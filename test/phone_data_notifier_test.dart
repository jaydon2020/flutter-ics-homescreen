import 'helpers/phone_cache.dart';
import 'dart:async';
import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:bluez_obex_native/bluez_obex_native.dart' hide BlueZDevice;
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';
import 'package:flutter_ics_homescreen/data/services/obex_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'helpers/fake_map.dart' show FakeBluetooth;
import 'helpers/wait_for_provider.dart';

class FakePbap extends Fake implements ObexBackend {
  final controller = StreamController<BlueZObexEvent>.broadcast();
  String folder = '';
  String name = 'Alice';
  Future<void>? pullGate;
  final pullStarted = Completer<void>();
  final targets = <String>[];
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
    targets.add(targetFile);
    if (folder == 'pb') {
      if (!pullStarted.isCompleted) pullStarted.complete();
      await pullGate;
    }
    await File(targetFile).writeAsString(folder == 'pb'
        ? 'BEGIN:VCARD\nVERSION:3.0\nFN:$name\nTEL:1234\nEND:VCARD'
        : '');
    if (folder != 'pb') {
      return const BlueZObexTransferResult(
          transferPath: '/pbap/history',
          properties: [BlueZObexProperty(key: 'Status', value: 'complete')]);
    }
    if (controller.isClosed) {
      return const BlueZObexTransferResult(transferPath: '/pbap/transfer');
    }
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

class _DeniedPbap extends FakePbap {
  @override
  Future<void> open(String address) async => throw StateError('Access denied');
}

BlueZDevice _phone(String address) => BlueZDevice.internal(
    Object(),
    BlueZDeviceProps(
        objectPath: '/phone/$address',
        address: address,
        connected: true,
        paired: true,
        uuids: const [bluetoothPbapPhonebookServerUuid]));

void main() {
  test(
      'switching phones rejects a late PBAP transfer and saves only the selected phone',
      () async {
    final directory = await Directory.systemTemp.createTemp('agl-pbap-switch-');
    addTearDown(() => directory.delete(recursive: true));
    final store = ContactStore(File('${directory.path}/contacts.json'),
        cache: testPhoneCache);
    final gate = Completer<void>();
    final old = FakePbap()..pullGate = gate.future;
    final next = FakePbap()..name = 'Phone B';
    var opens = 0;
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      obexBackendFactoryProvider
          .overrideWithValue(() => opens++ == 0 ? old : next),
      contactStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(container.dispose);
    container.read(phoneDataProvider);
    final bluetooth =
        container.read(bluetoothProvider.notifier) as FakeBluetooth;
    bluetooth.publish(BluetoothState(devices: [_phone('AA:AA')]));
    await old.pullStarted.future.timeout(const Duration(seconds: 5));
    bluetooth.publish(BluetoothState(devices: [_phone('BB:BB')]));
    gate.complete();
    await waitForProvider(
        container,
        phoneDataProvider,
        (state) =>
            state.deviceAddress == 'BB:BB' &&
            state.contacts.firstOrNull?.name == 'Phone B');
    expect(await store.load('AA:AA'), isNull);
    expect((await store.load('BB:BB'))!.contacts.single.name, 'Phone B');
    await container.read(phoneDataProvider.notifier).refreshRecents();
    await container
        .read(phoneDataProvider.notifier)
        .refreshContacts(force: true);
    expect(next.targets, isNotEmpty);
    expect(next.targets.toSet(), hasLength(next.targets.length));
    for (final target in [...old.targets, ...next.targets]) {
      expect(await File(target).exists(), isFalse);
    }
  });

  test('permission denial retains only the selected phone cache', () async {
    final directory = await Directory.systemTemp.createTemp('agl-pbap-denied-');
    addTearDown(() => directory.delete(recursive: true));
    final store = ContactStore(File('${directory.path}/contacts.json'),
        cache: testPhoneCache);
    await store.save(
        'AA:AA', 'BEGIN:VCARD\nFN:Saved Alice\nTEL:1234\nEND:VCARD');
    await store.save(
        'BB:BB', 'BEGIN:VCARD\nFN:Private Bob\nTEL:5678\nEND:VCARD');
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(FakeBluetooth.new),
      obexBackendFactoryProvider.overrideWithValue(_DeniedPbap.new),
      contactStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(container.dispose);
    container.read(phoneDataProvider);
    (container.read(bluetoothProvider.notifier) as FakeBluetooth)
        .publish(BluetoothState(devices: [_phone('AA:AA')]));
    await waitForProvider(container, phoneDataProvider,
        (state) => state.status == PhoneConnectionStatus.error);
    expect(
        container.read(phoneDataProvider).contacts.single.name, 'Saved Alice');
    expect(container.read(phoneDataProvider).error, contains('Access denied'));
  });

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
    await waitForProvider(
        container, phoneDataProvider, (state) => state.contacts.isNotEmpty);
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
    await waitForProvider(container, phoneDataProvider,
        (state) => state.status == PhoneConnectionStatus.error);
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
    await waitForProvider(
        container, phoneDataProvider, (state) => state.contacts.isNotEmpty);
    expect(container.read(phoneDataProvider).contacts.single.name, 'Alice');
    expect(container.read(phoneDataProvider).pbapAvailable, isTrue);
    expect(container.read(phoneDataProvider).error,
        isNot(contains('UnknownObject')));
  });
}
