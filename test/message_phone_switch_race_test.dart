import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/export.dart';
import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:bluez_obex_native/bluez_obex_native.dart' hide BlueZDevice;
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';
import 'support/fake_map.dart';

class _Store extends MessageStore {
  _Store() : super(Directory('/tmp/unused-agl-review-store'));
  final saving = Completer<void>(), release = Completer<void>();
  var saves = 0;
  @override
  Future<List<MessageItem>> load(String address) async => [];
  @override
  Future<void> save(String address, List<MessageItem> items) async {
    if (address == 'AA:AA' && ++saves == 2) {
      saving.complete();
      await release.future;
    }
  }
}

class _Contacts extends PhoneDataNotifier {
  @override
  PhoneDataState build() => const PhoneDataState();
}

BlueZDevice phone(String address) => BlueZDevice.internal(
    Object(),
    BlueZDeviceProps(
        objectPath: '/phone/$address',
        address: address,
        paired: true,
        connected: true,
        uuids: const [bluetoothMapMessageAccessServerUuid]));
void main() {
  test('late sync feedback from phone A does not modify phone B', () async {
    final store = _Store();
    final old = FakeMap()
      ..removedTransfer = true
      ..inbox.add(BlueZObexMessageProps(
          objectPath: '/inbox/1',
          folder: 'inbox',
          senderAddress: '1234',
          timestamp: DateTime.now().toIso8601String(),
          size: maxMessageBytes + 1))
      ..inbox.add(BlueZObexMessageProps(
          objectPath: '/inbox/2',
          folder: 'inbox',
          senderAddress: '1234',
          timestamp: DateTime.now().toIso8601String(),
          size: 100));
    final gate = Completer<void>();
    final next = FakeMap()..openGate = gate.future;
    var opens = 0;
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      phoneDataProvider.overrideWith(_Contacts.new),
      messageStoreProvider.overrideWithValue(store),
      mapObexBackendFactoryProvider
          .overrideWithValue(() => opens++ == 0 ? old : next)
    ]);
    addTearDown(container.dispose);
    container.read(messagesProvider);
    final bt = container.read(bluetoothProvider.notifier) as FakeBluetooth;
    bt.publish(BluetoothState(devices: [phone('AA:AA')]));
    await store.saving.future.timeout(const Duration(seconds: 5));
    bt.publish(BluetoothState(devices: [phone('BB:BB')]));
    await next.openStarted.future.timeout(const Duration(seconds: 5));
    expect(container.read(messagesProvider).deviceAddress, 'BB:BB');
    expect(container.read(messagesProvider).error, isNull);
    store.release.complete();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(messagesProvider).deviceAddress, 'BB:BB');
    expect(container.read(messagesProvider).error, isNull);
    gate.complete();
    await waitForMap(container, next);
  });
}
