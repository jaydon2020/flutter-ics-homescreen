import 'dart:async';

import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart'
    show BlueZAdapterProps, BlueZDeviceProps;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/export.dart';

class _Adapter extends BlueZAdapter {
  _Adapter()
      : super.internal(Object(),
            const BlueZAdapterProps(objectPath: '/adapter', powered: true));
  bool scanning = false;
  @override
  bool get discovering => scanning;
  @override
  Future<void> setDiscoveryFilter(
      {BlueZDiscoveryTransport? transport,
      int? rssiThreshold,
      List<String>? uuids}) async {}
  @override
  Future<void> startDiscovery() async {
    scanning = true;
  }

  @override
  Future<void> stopDiscovery() async {
    scanning = false;
  }
}

class _Device extends BlueZDevice {
  _Device()
      : super.internal(
            Object(),
            const BlueZDeviceProps(
                objectPath: '/adapter/device',
                address: 'AC:F2:3C:7E:3A:FC',
                connected: true));
  int disconnects = 0;
  @override
  Future<void> disconnect() async {
    disconnects++;
  }
}

class _Client extends BlueZClient {
  final adapter = _Adapter();
  final changes = StreamController<BlueZDevice>.broadcast();
  final requests = StreamController<BlueZAgentRequest>.broadcast();
  final responses = <bool>[];
  @override
  List<BlueZAdapter> get adapters => [adapter];
  @override
  List<BlueZDevice> get devices => [];
  @override
  Stream<BlueZDevice> get deviceChanged => changes.stream;
  @override
  Stream<BlueZAgentRequest> get agentRequest => requests.stream;
  @override
  Future<void> connect() async {}
  @override
  void registerAgent() {}
  @override
  void unregisterAgent() {}
  @override
  void agentRespond(int requestId, {bool accepted = true, String? response}) {
    responses.add(accepted);
  }

  @override
  Future<void> close() async {
    await changes.close();
    await requests.close();
  }
}

void main() {
  for (final scanning in [true, false]) {
    test('incoming unpaired link before agent request, scanning=$scanning',
        () async {
      final client = _Client();
      final container = ProviderContainer(overrides: [
        blueZClientFactoryProvider.overrideWithValue(() => client)
      ]);
      addTearDown(container.dispose);
      final notifier = container.read(bluetoothProvider.notifier);
      if (scanning) {
        container.read(appProvider.notifier).update(AppState.bluetoothScan);
        await notifier.enterScanMode();
      } else {
        await notifier.connect();
      }
      final device = _Device();
      client.changes.add(device);
      await Future<void>.delayed(Duration.zero);
      expect(device.disconnects, scanning ? 0 : 1);
      client.requests.add(BlueZAgentRequest(
          requestId: 1,
          requestType: AgentRequestType.requestPasskey,
          devicePath: device.objectPath));
      await Future<void>.delayed(Duration.zero);
      if (scanning) {
        expect(container.read(bluetoothProvider).pairingRequest?.requestType,
            AgentRequestType.requestPasskey);
        expect(client.responses, isEmpty);
      } else {
        expect(container.read(bluetoothProvider).pairingRequest, isNull);
        expect(client.responses, [false]);
      }
    });
  }
}
