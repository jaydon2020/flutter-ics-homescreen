import 'dart:async';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/obex_session.dart';
import 'package:flutter_ics_homescreen/data/services/obex_transfer.dart';

const _path = '/session/transfer';
const _result = BlueZObexTransferResult(transferPath: _path);

class _Transport extends Fake implements ObexTransport {
  final controller = StreamController<BlueZObexEvent>.broadcast();
  final cancelled = <String>[];
  Future<BlueZObexTransferProps> Function()? poll;
  int polls = 0;
  @override
  String? get sessionPath => '/session';
  @override
  Stream<BlueZObexEvent> get events => controller.stream;
  void emit(String status,
          {String path = _path, int size = 0, int transferred = 0}) =>
      controller.add(BlueZObexEvent(
          BlueZObexEventType.transfer,
          BlueZObexTransferProps(
              objectPath: path,
              status: status,
              size: size,
              transferred: transferred)));
  @override
  Future<BlueZObexTransferProps> transferProperties(String path) async {
    polls++;
    if (poll != null) return await poll!();
    throw StateError('UnknownObject');
  }

  @override
  Future<void> cancelTransfer(String path) async {
    cancelled.add(path);
  }
}

class _Clock extends Fake implements Stopwatch {
  @override
  Duration elapsed = Duration.zero;
  @override
  void start() {}
  @override
  void stop() {}
}

