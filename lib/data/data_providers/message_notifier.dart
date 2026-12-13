import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/data/services/bmessage_codec.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/obex_transfer.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';

final mapObexBackendFactoryProvider =
    Provider<MapObexBackend Function()>((ref) => NativeMapObexBackend.new);

final messageStoreProvider =
    Provider<MessageStore?>((ref) => MessageStore.forCurrentUser());

class MessageNotifier extends Notifier<MessagesState> {
  MessageNotifier({
    this.bodySyncBudget = maxMessageSyncTime,
    this.postSendFallbackDelay = const Duration(seconds: 2),
  });
  static const int postSendSentSyncCount = 10;
  final Duration bodySyncBudget;
  final Duration postSendFallbackDelay;
  MapObexBackend? _backend;
  Directory? _temporaryDirectory;
  StreamSubscription<BlueZObexEvent>? _eventSubscription;
  Timer? _refreshTimer;
  Future<void> _connectionQueue = Future.value();
  Future<void> _operationQueue = Future.value();
  final _remotePaths = <String>{};
  int _generation = 0;
  int _nextTransferId = 0;
  int _inboxOffset = 0;
  int _sentOffset = 0;
  bool _hasMoreInbox = false;
  bool _hasMoreSent = false;
  bool _disposed = false;
  bool _operationRunning = false;
  bool _refreshPending = false;
  String? _requestedAddress;

  bool _current(int generation, [MapObexBackend? backend]) =>
      !_disposed &&
      generation == _generation &&
      (backend == null || identical(backend, _backend));

  List<MessageItem> get _items =>
      [for (final thread in state.threads) ...thread.messages];

  @override
  MessagesState build() {
    ref.listen(bluetoothProvider, (previous, next) => _syncBluetooth(next));
    ref.listen(
      phoneDataProvider.select(
        (phone) => (phone.contactsAddress, phone.contacts),
      ),
      (_, __) {
        if (!_disposed && state.threads.isNotEmpty) {
          state = state.copyWith(threads: _group(_items));
        }
      },
    );
    ref.onDispose(() {
      _disposed = true;
      ++_generation;
      _refreshTimer?.cancel();
      unawaited(_connectionQueue
          .then((_) => _operationQueue)
          .then((_) => _disposeNative()));
    });
    return const MessagesState();
  }

