import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';
import 'package:flutter_ics_homescreen/data/services/obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/phone_parsers.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final obexBackendFactoryProvider = Provider<ObexBackend Function()>(
  (ref) => NativeObexBackend.new,
);

final contactStoreProvider = Provider<ContactStore?>(
  (ref) => ContactStore.forCurrentUser(),
);

class PhoneDataNotifier extends Notifier<PhoneDataState> {
  ObexBackend? _backend;
  Directory? _temporaryDirectory;
  StreamSubscription<BlueZObexEvent>? _eventSubscription;
  int _generation = 0;
  bool _disposed = false;
  String? _requestedAddress;
  CachedPhonebook? _cachedPhonebook;
  Future<void> _lifecycle = Future.value();
  Future<void> _pbap = Future.value();
  final _transferSnapshots = <String, BlueZObexTransferProps>{};

  bool _isCurrent(int generation, [ObexBackend? backend]) =>
      !_disposed &&
      generation == _generation &&
      (backend == null || identical(backend, _backend));

  @override
  PhoneDataState build() {
    ref.onDispose(() {
      _disposed = true;
      ++_generation;
      unawaited(_lifecycle.then((_) => _disposeNative()));
    });
    ref.listen(bluetoothProvider, (previous, next) => _syncBluetooth(next));
    return const PhoneDataState();
  }

  void connect() => _syncBluetooth(ref.read(bluetoothProvider));

  Future<void> _loadCachedContacts(int generation, String address) async {
    if (!_isCurrent(generation)) return;
    try {
      final cached = await ref.read(contactStoreProvider)?.load(address);
      final contacts = cached == null
          ? <PhoneContact>[]
          : await compute(parseAndSortContacts, cached.source);
      if (!_isCurrent(generation)) return;
      _cachedPhonebook = cached;
      state = state.copyWith(
        contacts: contacts,
        contactsAddress: address,
      );
    } catch (error) {
      // A damaged cache should not prevent a fresh phonebook transfer.
      if (_isCurrent(generation)) {
        _cachedPhonebook = null;
        state = state.copyWith(contacts: const [], contactsAddress: address);
      }
      debugPrint('Could not load cached contacts: $error');
    }
  }

  void _syncBluetooth(BluetoothState bluetooth) {
    if (_disposed) return;
    final device = bluetooth.connectedPhone;
    final address = device?.address;
    if (address == _requestedAddress) return;
    if (address == null) {
      unawaited(_disconnect());
    } else {
      unawaited(
        _connect(
          address,
          bluetoothDeviceName(device!),
        ),
      );
    }
  }

  Future<void> retry() async {
    final bluetooth = ref.read(bluetoothProvider);
    final connected = bluetooth.connectedPhone;
    if (connected == null) {
      _syncBluetooth(bluetooth);
      return;
    }
    await _connect(
      connected.address,
      bluetoothDeviceName(connected),
      forceContacts: true,
    );
  }

  Future<void> _connect(
    String address,
    String name, {
    bool forceContacts = false,
  }) async {
    final generation = ++_generation;
    _transferSnapshots.clear();
    _requestedAddress = address;
    state = PhoneDataState(
      status: PhoneConnectionStatus.connecting,
      deviceAddress: address,
      deviceName: name,
      contacts: state.contactsAddress == address ? state.contacts : const [],
      contactsAddress: address,
      busy: true,
    );
    final cachedContacts = _loadCachedContacts(generation, address);
    final task = _lifecycle.then((_) async {
      await _disposeNative();
      if (!_isCurrent(generation)) return;
      await cachedContacts;
      if (!_isCurrent(generation)) return;
      try {
        final backend = ref.read(obexBackendFactoryProvider)();
        _backend = backend;
        _temporaryDirectory = await Directory.systemTemp.createTemp(
          'agl-phone-',
        );
        if (!_isCurrent(generation, backend)) return;
        await backend.open(address).timeout(const Duration(seconds: 15));
        if (!_isCurrent(generation, backend)) return;
        _eventSubscription = backend.events.listen(
          (event) {
            if (!_isCurrent(generation, backend)) return;
            final payload = event.payload;
            if (payload is BlueZObexObjectRemoved &&
                payload.interfaceName == 'org.bluez.obex.Session1' &&
                payload.objectPath == backend.sessionPath) {
              unawaited(_handleServiceLoss());
              return;
            }
            if (payload is BlueZObexTransferProps) _recordTransfer(payload);
          },
          onError: (Object error) {
            if (_isCurrent(generation, backend)) _setError(error);
          },
          onDone: () {
            if (_isCurrent(generation, backend)) {
              unawaited(_handleServiceLoss());
            }
          },
        );
        state = state.copyWith(
          status: PhoneConnectionStatus.ready,
          busy: false,
          clearError: true,
        );
      } catch (_) {
        await _disposeNative();
        rethrow;
      }
    });
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    try {
      await task;
      if (!_isCurrent(generation)) return;
      await refreshContacts(force: forceContacts);
      if (!_isCurrent(generation)) return;
      await refreshRecents();
    } catch (error) {
      if (!_isCurrent(generation)) return;
      state = state.copyWith(
        status: PhoneConnectionStatus.error,
        busy: false,
        error: _friendlyError(error),
      );
    }
  }

