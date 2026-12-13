import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint, setEquals;
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/call_state.dart';
import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/data/services/telephony_backend.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pipewire_telephony_native/pipewire_telephony_native.dart';

final telephonyBackendFactoryProvider =
    Provider<TelephonyBackend Function(String)>(
      (ref) => NativeTelephonyBackend.new,
    );

class CallStateNotifier extends Notifier<CallState> {
  CallStateNotifier({this.commandTimeout = const Duration(seconds: 15)});
  final Duration commandTimeout;
  TelephonyBackend? _backend;
  StreamSubscription<TelephonySnapshot>? _subscription;
  Timer? _durationTimer;
  Timer? _reconnectTimer;
  DateTime? _activeSince;
  final Map<String, DateTime> _callStartTimes = {};
  int _savedMicrophoneVolume = 8;
  int _savedSpeakerVolume = 8;
  int _generation = 0;
  bool _disposed = false;
  int _pendingCommands = 0;
  bool get _commandInFlight => _pendingCommands > 0;
  Future<void> _commandQueue = Future.value();
  int? _activatingTransport;
  int? _retryTransportActivation;
  int _transportActivationAttempts = 0;
  static const int _maxTransportActivationAttempts = 3;
  String? _requestedAddress;
  String? _pendingDialName;
  String? _pendingDialNumber;
  Future<void> _lifecycle = Future.value();

  bool _isCurrent(int generation) => !_disposed && generation == _generation;

  @override
  CallState build() {
    ref.onDispose(() {
      _disposed = true;
      ++_generation;
      _durationTimer?.cancel();
      _durationTimer = null;
      _reconnectTimer?.cancel();
      unawaited(_lifecycle.then((_) => _disposeBackend()));
    });
    ref.listen(bluetoothProvider, (previous, next) => _syncBluetooth(next));
    ref.listen(
      phoneDataProvider.select(
        (phone) => (phone.contactsAddress, phone.contacts),
      ),
      (_, __) {
        final backend = _backend;
        if (!_disposed && backend != null) {
          _applySnapshot(backend.current, _generation);
        }
      },
    );
    return const CallState.initial();
  }

  void connect() => _syncBluetooth(ref.read(bluetoothProvider));

  void _syncBluetooth(BluetoothState bluetooth) {
    if (_disposed) return;
    final device = bluetooth.connectedPhone;
    if (device == null) {
      if (_requestedAddress != null) unawaited(_disconnect());
    } else if (device.address != _requestedAddress ||
        (!state.busy && _backend == null && _reconnectTimer == null)) {
      unawaited(_connect(device.address));
    }
  }

  Future<void> _connect(String address) async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final generation = ++_generation;
    _pendingCommands = 0;
    _commandQueue = Future.value();
    _transportActivationAttempts = 0;
    _pendingDialName = null;
    _pendingDialNumber = null;
    _callStartTimes.clear();
    _requestedAddress = address;
    state = const CallState.initial().copyWith(
      deviceAddress: address,
      busy: true,
    );
    final task = _lifecycle.then((_) async {
      await _disposeBackend();
      if (!_isCurrent(generation)) return;
      try {
        final backend = ref.read(telephonyBackendFactoryProvider)(address);
        _backend = backend;
        _subscription = backend.snapshots.listen(
          (snapshot) {
            if (_isCurrent(generation)) _applySnapshot(snapshot, generation);
          },
          onError: (Object error) {
            if (_isCurrent(generation)) {
              _durationTimer?.cancel();
              _activeSince = null;
              _scheduleDisposeBackend();
              state = const CallState.initial().copyWith(
                deviceAddress: address,
                error: _friendlyTelephonyError(error),
              );
              _scheduleReconnect(address, generation);
            }
          },
          onDone: () {
            if (_isCurrent(generation)) {
              _durationTimer?.cancel();
              _activeSince = null;
              _scheduleDisposeBackend();
              state = const CallState.initial().copyWith(
                deviceAddress: address,
                error: 'Telephony service disconnected',
              );
              _scheduleReconnect(address, generation);
            }
          },
        );
        await backend.connect().timeout(const Duration(seconds: 12));
        if (!_isCurrent(generation)) return;
        try {
          await backend.refresh().timeout(const Duration(seconds: 8));
        } catch (refreshError) {
          debugPrint(
            'Telephony initial refresh skipped (${refreshError.runtimeType})',
          );
        }
        if (_isCurrent(generation)) _applySnapshot(backend.current, generation);
      } catch (error) {
        if (_isCurrent(generation)) {
          await _disposeBackend();
          if (_isCurrent(generation)) {
            _operationFailed(error);
            _scheduleReconnect(address, generation);
          }
        }
      }
    });
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  Future<void> retry() async {
    final address = state.deviceAddress;
    if (address != null) await _connect(address);
  }

