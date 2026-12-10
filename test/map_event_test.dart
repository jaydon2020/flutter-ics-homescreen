import 'dart:async';
import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:bluez_obex_native/bluez_obex_native.dart' hide BlueZDevice;
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/fake_map.dart';
import 'support/wait_for_provider.dart';

class _PausedMap extends FakeMap {
  final started = Completer<void>();
  final release = Completer<void>();
  @override
  Future<BlueZObexTransferResult> getMessage(String path, String target,
      {bool attachment = false}) async {
    if (!started.isCompleted) started.complete();
    await release.future;
    return super.getMessage(path, target, attachment: attachment);
  }
}

void main() {
  test(
      'MAP session removal marks it unavailable and Retry reconnects without changing Bluetooth',
      () async {
    final old = FakeMap();
    final replacement = FakeMap();
    var opens = 0;
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      mapObexBackendFactoryProvider
          .overrideWithValue(() => opens++ == 0 ? old : replacement),
      messageStoreProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    container.read(messagesProvider);
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [
      BlueZDevice.internal(
          Object(),
          const BlueZDeviceProps(
              objectPath: '/phone',
              address: 'AA:BB',
              paired: true,
              connected: true,
              uuids: [bluetoothMapMessageAccessServerUuid]))
    ]));
    await waitForMap(container, old);
    old.controller.add(const BlueZObexEvent(
        BlueZObexEventType.objectRemoved,
        BlueZObexObjectRemoved(
            objectPath: '/other-session',
            interfaceName: 'org.bluez.obex.Session1')));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(messagesProvider).status,
        MessagesConnectionStatus.connected);
    old.controller.add(const BlueZObexEvent(
        BlueZObexEventType.objectRemoved,
        BlueZObexObjectRemoved(
            objectPath: '/map', interfaceName: 'org.bluez.obex.Session1')));
    await waitForProvider(container, messagesProvider,
        (state) => state.status == MessagesConnectionStatus.error);
    expect(container.read(messagesProvider).status,
        MessagesConnectionStatus.error);
    await container.read(messagesProvider.notifier).retry();
    expect(replacement.address, 'AA:BB');
    expect(container.read(messagesProvider).status,
        MessagesConnectionStatus.connected);
  });

  test('incoming events during sync trigger one follow-up refresh', () async {
    final backend = _PausedMap()..removedTransfer = true;
    BlueZObexMessageProps message(String path) => BlueZObexMessageProps(
        objectPath: path,
        folder: 'inbox',
        senderAddress: '1234',
        timestamp: DateTime.now().toIso8601String());
    backend.inbox.add(message('/inbox/1'));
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
              objectPath: '/phone',
              address: 'AA:BB',
              connected: true,
              paired: true,
              uuids: [bluetoothMapMessageAccessServerUuid]))
    ]));
    await backend.started.future.timeout(const Duration(seconds: 5));
    final incoming = message('/inbox/2');
    backend.inbox.add(incoming);
    backend.controller
        .add(BlueZObexEvent(BlueZObexEventType.message, incoming));
    await Future<void>.delayed(Duration.zero);
    backend.release.complete();
    await waitForProvider(container, messagesProvider,
        (state) => !state.syncing && state.totalCount == 2);
    expect(container.read(messagesProvider).syncing, isFalse);
    expect(container.read(messagesProvider).threads.single.messages.length, 2);
    expect(backend.downloads, ['/inbox/1', '/inbox/2']);
    expect(backend.offsets.length, 4);
  });
}
