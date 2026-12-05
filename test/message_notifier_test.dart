import 'dart:async';
import 'dart:io';

import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:bluez_obex_native/bluez_obex_native.dart' hide BlueZDevice;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';

class FakeBluetooth extends BluetoothNotifier {
  @override
  BluetoothState build() => const BluetoothState();
  void publish(BluetoothState next) => state = next;
}

class FakeMap implements MapObexBackend {
  final controller = StreamController<BlueZObexEvent>.broadcast();
  Future<void>? openGate;
  final inbox = <BlueZObexMessageProps>[];
  final sent = <BlueZObexMessageProps>[];
  final readPaths = <String>[];
  final deletedPaths = <String>[];
  String? address;
  String? pushed;
  bool closed = false;
  @override
  Stream<BlueZObexEvent> get events => controller.stream;
  @override
  Future<void> open(String address) async {
    this.address = address;
    await openGate;
  }

  @override
  Future<void> close() async {
    closed = true;
    await controller.close();
  }

  @override
  Future<BlueZObexMessageAccessProps> messageAccessProperties() async =>
      const BlueZObexMessageAccessProps(objectPath: '/map');
  @override
  Future<void> setFolder(String folder) async {}
  @override
  Future<List<BlueZObexMessageFolder>> listFolders(
          {Map<String, Object?> filters = const {}}) async =>
      [];
  @override
  Future<List<BlueZObexMessageProps>> listMessages(String folder,
          {Map<String, Object?> filters = const {}}) async =>
      folder == 'inbox' ? inbox : sent;
  @override
  Future<void> updateInbox() async {}
  @override
  Future<BlueZObexTransferResult> getMessage(
      String messagePath, String targetFile,
      {bool attachment = false}) async {
    await File(targetFile).writeAsString(
        'BEGIN:BMSG\r\nBEGIN:BBODY\r\nBEGIN:MSG\r\nHello from phone\r\nEND:MSG\r\nEND:BBODY\r\nEND:BMSG\r\n');
    return const BlueZObexTransferResult(transferPath: '/transfer');
  }

  @override
  Future<void> setMessageRead(String messagePath, bool read) async {
    readPaths.add(messagePath);
    for (var i = 0; i < inbox.length; i++) {
      final old = inbox[i];
      if (old.objectPath == messagePath) {
        inbox[i] = BlueZObexMessageProps(
            objectPath: old.objectPath,
            folder: old.folder,
            senderAddress: old.senderAddress,
            timestamp: old.timestamp,
            read: read);
      }
    }
  }

  @override
  Future<void> setMessageDeleted(String messagePath, bool deleted) async {
    deletedPaths.add(messagePath);
    inbox.removeWhere((m) => m.objectPath == messagePath);
  }

  @override
  Future<BlueZObexTransferResult> pushMessage(String sourceFile, String folder,
      {Map<String, Object?> args = const {}}) async {
    pushed = await File(sourceFile).readAsString();
    return const BlueZObexTransferResult(transferPath: '/transfer');
  }

  @override
  Future<BlueZObexTransferProps> transferProperties(String path) async =>
      const BlueZObexTransferProps(objectPath: '/transfer', status: 'complete');
  @override
  Future<void> cancelTransfer(String path) async {}
}

void main() {
  test('connects, groups, fetches, marks read, sends and deletes', () async {
    final backend = FakeMap();
    backend.inbox.add(const BlueZObexMessageProps(
        objectPath: '/inbox/1',
        folder: 'inbox',
        senderAddress: '+60123',
        timestamp: '2026-12-05T12:00:00',
        subject: 'Hello'));
    backend.sent.add(const BlueZObexMessageProps(
        objectPath: '/sent/1',
        folder: 'sent',
        recipientAddress: '+60123',
        timestamp: '2026-12-05T12:01:00',
        sent: true,
        subject: 'Reply'));
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider.overrideWithValue(() => backend),
    ]);
    addTearDown(container.dispose);
    final subscription =
        container.listen(messagesProvider, (previous, next) {});
    addTearDown(subscription.close);
    final device = BlueZDevice.internal(
        Object(),
        const BlueZDeviceProps(
            objectPath: '/device',
            address: 'AA:BB',
            name: 'Phone A',
            connected: true,
            uuids: [bluetoothMapMessageAccessServerUuid]));
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [device]));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    var state = container.read(messagesProvider);
    expect(backend.address, 'AA:BB');
    expect(state.status, MessagesConnectionStatus.connected);
    expect(state.threads, hasLength(1));
    expect(state.threads.single.messages, hasLength(2));
    await container.read(messagesProvider.notifier).selectThread('+60123');
    state = container.read(messagesProvider);
    expect(state.selectedThread!.messages.first.body, 'Hello from phone');
    expect(backend.readPaths, contains('/inbox/1'));
    await container
        .read(messagesProvider.notifier)
        .sendReply(recipientAddress: '+60123', body: 'On my way');
    expect(backend.pushed, contains('On my way'));
    await container.read(messagesProvider.notifier).deleteMessage('/inbox/1');
    expect(backend.deletedPaths, contains('/inbox/1'));
    expect(
        container.read(messagesProvider).threads.single.messages, hasLength(2));
    expect(container.read(messagesProvider).threads.single.latest.body,
        'On my way');
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(const BluetoothState());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(container.read(messagesProvider).status,
        MessagesConnectionStatus.disconnected);
    expect(backend.closed, isTrue);
  });

  test('switching phones discards a late MAP connection from the old phone',
      () async {
    final gate = Completer<void>();
    final oldBackend = FakeMap()..openGate = gate.future;
    final newBackend = FakeMap();
    var created = 0;
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider
          .overrideWithValue(() => created++ == 0 ? oldBackend : newBackend),
    ]);
    addTearDown(container.dispose);
    final subscription =
        container.listen(messagesProvider, (previous, next) {});
    addTearDown(subscription.close);
    BlueZDevice phone(String address) => BlueZDevice.internal(
        Object(),
        BlueZDeviceProps(
            objectPath: '/device/$address',
            address: address,
            connected: true,
            uuids: const [bluetoothMapMessageAccessServerUuid]));
    final bluetooth =
        container.read(bluetoothProvider.notifier) as FakeBluetooth;
    bluetooth.publish(BluetoothState(devices: [phone('AA:AA')]));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    bluetooth.publish(BluetoothState(devices: [phone('BB:BB')]));
    gate.complete();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(oldBackend.closed, isTrue);
    expect(newBackend.address, 'BB:BB');
    expect(container.read(messagesProvider).deviceAddress, 'BB:BB');
    expect(container.read(messagesProvider).status,
        MessagesConnectionStatus.connected);
  });
}
