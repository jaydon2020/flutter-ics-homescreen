import 'dart:async';
import 'dart:io';
import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:bluez_obex_native/bluez_obex_native.dart' hide BlueZDevice;
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';
import 'package:flutter_ics_homescreen/data/services/obex_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'message_notifier_test.dart' show FakeBluetooth;

class FakePbap extends Fake implements ObexBackend {
  final controller = StreamController<BlueZObexEvent>.broadcast();
  String folder = '';
  @override
  String? get sessionPath => '/pbap';
  @override
  Stream<BlueZObexEvent> get events => controller.stream;
  @override
  Future<void> open(String address) async {}
  @override
  Future<void> close() async => controller.close();
  @override
  Future<void> selectPhonebook(String location, String folder) async {
    this.folder = folder;
  }

  @override
  Future<void> updatePhonebookVersion() async =>
      throw UnsupportedError('No counters');
  @override
  Future<int> phonebookSize() async => 1;
  @override
  Future<List<BlueZObexPhonebookEntry>> listPhonebook(
          {Map<String, Object?> filters = const {}}) async =>
      [];
  @override
  Future<BlueZObexTransferResult> pullAllPhonebook(String targetFile,
      {Map<String, Object?> filters = const {}}) async {
    await File(targetFile).writeAsString(folder == 'pb'
        ? 'BEGIN:VCARD\nVERSION:3.0\nFN:Alice\nTEL:1234\nEND:VCARD'
        : '');
    if (folder != 'pb')
      return const BlueZObexTransferResult(
          transferPath: '/pbap/history',
          properties: [BlueZObexProperty(key: 'Status', value: 'complete')]);
    controller.add(const BlueZObexEvent(
        BlueZObexEventType.transfer,
        BlueZObexTransferProps(
            objectPath: '/pbap/transfer', status: 'complete')));
    controller.add(const BlueZObexEvent(BlueZObexEventType.transfer,
        BlueZObexTransferProps(objectPath: '/map', status: 'complete')));
    await Future<void>.delayed(Duration.zero);
    return const BlueZObexTransferResult(transferPath: '/pbap/transfer');
  }

  @override
  Future<BlueZObexTransferProps> transferProperties(String path) async =>
      throw StateError('org.freedesktop.DBus.Error.UnknownObject');
}

void main() {
  test('PBAP session loss preserves cached display and allows Retry', () async {
    final old = FakePbap();
    final replacement = FakePbap();
    var opens = 0;
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      obexBackendFactoryProvider
          .overrideWithValue(() => opens++ == 0 ? old : replacement),
      contactStoreProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    container.read(phoneDataProvider);
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [
      BlueZDevice.internal(
          Object(),
          const BlueZDeviceProps(
              objectPath: '/phone',
              address: 'AA:BB',
              paired: true,
              connected: true,
              uuids: [bluetoothPbapPhonebookServerUuid]))
    ]));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    old.controller.add(const BlueZObexEvent(
        BlueZObexEventType.objectRemoved,
        BlueZObexObjectRemoved(
            objectPath: '/unrelated',
            interfaceName: 'org.bluez.obex.Session1')));
    await Future<void>.delayed(Duration.zero);
    expect(
        container.read(phoneDataProvider).status, PhoneConnectionStatus.ready);
    old.controller.add(const BlueZObexEvent(
        BlueZObexEventType.objectRemoved,
        BlueZObexObjectRemoved(
            objectPath: '/pbap', interfaceName: 'org.bluez.obex.Session1')));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
        container.read(phoneDataProvider).status, PhoneConnectionStatus.error);
    expect(container.read(phoneDataProvider).contacts.single.name, 'Alice');
    await container.read(phoneDataProvider.notifier).retry();
    expect(
        container.read(phoneDataProvider).status, PhoneConnectionStatus.ready);
  });

  test('MAP completion cannot discard the PBAP completion snapshot', () async {
    final backend = FakePbap();
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      obexBackendFactoryProvider.overrideWithValue(() => backend),
      contactStoreProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);
    container.read(phoneDataProvider);
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [
      BlueZDevice.internal(
          Object(),
          const BlueZDeviceProps(
              objectPath: '/phone',
              address: 'AA:BB',
              connected: true,
              paired: true,
              uuids: [bluetoothPbapPhonebookServerUuid]))
    ]));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(container.read(phoneDataProvider).contacts.single.name, 'Alice');
    expect(container.read(phoneDataProvider).pbapAvailable, isTrue);
    expect(container.read(phoneDataProvider).error,
        isNot(contains('UnknownObject')));
  });
}
