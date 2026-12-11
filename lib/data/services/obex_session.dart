import 'dart:async';

import 'package:bluez_obex_native/bluez_obex_native.dart';

/// Common transport contract; profile adapters expose only their own operations.
abstract interface class ObexTransport {
  String? get sessionPath;
  Stream<BlueZObexEvent> get events;
  Future<void> open(String address);
  Future<void> close();
  Future<BlueZObexTransferProps> transferProperties(String path);
  Future<void> cancelTransfer(String path);
}

enum ObexProfile { pbap, map }

enum ObexSessionPhase {
  disconnected,
  connecting,
  connected,
  disconnecting,
  failed
}

typedef ObexClientFactory = Future<BlueZObexClient> Function();

/// Template Method: both profile adapters share resource ownership and transitions.
/// Requests invalidate earlier work immediately; native resource changes are serialized.
abstract class NativeObexSession implements ObexTransport {
  NativeObexSession(
      {required this.profile,
      ObexClientFactory connect = BlueZObexClient.connect,
      this.connectionTimeout = const Duration(seconds: 15)})
      : _connect = connect;

  final ObexProfile profile;
  final Duration connectionTimeout;
  final ObexClientFactory _connect;
  // Only a connected session publishes these two resources.
  BlueZObexClient? _client;
  BlueZObexSession? _session;
  ObexSessionPhase _phase = ObexSessionPhase.disconnected;
  ObexSessionPhase get phase => _phase;
  // Rejects results from a replaced/closed connection attempt.
  int _requestId = 0;
  // Orders open/close resource mutations.
  Future<void> _pending = Future.value();

  BlueZObexClient get client => _phase == ObexSessionPhase.connected
      ? _client!
      : throw StateError('${profile.name} is not connected');
  BlueZObexSession get session => _phase == ObexSessionPhase.connected
      ? _session!
      : throw StateError('${profile.name} is not connected');
  @override
  String? get sessionPath =>
      _phase == ObexSessionPhase.connected ? _session?.objectPath : null;
  @override
  Stream<BlueZObexEvent> get events => client.events;

  Future<void> _enqueue(Future<void> Function() operation) {
    final task = _pending.then((_) => operation());
    _pending = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  void _check(int request) {
    if (request != _requestId) throw StateError('OBEX connection cancelled');
  }

  Future<T> _acquire<T>(Future<T> pending, Future<void> Function(T) discard,
      Duration timeout) async {
    var expired = false;
    final tracked = pending.then((resource) async {
      if (expired) {
        await discard(resource);
        throw StateError('OBEX resource arrived after timeout');
      }
      return resource;
    });
    try {
      return await tracked.timeout(timeout);
    } on TimeoutException {
      expired = true;
      rethrow;
    }
  }

  @override
  Future<void> open(String address) {
    final request = ++_requestId;
    _phase = ObexSessionPhase.connecting;
    return _enqueue(() async {
      BlueZObexClient? ownedClient;
      BlueZObexSession? ownedSession;
      try {
        await _releasePublished();
        _check(request);
        final acquisition = Stopwatch()..start();
        ownedClient = await _acquire(
            _connect(), (client) => _release(client, null), connectionTimeout);

        _check(request);
        final remaining = connectionTimeout - acquisition.elapsed;
        if (remaining <= Duration.zero) {
          throw TimeoutException('OBEX connection timed out');
        }
        ownedSession = await _acquire(
            ownedClient!.createSession(address, target: profile.name),
            (session) => _release(null, session),
            remaining);
        _check(request);
        _client = ownedClient;
        _session = ownedSession;
        ownedClient = null;
        ownedSession = null;
        _phase = ObexSessionPhase.connected;
      } catch (_) {
        if (request == _requestId) _phase = ObexSessionPhase.failed;
        rethrow;
      } finally {
        await _release(ownedClient, ownedSession);
      }
    });
  }

  @override
  Future<void> close() {
    final request = ++_requestId;
    _phase = ObexSessionPhase.disconnecting;
    return _enqueue(() async {
      try {
        await _releasePublished();
      } finally {
        if (request == _requestId) _phase = ObexSessionPhase.disconnected;
      }
    });
  }

  Future<void> _releasePublished() async {
    final client = _client;
    final session = _session;
    _client = null;
    _session = null;
    await _release(client, session);
  }

  Future<void> _release(
      BlueZObexClient? client, BlueZObexSession? session) async {
    try {
      try {
        await session?.remove().timeout(const Duration(seconds: 5));
      } catch (_) {
        // obexd may already have removed this session after service loss.
      }
    } finally {
      await client?.dispose().timeout(const Duration(seconds: 5));
    }
  }

  @override
  Future<BlueZObexTransferProps> transferProperties(String path) =>
      client.transfer(path).properties();
  @override
  Future<void> cancelTransfer(String path) => client.transfer(path).cancel();
}