void main() {
  group('ObexTransfer', () {
    late _Transport backend;
    setUp(() {
      backend = _Transport();
    });
    tearDown(() => backend.controller.close());

    test(
        'subscribes before start and accepts completion before the method reply',
        () async {
      final transfer =
          ObexTransfer(backend: backend, isCurrent: () => true, maxBytes: 100);
      await transfer.run(() async {
        backend.emit('complete');
        await Future<void>.delayed(Duration.zero);
        return _result;
      });
      expect(transfer.phase, ObexTransferPhase.completed);
      expect(backend.polls, 0);
      expect(backend.cancelled, isEmpty);
      expect(backend.controller.hasListener, isFalse);
      await expectLater(transfer.run(() async => _result), throwsStateError);
      expect(transfer.phase, ObexTransferPhase.completed);
    });

    for (final status in ['complete', 'error', 'failed', 'cancelled']) {
      test('a terminal $status event wins over a late active polling response',
          () async {
        backend.poll = () async {
          backend.emit(status);
          await Future<void>.delayed(Duration.zero);
          return const BlueZObexTransferProps(
              objectPath: _path, status: 'active');
        };
        final transfer = ObexTransfer(
            backend: backend, isCurrent: () => true, maxBytes: 100);
        final task = transfer.run(() async => _result);
        if (status == 'complete') {
          await task;
          expect(transfer.phase, ObexTransferPhase.completed);
          expect(backend.cancelled, isEmpty);
        } else {
          await expectLater(task, throwsA(isA<ObexTransferException>()));
          expect(
              transfer.phase,
              status == 'cancelled'
                  ? ObexTransferPhase.cancelled
                  : ObexTransferPhase.failed);
          expect(backend.cancelled, [_path]);
        }
        expect(backend.controller.hasListener, isFalse);
      });
    }

    test(
        'rejects oversized completion properties instead of trusting complete status',
        () async {
      final transfer =
          ObexTransfer(backend: backend, isCurrent: () => true, maxBytes: 100);
      await expectLater(
          transfer.run(() async =>
              const BlueZObexTransferResult(transferPath: _path, properties: [
                BlueZObexProperty(key: 'Status', value: 'complete'),
                BlueZObexProperty(key: 'Size', value: '101')
              ])),
          throwsFormatException);
      expect(transfer.phase, ObexTransferPhase.failed);
      expect(backend.cancelled, [_path]);
    });

    test(
        'an early terminal event still accepts later size metadata for limit checks',
        () async {
      final transfer =
          ObexTransfer(backend: backend, isCurrent: () => true, maxBytes: 100);
      await expectLater(transfer.run(() async {
        backend.emit('complete');
        await Future<void>.delayed(Duration.zero);
        return const BlueZObexTransferResult(transferPath: _path, properties: [
          BlueZObexProperty(key: 'Status', value: 'complete'),
          BlueZObexProperty(key: 'Size', value: '101')
        ]);
      }), throwsFormatException);
      expect(transfer.phase, ObexTransferPhase.failed);
      expect(backend.cancelled, [_path]);
    });

    test('progress resets inactivity while the absolute deadline still applies',
        () async {
      final clock = _Clock();
      backend.poll = () async {
        clock.elapsed += const Duration(milliseconds: 90);
        return BlueZObexTransferProps(
            objectPath: _path,
            status: backend.polls == 3 ? 'complete' : 'active',
            transferred: backend.polls);
      };
      final transfer = ObexTransfer(
          backend: backend,
          isCurrent: () => true,
          maxBytes: 100,
          stopwatch: clock,
          pollInterval: Duration.zero,
          inactivityTimeout: const Duration(milliseconds: 100),
          maximumDuration: const Duration(milliseconds: 500));
      await transfer.run(() async => _result);
      expect(transfer.phase, ObexTransferPhase.completed);
      expect(clock.elapsed, const Duration(milliseconds: 270));
    });

    for (final progress in [false, true]) {
      test(
          'expires ${progress ? 'absolute' : 'inactivity'} deadline deterministically',
          () async {
        final clock = _Clock();
        backend.poll = () async {
          clock.elapsed += const Duration(milliseconds: 40);
          return BlueZObexTransferProps(
              objectPath: _path,
              status: 'active',
              transferred: progress ? backend.polls : 0);
        };
        final transfer = ObexTransfer(
            backend: backend,
            isCurrent: () => true,
            maxBytes: 100,
            stopwatch: clock,
            pollInterval: Duration.zero,
            inactivityTimeout: const Duration(milliseconds: 100),
            maximumDuration: Duration(milliseconds: progress ? 100 : 500));
        await expectLater(transfer.run(() async => _result),
            throwsA(isA<TimeoutException>()));
        expect(transfer.phase, ObexTransferPhase.timedOut);
        expect(backend.polls, 3);
        expect(backend.cancelled, [_path]);
      });
    }

    test('ignores another session and another transfer in the same session',
        () async {
      final transfer = ObexTransfer(
          backend: backend,
          isCurrent: () => true,
          maxBytes: 100,
          pollInterval: Duration.zero);
      await expectLater(transfer.run(() async {
        backend.emit('complete', path: '/other/transfer');
        backend.emit('complete', path: '/session/other');
        await Future<void>.delayed(Duration.zero);
        return _result;
      }), throwsStateError);
      expect(transfer.phase, ObexTransferPhase.failed);
      expect(backend.cancelled, [_path]);
    });

    test(
        'a replaced connection cancels publication and leaves native cleanup to its owner',
        () async {
      var current = true;
      backend.poll = () async {
        current = false;
        return const BlueZObexTransferProps(
            objectPath: _path, status: 'complete');
      };
      final transfer = ObexTransfer(
          backend: backend, isCurrent: () => current, maxBytes: 100);
      await expectLater(transfer.run(() async => _result),
          throwsA(isA<ObexTransferException>()));
      expect(transfer.phase, ObexTransferPhase.cancelled);
      expect(backend.cancelled, isEmpty);
      expect(backend.controller.hasListener, isFalse);
    });

    test(
        'times out and cancels a late method reply, including its abandoned file cleanup',
        () async {
      final reply = Completer<BlueZObexTransferResult>();
      final abandoned = Completer<void>();
      final transfer = ObexTransfer(
          backend: backend,
          isCurrent: () => true,
          maxBytes: 100,
          startTimeout: const Duration(milliseconds: 5),
          onAbandoned: () async {
            abandoned.complete();
          });
      await expectLater(
          transfer.run(() => reply.future), throwsA(isA<TimeoutException>()));
      expect(transfer.phase, ObexTransferPhase.timedOut);
      expect(backend.controller.hasListener, isFalse);
      reply.complete(_result);
      await abandoned.future;
      expect(backend.cancelled, [_path]);
    });
  });
}
