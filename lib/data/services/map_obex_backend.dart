import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class MapObexBackend {
  String? get sessionPath;
  Stream<BlueZObexEvent> get events;
  Future<void> open(String address);
  Future<void> close();
  Future<BlueZObexMessageAccessProps> messageAccessProperties();
  Future<void> setFolder(String folder);
  Future<List<BlueZObexMessageFolder>> listFolders(
      {Map<String, Object?> filters = const {}});
  Future<List<BlueZObexMessageProps>> listMessages(String folder,
      {Map<String, Object?> filters = const {}});
  Future<void> updateInbox();
  Future<BlueZObexTransferResult> getMessage(
      String messagePath, String targetFile,
      {bool attachment = false});
  Future<void> setMessageRead(String messagePath, bool read);
  Future<void> setMessageDeleted(String messagePath, bool deleted);
  Future<BlueZObexTransferResult> pushMessage(String sourceFile, String folder,
      {Map<String, Object?> args = const {}});
  Future<BlueZObexTransferProps> transferProperties(String path);
  Future<void> cancelTransfer(String path);
}

class NativeMapObexBackend implements MapObexBackend {
  BlueZObexClient? _client;
  BlueZObexSession? _session;
  int _generation = 0;

  @override
  String? get sessionPath => _session?.objectPath;

  BlueZObexClient get _connected =>
      _client ?? (throw StateError('MAP is not connected'));
  BlueZObexMessageAccess get _access =>
      _session?.messageAccess ?? (throw StateError('MAP is unavailable'));

  @override
  Stream<BlueZObexEvent> get events => _connected.events;

  @override
  Future<void> open(String address) async {
    await close();
    final generation = _generation;
    final client = await BlueZObexClient.connect();
    if (generation != _generation) {
      await client.dispose();
      throw StateError('MAP connection cancelled');
    }
    _client = client;
    try {
      final session = await client.createSession(address, target: 'map');
      if (generation != _generation) {
        await session.remove();
        throw StateError('MAP connection cancelled');
      }
      _session = session;
    } catch (_) {
      await close();
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    ++_generation;
    final session = _session;
    final client = _client;
    _session = null;
    _client = null;
    try {
      await session?.remove();
    } catch (_) {}
    await client?.dispose();
  }

  @override
  Future<BlueZObexMessageAccessProps> messageAccessProperties() =>
      _access.properties();
  @override
  Future<void> setFolder(String folder) => _access.setFolder(folder);
  @override
  Future<List<BlueZObexMessageFolder>> listFolders(
          {Map<String, Object?> filters = const {}}) =>
      _access.listFolders(filters: filters);
  @override
  Future<List<BlueZObexMessageProps>> listMessages(String folder,
          {Map<String, Object?> filters = const {}}) async =>
      (await _access.listMessages(folder, filters: filters))
          .map((message) => message.lastProperties!)
          .toList();
  @override
  Future<void> updateInbox() => _access.updateInbox();
  @override
  Future<BlueZObexTransferResult> getMessage(
          String messagePath, String targetFile,
          {bool attachment = false}) =>
      _connected.message(messagePath).get(targetFile, attachment: attachment);
  @override
  Future<void> setMessageRead(String messagePath, bool read) =>
      _connected.message(messagePath).setRead(read);
  @override
  Future<void> setMessageDeleted(String messagePath, bool deleted) =>
      _connected.message(messagePath).setDeleted(deleted);
  @override
  Future<BlueZObexTransferResult> pushMessage(String sourceFile, String folder,
          {Map<String, Object?> args = const {}}) =>
      _access.pushMessage(sourceFile, folder, args: args);
  @override
  Future<BlueZObexTransferProps> transferProperties(String path) =>
      _connected.transfer(path).properties();
  @override
  Future<void> cancelTransfer(String path) =>
      _connected.transfer(path).cancel();
}

final mapObexBackendFactoryProvider =
    Provider<MapObexBackend Function()>((ref) => NativeMapObexBackend.new);