  Future<void> _disconnect() async {
    ++_generation;
    _transferSnapshots.clear();
    _requestedAddress = null;
    state = const PhoneDataState();
    final task = _lifecycle.then((_) => _disposeNative());
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  Future<void> _handleServiceLoss() async {
    final generation = _generation;
    final saved = state;
    await _disconnect();
    if (_disposed ||
        _generation != generation + 1 ||
        _requestedAddress != null) {
      return;
    }
    state = saved.copyWith(
      status: PhoneConnectionStatus.error,
      busy: false,
      pbapAvailable: false,
      error: 'Bluetooth data service disconnected',
    );
  }

  Future<void> _disposeNative() async {
    final subscription = _eventSubscription;
    final backend = _backend;
    final directory = _temporaryDirectory;
    _eventSubscription = null;
    _backend = null;
    _temporaryDirectory = null;
    await subscription?.cancel();
    // Removing our sessions cancels their transfers. Never cancel the global
    // ObjectManager transfer list: it includes other applications' transfers.
    try {
      await backend?.close();
    } catch (error) {
      debugPrint('Could not close phone data session: $error');
    }
    if (directory != null && await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  Future<void> _queuePhonebook(Future<void> Function() operation) {
    final task = _pbap.then((_) => operation());
    _pbap = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  Future<void> refreshContacts({bool force = false}) {
    final backend = _backend;
    final directory = _temporaryDirectory;
    final address = state.deviceAddress;
    final generation = _generation;
    if (backend == null || directory == null || address == null) {
      return Future.value();
    }
    return _queuePhonebook(() async {
      if (!_isCurrent(generation, backend)) return;
      try {
        await backend.selectPhonebook('int', 'pb');
        String? revision;
        try {
          await backend.updatePhonebookVersion();
          final props = await backend.phonebookProperties();
          if (props.databaseIdentifier.isNotEmpty &&
              props.primaryCounter.isNotEmpty &&
              props.secondaryCounter.isNotEmpty) {
            revision = jsonEncode([
              props.databaseIdentifier,
              props.primaryCounter,
              props.secondaryCounter,
            ]);
          }
        } catch (_) {} // PBAP version counters are optional.
        final cached = _cachedPhonebook;
        String? listing;
        if (revision == null || cached?.revision == null) {
          try {
            final size = await backend.phonebookSize();
            final entries = await backend.listPhonebook(
              filters: const {'Order': 'indexed', 'MaxCount': 65535},
            );
            if (entries.length == size) {
              final rows = entries.map((e) => [e.vcard, e.name]).toList()
                ..sort((a, b) => a[0].compareTo(b[0]));
              listing = jsonEncode(rows);
            }
          } catch (_) {} // An inconclusive check requires a full transfer.
        }
        if (!_isCurrent(generation, backend)) return;
        // shortcut: Listings omit numbers/photos. Without version counters,
        // edits to those fields require the explicit Refresh contacts action.
        final unchanged = cached != null &&
            cached.address.replaceAll(':', '').toLowerCase() ==
                address.replaceAll(':', '').toLowerCase() &&
            (revision != null
                ? revision == cached.revision
                : listing != null && listing == cached.listing);
        if (!force && unchanged) {
          state = state.copyWith(
            pbapAvailable: true,
            clearError: state.error?.startsWith('Contacts ') ?? false,
          );
          await _saveContacts(cached, generation, backend);
          return;
        }
        final source = await _pullPhonebook(
            backend, generation, '${directory.path}/contacts.vcf',
            filters: const {
              'Format': 'vcard30',
              'Fields': ['FN', 'N', 'TEL', 'UID', 'PHOTO'],
            });
        validatePhonebook(source);
        if (source.trim().isEmpty && await backend.phonebookSize() != 0) {
          throw const FormatException('Received an incomplete phonebook');
        }
        if (!_isCurrent(generation, backend)) return;
        final updated = CachedPhonebook(
          address: address,
          source: source,
          revision: revision,
          listing: listing,
        );
        final contacts = await compute(parseAndSortContacts, source);
        if (!_isCurrent(generation, backend)) return;
        state = state.copyWith(
          contacts: contacts,
          contactsAddress: address,
          pbapAvailable: true,
          clearError: state.error?.startsWith('Contacts ') ?? false,
        );
        _cachedPhonebook = updated;
        await _saveContacts(updated, generation, backend);
        if (_isCurrent(generation, backend) &&
            RegExp('BEGIN:VCARD', caseSensitive: false)
                    .allMatches(source)
                    .length >
                maxContacts) {
          _setError(
              'Showing the first $maxContacts contacts. The phonebook exceeds the supported contact limit.');
        }
      } catch (error) {
        if (!_isCurrent(generation, backend)) return;
        state = state.copyWith(
          pbapAvailable: false,
          error: 'Contacts unavailable: ${_friendlyError(error)}',
        );
      }
    });
  }

  Future<void> _saveContacts(
    CachedPhonebook phonebook,
    int generation,
    ObexBackend backend,
  ) async {
    try {
      final store = ref.read(contactStoreProvider);
      if (store == null) {
        throw StateError('No contact storage directory is configured');
      }
      await store.save(
        phonebook.address,
        phonebook.source,
        revision: phonebook.revision,
        listing: phonebook.listing,
      );
    } catch (error) {
      if (_isCurrent(generation, backend)) {
        _setError('Contacts loaded but could not be saved: $error');
      }
    }
  }

  Future<List<PhoneContact>> searchContacts(String query) async {
    return state.contacts
        .where((contact) => phoneContactMatchesQuery(contact, query))
        .toList();
  }

  Future<void> refreshRecents() {
    final backend = _backend;
    final directory = _temporaryDirectory;
    final generation = _generation;
    if (backend == null || directory == null) return Future.value();
    return _queuePhonebook(() async {
      if (!_isCurrent(generation, backend)) return;
      try {
        List<RecentCall> recents;
        try {
          recents = await _pullRecents(
            backend,
            generation,
            'cch',
            '${directory.path}/combined.vcf',
          );
        } catch (_) {
          final lists = <List<RecentCall>>[];
          for (final item in const [
            ('ich', 'incoming.vcf'),
            ('och', 'outgoing.vcf'),
            ('mch', 'missed.vcf'),
          ]) {
            lists.add(
              await _pullRecents(
                backend,
                generation,
                item.$1,
                '${directory.path}/${item.$2}',
              ),
            );
          }
          recents = lists.expand((items) => items).toList();
        }
        if (!_isCurrent(generation, backend)) return;
        final unique = <String, RecentCall>{
          for (final item in recents) item.id: item,
        };
        final sorted = unique.values.toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        if (sorted.length > maxRecentCalls) {
          _setError(
              'Showing the latest $maxRecentCalls calls. Call history exceeds the supported limit.');
        }
        state = state.copyWith(
          recents: sorted.take(maxRecentCalls).toList(),
          clearError:
              state.error?.startsWith('Call history unavailable:') ?? false,
        );
      } catch (error) {
        if (!_isCurrent(generation, backend)) return;
        state = state.copyWith(
          error: 'Call history unavailable: ${_friendlyError(error)}',
        );
      }
    });
  }

  Future<List<RecentCall>> _pullRecents(
    ObexBackend backend,
    int generation,
    String phonebook,
    String target,
  ) async {
    if (!_isCurrent(generation, backend)) {
      throw StateError('Phone disconnected');
    }
    await backend.selectPhonebook('int', phonebook);
    final source = await _pullPhonebook(backend, generation, target);
    final recents = await compute(parseVCardRecents, source);
    if (_isCurrent(generation, backend) &&
        RegExp('BEGIN:VCARD', caseSensitive: false).allMatches(source).length >
            maxRecentCalls) {
      _setError(
          'Showing the first $maxRecentCalls calls per phonebook. Call history exceeds the supported limit.');
    }
    return recents;
  }

  Future<String> _pullPhonebook(
      ObexBackend backend, int generation, String target,
      {Map<String, Object?> filters = const {'Format': 'vcard30'}}) async {
    final file = File(target);
    BlueZObexTransferResult? transfer;
    try {
      if (await file.exists()) await file.delete();
      if (!_isCurrent(generation, backend)) {
        throw StateError('Phone disconnected');
      }
      _transferSnapshots.clear();
      transfer = await backend.pullAllPhonebook(target, filters: filters);
      await _waitForTransfer(transfer,
          backend: backend, generation: generation);
      return await readBoundedText(file, maxPhonebookBytes);
    } catch (_) {
      if (transfer != null) {
        try {
          await backend.cancelTransfer(transfer.transferPath);
        } catch (_) {
          // The completed/removed transfer or disconnected session may no longer exist.
        }
      }
      rethrow;
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {
        debugPrint('Could not remove PBAP transfer file');
      }
    }
  }

  bool _transferFinished(BlueZObexTransferProps? props) =>
      props?.status.toLowerCase() == 'complete' ||
      props?.status.toLowerCase() == 'error';

  void _recordTransfer(BlueZObexTransferProps props) {
    final session = _backend?.sessionPath;
    if (session == null || !props.objectPath.startsWith('$session/')) return;
    // A late polling response must not overwrite a terminal event snapshot.
    if (!_transferFinished(_transferSnapshots[props.objectPath])) {
      _transferSnapshots[props.objectPath] = props;
    }
  }

  Future<void> _waitForTransfer(
    BlueZObexTransferResult transfer, {
    required ObexBackend backend,
    required int generation,
  }) async {
    if (!_isCurrent(generation, backend)) {
      throw StateError('Phone disconnected');
    }
    final id = transfer.transferPath;
    final initial = {
      for (final property in transfer.properties)
        property.key.toLowerCase(): property.value,
    };
    if (initial.containsKey('status')) {
      _recordTransfer(
        BlueZObexTransferProps(
          objectPath: id,
          status: initial['status']!,
          size: int.tryParse(initial['size'] ?? '') ?? 0,
          transferred: int.tryParse(initial['transferred'] ?? '') ?? 0,
        ),
      );
    }
    final absoluteDeadline = DateTime.now().add(const Duration(minutes: 5));
    var inactivityDeadline = DateTime.now().add(const Duration(seconds: 30));
    var lastTransferred = -1;
    try {
      while (DateTime.now().isBefore(absoluteDeadline) &&
          DateTime.now().isBefore(inactivityDeadline)) {
        if (!_isCurrent(generation, backend)) {
          throw StateError('Phone disconnected');
        }
        var props = _transferSnapshots[id];
        if (!_transferFinished(props)) {
          try {
            final polled = await backend.transferProperties(id);
            if (!_isCurrent(generation, backend)) {
              throw StateError('Phone disconnected');
            }
            _recordTransfer(polled);
            props = _transferSnapshots[id];
          } catch (error) {
            if (!error.toString().contains('UnknownObject')) rethrow;
            // Native events queued while GetAll was in flight can confirm that
            // BlueZ completed or failed the transfer before removing its object.
            if (!_transferFinished(_transferSnapshots[id])) {
              await Future<void>.delayed(const Duration(milliseconds: 200));
            }
            props = _transferSnapshots[id];
            if (!_transferFinished(props)) rethrow;
          }
        }
        if (!_isCurrent(generation, backend)) {
          throw StateError('Phone disconnected');
        }
        if (props!.transferred > lastTransferred) {
          lastTransferred = props.transferred;
          inactivityDeadline = DateTime.now().add(
            const Duration(seconds: 30),
          );
        }
        if (props.size > maxPhonebookBytes ||
            props.transferred > maxPhonebookBytes) {
          await backend.cancelTransfer(id);
          throw const FormatException(
              'Phonebook exceeds the supported size limit');
        }
        final status = props.status.toLowerCase();
        if (status == 'complete') return;
        if (status == 'error') throw StateError('OBEX transfer failed');
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      await backend.cancelTransfer(id);
      throw TimeoutException(
        DateTime.now().isAfter(absoluteDeadline)
            ? 'OBEX transfer exceeded 5 minutes'
            : 'OBEX transfer made no progress for 30 seconds',
      );
    } finally {
      _transferSnapshots.remove(id);
    }
  }

  void _setError(Object error) {
    state = state.copyWith(error: _friendlyError(error), busy: false);
  }
}

String _friendlyError(Object error) =>
    error.toString().replaceFirst(RegExp(r'^\w+(?:Exception|Error):\s*'), '');

final phoneDataProvider = NotifierProvider<PhoneDataNotifier, PhoneDataState>(
  PhoneDataNotifier.new,
);
