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
import 'package:flutter_ics_homescreen/data/services/message_store.dart';

import 'helpers/fake_map.dart';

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
          !finished.isCompleted) {
        finished.complete();
      }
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
    expect(container.read(messagesProvider).hasMoreMessages, isTrue);
    expect(container.read(messagesProvider).error,
        contains('$maxMessagesPerFolder messages could not'));
  });

  test('loadMore fetches older messages with Offset and clears hasMoreMessages',
      () async {
    final backend = FakeMap()..removedTransfer = true;
    final baseTime = DateTime(2026, 12, 11, 12);
    for (var i = 0; i < maxMessagesPerFolder + 2; i++) {
      backend.inbox.add(BlueZObexMessageProps(
        objectPath: '/inbox/$i',
        folder: 'inbox',
        senderAddress: '+601234',
        timestamp: baseTime.subtract(Duration(minutes: i)).toIso8601String(),
      ));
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
          paired: true,
          connected: true,
          uuids: [bluetoothMapMessageAccessServerUuid],
        ),
      ),
    ]));
    await waitForMap(container, backend);
    expect(container.read(messagesProvider).totalCount, maxMessagesPerFolder);
    expect(container.read(messagesProvider).hasMoreMessages, isTrue);
    expect(
      container.read(messagesProvider).error,
      isNot(contains('Message limit reached')),
    );

    await container.read(messagesProvider.notifier).loadMore();
    expect(backend.offsets, contains(maxMessagesPerFolder));
    expect(
      container.read(messagesProvider).totalCount,
      maxMessagesPerFolder + 2,
    );
    expect(container.read(messagesProvider).hasMoreMessages, isFalse);

    // Refreshing after a new message arrives merges the new message without
    // discarding older messages that were already loaded via loadMore().
    backend.inbox.insert(
      0,
      BlueZObexMessageProps(
        objectPath: '/inbox/new',
        folder: 'inbox',
        senderAddress: '+601234',
        timestamp: baseTime.add(const Duration(minutes: 1)).toIso8601String(),
      ),
    );
    await container.read(messagesProvider.notifier).refresh();
    expect(
      container.read(messagesProvider).totalCount,
      maxMessagesPerFolder + 3,
    );
    expect(container.read(messagesProvider).hasMoreMessages, isFalse);
  });

  test('loads old messages without date filters and blocks sending during sync',
      () async {
    final gate = Completer<void>();
    final backend = FakeMap()..listGate = gate.future;
    final now = DateTime.now();
    for (final entry in {
      'recent': now.subtract(const Duration(days: 120)),
      'old': now.subtract(const Duration(days: 500))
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
    await backend.syncStarted.future;
    expect(container.read(messagesProvider).syncing, isTrue);
    expect(
        await container
            .read(messagesProvider.notifier)
            .sendReply(recipientAddress: '+60123', body: 'Keep my draft'),
        isFalse);
    expect(container.read(messagesProvider).error, contains('still loading'));
    expect(backend.pushed, isNull);
    gate.complete();
    await waitForMap(container, backend);
    expect(
        backend.filtersSeen.every((f) =>
            !f.containsKey('PeriodBegin') && !f.containsKey('PeriodEnd')),
        isTrue);
    expect(backend.downloads, ['/inbox/recent', '/inbox/old']);
    expect(
        container.read(messagesProvider).threads.single.messages, hasLength(2));
    expect(
        await container
            .read(messagesProvider.notifier)
            .sendReply(recipientAddress: '+60123', body: 'Now send'),
        isTrue);
  });

  test('pauses missing body downloads when the sync budget expires', () async {
    final backend = FakeMap()..removedTransfer = true;
    backend.inbox.add(const BlueZObexMessageProps(
        objectPath: '/inbox/old',
        folder: 'inbox',
        senderAddress: '1234',
        timestamp: '20200101T010000'));
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      messagesProvider
          .overrideWith(() => MessageNotifier(bodySyncBudget: Duration.zero)),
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
              paired: true,
              connected: true,
              uuids: [bluetoothMapMessageAccessServerUuid]))
    ]));
    await waitForMap(container, backend);
    final state = container.read(messagesProvider);
    expect(state.totalCount, 1);
    expect(state.syncing, isFalse);
    expect(state.error, contains('Download paused'));
    expect(backend.downloads, isEmpty);
    expect(state.threads.single.messages.single.body, isNull);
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
    await waitForMap(container, backend);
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
    await backend.didClose.future;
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
    await oldBackend.openStarted.future;
    bluetooth.publish(BluetoothState(devices: [phone('BB:BB')]));
    gate.complete();
    await waitForMap(container, newBackend);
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
    await waitForMap(container, backend);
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
    await waitForMap(container, backend);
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
      'requests one bounded listing per folder and accepts completed transfer properties',
      () async {
    final backend = FakeMap()..removedTransfer = true;
    for (var index = 0; index < 75; index++) {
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
      if (!next.syncing && next.loadedCount == 75 && !finished.isCompleted) {
        finished.complete();
      }
    }, fireImmediately: true);
    await finished.future.timeout(const Duration(seconds: 5));
    subscription.close();
    expect(backend.offsets, [0, 0]);
    expect(
        backend.filtersSeen
            .every((filter) => filter['MaxCount'] == maxMessagesPerFolder),
        isTrue);
    expect(backend.downloads, hasLength(75));
    expect(container.read(messagesProvider).threads.single.messages,
        hasLength(75));
    expect(container.read(messagesProvider).loadedCount, 75);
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
      await waitForMap(container, backend);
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
