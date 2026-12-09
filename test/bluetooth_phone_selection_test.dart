import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';

class _Bluetooth extends BluetoothNotifier {
  @override
  BluetoothState build() => const BluetoothState();
  void publish(BluetoothState value) => state = value;
}

BlueZDevice _phone(String address, {bool paired = true}) =>
    BlueZDevice.internal(
        Object(),
        BlueZDeviceProps(
            objectPath: '/device/$address',
            address: address,
            name: 'Phone $address',
            connected: true,
            paired: paired,
            uuids: const [bluetoothPbapPhonebookServerUuid]));

void main() {
  test('Contacts and Messages wait for pairing and connection completion',
      () async {
    var pbapAttempts = 0;
    var mapAttempts = 0;
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(_Bluetooth.new),
      contactStoreProvider.overrideWithValue(null),
      messageStoreProvider.overrideWithValue(null),
      obexBackendFactoryProvider.overrideWithValue(() {
        pbapAttempts++;
        throw StateError('Test backend unavailable');
      }),
      mapObexBackendFactoryProvider.overrideWithValue(() {
        mapAttempts++;
        throw StateError('Test backend unavailable');
      }),
    ]);
    addTearDown(container.dispose);
    container.read(phoneDataProvider);
    container.read(messagesProvider);
    final bluetooth = container.read(bluetoothProvider.notifier) as _Bluetooth;
    final candidate = _phone('B');
    for (final state in [
      BluetoothState(devices: [_phone('B', paired: false)]),
      BluetoothState(
          devices: [candidate],
          pairingRequest: const BlueZAgentRequest(
              requestId: 1,
              requestType: AgentRequestType.requestPinCode,
              devicePath: '/device/B')),
      BluetoothState(
          devices: [candidate],
          busyAddress: 'B',
          operation: BluetoothOperation.connecting),
    ]) {
      bluetooth.publish(state);
      container.read(phoneDataProvider.notifier).connect();
      container.read(messagesProvider.notifier).connect();
      await container.read(phoneDataProvider.notifier).retry();
      await container.read(messagesProvider.notifier).retry();
      expect(container.read(phoneDataProvider).deviceAddress, isNull);
      expect(container.read(messagesProvider).deviceAddress, isNull);
      expect(pbapAttempts, 0);
      expect(mapAttempts, 0);
    }
    // A cancelled attempt never becomes the selected phone.
    bluetooth.publish(const BluetoothState());
    expect(container.read(phoneDataProvider).deviceName, isNull);
    expect(container.read(messagesProvider).deviceName, isNull);

    bluetooth.publish(BluetoothState(devices: [candidate]));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(phoneDataProvider).deviceName, 'Phone B');
    expect(container.read(messagesProvider).deviceName, 'Phone B');
    expect(pbapAttempts, 1);
    expect(mapAttempts, 1);
  });

  test('keeps the current phone while a different phone pairs', () {
    final current = _phone('A');
    final next = _phone('B');
    expect(
        BluetoothState(
                devices: [next, current],
                busyAddress: 'B',
                operation: BluetoothOperation.connecting)
            .connectedPhone,
        same(current));
    expect(
        BluetoothState(
                devices: [next, current],
                pairingRequest: const BlueZAgentRequest(
                    requestId: 1,
                    requestType: AgentRequestType.requestPinCode,
                    devicePath: '/device/B'))
            .connectedPhone,
        same(current));
    expect(
        BluetoothState(
                devices: [current],
                busyAddress: 'A',
                operation: BluetoothOperation.removing)
            .connectedPhone,
        isNull);
  });
}
