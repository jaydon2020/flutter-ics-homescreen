import 'dart:async';
import 'dart:io';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/bmessage_codec.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';

class MessageNotifier extends Notifier<MessagesState> {
  MapObexBackend? _backend;
  Directory? _temp;
  StreamSubscription<BlueZObexEvent>? _events;
  Timer? _refreshTimer;
  final _transfers = <String, BlueZObexTransferProps>{};
  Future<void> _lifecycle = Future.value();
  int _generation = 0;
  int _fileNumber = 0;
  bool _disposed = false;
  String? _requestedAddress;
  bool _requestedOpen = false;

  bool _current(int generation, [MapObexBackend? backend]) =>
      !_disposed &&
      generation == _generation &&
      (backend == null || identical(backend, _backend));

  @override
  MessagesState build() {
    ref.listen(bluetoothProvider, (previous, next) => _syncBluetooth(next));
    ref.onDispose(() {
      _disposed = true;
      ++_generation;
      _refreshTimer?.cancel();
      unawaited(_lifecycle.then((_) => _disposeNative()));
    });
    return const MessagesState();
  }

  void connect() => _syncBluetooth(ref.read(bluetoothProvider));

  void _syncBluetooth(BluetoothState bluetooth) {
    if (_disposed) return;
    final pending = bluetooth.operation == BluetoothOperation.connecting
        ? bluetooth.busyAddress
        : null;
    final device = bluetooth.devices
        .where((d) => pending != null
            ? d.address == pending
            : d.connected && bluetoothDeviceIsSupported(d))
        .firstOrNull;
    final address = pending ?? device?.address;
    final open = pending == null && device != null;
    if (address == _requestedAddress && open == _requestedOpen) return;
    if (address == null) {
      unawaited(_disconnect());
      return;
    }
    unawaited(_connect(
        address, device == null ? address : bluetoothDeviceName(device),
        open: open));
  }

  Future<void> retry() async {
    final bluetooth = ref.read(bluetoothProvider);
    final device = bluetooth.devices
        .where((d) => d.connected && bluetoothDeviceIsSupported(d))
        .firstOrNull;
    if (device == null) {
      _syncBluetooth(bluetooth);
      return;
    }
    await _connect(device.address, bluetoothDeviceName(device), open: true);
  }

