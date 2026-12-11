import 'obex_session.dart';
import 'package:bluez_obex_native/bluez_obex_native.dart';

abstract interface class ObexBackend implements ObexTransport {
  Future<BlueZObexPhonebookProps> phonebookProperties();
  Future<void> selectPhonebook(String location, String phonebook);
  Future<int> phonebookSize();
  Future<List<BlueZObexPhonebookEntry>> listPhonebook({
    Map<String, Object?> filters = const {},
  });
  Future<BlueZObexTransferResult> pullAllPhonebook(
    String targetFile, {
    Map<String, Object?> filters = const {},
  });
  Future<void> updatePhonebookVersion();
}

class NativeObexBackend extends NativeObexSession implements ObexBackend {
  NativeObexBackend({super.connect, super.connectionTimeout})
      : super(profile: ObexProfile.pbap);

  BlueZObexPhonebook get _phonebook => session.phonebook;

  @override
  Future<BlueZObexPhonebookProps> phonebookProperties() =>
      _phonebook.properties();

  @override
  Future<void> selectPhonebook(String location, String phonebook) =>
      _phonebook.select(location, phonebook);

  @override
  Future<int> phonebookSize() => _phonebook.getSize();

  @override
  Future<List<BlueZObexPhonebookEntry>> listPhonebook({
    Map<String, Object?> filters = const {},
  }) =>
      _phonebook.list(filters: filters);

  @override
  Future<BlueZObexTransferResult> pullAllPhonebook(
    String targetFile, {
    Map<String, Object?> filters = const {},
  }) =>
      _phonebook.pullAll(targetFile, filters: filters);

  @override
  Future<void> updatePhonebookVersion() => _phonebook.updateVersion();
}
