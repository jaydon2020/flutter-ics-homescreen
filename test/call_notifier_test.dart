import 'dart:async';

import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/call_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/call_state.dart';
import 'package:flutter_ics_homescreen/data/services/telephony_backend.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pipewire_telephony_native/pipewire_telephony_native.dart';

import 'helpers/fake_map.dart' show FakeBluetooth;
import 'helpers/wait_for_provider.dart';

class _FakeTelephonyBackend implements TelephonyBackend {
  final controller = StreamController<TelephonySnapshot>.broadcast();
  TelephonySnapshot _current = const TelephonySnapshot(
    clientState: PipeWireTelephonyClientState.ready,
    gatewayAddress: 'AA:BB:CC:DD:EE:FF',
    speakerVolume: 8,
    microphoneVolume: 8,
    transportState: PipeWireTransportState.active,
  );
  final dialed = <String>[];
  final tonesSent = <String>[];
  final hungUp = <String>[];
  int transportActivations = 0;
  bool closed = false;
  Completer<void>? dialGate;

  void emit(TelephonySnapshot snapshot) {
    _current = snapshot;
    if (!controller.isClosed) controller.add(snapshot);
  }

  @override
  Stream<TelephonySnapshot> get snapshots => controller.stream;

  @override
  TelephonySnapshot get current => _current;

  @override
  Future<void> connect() async {}

  @override
  Future<void> refresh() async {}

  @override
  Future<void> dial(String address, String number) async {
    dialed.add(sanitizeDialNumber(number));
    if (dialGate != null) await dialGate!.future;
  }

  @override
  Future<void> answer(String callId) async {}

  @override
  Future<void> hangup(String callId) async {
    hungUp.add(callId);
  }

  @override
  Future<void> hangupAll(String address) async {
    hungUp.add('ALL');
  }

  @override
  Future<void> sendTones(String address, String tones) async {
    tonesSent.add(sanitizeDtmfTones(tones));
  }

  @override
  Future<void> swapCalls(String address) async {}

  @override
  Future<void> holdAndAnswer(String address) async {}

  @override
  Future<void> releaseAndAnswer(String address) async {}

  @override
  Future<void> releaseAndSwap(String address) async {}

  @override
  Future<void> createMultiparty(String address) async {}

  @override
  Future<void> setSpeakerVolume(String address, int volume) async {
    emit(TelephonySnapshot(
      clientState: _current.clientState,
      gatewayAddress: _current.gatewayAddress,
      speakerVolume: volume,
      microphoneVolume: _current.microphoneVolume,
      transportState: _current.transportState,
      calls: _current.calls,
    ));
  }

  @override
  Future<void> setMicrophoneVolume(String address, int volume) async {
    emit(TelephonySnapshot(
      clientState: _current.clientState,
      gatewayAddress: _current.gatewayAddress,
      speakerVolume: _current.speakerVolume,
      microphoneVolume: volume,
      transportState: _current.transportState,
      calls: _current.calls,
    ));
  }

  @override
  Future<void> activateTransport(String address) async {
    transportActivations++;
  }

  @override
  Future<void> setRejectSco(String address, bool value) async {}

  @override
  Future<void> close() async {
    closed = true;
    await controller.close();
  }
}

BlueZDevice _connectedPhone(String address) => BlueZDevice.internal(
      Object(),
      BlueZDeviceProps(
        objectPath: '/org/bluez/hci0/dev_${address.replaceAll(':', '_')}',
        address: address,
        name: 'Test Phone',
        paired: true,
        trusted: true,
        connected: true,
        uuids: const [bluetoothHfpAudioGatewayUuid],
      ),
    );