  Future<void> _connect(String address, String name,
      {required bool open}) async {
    final generation = ++_generation;
    _requestedAddress = address;
    _requestedOpen = open;
    _refreshTimer?.cancel();
    state = MessagesState(
        status: MessagesConnectionStatus.connecting,
        deviceAddress: address,
        deviceName: name,
        loading: true);
    final task = _lifecycle.then((_) async {
      await _disposeNative();
      if (!_current(generation) || !open) return;
      try {
        final backend = ref.read(mapObexBackendFactoryProvider)();
        _backend = backend;
        _temp = await Directory.systemTemp.createTemp('agl-map-');
        if (!_current(generation, backend)) return;
        await backend.open(address).timeout(const Duration(seconds: 15));
        if (!_current(generation, backend)) return;
        _events = backend.events.listen((event) {
          if (!_current(generation, backend)) return;
          if (event.type == BlueZObexEventType.transfer &&
              event.payload is BlueZObexTransferProps) {
            final transfer = event.payload! as BlueZObexTransferProps;
            _transfers[transfer.objectPath] = transfer;
            if (_transfers.length > 32) {
              _transfers.remove(_transfers.keys.first);
            }
          }
          final added = event.payload is BlueZObexObjectAdded &&
              (event.payload! as BlueZObexObjectAdded).interfaceName ==
                  'org.bluez.obex.Message1';
          final removed = event.payload is BlueZObexObjectRemoved &&
              (event.payload! as BlueZObexObjectRemoved).interfaceName ==
                  'org.bluez.obex.Message1';
          if (event.type == BlueZObexEventType.message || added || removed) {
            _refreshTimer?.cancel();
            _refreshTimer = Timer(const Duration(milliseconds: 500), () {
              if (_current(generation, backend)) unawaited(refresh());
            });
          }
        }, onError: (Object error) {
          if (_current(generation, backend)) {
            state = state.copyWith(error: '$error');
          }
        }, onDone: () {
          if (_current(generation, backend)) unawaited(_handleServiceLoss());
        });
        state = state.copyWith(
            status: MessagesConnectionStatus.connected,
            loading: false,
            clearError: true);
        await refresh();
      } catch (error) {
        if (_current(generation)) {
          await _disposeNative();
          state = state.copyWith(
              status: MessagesConnectionStatus.error,
              loading: false,
              error: 'Message Access unavailable: $error');
        }
      }
    });
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  Future<void> _disconnect() async {
    ++_generation;
    _requestedAddress = null;
    _requestedOpen = false;
    _refreshTimer?.cancel();
    state = const MessagesState();
    final task = _lifecycle.then((_) => _disposeNative());
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  Future<void> _handleServiceLoss() async {
    final generation = _generation;
    await _disconnect();
    if (!_disposed &&
        _generation == generation + 1 &&
        _requestedAddress == null) {
      state = state.copyWith(
        status: MessagesConnectionStatus.error,
        error: 'Bluetooth message service disconnected',
      );
    }
  }

  Future<void> _disposeNative() async {
    final events = _events;
    final backend = _backend;
    final temp = _temp;
    _events = null;
    _backend = null;
    _temp = null;
    _transfers.clear();
    await events?.cancel();
    try {
      await backend?.close();
    } catch (error) {
      debugPrint('Could not close MAP: $error');
    }
    if (temp != null && await temp.exists()) await temp.delete(recursive: true);
  }

  Future<void> refresh() async {
    final backend = _backend;
    final generation = _generation;
    if (backend == null || state.syncing) return;
    state = state.copyWith(syncing: true, clearError: true);
    try {
      try {
        await backend.updateInbox();
      } catch (_) {/* Optional MAP operation. */}
      await backend.setFolder('/telecom/msg');
      final inbox = await backend.listMessages('inbox');
      final sent = await backend.listMessages('sent');
      if (!_current(generation, backend)) return;
      final old = {
        for (final thread in state.threads)
          for (final item in thread.messages) item.props.objectPath: item
      };
      final items = <MessageItem>[
        for (final props in [...inbox, ...sent])
          if (!props.deleted)
            MessageItem(props: props, body: old[props.objectPath]?.body),
      ];
      for (final local in old.values
          .where((item) => item.props.objectPath.startsWith('local:'))) {
        final confirmed = items.any((item) =>
            item.outgoing &&
            item.props.recipientAddress == local.props.recipientAddress &&
            item.props.subject == local.props.subject &&
            item.time.difference(local.time).inMinutes.abs() <= 5);
        if (!confirmed) items.add(local);
      }
      state = state.copyWith(
          threads: _group(items), syncing: false, clearError: true);
    } catch (error) {
      if (_current(generation, backend)) {
        state = state.copyWith(
            syncing: false, error: 'Could not load messages: $error');
      }
    }
  }

  List<MessageThread> _group(List<MessageItem> items) {
    final grouped = <String, List<MessageItem>>{};
    for (final item in items) {
      final peer = item.peerAddress.isNotEmpty
          ? item.peerAddress
          : (item.props.conversationId != 0
              ? 'conversation:${item.props.conversationId}'
              : item.props.objectPath);
      grouped.putIfAbsent(peer, () => []).add(item);
    }
    final contacts = ref.read(phoneDataProvider);
    final threads = <MessageThread>[];
    for (final entry in grouped.entries) {
      entry.value.sort((a, b) => a.time.compareTo(b.time));
      var name = entry.value.last.outgoing
          ? entry.value.last.props.recipient
          : entry.value.last.props.sender;
      if (name.isEmpty && contacts.contactsAddress == state.deviceAddress) {
        final normalized = entry.key.replaceAll(RegExp(r'[^0-9]'), '');
        for (final contact in contacts.contacts) {
          if (normalized.isEmpty) break;
          if (contact.numbers.any((number) =>
              number.replaceAll(RegExp(r'[^0-9]'), '').endsWith(normalized))) {
            name = contact.name;
            break;
          }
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

  void setFolder(MessageFolder folder) =>
      state = state.copyWith(folder: folder);

  Future<void> selectThread(String threadId) async {
    state = state.copyWith(selectedThreadId: threadId);
    final thread = state.selectedThread;
    if (thread == null) return;
    for (final item in thread.messages) {
      if (item.body == null) await _fetchBody(item.props.objectPath);
      if (!item.outgoing && !item.props.read) {
        await toggleRead(item.props.objectPath, true);
      }
    }
  }

  Future<void> _fetchBody(String path) async {
    final backend = _backend;
    final temp = _temp;
    final generation = _generation;
    if (backend == null || temp == null) return;
    final file = File('${temp.path}/message-${_fileNumber++}.bmsg');
    try {
      final transfer = await backend.getMessage(path, file.path);
      await _awaitTransfer(backend, transfer.transferPath, generation);
      final message = BMessageCodec.parse(await file.readAsString());
      if (!_current(generation, backend)) return;
      _replaceMessage(path, (item) => item.copyWith(body: message.body));
    } catch (error) {
      if (_current(generation, backend)) {
        state = state.copyWith(error: 'Could not open message: $error');
      }
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> _awaitTransfer(
      MapObexBackend backend, String path, int generation) async {
    try {
      await _awaitTransferPolling(backend, path, generation);
    } finally {
      _transfers.remove(path);
    }
  }

  Future<void> _awaitTransferPolling(
      MapObexBackend backend, String path, int generation) async {
    if (path.isEmpty) return;
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    while (_current(generation, backend) && DateTime.now().isBefore(deadline)) {
      final BlueZObexTransferProps props;
      try {
        props = await backend.transferProperties(path);
      } catch (_) {
        final eventProps = _transfers[path];
        if (eventProps?.status == 'complete') return;
        rethrow;
      }
      if (props.status == 'complete') return;
      if (props.status == 'error') throw StateError('OBEX transfer failed');
      final eventProps = _transfers[path];
      if (eventProps?.status == 'complete') return;
      if (eventProps?.status == 'error') {
        throw StateError('OBEX transfer failed');
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    if (!_current(generation, backend)) throw StateError('Phone disconnected');
    await backend.cancelTransfer(path);
    throw TimeoutException('OBEX transfer timed out');
  }

  void _replaceMessage(String path, MessageItem Function(MessageItem) update) {
    final items = [
      for (final thread in state.threads)
        for (final item in thread.messages)
          item.props.objectPath == path ? update(item) : item
    ];
    state = state.copyWith(threads: _group(items));
  }

  Future<void> toggleRead(String objectPath, bool read) async {
    final backend = _backend;
    final generation = _generation;
    if (backend == null) return;
    try {
      await backend.setMessageRead(objectPath, read);
      if (_current(generation, backend)) await refresh();
    } catch (error) {
      if (_current(generation, backend)) {
        state = state.copyWith(error: 'Could not mark message: $error');
      }
    }
  }

  Future<void> deleteMessage(String objectPath) async {
    final backend = _backend;
    final generation = _generation;
    if (backend == null) return;
    try {
      await backend.setMessageDeleted(objectPath, true);
      if (_current(generation, backend)) {
        state = state.copyWith(
            threads: _group([
          for (final thread in state.threads)
            for (final item in thread.messages)
              if (item.props.objectPath != objectPath) item,
        ]));
      }
    } catch (error) {
      if (_current(generation, backend)) {
        state = state.copyWith(error: 'Could not delete message: $error');
      }
    }
  }

  Future<bool> sendReply(
      {required String recipientAddress,
      required String body,
      String? messageType}) async {
    final backend = _backend;
    final temp = _temp;
    final generation = _generation;
    if (backend == null ||
        temp == null ||
        state.sending ||
        body.trim().isEmpty) {
      return false;
    }
    state = state.copyWith(sending: true, clearError: true);
    final file = File('${temp.path}/reply-${_fileNumber++}.bmsg');
    try {
      await file.writeAsString(BMessageCodec.build(
          recipientAddress: recipientAddress,
          body: body,
          type: messageType ?? 'SMS_GSM'));
      final transfer = await backend.pushMessage(file.path, 'outbox');
      await _awaitTransfer(backend, transfer.transferPath, generation);
      if (!_current(generation, backend)) return false;
      final local = MessageItem(
        props: BlueZObexMessageProps(
          objectPath: 'local:${DateTime.now().microsecondsSinceEpoch}',
          folder: 'sent',
          recipientAddress: recipientAddress,
          subject: body,
          timestamp: DateTime.now().toIso8601String(),
          sent: true,
          read: true,
          type: messageType ?? 'SMS_GSM',
        ),
        body: body,
      );
      state = state.copyWith(
          threads: _group([
        for (final thread in state.threads) ...thread.messages,
        local,
      ]));
      state = state.copyWith(sending: false);
      await refresh();
      return true;
    } catch (error) {
      if (_current(generation, backend)) {
        state = state.copyWith(
            sending: false, error: 'Could not send message: $error');
      }
      return false;
    } finally {
      if (await file.exists()) await file.delete();
    }
  }
}

final messagesProvider =
    NotifierProvider<MessageNotifier, MessagesState>(MessageNotifier.new);
