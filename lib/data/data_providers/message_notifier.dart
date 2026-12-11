import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/bmessage_codec.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';
import 'package:flutter_ics_homescreen/data/services/encrypted_phone_cache.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';

final messageStoreProvider =
    Provider<MessageStore?>((ref) => MessageStore.forCurrentUser());

class MessageNotifier extends Notifier<MessagesState> {
  MessageNotifier({this.bodySyncBudget = maxMessageSyncTime});
  final Duration bodySyncBudget;
  MapObexBackend? _backend;
  Directory? _temp;
  StreamSubscription<BlueZObexEvent>? _events;
  Timer? _refreshTimer;
  Future<void> _lifecycle = Future.value();
  Future<void> _operations = Future.value();
  final _remotePaths = <String>{};
  int _generation = 0;
  int _fileNumber = 0;
  bool _disposed = false;
  bool _operating = false;
  bool _refreshPending = false;
  bool _listingLimited = false;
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
    ref.onDispose(() {
      _disposed = true;
      ++_generation;
      _refreshTimer?.cancel();
      unawaited(
          _lifecycle.then((_) => _operations).then((_) => _disposeNative()));
    });
    return const MessagesState();
  }

  void connect() => _syncBluetooth(ref.read(bluetoothProvider));

  void _syncBluetooth(BluetoothState bluetooth) {
    if (_disposed) return;
    final device = bluetooth.connectedPhone;
    final address = device?.address;
    if (address == _requestedAddress) return;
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
    _refreshTimer?.cancel();
    _remotePaths.clear();
    state = MessagesState(
        status: MessagesConnectionStatus.connecting,
        deviceAddress: address,
        deviceName: name,
        loading: true);
    final task = _lifecycle.then((_) async {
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
      try {
        final backend = ref.read(mapObexBackendFactoryProvider)();
        _backend = backend;
        _temp = await Directory.systemTemp.createTemp('agl-map-');
        if (!_current(generation, backend)) return;
        await backend.open(address).timeout(const Duration(seconds: 15));
        if (!_current(generation, backend)) return;
        _events = backend.events.listen((event) {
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
            if (!_operating) _scheduleRefresh(generation, backend);
          }
        }, onError: (Object error) {
          _report(
              generation,
              'The phone message service is unavailable. Reconnect the phone and retry.',
              error);
        }, onDone: () {
          if (_current(generation, backend)) unawaited(_handleServiceLoss());
        });
        state = state.copyWith(
            status: MessagesConnectionStatus.connected, loading: false);
      } catch (error) {
        if (!_current(generation)) return;
        await _disposeNative();
        if (!_current(generation)) return;
        state = state.copyWith(
            status: MessagesConnectionStatus.error, loading: false);
        _report(
            generation,
            'Message Access is unavailable. Allow message access on your phone and retry.',
            error);
      }
    });
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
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
    _remotePaths.clear();
    _refreshTimer?.cancel();
    state = const MessagesState();
    final operations = _operations;
    final task =
        _lifecycle.then((_) => operations).then((_) => _disposeNative());
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  Future<void> _handleServiceLoss() async {
    final generation = _generation;
    final saved = state;
    await _disconnect();
    if (!_disposed &&
        _generation == generation + 1 &&
        _requestedAddress == null) {
      state = saved.copyWith(
          status: MessagesConnectionStatus.error,
          syncing: false,
          sending: false,
          error:
              'Bluetooth message service disconnected. Reconnect the phone and retry.');
    }
  }

  Future<void> _disposeNative() async {
    final events = _events;
    final backend = _backend;
    final temp = _temp;
    _events = null;
    _backend = null;
    _temp = null;
    await events?.cancel();
    try {
      await backend?.close();
    } catch (error) {
      debugPrint('Could not close MAP: $error');
    }
    try {
      if (temp != null && await temp.exists()) {
        await temp.delete(recursive: true);
      }
    } catch (error) {
      debugPrint('Could not remove MAP temporary files: $error');
    }
  }

  Future<void> _queue(Future<void> Function(int, MapObexBackend) operation) {
    final generation = _generation;
    final backend = _backend;
    if (backend == null) return Future.value();
    final task = _operations.then((_) async {
      if (!_current(generation, backend)) return;
      _operating = true;
      try {
        await operation(generation, backend);
      } finally {
        _operating = false;
        if (_current(generation, backend) && _refreshPending) {
          _scheduleRefresh(generation, backend);
        }
      }
    });
    _operations = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  void _scheduleRefresh(int generation, MapObexBackend backend) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 500), () {
      if (_current(generation, backend) && !_operating && !state.syncing) {
        unawaited(refresh());
      }
    });
  }

  void _check(int generation, MapObexBackend backend) {
    if (!_current(generation, backend)) throw StateError('Phone disconnected');
  }

  void _report(int generation, String message, Object error) {
    debugPrint('MAP: $message ($error)');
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
          error is PhoneCacheUnavailable
              ? 'Messages are available but cannot be saved. Unlock secure storage and try Refresh.'
              : 'Messages are available, but could not be saved. Check free storage and try Refresh.',
          error);
    }
  }

  Future<List<BlueZObexMessageProps>> _listLatest(
      MapObexBackend backend, String folder, int generation) async {
    _check(generation, backend);
    // MAP listings are newest first; a single bounded request avoids scanning history.
    final page = await backend.listMessages(folder, filters: {
      'Offset': 0,
      'MaxCount': maxMessagesPerFolder,
      'SubjectLength': 128,
    }).timeout(const Duration(seconds: 30));
    _check(generation, backend);
    _listingLimited |= page.length >= maxMessagesPerFolder;
    return {
      for (final props in page.take(maxMessagesPerFolder))
        props.objectPath: props
    }.values.toList();
  }

  Future<void> refresh() {
    if (state.syncing || state.status != MessagesConnectionStatus.connected) {
      return Future.value();
    }
    state = state.copyWith(syncing: true, clearError: true);
    _refreshPending = false;
    _listingLimited = false;
    return _queue((generation, backend) async {
      try {
        try {
          await backend.updateInbox().timeout(const Duration(seconds: 10));
        } catch (_) {/* Optional MAP operation. */}
        _check(generation, backend);
        await backend
            .setFolder('/telecom/msg')
            .timeout(const Duration(seconds: 10));
        final inbox = await _listLatest(backend, 'inbox', generation);
        final sent = await _listLatest(backend, 'sent', generation);
        _check(generation, backend);
        final old = {for (final item in _items) item.cacheKey: item};
        final items = [
          for (final props in [...inbox, ...sent])
            if (!props.deleted)
              MessageItem(
                  props: props,
                  body: old[MessageItem(props: props).cacheKey]?.body)
        ]..sort((a, b) => b.time.compareTo(a.time));
        _remotePaths
          ..clear()
          ..addAll(items.map((item) => item.props.objectPath));
        state = state.copyWith(
            threads: _group(items),
            totalCount: items.length,
            loadedCount: items.where((item) => item.body != null).length);
        await _persist(generation);
        var failures = 0;
        var downloaded = 0;
        var bodyBytes = items.fold<int>(
            0,
            (size, item) =>
                size +
                (item.body == null ? 0 : utf8.encode(item.body!).length));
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
              ]),
              loadedCount: state.loadedCount + updates.length);
          updates.clear();
          await _persist(generation);
        }

        for (final item in items.where((item) => item.body == null)) {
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
            final body = await _readBody(
                backend, item.props.objectPath, generation,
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
                'MAP: Could not download ${item.props.objectPath}: $error');
          }
        }
        await publishBodies();
        _check(generation, backend);
        if (failures > 0 || _listingLimited || bodyLimited || timeLimited) {
          state = state.copyWith(
              error:
                  '${_listingLimited || bodyLimited ? 'Message limit reached: showing up to $maxMessagesPerFolder messages per folder and 8 MiB of text. ' : ''}'
                  '${timeLimited ? 'Download paused to keep sync responsive. ' : ''}'
                  '${failures > 0 ? '$failures messages could not be downloaded (maximum 1 MiB per message). ' : ''}'
                  'Downloaded messages are available. Refresh retries missing bodies within this limit.');
        }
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

  List<MessageThread> _group(List<MessageItem> items) {
    final grouped = <String, List<MessageItem>>{};
    for (final item in items.where((item) => !item.isLocal)) {
      final peer = item.peerAddress.isNotEmpty
          ? item.peerAddress
          : (item.props.conversationId != 0
              ? 'conversation:${item.props.conversationId}'
              : item.cacheKey);
      grouped.putIfAbsent(peer, () => []).add(item);
    }
    final contacts = ref.read(phoneDataProvider);
    final names = <String, String>{};
    if (contacts.contactsAddress == state.deviceAddress) {
      for (final contact in contacts.contacts) {
        for (final number in contact.numbers) {
          names[number.replaceAll(RegExp(r'[^0-9]'), '')] = contact.name;
        }
      }
    }
    final threads = <MessageThread>[];
    for (final entry in grouped.entries) {
      entry.value.sort((a, b) => a.time.compareTo(b.time));
      var name = entry.value.last.outgoing
          ? entry.value.last.props.recipient
          : entry.value.last.props.sender;
      if (name.isEmpty && contacts.contactsAddress == state.deviceAddress) {
        final normalized = entry.key.replaceAll(RegExp(r'[^0-9]'), '');
        if (normalized.isNotEmpty) {
          name = names[normalized] ?? '';
        }
      }
      threads.add(MessageThread(
          id: entry.key,
          address: entry.value
              .map((item) => item.peerAddress)
              .firstWhere((address) => address.isNotEmpty, orElse: () => ''),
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
    if (phoneAddress != state.deviceAddress ||
        state.status != MessagesConnectionStatus.connected ||
        address.trim().isEmpty) {
      state = state.copyWith(
          error:
              'Connect Message Access for the contact’s phone before writing a message.');
      return false;
    }
    final digits = address.replaceAll(RegExp(r'[^0-9]'), '');
    final existing = state.threads
        .where((thread) =>
            digits.isNotEmpty &&
            thread.address.replaceAll(RegExp(r'[^0-9]'), '') == digits)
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
    final temp = _temp!;
    final file = File('${temp.path}/message-${_fileNumber++}.bmsg');
    try {
      await _transfer(backend, () async {
        final result = await backend.getMessage(path, file.path);
        // A timed-out method can still complete later; clean up its transfer too.
        if (deadline != null && !DateTime.now().isBefore(deadline)) {
          try {
            await backend
                .cancelTransfer(result.transferPath)
                .timeout(const Duration(seconds: 5));
          } catch (_) {/* The transfer may already be gone. */}
          await _removeTemporaryFile(file);
        }
        return result;
      }, generation, deadline: deadline);
      _check(generation, backend);
      final source = await readBoundedText(file, maxMessageBytes);
      return (await compute(BMessageCodec.parse, source)).body;
    } finally {
      await _removeTemporaryFile(file);
    }
  }

  Future<void> _removeTemporaryFile(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (error) {
      debugPrint('Could not remove MAP transfer file: $error');
    }
  }

  /// Subscribe before starting; obexd can finish and remove a transfer before the method returns.
  Future<void> _transfer(MapObexBackend backend,
      Future<BlueZObexTransferResult> Function() start, int generation,
      {DateTime? deadline}) async {
    Duration remaining(Duration maximum) {
      if (deadline == null) return maximum;
      final left = deadline.difference(DateTime.now());
      if (left <= Duration.zero) {
        throw TimeoutException('Message sync time limit reached');
      }
      return left < maximum ? left : maximum;
    }

    final statuses = <String, String>{};
    final oversized = <String>{};
    void record(String path, String status) {
      if (status.isEmpty) return;
      final previous = statuses[path];
      if (previous == 'complete' ||
          previous == 'error' ||
          previous == 'failed' ||
          previous == 'cancelled') {
        return;
      }
      statuses[path] = status;
    }

    final subscription = backend.events.listen((event) {
      if (event.payload is BlueZObexTransferProps) {
        final props = event.payload! as BlueZObexTransferProps;
        record(props.objectPath, props.status);
        if (props.size > maxMessageBytes ||
            props.transferred > maxMessageBytes) {
          oversized.add(props.objectPath);
        }
      }
    }, onError: (Object _) {});
    String? path;
    try {
      final startLimit = remaining(const Duration(seconds: 30));
      final result = await start().timeout(startLimit);
      path = result.transferPath;
      if (path.isEmpty) throw StateError('Transfer did not start');
      for (final property in result.properties) {
        if (property.key == 'Status') record(path, property.value);
      }
      final completionDeadline =
          deadline ?? DateTime.now().add(const Duration(seconds: 60));
      while (DateTime.now().isBefore(completionDeadline)) {
        _check(generation, backend);
        if (oversized.contains(path)) {
          throw const FormatException('Message exceeds the 1 MiB size limit');
        }
        final status = statuses[path];
        if (status == 'complete') return;
        if (status == 'error' || status == 'failed' || status == 'cancelled') {
          throw StateError('Transfer failed');
        }
        try {
          final props = await backend
              .transferProperties(path)
              .timeout(remaining(const Duration(seconds: 5)));
          record(path, props.status);
          if (props.size > maxMessageBytes ||
              props.transferred > maxMessageBytes) {
            throw const FormatException('Message exceeds the 1 MiB size limit');
          }
        } catch (_) {
          // Allow already queued completion events to arrive before declaring failure.
          await Future<void>.delayed(const Duration(milliseconds: 100));
          if (statuses[path] == 'complete') return;
          rethrow;
        }
        if (statuses[path] == 'complete') return;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      throw TimeoutException('Transfer completion was not confirmed');
    } catch (_) {
      if (path != null && _current(generation, backend)) {
        try {
          await backend
              .cancelTransfer(path)
              .timeout(const Duration(seconds: 5));
        } catch (_) {/* It may already be removed. */}
      }
      rethrow;
    } finally {
      await subscription.cancel();
    }
  }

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
              error: 'Refresh messages before changing read status.');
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
              error: 'Refresh messages before deleting this message.');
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
    if (recipientAddress.trim().isEmpty) {
      state = state.copyWith(
          error: 'Message not sent. This conversation has no reply address.');
      return false;
    }
    state = state.copyWith(sending: true, clearError: true);
    var sent = false;
    final generation = _generation;
    await _queue((generation, backend) async {
      final file = File('${_temp!.path}/reply-${_fileNumber++}.bmsg');
      try {
        await file.writeAsString(BMessageCodec.build(
            recipientAddress: recipientAddress,
            body: body,
            type: messageType ?? 'SMS_GSM'));
        _check(generation, backend);
        await backend
            .setFolder('/telecom/msg')
            .timeout(const Duration(seconds: 10));
        await _transfer(
            backend,
            () => backend.pushMessage(file.path, 'outbox',
                args: {'Transparent': false, 'Retry': false}),
            generation);
        _check(generation, backend);
        sent = true;
      } catch (error) {
        _report(
            generation,
            'Message not sent: the phone did not confirm sending. Check the phone before retrying.',
            error);
      } finally {
        await _removeTemporaryFile(file);
        if (_current(generation)) state = state.copyWith(sending: false);
      }
    });
    // Only real phone messages appear in the conversation; never invent a local BlueZ path.
    if (sent && _current(generation)) await refresh();
    return sent;
  }
}

final messagesProvider =
    NotifierProvider<MessageNotifier, MessagesState>(MessageNotifier.new);