  Future<void> refresh() async {
    if (_backend == null) return;
    await _run((backend, _) => backend.refresh());
  }

  Future<void> _disconnect() async {
    ++_generation;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _pendingCommands = 0;
    _commandQueue = Future.value();
    _pendingDialName = null;
    _pendingDialNumber = null;
    _callStartTimes.clear();
    _requestedAddress = null;
    state = const CallState.initial();
    final task = _lifecycle.then((_) => _disposeBackend());
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
    await task;
  }

  void _scheduleDisposeBackend() {
    final task = _lifecycle.then((_) => _disposeBackend());
    _lifecycle = task.then((_) {}, onError: (Object _, StackTrace __) {});
  }

  Future<void> _disposeBackend() async {
    _durationTimer?.cancel();
    _durationTimer = null;
    _activeSince = null;
    final subscription = _subscription;
    final backend = _backend;
    _subscription = null;
    _backend = null;
    await subscription?.cancel();
    try {
      if (backend != null) {
        await backend.close().timeout(const Duration(seconds: 5));
      }
    } catch (_) {}
  }

  void _scheduleReconnect(String address, int generation) {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      _reconnectTimer = null;
      if (!_isCurrent(generation) || _requestedAddress != address) return;
      final connected =
          ref.read(bluetoothProvider).connectedPhone?.address == address;
      if (connected) unawaited(_connect(address));
    });
  }

  void _applySnapshot(TelephonySnapshot snapshot, int generation) {
    final address = state.deviceAddress;
    if (snapshot.clientState == PipeWireTelephonyClientState.unavailable ||
        snapshot.clientState == PipeWireTelephonyClientState.closed) {
      _durationTimer?.cancel();
      _durationTimer = null;
      _activeSince = null;
      _pendingDialName = null;
      _pendingDialNumber = null;
      _callStartTimes.clear();
      _scheduleDisposeBackend();
      state = const CallState.initial().copyWith(
        deviceAddress: address,
        error: snapshot.error != null
            ? _friendlyTelephonyError(snapshot.error!)
            : 'Telephony service unavailable',
      );
      if (address != null) _scheduleReconnect(address, generation);
      return;
    }
    final matchingGateway =
        snapshot.gatewayAddress != null &&
        address != null &&
        _normalizeAddress(snapshot.gatewayAddress!) ==
            _normalizeAddress(address);
    final connected =
        snapshot.clientState == PipeWireTelephonyClientState.ready &&
        snapshot.gatewayAddress != null &&
        matchingGateway;
    final gatewayError =
        snapshot.clientState == PipeWireTelephonyClientState.ready &&
            !matchingGateway &&
            address != null
        ? 'Bluetooth is connected, but hands-free calling is unavailable. Reconnect the phone in Bluetooth settings.'
        : null;
    final calls = snapshot.calls
        .where(
          (call) => connected && call.state != PipeWireCallState.disconnected,
        )
        .toList();
    final primary = _primaryCall(calls);
    final nextStatus = primary == null
        ? CallStatus.idle
        : _mapStatus(primary.state);
    if (primary == null && state.hasCall) {
      _pendingDialName = null;
      _pendingDialNumber = null;
    }
    final activeIds = calls.map((call) => call.id).toSet();
    _callStartTimes.removeWhere((id, _) => !activeIds.contains(id));
    for (final call in calls) {
      if (call.state == PipeWireCallState.active) {
        _callStartTimes.putIfAbsent(call.id, DateTime.now);
      }
    }
    _activeSince = primary == null ? null : _callStartTimes[primary.id];
    if (_activeSince != null &&
        (nextStatus == CallStatus.active || nextStatus == CallStatus.held)) {
      if (_durationTimer == null || !_durationTimer!.isActive) {
        _startDurationTimer();
      }
    } else {
      _durationTimer?.cancel();
      _durationTimer = null;
    }
    final transport = snapshot.transportState;
    if (calls.isEmpty || transport == PipeWireTransportState.active) {
      _transportActivationAttempts = 0;
    }
    final activateAudio =
        calls.any((call) => call.state == PipeWireCallState.active) &&
        transport != null &&
        transport != PipeWireTransportState.active &&
        transport != PipeWireTransportState.pending &&
        snapshot.rejectSco != true &&
        (!state.participants.any((call) => call.status == CallStatus.active) ||
            state.transportState != transport.name);
    final participants = calls
        .map(
          (call) => CallParticipant(
            id: call.id,
            name: _displayName(call),
            number: call.number,
            status: _mapStatus(call.state),
            multiparty: call.multiparty,
          ),
        )
        .toList(growable: false);
    state = state.copyWith(
      status: nextStatus,
      name: primary == null ? '' : _displayName(primary),
      number: primary?.number ?? '',
      photo: primary == null
          ? null
          : _contactForNumber(primary.number, name: primary.name)?.photo,
      duration: _activeSince == null
          ? Duration.zero
          : DateTime.now().difference(_activeSince!),
      isHeld: nextStatus == CallStatus.held,
      connected: connected,
      busy: _commandInFlight,
      isMuted: snapshot.microphoneVolume == 0,
      isSpeaker: (snapshot.speakerVolume ?? 0) > 0,
      gatewayAddress: snapshot.gatewayAddress,
      activeCallId: primary?.id,
      speakerVolume: snapshot.speakerVolume,
      microphoneVolume: snapshot.microphoneVolume,
      transportState: snapshot.transportState?.name,
      codec: snapshot.codec,
      rejectSco: snapshot.rejectSco,
      participants: participants,
      error: snapshot.error != null
          ? _friendlyTelephonyError(snapshot.error!)
          : gatewayError,
      clearCall: primary == null,
      clearError: snapshot.error == null && gatewayError == null,
    );
    if ((snapshot.microphoneVolume ?? 0) > 0) {
      _savedMicrophoneVolume = snapshot.microphoneVolume!;
    }
    if ((snapshot.speakerVolume ?? 0) > 0) {
      _savedSpeakerVolume = snapshot.speakerVolume!;
    }
    if (activateAudio && address != null) {
      unawaited(_activateCallTransport(address, _generation));
    }
  }

  Future<void> _activateCallTransport(String address, int generation) async {
    if (_activatingTransport == generation) {
      _retryTransportActivation = generation;
      return;
    }
    if (_transportActivationAttempts >= _maxTransportActivationAttempts) return;
    _transportActivationAttempts++;
    _activatingTransport = generation;
    try {
      await _backend?.activateTransport(address);
    } catch (error) {
      if (_isCurrent(generation)) _operationFailed(error);
    } finally {
      if (_activatingTransport == generation) _activatingTransport = null;
      if (_retryTransportActivation == generation) {
        _retryTransportActivation = null;
        if (_isCurrent(generation) &&
            _transportActivationAttempts < _maxTransportActivationAttempts &&
            state.participants.any(
              (call) => call.status == CallStatus.active,
            ) &&
            state.transportState != null &&
            state.transportState != 'active' &&
            state.transportState != 'pending' &&
            state.rejectSco != true) {
          unawaited(_activateCallTransport(address, generation));
        }
      }
    }
  }

  TelephonyCallInfo? _primaryCall(List<TelephonyCallInfo> calls) {
    if (calls.isEmpty) return null;
    final incoming = calls.where((call) =>
        call.state == PipeWireCallState.incoming ||
        call.state == PipeWireCallState.waiting).firstOrNull;
    if (incoming != null) return incoming;
    final outgoing = calls.where((call) =>
        (call.state == PipeWireCallState.dialing ||
            call.state == PipeWireCallState.alerting) &&
        normalizePhoneNumber(call.number) == _pendingDialNumber).firstOrNull;
    if (outgoing != null) return outgoing;
    for (final desired in [
      PipeWireCallState.active,
      PipeWireCallState.dialing,
      PipeWireCallState.alerting,
      PipeWireCallState.held,
    ]) {
      final found = calls.where((call) => call.state == desired).firstOrNull;
      if (found != null) return found;
    }
    return calls.first;
  }

  String _displayName(TelephonyCallInfo call) {
    if (call.name.trim().isNotEmpty) return call.name;
    final normalized = normalizePhoneNumber(call.number);
    if ((call.state == PipeWireCallState.dialing ||
            call.state == PipeWireCallState.alerting ||
            call.state == PipeWireCallState.active ||
            call.state == PipeWireCallState.held) &&
        normalized == _pendingDialNumber &&
        _pendingDialName != null) {
      return _pendingDialName!;
    }
    final contact = _contactForNumber(call.number, name: call.name);
    return contact?.name ??
        (call.number.isEmpty ? 'Unknown caller' : call.number);
  }

  Future<void> startCall(String number, {String? name}) async {
    final String dialNumber;
    try {
      dialNumber = sanitizeDialNumber(number);
    } on FormatException catch (error) {
      _operationFailed(error);
      return;
    }
    final generation = _generation;
    await _run((backend, address) {
      final resolvedName = name?.trim();
      _pendingDialName = resolvedName == null || resolvedName.isEmpty
          ? _contactName(dialNumber)
          : resolvedName;
      _pendingDialNumber = normalizePhoneNumber(dialNumber);
      return backend.dial(address, dialNumber);
    });
    if (_isCurrent(generation) &&
        state.error != null &&
        !_commandInFlight) {
      _pendingDialName = null;
      _pendingDialNumber = null;
    }
  }

  String? _contactName(String number) {
    return _contactForNumber(number)?.name;
  }

  PhoneContact? _contactForNumber(String number, {String name = ''}) {
    final phone = ref.read(phoneDataProvider);
    final address = state.deviceAddress;
    if (address == null ||
        phone.contactsAddress == null ||
        _normalizeAddress(phone.contactsAddress!) !=
            _normalizeAddress(address)) {
      return null;
    }
    return matchPhoneContact(phone.contacts, number: number, name: name);
  }

  Future<void> acceptCall() async {
    if (state.hasWaitingCall) return holdAndAnswer();
    final id = _incomingCallId;
    if (id != null) await _run((backend, _) => backend.answer(id));
  }

  Future<void> rejectCall() => endCall();
  Future<void> endCall() async {
    final id = state.activeCallId;
    if (id != null) {
      await _run((backend, _) => backend.hangup(id));
    } else {
      await hangupAll();
    }
  }

  Future<void> hangupAll() =>
      _run((backend, address) => backend.hangupAll(address));
  Future<void> sendTones(String tones) async {
    final String sanitized;
    try {
      sanitized = sanitizeDtmfTones(tones);
    } on FormatException catch (error) {
      _operationFailed(error);
      return;
    }
    await _run((backend, address) => backend.sendTones(address, sanitized));
  }
  Future<void> swapCalls() async {
    if (state.canSwap) {
      await _run((backend, address) async {
        if (state.canSwap) await backend.swapCalls(address);
      });
    }
  }

  Future<void> toggleHold() async {
    if (state.status == CallStatus.active || state.status == CallStatus.held) {
      await _run((backend, address) async {
        if (!state.hasWaitingCall) await backend.swapCalls(address);
      });
    }
  }

  Future<void> releaseAndAnswer() async {
    final waiting = _incomingCallId;
    final active = _activeIds;
    if (waiting == null || active.isEmpty) return;
    await _run((backend, address) async {
      if (_incomingCallId == waiting && setEquals(active, _activeIds)) {
        await backend.releaseAndAnswer(address);
      }
    });
  }

  Set<String> get _activeIds => {
    for (final call in state.participants)
      if (call.status == CallStatus.active) call.id,
  };

  Future<void> releaseAndSwap() async {
    if (!state.canSwap) return;
    final active = _activeIds;
    await _run((backend, address) async {
      if (state.canSwap && setEquals(active, _activeIds)) {
        await backend.releaseAndSwap(address);
      }
    });
  }

  Future<void> holdAndAnswer() async {
    final waiting = _incomingCallId;
    if (!state.hasWaitingCall || state.requiresReleaseToAnswer) return;
    await _run((backend, address) async {
      if (_incomingCallId == waiting && state.hasWaitingCall &&
          !state.requiresReleaseToAnswer) {
        await backend.holdAndAnswer(address);
      }
    });
  }

  Future<void> createMultiparty() async {
    if (state.canMerge) {
      await _run((backend, address) async {
        if (state.canMerge) await backend.createMultiparty(address);
      });
    }
  }

  Future<void> setSpeakerVolume(int volume) => _run(
    (backend, address) =>
        backend.setSpeakerVolume(address, volume.clamp(0, 15)),
  );
  Future<void> setMicrophoneVolume(int volume) => _run(
    (backend, address) =>
        backend.setMicrophoneVolume(address, volume.clamp(0, 15)),
  );
  Future<void> activateTransport() =>
      _run((backend, address) => backend.activateTransport(address));
  Future<void> setRejectSco(bool reject) =>
      _run((backend, address) => backend.setRejectSco(address, reject));

  Future<void> toggleMute() async {
    final generation = _generation;
    final muted = !state.isMuted;
    await setMicrophoneVolume(muted ? 0 : _savedMicrophoneVolume);
    if (_isCurrent(generation) && state.error == null) {
      state = state.copyWith(isMuted: muted);
    }
  }

  Future<void> toggleSpeaker() async {
    final generation = _generation;
    final enabled = !state.isSpeaker;
    await setSpeakerVolume(enabled ? _savedSpeakerVolume : 0);
    if (_isCurrent(generation) && state.error == null) {
      state = state.copyWith(isSpeaker: enabled);
    }
  }

  String? get _incomingCallId => state.participants
      .where((call) => call.status == CallStatus.incoming)
      .map((call) => call.id)
      .firstOrNull;

  Future<void> _run(
    Future<void> Function(TelephonyBackend, String) action,
  ) {
    if (_disposed) return Future.value();
    final generation = _generation;
    _pendingCommands++;
    final task = _commandQueue.then((_) async {
      if (!_isCurrent(generation)) return;
      final backend = _backend;
      final address = state.deviceAddress;
      if (backend == null || address == null || !state.connected) {
        _operationFailed('Phone telephony is not connected');
        return;
      }
      state = state.copyWith(busy: true, clearError: true);
      try {
        await action(backend, address).timeout(commandTimeout);
      } catch (error) {
        if (_isCurrent(generation)) {
          _operationFailed(error);
          if (error is TimeoutException) {
            final nextGeneration = ++_generation;
            _pendingCommands = 0;
            _commandQueue = Future.value();
            state = state.copyWith(connected: false, busy: false);
            _scheduleDisposeBackend();
            _scheduleReconnect(address, nextGeneration);
          }
        }
      }
    }).whenComplete(() {
      if (_isCurrent(generation) && _pendingCommands > 0) _pendingCommands--;
      if (_isCurrent(generation)) {
        state = state.copyWith(busy: _commandInFlight);
      }
    });
    _commandQueue = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  void clearError() => state = state.copyWith(clearError: true);

  void _operationFailed(Object error) {
    debugPrint('Telephony operation failed (${error.runtimeType})');
    state = state.copyWith(
      busy: _commandInFlight,
      error: _friendlyTelephonyError(error),
    );
  }

  void _startDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      final since = _activeSince;
      if (since != null &&
          (state.status == CallStatus.active ||
              state.status == CallStatus.held)) {
        state = state.copyWith(duration: DateTime.now().difference(since));
      }
    });
  }
}

String _friendlyTelephonyError(Object error) {
  if (error is String) return error;
  if (error is TimeoutException) {
    return 'Telephony request timed out. Check your phone and retry.';
  }
  if (error is FormatException || error is ArgumentError) {
    return 'Invalid phone number or tone input.';
  }
  return 'Unable to complete call action. Check phone connection and retry.';
}

CallStatus _mapStatus(PipeWireCallState status) => switch (status) {
  PipeWireCallState.active => CallStatus.active,
  PipeWireCallState.held => CallStatus.held,
  PipeWireCallState.dialing || PipeWireCallState.alerting => CallStatus.dialing,
  PipeWireCallState.incoming ||
  PipeWireCallState.waiting => CallStatus.incoming,
  PipeWireCallState.disconnected => CallStatus.ended,
  PipeWireCallState.unknown => CallStatus.idle,
};

String _normalizeAddress(String value) =>
    value.replaceAll(':', '').toLowerCase();

final callStateProvider = NotifierProvider<CallStateNotifier, CallState>(
  CallStateNotifier.new,
);
