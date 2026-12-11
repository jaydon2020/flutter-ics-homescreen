import 'obex_session.dart';
import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class MapObexBackend implements ObexTransport {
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
}

class NativeMapObexBackend extends NativeObexSession implements MapObexBackend {
  NativeMapObexBackend({super.connect, super.connectionTimeout})
      : super(profile: ObexProfile.map);

  BlueZObexMessageAccess get _access => session.messageAccess;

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
      client.message(messagePath).get(targetFile, attachment: attachment);
  @override
  Future<void> setMessageRead(String messagePath, bool read) =>
      client.message(messagePath).setRead(read);
  @override
  Future<void> setMessageDeleted(String messagePath, bool deleted) =>
      client.message(messagePath).setDeleted(deleted);
  @override
  Future<BlueZObexTransferResult> pushMessage(String sourceFile, String folder,
          {Map<String, Object?> args = const {}}) =>
      _access.pushMessage(sourceFile, folder, args: args);
}

final mapObexBackendFactoryProvider =
    Provider<MapObexBackend Function()>((ref) => NativeMapObexBackend.new);