void main() {
  group('Telephony input validation', () {
    test('sanitizes valid dial numbers and rejects invalid input', () {
      expect(sanitizeDialNumber('+60 (12) 345-6789'), '+60123456789');
      expect(() => sanitizeDialNumber(''), throwsFormatException);
      expect(() => sanitizeDialNumber('123\r\nAT+VTS=1'), throwsFormatException);
      expect(() => sanitizeDialNumber('1' * 65), throwsFormatException);
    });

    test('sanitizes valid DTMF tones and rejects invalid input', () {
      expect(sanitizeDtmfTones(' 123*#A '), '123*#A');
      expect(() => sanitizeDtmfTones(''), throwsFormatException);
      expect(() => sanitizeDtmfTones('12Z'), throwsFormatException);
      expect(() => sanitizeDtmfTones('1' * 33), throwsFormatException);
    });
  });

  group(CallState, () {
    test('computes call-waiting, swap, and merge capabilities', () {
      final state = const CallState.initial().copyWith(
        status: CallStatus.incoming,
        name: 'Caller B',
        number: '2222',
        duration: Duration.zero,
        participants: const [
          CallParticipant(
            id: '/call/1',
            name: 'Caller A',
            number: '1111',
            status: CallStatus.active,
          ),
          CallParticipant(
            id: '/call/2',
            name: 'Caller B',
            number: '2222',
            status: CallStatus.incoming,
          ),
        ],
      );
      expect(state.hasCall, isTrue);
      expect(state.hasWaitingCall, isTrue);
      expect(state.canSwap, isFalse);
      expect(state.canMerge, isFalse);

      final heldAndActive = state.copyWith(
        status: CallStatus.active,
        participants: const [
          CallParticipant(
            id: '/call/1',
            name: 'Caller A',
            number: '1111',
            status: CallStatus.active,
          ),
          CallParticipant(
            id: '/call/2',
            name: 'Caller B',
            number: '2222',
            status: CallStatus.held,
          ),
        ],
      );
      expect(heldAndActive.canSwap, isTrue);
      expect(heldAndActive.canMerge, isTrue);
    });
  });

  group(CallStateNotifier, () {
    late _FakeTelephonyBackend backend;
    late ProviderContainer container;

    setUp(() {
      backend = _FakeTelephonyBackend();
      container = ProviderContainer(overrides: [
        bluetoothProvider.overrideWith(FakeBluetooth.new),
        telephonyBackendFactoryProvider.overrideWithValue((_) => backend),
      ]);
      addTearDown(container.dispose);
    });

    Future<void> connectPhone() async {
      container.read(callStateProvider);
      (container.read(bluetoothProvider.notifier) as FakeBluetooth).publish(
        BluetoothState(devices: [_connectedPhone('AA:BB:CC:DD:EE:FF')]),
      );
      await waitForProvider(
        container,
        callStateProvider,
        (state) => state.connected,
      );
    }

    test('syncs isSpeaker from snapshot volume and rejects invalid dial input',
        () async {
      await connectPhone();
      backend.emit(
        const TelephonySnapshot(
          clientState: PipeWireTelephonyClientState.ready,
          gatewayAddress: 'AA:BB:CC:DD:EE:FF',
          speakerVolume: 8,
          microphoneVolume: 8,
          transportState: PipeWireTransportState.active,
          calls: [
            TelephonyCallInfo(
              id: '/call/1',
              name: 'Alice',
              number: '+601234',
              state: PipeWireCallState.active,
              multiparty: false,
            ),
          ],
        ),
      );
      await waitForProvider(
        container,
        callStateProvider,
        (state) => state.status == CallStatus.active,
      );
      expect(container.read(callStateProvider).isSpeaker, isTrue);

      await container.read(callStateProvider.notifier).startCall('bad\r\nnum');
      expect(backend.dialed, isEmpty);
      expect(
        container.read(callStateProvider).error,
        'Invalid phone number or tone input.',
      );
    });

    test('serializes concurrent commands instead of dropping endCall',
        () async {
      await connectPhone();
      backend.dialGate = Completer<void>();

      final dialFuture =
          container.read(callStateProvider.notifier).startCall('+601234');
      final hangupFuture =
          container.read(callStateProvider.notifier).endCall();

      backend.dialGate!.complete();
      await Future.wait([dialFuture, hangupFuture]);

      expect(backend.dialed, ['+601234']);
      expect(backend.hungUp, ['ALL']);
    });

    test('sanitizes snapshot errors instead of exposing raw exception text',
        () async {
      await connectPhone();
      backend.emit(
        TelephonySnapshot(
          clientState: PipeWireTelephonyClientState.ready,
          gatewayAddress: 'AA:BB:CC:DD:EE:FF',
          error: StateError('/secret/path AA:BB:CC:DD:EE:FF'),
        ),
      );
      await waitForProvider(
        container,
        callStateProvider,
        (state) => state.error != null,
      );
      expect(container.read(callStateProvider).error, isNot(contains('/secret')));
      expect(container.read(callStateProvider).error, isNot(contains('AA:BB')));
    });

    test('closes backend cleanly on dispose', () async {
      await connectPhone();
      container.dispose();
      await pumpEventQueue();
      expect(backend.closed, isTrue);
    });
  });
}
