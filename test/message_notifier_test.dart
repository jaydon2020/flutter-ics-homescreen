import 'dart:async';
import 'dart:io';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';

import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:bluez_obex_native/bluez_obex_native.dart' hide BlueZDevice;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/bmessage_codec.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';

class FakeBluetooth extends BluetoothNotifier {
  @override
  BluetoothState build() => const BluetoothState();
  void publish(BluetoothState next) => state = next;
}

class FakeMap implements MapObexBackend {
  @override
  String? get sessionPath => '/map';
  final controller = StreamController<BlueZObexEvent>.broadcast();
  Future<void>? openGate;
  Future<void>? listGate;
  final filtersSeen = <Map<String, Object?>>[];
  final inbox = <BlueZObexMessageProps>[];
  final sent = <BlueZObexMessageProps>[];
  final readPaths = <String>[];
  final deletedPaths = <String>[];
  final downloads = <String>[];
  final offsets = <int>[];
  bool failSend = false;
  bool removedTransfer = false;
  bool completeEvent = false;
  String transferStatus = 'complete';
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
      {Map<String, Object?> filters = const {}}) async {
    filtersSeen.add(filters);
    await listGate;
    final offset = filters['Offset'] as int? ?? 0;
    offsets.add(offset);
    return (folder == 'inbox' ? inbox : sent)
        .skip(offset)
        .take(filters['MaxCount'] as int? ?? 200)
        .toList();
  }

  @override
  Future<void> updateInbox() async {}
  @override
  Future<BlueZObexTransferResult> getMessage(
      String messagePath, String targetFile,
      {bool attachment = false}) async {
    downloads.add(messagePath);
    await File(targetFile).writeAsString(
        'BEGIN:BMSG\r\nBEGIN:BBODY\r\nBEGIN:MSG\r\nHello from phone\r\nEND:MSG\r\nEND:BBODY\r\nEND:BMSG\r\n');
    if (completeEvent) {
      controller.add(const BlueZObexEvent(BlueZObexEventType.transfer,
          BlueZObexTransferProps(objectPath: '/transfer', status: 'complete')));
    }
    return BlueZObexTransferResult(transferPath: '/transfer', properties: [
      if (removedTransfer && !completeEvent)
        const BlueZObexProperty(key: 'Status', value: 'complete'),
    ]);
  }

  @override
  Future<void> setMessageRead(String messagePath, bool read) async {
    readPaths.add(messagePath);
    for (var i = 0; i < inbox.length; i++) {
      final old = inbox[i];
      if (old.objectPath == messagePath) {
        inbox[i] = MessageItem(props: old).withRead(read).props;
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
    if (failSend) throw StateError('Phone rejected PushMessage');
    if (transferStatus == 'complete') {
      final message = BMessageCodec.parse(pushed!);
      sent.add(BlueZObexMessageProps(
          objectPath: '/sent/${sent.length + 1}',
          folder: 'sent',
          recipientAddress: message.recipientAddress,
          timestamp: DateTime.now().toIso8601String(),
          subject: message.body,
          sent: true,
          read: true));
    }
    if (completeEvent) {
      controller.add(BlueZObexEvent(
          BlueZObexEventType.transfer,
          BlueZObexTransferProps(
              objectPath: '/transfer', status: transferStatus)));
    }
    return const BlueZObexTransferResult(transferPath: '/transfer');
  }

  @override
  Future<BlueZObexTransferProps> transferProperties(String path) async {
    if (removedTransfer) throw StateError('UnknownObject');
    return BlueZObexTransferProps(
        objectPath: '/transfer', status: transferStatus);
  }

  @override
  Future<void> cancelTransfer(String path) async {}
}

void main() {
  test('caps large listings and reports skipped oversized message bodies',
      () async {
    final backend = FakeMap()..removedTransfer = true;
    for (var i = 0; i < maxMessagesPerFolder + 1; i++) {
      backend.inbox.add(BlueZObexMessageProps(
          objectPath: '/inbox/$i',
          folder: 'inbox',
          senderAddress: '1234',
          timestamp: DateTime.now().toIso8601String(),
          size: maxMessageBytes + 1));
    }
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider.overrideWithValue(() => backend),
      messageStoreProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    container.read(messagesProvider);
    final finished = Completer<void>();
    final sub = container.listen(messagesProvider, (old, next) {
      if (next.status == MessagesConnectionStatus.connected &&
          !next.syncing &&
          next.totalCount == maxMessagesPerFolder &&
          !finished.isCompleted) finished.complete();
    });
    addTearDown(sub.close);
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [
      BlueZDevice.internal(
          Object(),
          const BlueZDeviceProps(
              objectPath: '/device',
              address: 'AA:BB',
              paired: true,
              connected: true,
              uuids: [bluetoothMapMessageAccessServerUuid]))
    ]));
    await finished.future.timeout(const Duration(seconds: 5));
    expect(backend.downloads, isEmpty);
    expect(container.read(messagesProvider).totalCount, maxMessagesPerFolder);
    expect(container.read(messagesProvider).error,
        contains('Message limit reached'));
    expect(container.read(messagesProvider).error,
        contains('500 messages could not'));
  });

  test(
      'filters to three months even when the phone ignores date filters and blocks sending during sync',
      () async {
    final gate = Completer<void>();
    final backend = FakeMap()..listGate = gate.future;
    final now = DateTime.now();
    for (final entry in {
      'recent': now.subtract(const Duration(days: 1)),
      'old': now.subtract(const Duration(days: 120)),
      'future': now.add(const Duration(days: 1))
    }.entries) {
      backend.inbox.add(BlueZObexMessageProps(
          objectPath: '/inbox/${entry.key}',
          folder: 'inbox',
          senderAddress: '+60123',
          timestamp: entry.value.toIso8601String()));
    }
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider.overrideWithValue(() => backend),
      messageStoreProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    container.read(messagesProvider);
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [
      BlueZDevice.internal(
          Object(),
          const BlueZDeviceProps(
              objectPath: '/device',
              address: 'AA:BB',
              connected: true,
              paired: true,
              uuids: [bluetoothMapMessageAccessServerUuid]))
    ]));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(messagesProvider).syncing, isTrue);
    expect(
        await container
            .read(messagesProvider.notifier)
            .sendReply(recipientAddress: '+60123', body: 'Keep my draft'),
        isFalse);
    expect(container.read(messagesProvider).error, contains('still loading'));
    expect(backend.pushed, isNull);
    gate.complete();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(
        backend.filtersSeen.every((f) =>
            RegExp(r'^\d{8}T\d{6}$').hasMatch(f['PeriodBegin'] as String) &&
            f.containsKey('PeriodEnd')),
        isTrue);
    expect(backend.downloads, ['/inbox/recent']);
    expect(
        container.read(messagesProvider).threads.single.messages, hasLength(1));
    expect(
        await container
            .read(messagesProvider.notifier)
            .sendReply(recipientAddress: '+60123', body: 'Now send'),
        isTrue);
  });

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
      messageStoreProvider.overrideWithValue(null),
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
            paired: true,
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
    expect(container.read(messagesProvider).threads.single.latest.props.subject,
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
      messageStoreProvider.overrideWithValue(null),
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
            paired: true,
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

  test('failed send never adds a sent bubble or writes it to the cache',
      () async {
    final directory = await Directory.systemTemp.createTemp('agl-map-test-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory);
    final backend = FakeMap()..failSend = true;
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider.overrideWithValue(() => backend),
      messageStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(container.dispose);
    container.read(messagesProvider);
    final device = BlueZDevice.internal(
        Object(),
        const BlueZDeviceProps(
            objectPath: '/device',
            address: 'AA:BB',
            connected: true,
            paired: true,
            uuids: [bluetoothMapMessageAccessServerUuid]));
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [device]));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final success = await container.read(messagesProvider.notifier).sendReply(
        recipientAddress: '+60123', body: 'Do not display me as sent');
    expect(success, isFalse);
    expect(
        container.read(messagesProvider).error, contains('Message not sent'));
    expect(container.read(messagesProvider).threads, isEmpty);
    expect(await store.load('AA:BB'), isEmpty);
  });

  test('reconnect reuses saved bodies and binds commands to the new session',
      () async {
    final directory = await Directory.systemTemp.createTemp('agl-map-test-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory);
    const props = BlueZObexMessageProps(
        objectPath: '/old/session/message1',
        folder: 'inbox',
        senderAddress: '+60123',
        timestamp: '2026-12-05T12:00:00',
        subject: 'Hi');
    await store.save(
        'AA:BB', [const MessageItem(props: props, body: 'Saved full body')]);
    final backend = FakeMap();
    backend.inbox.add(MessageItem.fromJson({
      ...const MessageItem(props: props).toJson(),
      'objectPath': '/new/session/message1'
    }).props);
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider.overrideWithValue(() => backend),
      messageStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(container.dispose);
    container.read(messagesProvider);
    final device = BlueZDevice.internal(
        Object(),
        const BlueZDeviceProps(
            objectPath: '/device',
            address: 'AA:BB',
            connected: true,
            paired: true,
            uuids: [bluetoothMapMessageAccessServerUuid]));
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [device]));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container.read(messagesProvider).threads.single.latest.body,
        'Saved full body');
    expect(backend.downloads, isEmpty);
    await container.read(messagesProvider.notifier).selectThread('+60123');
    expect(backend.readPaths, ['/new/session/message1']);
    await container
        .read(messagesProvider.notifier)
        .deleteMessage('/new/session/message1');
    expect(await store.load('AA:BB'), isEmpty);
  });

  test(
      'loads every page and accepts completed transfer properties without polling a removed object',
      () async {
    final backend = FakeMap()..removedTransfer = true;
    for (var index = 0; index < 201; index++) {
      backend.inbox.add(BlueZObexMessageProps(
          objectPath: '/message$index',
          folder: 'inbox',
          senderAddress: '+60123',
          timestamp: DateTime.now().toIso8601String(),
          subject: 'Message $index'));
    }
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider.overrideWithValue(() => backend),
      messageStoreProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    container.read(messagesProvider);
    final device = BlueZDevice.internal(
        Object(),
        const BlueZDeviceProps(
            objectPath: '/device',
            address: 'AA:BB',
            connected: true,
            paired: true,
            uuids: [bluetoothMapMessageAccessServerUuid]));
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [device]));
    final finished = Completer<void>();
    final subscription = container.listen(messagesProvider, (previous, next) {
      if (!next.syncing && next.loadedCount == 201 && !finished.isCompleted) {
        finished.complete();
      }
    }, fireImmediately: true);
    await finished.future.timeout(const Duration(seconds: 5));
    subscription.close();
    expect(backend.offsets, contains(200));
    expect(backend.downloads, hasLength(201));
    expect(container.read(messagesProvider).threads.single.messages,
        hasLength(201));
    expect(container.read(messagesProvider).loadedCount, 201);
  });

  for (final status in ['error', 'complete']) {
    test('transfer event $status arriving before reply determines send result',
        () async {
      final backend = FakeMap()
        ..transferStatus = status
        ..completeEvent = true
        ..removedTransfer = true;
      final container = ProviderContainer(overrides: [
        bluetoothProvider.overrideWith(FakeBluetooth.new),
        mapObexBackendFactoryProvider.overrideWithValue(() => backend),
        messageStoreProvider.overrideWithValue(null),
      ]);
      addTearDown(container.dispose);
      container.read(messagesProvider);
      final device = BlueZDevice.internal(
          Object(),
          const BlueZDeviceProps(
              objectPath: '/device',
              address: 'AA:BB',
              connected: true,
              paired: true,
              uuids: [bluetoothMapMessageAccessServerUuid]));
      (container.read(bluetoothProvider.notifier) as FakeBluetooth)
          .publish(BluetoothState(devices: [device]));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final success = await container
          .read(messagesProvider.notifier)
          .sendReply(recipientAddress: '+60123', body: 'Transfer event');
      expect(success, status == 'complete');
      if (status == 'error') {
        expect(container.read(messagesProvider).error,
            contains('Message not sent'));
        expect(container.read(messagesProvider).threads, isEmpty);
      } else {
        expect(
            container
                .read(messagesProvider)
                .threads
                .single
                .latest
                .props
                .objectPath,
            startsWith('/sent/'));
        expect(container.read(messagesProvider).threads.single.latest.isLocal,
            isFalse);
      }
    });
  }
}