  void connect() => _syncBluetooth(ref.read(bluetoothProvider));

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
      unawaited(_connect(address, bluetoothDeviceName(device!)));
    }
  }

  Future<void> retry() async {
    final bluetooth = ref.read(bluetoothProvider);
    if (bluetooth.operation != null) return;
    final device = bluetooth.connectedPhone;
    if (device == null) {
      _syncBluetooth(bluetooth);
      return;
    }
    await _connect(device.address, bluetoothDeviceName(device));
  }

  Future<void> _connect(String address, String name) async {
    final generation = ++_generation;
    _requestedAddress = address;
    _refreshPending = false;
    _inboxOffset = 0;
    _sentOffset = 0;
    _hasMoreInbox = false;
    _hasMoreSent = false;
    _refreshTimer?.cancel();
    _remotePaths.clear();
    state = MessagesState(
        status: MessagesConnectionStatus.connecting,
        deviceAddress: address,
        deviceName: name);
    final operations = _operationQueue;
    final task = _connectionQueue.then((_) async {
      await operations;
      await _disposeNative();
      if (!_current(generation)) return;
      try {
        final cached = await ref.read(messageStoreProvider)?.load(address) ??
            <MessageItem>[];
        if (!_current(generation)) return;
        state = state.copyWith(threads: _group(cached));
      } catch (error) {
        _report(
            generation,
            'Saved messages could not be loaded. Refresh to download them again.',
            error);
      }
      if (!_current(generation)) return;
      MapObexBackend? localBackend;
      Directory? localTempDir;
      try {
        localBackend = ref.read(mapObexBackendFactoryProvider)();
        localTempDir = await Directory.systemTemp.createTemp('agl-map-');
        if (!_current(generation)) {
          await localBackend.close();
          if (await localTempDir.exists()) {
            await localTempDir.delete(recursive: true);
          }
          return;
        }
        await localBackend.open(address).timeout(const Duration(seconds: 15));
        if (!_current(generation)) {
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
        _eventSubscription = backend.events.listen((event) {
          if (!_current(generation, backend)) return;
          final payload = event.payload;
          if (payload is BlueZObexObjectRemoved &&
              payload.interfaceName == 'org.bluez.obex.Session1' &&
              payload.objectPath == backend.sessionPath) {
            unawaited(_handleServiceLoss());
            return;
          }
          final added = event.payload is BlueZObexObjectAdded &&
              (event.payload! as BlueZObexObjectAdded).interfaceName ==
                  'org.bluez.obex.Message1';
          final removed = event.payload is BlueZObexObjectRemoved &&
              (event.payload! as BlueZObexObjectRemoved).interfaceName ==
                  'org.bluez.obex.Message1';
          if (event.type == BlueZObexEventType.message || added || removed) {
            _refreshPending = true;
            if (!_operationRunning) _scheduleRefresh(generation, backend);
          }
        }, onError: (Object error) {
          _report(
              generation,
              'The phone message service is unavailable. Reconnect the phone and retry.',
              error);
        }, onDone: () {
          if (_current(generation, backend)) unawaited(_handleServiceLoss());
        });
        state = state.copyWith(status: MessagesConnectionStatus.connected);
      } catch (error) {
        try {
          await localBackend?.close();
        } catch (_) {}
        if (localTempDir != null && await localTempDir.exists()) {
          try {
            await localTempDir.delete(recursive: true);
          } catch (_) {}
        }
        if (!_current(generation)) return;
        await _disposeNative();
        if (!_current(generation)) return;
        state = state.copyWith(status: MessagesConnectionStatus.error);
        _report(
            generation,
            'Message Access is unavailable. Allow message access on your phone and retry.',
            error);
      }
    });
    _connectionQueue = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
    if (_current(generation) &&
        state.status == MessagesConnectionStatus.connected) {
      await refresh();
    }
  }

  Future<void> _disconnect() async {
    ++_generation;
    _requestedAddress = null;
    _refreshPending = false;
    _inboxOffset = 0;
    _sentOffset = 0;
    _hasMoreInbox = false;
    _hasMoreSent = false;
    _remotePaths.clear();
    _refreshTimer?.cancel();
    state = const MessagesState();
    final operations = _operationQueue;
    final task =
        _connectionQueue.then((_) => operations).then((_) => _disposeNative());
    _connectionQueue = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  Future<void> _handleServiceLoss() async {
    final generation = _generation;
    final saved = state;
    await _disconnect();
    if (!_disposed &&
        _generation == generation + 1 &&
        _requestedAddress == null &&
        ref.read(bluetoothProvider).connectedPhone?.address ==
            saved.deviceAddress) {
      state = saved.copyWith(
          status: MessagesConnectionStatus.error,
          syncing: false,
          loadingMore: false,
          sending: false,
          error:
              'Bluetooth message service disconnected. Reconnect the phone and retry.');
    }
  }

  Future<void> _disposeNative() async {
    final events = _eventSubscription;
    final backend = _backend;
    final temp = _temporaryDirectory;
    _eventSubscription = null;
    _backend = null;
    _temporaryDirectory = null;
    await events?.cancel();
    try {
      await backend?.close();
    } catch (error) {
      debugPrint('Could not close MAP (${error.runtimeType})');
    }
    try {
      if (temp != null && await temp.exists()) {
        await temp.delete(recursive: true);
      }
    } catch (error) {
      debugPrint(
        'Could not remove MAP temporary files (${error.runtimeType})',
      );
    }
  }

  Future<void> _queue(Future<void> Function(int, MapObexBackend) operation) {
    final generation = _generation;
    final backend = _backend;
    if (backend == null) return Future.value();
    final task = _operationQueue.then((_) async {
      if (!_current(generation, backend)) return;
      _operationRunning = true;
      try {
        await operation(generation, backend);
      } finally {
        _operationRunning = false;
        if (_current(generation, backend) && _refreshPending) {
          _scheduleRefresh(generation, backend);
        }
      }
    });
    _operationQueue = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  void _scheduleRefresh(int generation, MapObexBackend backend) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 500), () {
      if (_current(generation, backend) &&
          !_operationRunning &&
          !state.syncing) {
        unawaited(refresh());
      }
    });
  }

  void _check(int generation, MapObexBackend backend) {
    if (!_current(generation, backend)) throw StateError('Phone disconnected');
  }

  void _report(int generation, String message, Object error) {
    debugPrint('MAP: $message (${error.runtimeType})');
    if (_current(generation)) state = state.copyWith(error: message);
  }

  Future<void> _persist(int generation) async {
    if (!_current(generation)) return;
    final address = state.deviceAddress;
    final store = ref.read(messageStoreProvider);
    if (address == null) return;
    try {
      if (store == null) throw StateError('No user data directory');
      await store.save(address, _items);
    } catch (error) {
      _report(
          generation,
          'Messages are available, but could not be saved. Check free storage and try Refresh.',
          error);
    }
  }

  Future<List<BlueZObexMessageProps>> _listPage(
    MapObexBackend backend,
    String folder,
    int generation, {
    int offset = 0,
    int maxCount = maxMessagesPerFolder,
  }) async {
    _check(generation, backend);
    // MAP listings are newest first; bounded Offset/MaxCount pages avoid scanning all history.
    final page = await backend.listMessages(folder, filters: {
      'Offset': offset,
      'MaxCount': maxCount,
      'SubjectLength': 128,
    }).timeout(const Duration(seconds: 30));
    _check(generation, backend);
    return {
      for (final props in page.take(maxCount))
        props.objectPath: props
    }.values.toList();
  }

  Future<void> _downloadBodies(
    MapObexBackend backend,
    int generation,
    List<MessageItem> targets,
  ) async {
    var failures = 0;
    var downloaded = 0;
    var bodyBytes = _items.fold<int>(
        0,
        (size, item) =>
            size + (item.body == null ? 0 : utf8.encode(item.body!).length));
    var bodyLimited = false;
    var timeLimited = false;
    final deadline = DateTime.now().add(bodySyncBudget);
    final updates = <String, String>{};
    Future<void> publishBodies() async {
      if (updates.isEmpty) return;
      state = state.copyWith(
          threads: _group([
        for (final item in _items)
          updates.containsKey(item.props.objectPath)
              ? item.copyWith(body: updates[item.props.objectPath])
              : item
      ]));
      updates.clear();
      await _persist(generation);
    }

    for (final item in targets.where((item) => item.body == null)) {
      _check(generation, backend);
      if (!DateTime.now().isBefore(deadline)) {
        timeLimited = true;
        break;
      }
      if (bodyBytes >= maxMessageBodyBytes) {
        bodyLimited = true;
        break;
      }
      if (item.props.size > maxMessageBytes) {
        failures++;
        continue;
      }
      try {
        final body = await _readBody(backend, item.props.objectPath, generation,
            deadline: deadline);
        _check(generation, backend);
        final size = utf8.encode(body).length;
        if (bodyBytes + size > maxMessageBodyBytes) {
          bodyLimited = true;
          break;
        }
        bodyBytes += size;
        updates[item.props.objectPath] = body;
        downloaded++;
        if (downloaded % 20 == 0) await publishBodies();
      } catch (error) {
        _check(generation, backend);
        if (!DateTime.now().isBefore(deadline)) {
          timeLimited = true;
          break;
        }
        failures++;
        debugPrint(
          'MAP: Could not download message (${error.runtimeType})',
        );
      }
    }
    await publishBodies();
    _check(generation, backend);
    if (failures > 0 || bodyLimited || timeLimited) {
      state = state.copyWith(
          error: '${bodyLimited ? 'Message text limit reached (8 MiB). ' : ''}'
              '${timeLimited ? 'Download paused to keep sync responsive. ' : ''}'
              '${failures > 0 ? '$failures messages could not be downloaded (maximum 1 MiB per message). ' : ''}'
              'Downloaded messages are available. Refresh retries missing bodies within this limit.');
    }
  }

  // Revalidate the window the user has already loaded, not the entire phone.
  Future<({List<BlueZObexMessageProps> items, int offset, bool hasMore})>
      _listWindow(MapObexBackend backend, String folder, int generation,
          int count) async {
    final items = <BlueZObexMessageProps>[];
    var hasMore = true;
    do {
      final page =
          await _listPage(backend, folder, generation, offset: items.length);
      items.addAll(page);
      hasMore = page.length == maxMessagesPerFolder;
    } while (hasMore && items.length < count);
    return (items: items, offset: items.length, hasMore: hasMore);
  }

  List<MessageItem> _mergeFolderRefresh({
    required List<MessageItem> existing,
    required List<BlueZObexMessageProps> latestPage,
    required Map<String, MessageItem> oldByKey,
    required bool preserveOlderPages,
  }) {
    final latestItems = <MessageItem>[
      for (final props in latestPage)
        if (!props.deleted)
          MessageItem(
            props: props,
            body: oldByKey[MessageItem(props: props).cacheKey]?.body,
          ),
    ];
    if (!preserveOlderPages) return latestItems;
    // Handles survive OBEX session changes; full object paths do not.
    final handles = {for (final props in latestPage) _handle(props)};
    // Missing boundary ties may be displaced by arrivals. Keep them until a
    // complete listing can distinguish displacement from external deletion.
    final cutoff = latestPage
        .map((props) => MessageItem(props: props).time)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    return [
      ...latestItems,
      for (final item in existing)
        if (!item.props.deleted &&
            !handles.contains(_handle(item.props)) &&
            !item.time.isAfter(cutoff))
          item,
    ];
  }

  String _handle(BlueZObexMessageProps props) =>
      props.objectPath.split('/').last;

  Future<void> refresh() {
    if (state.syncing ||
        state.loadingMore ||
        state.status != MessagesConnectionStatus.connected) {
      return Future.value();
    }
    _refreshTimer?.cancel();
    state = state.copyWith(syncing: true, clearError: true);
    _refreshPending = false;
    return _queue((generation, backend) async {
      try {
        try {
          await backend.updateInbox().timeout(const Duration(seconds: 10));
        } catch (_) {/* Optional MAP operation. */}
        _check(generation, backend);
        await backend
            .setFolder('/telecom/msg')
            .timeout(const Duration(seconds: 10));
        final existingItems = _items;
        final oldByKey = {
          for (final item in existingItems) item.cacheKey: item
        };
        final existingInbox =
            existingItems.where((item) => !item.outgoing).toList();
        final existingSent =
            existingItems.where((item) => item.outgoing).toList();
        final inboxDepth = _inboxOffset > existingInbox.length
            ? _inboxOffset
            : existingInbox.length;
        final sentDepth = _sentOffset > existingSent.length
            ? _sentOffset
            : existingSent.length;
        final inbox =
            await _listWindow(backend, 'inbox', generation, inboxDepth);
        final sent = await _listWindow(backend, 'sent', generation, sentDepth);
        _check(generation, backend);
        final mergedInbox = _mergeFolderRefresh(
          existing: existingInbox,
          latestPage: inbox.items,
          oldByKey: oldByKey,
          preserveOlderPages: inbox.hasMore,
        );
        final mergedSent = _mergeFolderRefresh(
          existing: existingSent,
          latestPage: sent.items,
          oldByKey: oldByKey,
          preserveOlderPages: sent.hasMore,
        );
        _inboxOffset = inbox.offset;
        _sentOffset = sent.offset;
        _hasMoreInbox = inbox.hasMore;
        _hasMoreSent = sent.hasMore;
        final items = [...mergedInbox, ...mergedSent]
          ..sort((a, b) => b.time.compareTo(a.time));
        final retainedPaths =
            items.map((item) => item.props.objectPath).toSet();
        _remotePaths
          ..retainAll(retainedPaths)
          ..addAll([...inbox.items, ...sent.items]
              .where((props) => !props.deleted)
              .map((props) => props.objectPath));
        final perFolder =
            _inboxOffset > _sentOffset ? _inboxOffset : _sentOffset;
        state = state.copyWith(
            threads: _group(items),
            hasMoreMessages: items.length < maxCachedMessages &&
                (_hasMoreInbox || _hasMoreSent),
            perFolderLimit: perFolder > maxMessagesPerFolder
                ? perFolder
                : maxMessagesPerFolder);
        await _persist(generation);
        await _downloadBodies(backend, generation, items);
      } catch (error) {
        _report(
            generation,
            'Could not sync messages. Saved messages are available. Check message access on your phone and retry.',
            error);
      } finally {
        if (_current(generation, backend)) {
          state = state.copyWith(syncing: false);
        }
      }
    });
  }

  Future<void> _refreshSentAfterSend({bool allowFallback = true}) {
    if (state.syncing ||
        state.loadingMore ||
        state.status != MessagesConnectionStatus.connected) {
      return Future.value();
    }
    _refreshTimer?.cancel();
    state = state.copyWith(syncing: true, clearError: allowFallback);
    final watch = Stopwatch()..start();
    return _queue((generation, backend) async {
      final queueWaitMs = watch.elapsedMilliseconds;
      var setFolderMs = 0;
      var listSentMs = 0;
      var bodiesMs = 0;
      var newCount = 0;
      var scheduleFallback = false;
      try {
        final setFolderStart = watch.elapsedMilliseconds;
        await backend
            .setFolder('/telecom/msg')
            .timeout(const Duration(seconds: 10));
        setFolderMs = watch.elapsedMilliseconds - setFolderStart;
        const limit = postSendSentSyncCount < maxMessagesPerFolder
            ? postSendSentSyncCount
            : maxMessagesPerFolder;
        final listSentStart = watch.elapsedMilliseconds;
        final page = await _listPage(
          backend,
          'sent',
          generation,
          offset: 0,
          maxCount: limit,
        );
        listSentMs = watch.elapsedMilliseconds - listSentStart;
        _check(generation, backend);
        final existingItems = _items;
        final oldByKey = {
          for (final item in existingItems) item.cacheKey: item
        };
        final existingSentHandles = {
          for (final item in existingItems)
            if (item.outgoing) _handle(item.props)
        };
        final latestHandles = {for (final props in page) _handle(props)};
        final latestSentItems = [
          for (final props in page)
            if (!props.deleted)
              MessageItem(
                props: props,
                body: oldByKey[MessageItem(props: props).cacheKey]?.body,
              ),
        ];
        final newlyDiscovered = [
          for (final item in latestSentItems)
            if (!existingSentHandles.contains(_handle(item.props))) item,
        ];
        newCount = newlyDiscovered.length;
        final preservedItems = [
          for (final item in existingItems)
            if (!item.outgoing || !latestHandles.contains(_handle(item.props)))
              item,
        ];
        final items = [...preservedItems, ...latestSentItems]
          ..sort((a, b) => b.time.compareTo(a.time));
        for (final props in page) {
          if (props.deleted) {
            _remotePaths.remove(props.objectPath);
          } else {
            _remotePaths.add(props.objectPath);
          }
        }
        _sentOffset += newlyDiscovered.length;
        state = state.copyWith(threads: _group(items));
        await _persist(generation);
        if (newlyDiscovered.isNotEmpty) {
          final bodiesStart = watch.elapsedMilliseconds;
          await _downloadBodies(backend, generation, newlyDiscovered);
          bodiesMs = watch.elapsedMilliseconds - bodiesStart;
        } else if (allowFallback) {
          scheduleFallback = true;
        }
      } catch (error) {
        _report(
            generation,
            'Could not sync sent messages. Saved messages are available. Check message access on your phone and retry.',
            error);
      } finally {
        debugPrint(
          'MAP post-send sent-refresh timing: '
          'queueWait=${queueWaitMs}ms setFolder=${setFolderMs}ms '
          'listSent=${listSentMs}ms bodies=${bodiesMs}ms '
          'total=${watch.elapsedMilliseconds}ms new=$newCount '
          'fallback=$scheduleFallback',
        );
        if (_current(generation, backend)) {
          state = state.copyWith(syncing: false);
          if (scheduleFallback && !_refreshPending) {
            _refreshTimer?.cancel();
            _refreshTimer = Timer(postSendFallbackDelay, () {
              if (_current(generation, backend) &&
                  !_operationRunning &&
                  !state.syncing &&
                  !state.loadingMore) {
                unawaited(_refreshSentAfterSend(allowFallback: false));
              }
            });
          }
        }
      }
    });
  }

  Future<void> loadMore() {
    if (state.syncing ||
        state.loadingMore ||
        !state.hasMoreMessages ||
        state.status != MessagesConnectionStatus.connected) {
      return Future.value();
    }
    state = state.copyWith(loadingMore: true, clearError: true);
    return _queue((generation, backend) async {
      try {
        await backend
            .setFolder('/telecom/msg')
            .timeout(const Duration(seconds: 10));
        final fetched = <BlueZObexMessageProps>[];
        var inboxOffset = _inboxOffset, sentOffset = _sentOffset;
        var hasMoreInbox = _hasMoreInbox, hasMoreSent = _hasMoreSent;
        if (_hasMoreInbox) {
          final page = await _listPage(
            backend,
            'inbox',
            generation,
            offset: _inboxOffset,
          );
          inboxOffset += page.length;
          hasMoreInbox = page.length >= maxMessagesPerFolder;
          fetched.addAll(page);
        }
        if (_hasMoreSent) {
          final page = await _listPage(
            backend,
            'sent',
            generation,
            offset: _sentOffset,
          );
          sentOffset += page.length;
          hasMoreSent = page.length >= maxMessagesPerFolder;
          fetched.addAll(page);
        }
        _check(generation, backend);
        _inboxOffset = inboxOffset;
        _sentOffset = sentOffset;
        _hasMoreInbox = hasMoreInbox;
        _hasMoreSent = hasMoreSent;
        final byHandle = {
          for (final item in _items) (item.outgoing, _handle(item.props)): item,
        };
        final oldByKey = {for (final item in _items) item.cacheKey: item};
        final added = <MessageItem>[];
        for (final props in fetched) {
          final candidate = MessageItem(props: props);
          final key = (candidate.outgoing, _handle(props));
          if (props.deleted) {
            byHandle.remove(key);
            continue;
          }
          final item = MessageItem(
            props: props,
            body: oldByKey[candidate.cacheKey]?.body,
          );
          byHandle[key] = item;
          added.add(item);
        }
        final merged = byHandle.values.toList()
          ..sort((a, b) => b.time.compareTo(a.time));
        _remotePaths.addAll(added.map((item) => item.props.objectPath));
        final perFolder =
            _inboxOffset > _sentOffset ? _inboxOffset : _sentOffset;
        state = state.copyWith(
          threads: _group(merged),
          hasMoreMessages: merged.length < maxCachedMessages &&
              (_hasMoreInbox || _hasMoreSent),
          perFolderLimit: perFolder > maxMessagesPerFolder
              ? perFolder
              : maxMessagesPerFolder,
        );
        await _persist(generation);
        if (added.isNotEmpty) {
          await _downloadBodies(backend, generation, added);
        }
      } catch (error) {
        _report(
          generation,
          'Could not load older messages. Check message access on your phone and retry.',
          error,
        );
      } finally {
        if (_current(generation, backend)) {
          state = state.copyWith(loadingMore: false);
        }
      }
    });
  }

  List<MessageThread> _group(List<MessageItem> items) {
    final grouped = <String, List<MessageItem>>{};
    final recent = items.toList()..sort((a, b) => b.time.compareTo(a.time));
    for (final item in recent.take(maxCachedMessages)) {
      final peer = item.peerAddress.isNotEmpty
          ? item.peerAddress
          : (item.props.conversationId != 0
              ? 'conversation:${item.props.conversationId}'
              : item.cacheKey);
      grouped.putIfAbsent(peer, () => []).add(item);
    }
    final contacts = ref.read(phoneDataProvider);
    final contactsMatchDevice = state.deviceAddress != null &&
        contacts.contactsAddress != null &&
        normalizeBluetoothAddress(contacts.contactsAddress!) ==
            normalizeBluetoothAddress(state.deviceAddress!);
    final threads = <MessageThread>[];
    for (final entry in grouped.entries) {
      entry.value.sort((a, b) => a.time.compareTo(b.time));
      var name = entry.value.last.outgoing
          ? entry.value.last.props.recipient
          : entry.value.last.props.sender;
      final address = entry.value
          .map((item) => item.peerAddress)
          .firstWhere((address) => address.isNotEmpty, orElse: () => '');
      if (name.isEmpty && contactsMatchDevice && address.isNotEmpty) {
        name = matchPhoneContact(contacts.contacts, number: address)?.name ?? '';
      }
      threads.add(MessageThread(
          id: entry.key,
          address: address,
          name: name.isEmpty ? entry.key : name,
          messages: List.unmodifiable(entry.value)));
    }
    threads.sort((a, b) => b.latest.time.compareTo(a.latest.time));
    return List.unmodifiable(threads);
  }

  void clearSelection() => state = state.copyWith(clearSelection: true);

  bool composeMessage(
      {required String phoneAddress,
      required String address,
      required String name}) {
    if (state.deviceAddress == null ||
        normalizeBluetoothAddress(phoneAddress) !=
            normalizeBluetoothAddress(state.deviceAddress!) ||
        state.status != MessagesConnectionStatus.connected ||
        address.trim().isEmpty) {
      state = state.copyWith(
          error:
              'Connect Message Access for the contact’s phone before writing a message.');
      return false;
    }
    final existing = state.threads
        .where((thread) => phoneNumbersMatch(thread.address, address))
        .firstOrNull;
    final thread = existing ??
        MessageThread(
            id: address,
            address: address,
            name: name.isEmpty ? address : name,
            messages: const []);
    state = state.copyWith(
        selectedThreadId: thread.id, composeThread: thread, clearError: true);
    return true;
  }

  void clearError() => state = state.copyWith(clearError: true);
  void setFolder(MessageFolder folder) =>
      state = state.copyWith(folder: folder);

  Future<void> selectThread(String threadId) async {
    state = state.copyWith(selectedThreadId: threadId, clearError: true);
    final generation = _generation;
    final thread = state.selectedThread;
    if (thread == null) return;
    for (final item in thread.messages) {
      if (!_current(generation) || state.selectedThreadId != threadId) return;
      if (!item.outgoing &&
          !item.props.read &&
          item.body != null &&
          _remotePaths.contains(item.props.objectPath)) {
        await toggleRead(item.props.objectPath, true);
      }
    }
  }

  Future<String> _readBody(MapObexBackend backend, String path, int generation,
      {DateTime? deadline}) async {
    final temp = _temporaryDirectory!;
    final file = File('${temp.path}/message-${_nextTransferId++}.bmsg');
    try {
      await _transfer(
          backend, () => backend.getMessage(path, file.path), generation,
          deadline: deadline, onAbandoned: () => _removeTemporaryFile(file));
      _check(generation, backend);
      final source = await readBoundedText(file, maxMessageBytes);
      return await compute(BMessageCodec.parse, source);
    } finally {
      await _removeTemporaryFile(file);
    }
  }

  Future<void> _removeTemporaryFile(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (error) {
      debugPrint('Could not remove MAP transfer file (${error.runtimeType})');
    }
  }

  Future<void> _transfer(MapObexBackend backend,
          Future<BlueZObexTransferResult> Function() start, int generation,
          {DateTime? deadline, Future<void> Function()? onAbandoned}) =>
      ObexTransfer(
              backend: backend,
              isCurrent: () => _current(generation, backend),
              maxBytes: maxMessageBytes,
              maximumDuration: const Duration(seconds: 90),
              deadline: deadline,
              onAbandoned: onAbandoned)
          .run(start);

  void _replaceMessage(String path, MessageItem Function(MessageItem) update) =>
      state = state.copyWith(
          threads: _group([
        for (final item in _items)
          item.props.objectPath == path ? update(item) : item
      ]));

  Future<void> toggleRead(String objectPath, bool read) =>
      _queue((generation, backend) async {
        if (!_remotePaths.contains(objectPath)) {
          state = state.copyWith(
              error: state.hasMoreMessages
                  ? 'Load older messages before changing read status.'
                  : 'Refresh messages before changing read status.');
          return;
        }
        try {
          await backend.setMessageRead(objectPath, read);
          _check(generation, backend);
          _replaceMessage(objectPath, (item) => item.withRead(read));
          await _persist(generation);
        } catch (error) {
          _report(
              generation,
              'Could not change read status. Refresh messages and try again.',
              error);
        }
      });

  Future<void> deleteMessage(String objectPath) =>
      _queue((generation, backend) async {
        if (!_remotePaths.contains(objectPath)) {
          state = state.copyWith(
              error: state.hasMoreMessages
                  ? 'Load older messages before deleting this message.'
                  : 'Refresh messages before deleting this message.');
          return;
        }
        try {
          await backend.setMessageDeleted(objectPath, true);
          _check(generation, backend);
          state = state.copyWith(
              threads: _group(_items
                  .where((item) => item.props.objectPath != objectPath)
                  .toList()),
              clearError: true);
          _remotePaths.remove(objectPath);
          await _persist(generation);
        } catch (error) {
          _report(
              generation,
              'Could not delete this message. Refresh messages and try again.',
              error);
        }
      });

  Future<bool> sendReply(
      {required String recipientAddress,
      required String body,
      String? messageType}) async {
    final unavailable = state.sendUnavailableReason;
    if (unavailable != null) {
      state = state.copyWith(error: unavailable);
      return false;
    }
    if (body.trim().isEmpty) return false;
    if (utf8.encode(body).length > maxMessageBytes - 2048) {
      state = state.copyWith(
          error: 'Message not sent. The reply exceeds the 1 MiB size limit.');
      return false;
    }
    if (_backend == null ||
        state.status != MessagesConnectionStatus.connected) {
      state = state.copyWith(
          error: 'Message not sent. Connect your phone and try again.');
      return false;
    }
    final String sanitizedRecipient;
    try {
      sanitizedRecipient =
          BMessageCodec.sanitizeRecipientAddress(recipientAddress);
    } on FormatException {
      state = state.copyWith(
          error: 'Message not sent. This conversation has no reply address.');
      return false;
    }
    _refreshTimer?.cancel();
    state = state.copyWith(sending: true, clearError: true);
    var sent = false;
    final generation = _generation;
    final watch = Stopwatch()..start();
    await _queue((generation, backend) async {
      final queueWaitMs = watch.elapsedMilliseconds;
      var setFolderMs = 0;
      var transferMs = 0;
      final file =
          File('${_temporaryDirectory!.path}/reply-${_nextTransferId++}.bmsg');
      try {
        await file.writeAsString(BMessageCodec.build(
            recipientAddress: sanitizedRecipient,
            body: body,
            type: messageType ?? 'SMS_GSM'));
        _check(generation, backend);
        final setFolderStart = watch.elapsedMilliseconds;
        await backend
            .setFolder('/telecom/msg')
            .timeout(const Duration(seconds: 10));
        setFolderMs = watch.elapsedMilliseconds - setFolderStart;
        final transferStart = watch.elapsedMilliseconds;
        await _transfer(
            backend,
            () => backend.pushMessage(file.path, 'outbox',
                args: {'Transparent': false, 'Retry': false}),
            generation);
        transferMs = watch.elapsedMilliseconds - transferStart;
        _check(generation, backend);
        sent = true;
      } catch (error) {
        _report(
            generation,
            'Message not sent: the phone did not confirm sending. Check the phone before retrying.',
            error);
      } finally {
        debugPrint(
          'MAP sendReply timing: '
          'queueWait=${queueWaitMs}ms setFolder=${setFolderMs}ms '
          'transfer=${transferMs}ms total=${watch.elapsedMilliseconds}ms '
          'sent=$sent',
        );
        await _removeTemporaryFile(file);
        if (_current(generation)) state = state.copyWith(sending: false);
      }
    });
    // Only real phone messages appear in the conversation; never invent a local BlueZ path.
    if (sent && _current(generation)) unawaited(_refreshSentAfterSend());
    return sent;
  }
}

final messagesProvider =
    NotifierProvider<MessageNotifier, MessagesState>(MessageNotifier.new);
