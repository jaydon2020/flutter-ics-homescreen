import 'dart:async';
import 'dart:math' as math;

import 'package:bluez_obex_native/bluez_obex_native.dart';

import 'obex_session.dart';

enum ObexTransferPhase {
  idle,
  starting,
  active,
  completed,
  failed,
  cancelled,
  timedOut;

  bool get isTerminal => switch (this) {
        completed || failed || cancelled || timedOut => true,
        _ => false,
      };
}

class ObexTransferException implements Exception {
  const ObexTransferException(this.phase, this.message);
  final ObexTransferPhase phase;
  final String message;
  @override
  String toString() => 'OBEX transfer: $message';
}

ObexTransferPhase _status(String status) => switch (status.toLowerCase()) {
      'complete' => ObexTransferPhase.completed,
      'error' || 'failed' => ObexTransferPhase.failed,
      'cancelled' || 'canceled' => ObexTransferPhase.cancelled,
      _ => ObexTransferPhase.active,
    };

/// Monotonic observations: a late poll cannot replace a terminal event or reduce bytes.
class _Observation {
  const _Observation(this.phase, this.size, this.transferred);
  final ObexTransferPhase phase;
  final int size;
  final int transferred;
}

/// One runner per transfer. It owns its subscription, observations, path and clocks.
/// Profile-specific policy supplies size/time limits; completion rules are shared.
class ObexTransfer {
  ObexTransfer(
      {required this.backend,
      required this.isCurrent,
      required this.maxBytes,
      this.maximumDuration = const Duration(minutes: 5),
      this.inactivityTimeout = const Duration(seconds: 30),
      this.startTimeout = const Duration(seconds: 30),
      this.pollInterval = const Duration(milliseconds: 200),
      this.deadline,
      this.onAbandoned,
      Stopwatch? stopwatch})
      : _elapsed = stopwatch ?? Stopwatch();

  final ObexTransport backend;
  final bool Function() isCurrent;
  final int maxBytes;
  final Duration maximumDuration;
  final Duration inactivityTimeout;
  final Duration startTimeout;
  final Duration pollInterval;
  // Optional caller budget (MAP sync), captured on run.
  final DateTime? deadline;
  // Removes files from a late method reply.
  final Future<void> Function()? onAbandoned;

  ObexTransferPhase _phase = ObexTransferPhase.idle;
  ObexTransferPhase get phase => _phase;
  // Set exactly once from this operation's method reply.
  String? _path;
  // Only this session, then only _path; cleared on exit.
  final _observations = <String, _Observation>{};
  final Stopwatch _elapsed;
  Duration _lastProgressAt = Duration.zero;
  late Duration _maximum;
  int _transferred = 0;
  Object? _streamError;

  void _transition(ObexTransferPhase next) {
    final allowed = switch (_phase) {
      ObexTransferPhase.idle => next == ObexTransferPhase.starting,
      ObexTransferPhase.starting =>
        next == ObexTransferPhase.active || next.isTerminal,
      ObexTransferPhase.active => next.isTerminal,
      _ => false,
    };
    if (!allowed) {
      throw StateError('Invalid OBEX transfer transition: $_phase -> $next');
    }
    _phase = next;
  }

  void _record(BlueZObexTransferProps props) {
    final path = _path;
    final session = backend.sessionPath;
    if (path != null
        ? props.objectPath != path
        : session == null || !props.objectPath.startsWith('$session/')) {
      return;
    }
    final previous = _observations[props.objectPath];
    _observations[props.objectPath] = _Observation(
        previous != null && previous.phase.isTerminal
            ? previous.phase
            : _status(props.status),
        math.max(previous?.size ?? 0, props.size),
        math.max(previous?.transferred ?? 0, props.transferred));
  }

  void _checkCurrent() {
    if (!isCurrent()) {
      throw const ObexTransferException(
          ObexTransferPhase.cancelled, 'Connection replaced or closed');
    }
    if (_streamError != null) throw _streamError!;
  }

