import 'dart:async';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/obex_session.dart';

class _Session extends Fake implements BlueZObexSession {
  @override
  String get objectPath => '/session';
  int removals = 0;
  @override
  Future<void> remove() async {
    removals++;
  }
}

class _Client extends Fake implements BlueZObexClient {
  final created = Completer<void>();
  final disposed = Completer<void>();
  final createdSession = _Session();
  Future<BlueZObexSession>? sessionGate;
  String? target;
  @override
  Future<BlueZObexSession> createSession(String address,
      {String target = 'pbap'}) async {
    this.target = target;
    if (!created.isCompleted) created.complete();
    return await sessionGate ?? createdSession;
  }

  @override
  Future<void> dispose() async {
    if (!disposed.isCompleted) disposed.complete();
  }
}

void main() {
  for (final profile in ObexProfile.values) {
    NativeObexSession adapter(ObexClientFactory connect,
            {Duration timeout = const Duration(seconds: 15)}) =>
        profile == ObexProfile.pbap
            ? NativeObexBackend(connect: connect, connectionTimeout: timeout)
            : NativeMapObexBackend(
                connect: connect, connectionTimeout: timeout);

    group('Native ${profile.name} session', () {
      test(
          'connects only after acquiring the profile session and closes idempotently',
          () async {
        final client = _Client();
        final backend = adapter(() async => client);
        expect(backend.phase, ObexSessionPhase.disconnected);
        final opening = backend.open('AA:BB');
        expect(backend.phase, ObexSessionPhase.connecting);
        expect(() => backend.client, throwsStateError);
        await opening;
        expect(backend.phase, ObexSessionPhase.connected);
        expect(client.target, profile.name);
        expect(backend.sessionPath, '/session');
        final closing = backend.close();
        expect(backend.phase, ObexSessionPhase.disconnecting);
        expect(() => backend.client, throwsStateError);
        await closing;
        await backend.close();
        expect(backend.phase, ObexSessionPhase.disconnected);
        expect(backend.sessionPath, isNull);
        expect(client.createdSession.removals, 1);
        expect(client.disposed.isCompleted, isTrue);
      });

      test(
          'close invalidates an in-flight open and releases its unpublished session',
          () async {
        final gate = Completer<BlueZObexSession>();
        final client = _Client()..sessionGate = gate.future;
        final backend = adapter(() async => client);
        final opening = expectLater(backend.open('AA:BB'), throwsStateError);
        await client.created.future;
        final closing = backend.close();
        gate.complete(client.createdSession);
        await opening;
        await closing;
        expect(backend.phase, ObexSessionPhase.disconnected);
        expect(client.createdSession.removals, 1);
        expect(client.disposed.isCompleted, isTrue);
      });

      test('a replaced attempt cannot close or publish over the new connection',
          () async {
        final gate = Completer<BlueZObexSession>();
        final first = _Client()..sessionGate = gate.future;
        final second = _Client();
        var attempts = 0;
        final backend = adapter(() async => attempts++ == 0 ? first : second);
        final oldOpening = expectLater(backend.open('AA:AA'), throwsStateError);
        await first.created.future;
        final newOpening = backend.open('BB:BB');
        gate.complete(first.createdSession);
        await oldOpening;
        await newOpening;
        expect(backend.phase, ObexSessionPhase.connected);
        expect(backend.client, same(second));
        expect(first.disposed.isCompleted, isTrue);
        expect(second.disposed.isCompleted, isFalse);
        await backend.close();
      });

      test(
          'failed acquisition permits retry and disposes a client arriving after timeout',
          () async {
        final gate = Completer<BlueZObexClient>();
        final late = _Client();
        final next = _Client();
        var attempts = 0;
        final backend = adapter(
            () => attempts++ == 0 ? gate.future : Future.value(next),
            timeout: const Duration(milliseconds: 5));
        await expectLater(
            backend.open('AA:BB'), throwsA(isA<TimeoutException>()));
        expect(backend.phase, ObexSessionPhase.failed);
        await backend.open('AA:BB');
        gate.complete(late);
        await late.disposed.future;
        expect(backend.phase, ObexSessionPhase.connected);
        expect(backend.client, same(next));
        await backend.close();
      });
    });
  }
}
