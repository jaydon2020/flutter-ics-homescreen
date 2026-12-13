import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';
import 'package:flutter_ics_homescreen/data/services/obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/obex_transfer.dart';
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
  int _nextTransferId = 0;
  bool _disposed = false;
  String? _requestedAddress;
  CachedPhonebook? _cachedPhonebook;
  Future<void> _lifecycle = Future.value();
  Future<void> _pbap = Future.value();

  bool _isCurrent(int generation, [ObexBackend? backend]) =>
      !_disposed &&
      generation == _generation &&
      (backend == null || identical(backend, _backend));

  @override
  PhoneDataState build() {
    ref.onDispose(() {
      _disposed = true;
      ++_generation;
      unawaited(
        _lifecycle.then((_) => _pbap).then((_) => _disposeNative()),
      );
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
      debugPrint('Could not load cached contacts (${error.runtimeType})');
    }
  }

  void _syncBluetooth(BluetoothState bluetooth) {
    if (_disposed) return;
    final device = bluetooth.connectedPhone;
    final address = device?.address;
    if (address == _requestedAddress &&
        (address != null || state.deviceAddress == null)) {
      return;
    }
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
    final operations = _pbap;
    final task = _lifecycle.then((_) async {
      await operations;
      await _disposeNative();
      if (!_isCurrent(generation)) return;
      await cachedContacts;
      if (!_isCurrent(generation)) return;
      ObexBackend? localBackend;
      Directory? localTempDir;
      try {
        localBackend = ref.read(obexBackendFactoryProvider)();
        localTempDir = await Directory.systemTemp.createTemp('agl-phone-');
        if (!_isCurrent(generation)) {
          await localBackend.close();
          if (await localTempDir.exists()) {
            await localTempDir.delete(recursive: true);
          }
          return;
        }
        await localBackend.open(address).timeout(const Duration(seconds: 15));
        if (!_isCurrent(generation)) {
          await localBackend.close();
          if (await localTempDir.exists()) {
            await localTempDir.delete(recursive: true);
          }
          return;
        }
        final backend = localBackend;
        _backend = backend;
        _temporaryDirectory = localTempDir;
        localBackend = null;
        localTempDir = null;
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
        try {
          await localBackend?.close();
        } catch (_) {}
        if (localTempDir != null && await localTempDir.exists()) {
          try {
            await localTempDir.delete(recursive: true);
          } catch (_) {}
        }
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
    _requestedAddress = null;
    _cachedPhonebook = null;
    state = const PhoneDataState();
    final operations = _pbap;
    final task =
        _lifecycle.then((_) => operations).then((_) => _disposeNative());
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  Future<void> _handleServiceLoss() async {
    final generation = _generation;
    final saved = state;
    await _disconnect();
    if (_disposed ||
        _generation != generation + 1 ||
        _requestedAddress != null ||
        ref.read(bluetoothProvider).connectedPhone?.address !=
            saved.deviceAddress) {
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
      debugPrint('Could not close phone data session (${error.runtimeType})');
    }
    try {
      if (directory != null && await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (error) {
      debugPrint(
        'Could not remove PBAP temporary files (${error.runtimeType})',
      );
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
    if (state.status != PhoneConnectionStatus.ready ||
        backend == null ||
        directory == null ||
        address == null) {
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
      debugPrint('Could not save cached contacts (${error.runtimeType})');
      if (_isCurrent(generation, backend)) {
        _setError('Contacts loaded, but could not be saved.');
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
    if (state.status != PhoneConnectionStatus.ready ||
        backend == null ||
        directory == null) {
      return Future.value();
    }
    return _queuePhonebook(() async {
      if (!_isCurrent(generation, backend)) return;
      try {
        List<RecentCall> recents;
        String? warning;
        try {
          recents = await _pullRecents(
            backend,
            generation,
            'cch',
            '${directory.path}/combined.vcf',
          );
        } catch (_) {
          final lists = <List<RecentCall>>[];
          var failedFolders = 0;
          Object? lastError;
          for (final item in const [
            ('ich', 'incoming.vcf'),
            ('och', 'outgoing.vcf'),
            ('mch', 'missed.vcf'),
          ]) {
            if (!_isCurrent(generation, backend)) return;
            try {
              lists.add(await _pullRecents(
                backend,
                generation,
                item.$1,
                '${directory.path}/${item.$2}',
              ));
            } catch (error) {
              failedFolders++;
              lastError = error;
            }
          }
          if (lists.isEmpty) throw lastError ?? StateError('No call history');
          if (failedFolders > 0) {
            warning = 'Some call history folders are unavailable. '
                'Showing the calls this phone provided.';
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
          error: warning,
          clearError: warning == null &&
              ((state.error?.startsWith('Call history unavailable:') ?? false) ||
                  (state.error?.startsWith('Some call history folders') ??
                      false)),
        );
      } catch (error) {
        if (!_isCurrent(generation, backend)) return;
        state = state.copyWith(
          error: 'Call history unavailable: ${_friendlyError(error)}',
        );
      }
    });
  }

  void clearError() => state = state.copyWith(clearError: true);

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
    final file = File('$target.${_nextTransferId++}');
    Future<void> removeFile() async {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {
        debugPrint('Could not remove PBAP transfer file');
      }
    }

    try {
      if (await file.exists()) await file.delete();
      await ObexTransfer(
              backend: backend,
              isCurrent: () => _isCurrent(generation, backend),
              maxBytes: maxPhonebookBytes,
              onAbandoned: removeFile)
          .run(() => backend.pullAllPhonebook(file.path, filters: filters));
      return await readBoundedText(file, maxPhonebookBytes);
    } finally {
      await removeFile();
    }
  }

  void _setError(Object error) {
    state = state.copyWith(error: _friendlyError(error), busy: false);
  }
}

String _friendlyError(Object error) {
  if (error is String) return error;
  if (error is TimeoutException) {
    return 'Request timed out. Check your phone and retry.';
  }
  if (error is FileSystemException) {
    return 'Could not access local phone storage.';
  }
  if (error is FormatException) {
    return 'Received unreadable phone data.';
  }
  if (error is ObexTransferException) {
    return 'Bluetooth data transfer did not complete.';
  }
  final detail = error.toString().toLowerCase();
  if (detail.contains('access denied') ||
      detail.contains('permission denied') ||
      detail.contains('not authorized')) {
    return 'Access denied. Allow phonebook access on your phone and retry.';
  }
  return 'Check Bluetooth phone access and retry.';
}

final phoneDataProvider = NotifierProvider<PhoneDataNotifier, PhoneDataState>(
  PhoneDataNotifier.new,
);