  Duration _remaining(Duration maximum) {
    var left = _maximum - _elapsed.elapsed;
    if (_phase == ObexTransferPhase.active) {
      final idle = inactivityTimeout - (_elapsed.elapsed - _lastProgressAt);
      if (idle < left) left = idle;
    }
    if (left <= Duration.zero) {
      throw TimeoutException('OBEX transfer time limit reached');
    }
    return left < maximum ? left : maximum;
  }

  bool _consume() {
    _checkCurrent();
    final observed = _observations[_path];
    if (observed != null) {
      if (observed.size > maxBytes || observed.transferred > maxBytes) {
        throw const FormatException('OBEX transfer exceeds its size limit');
      }
      if (observed.transferred > _transferred) {
        _transferred = observed.transferred;
        _lastProgressAt = _elapsed.elapsed;
      }
      if (observed.phase == ObexTransferPhase.completed) {
        _transition(ObexTransferPhase.completed);
        return true;
      }
      if (observed.phase.isTerminal) {
        throw ObexTransferException(
            observed.phase, 'Remote transfer ${observed.phase.name}');
      }
    }
    _remaining(Duration.zero);
    return false;
  }

  Future<void> _cancel(String path) async {
    if (!isCurrent() || path.isEmpty) return;
    try {
      await backend.cancelTransfer(path).timeout(const Duration(seconds: 5));
    } catch (_) {
      /* A completed transfer or disconnected session may be gone. */
    }
  }

  Future<void> run(Future<BlueZObexTransferResult> Function() start) async {
    _transition(ObexTransferPhase.starting);
    _maximum = maximumDuration;
    final budget = deadline?.difference(DateTime.now());
    if (budget != null && budget < _maximum) _maximum = budget;
    _elapsed.start();
    StreamSubscription<BlueZObexEvent>? subscription;
    try {
      _checkCurrent();
      // Subscribe before the method: obexd can complete and remove an object before replying.
      subscription = backend.events.listen((event) {
        if (event.payload case final BlueZObexTransferProps props) {
          _record(props);
        }
      }, onError: (Object error) {
        _streamError = error;
      }, onDone: () {
        _streamError = StateError('OBEX event stream closed');
      });
      final startLimit = _remaining(startTimeout);
      final pending = start().then((result) async {
        if (_phase.isTerminal) {
          await _cancel(result.transferPath);
          await onAbandoned?.call();
          throw const ObexTransferException(
              ObexTransferPhase.cancelled, 'Late transfer reply');
        }
        return result;
      });
      final result = await pending.timeout(startLimit);
      _path = result.transferPath;
      _checkCurrent();
      if (_path!.isEmpty) throw StateError('OBEX transfer did not start');
      _observations.removeWhere((path, _) => path != _path);
      _transition(ObexTransferPhase.active);
      _lastProgressAt = _elapsed.elapsed;
      final initial = {
        for (final property in result.properties)
          property.key.toLowerCase(): property.value
      };
      _record(BlueZObexTransferProps(
          objectPath: _path!,
          status: initial['status'] ?? '',
          size: int.tryParse(initial['size'] ?? '') ?? 0,
          transferred: int.tryParse(initial['transferred'] ?? '') ?? 0));
      while (true) {
        if (_consume()) return;
        final pollLimit = _remaining(const Duration(seconds: 5));
        try {
          _record(await backend.transferProperties(_path!).timeout(pollLimit));
        } catch (_) {
          // Let an already queued terminal event resolve a removed transfer object.
          if (_consume()) return;
          await Future<void>.delayed(_remaining(pollInterval));
          if (_consume()) return;
          rethrow;
        }
        if (_consume()) return;
        await Future<void>.delayed(_remaining(pollInterval));
      }
    } catch (error) {
      _transition(error is ObexTransferException
          ? error.phase
          : error is TimeoutException
              ? ObexTransferPhase.timedOut
              : ObexTransferPhase.failed);
      rethrow;
    } finally {
      _elapsed.stop();
      await subscription?.cancel();
      _observations.clear();
      if (_phase != ObexTransferPhase.completed && _path != null) {
        await _cancel(_path!);
      }
    }
  }
}
