import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/encrypted_phone_cache.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';
import 'helpers/phone_cache.dart';

Future<List<int>> _wrongKey() async => List<int>.filled(32, 42);
Future<List<int>> _unavailable() async => throw const PhoneCacheUnavailable();

void main() {
  late Directory directory;
  late File file;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('agl-encrypted-cache-');
    file = File('${directory.path}/cache');
  });
  tearDown(() => directory.delete(recursive: true));

  test('round trip is encrypted, randomized, authenticated and context bound',
      () async {
    const text = 'Private Name +6012345 José 世界';
    await testPhoneCache.write(file, text, 'contacts');
    final first = await file.readAsString();
    expect(first, isNot(contains('Private')));
    expect(await testPhoneCache.read(file, 1024, 'contacts'), text);
    await testPhoneCache.write(file, text, 'contacts');
    expect(await file.readAsString(), isNot(first));
    await expectLater(testPhoneCache.read(file, 1024, 'messages/aabb.json'),
        throwsA(anything));
    await expectLater(
        const EncryptedPhoneCache(keyProvider: _wrongKey)
            .read(file, 1024, 'contacts'),
        throwsA(anything));
    final encoded = await file.readAsString();
    final index = encoded.length - 8;
    await file.writeAsString(encoded.replaceRange(
        index, index + 1, encoded[index] == 'A' ? 'B' : 'A'));
    await expectLater(
        testPhoneCache.read(file, 1024, 'contacts'), throwsA(anything));
  });

  test(
      'missing key service never writes plaintext or overwrites encrypted data',
      () async {
    const cache = EncryptedPhoneCache(keyProvider: _unavailable);
    await expectLater(cache.write(file, 'secret', 'contacts'),
        throwsA(isA<PhoneCacheUnavailable>()));
    expect(await file.exists(), isFalse);
    expect(await File('${file.path}.tmp').exists(), isFalse);
    await testPhoneCache.write(file, 'saved secret', 'contacts');
    final original = await file.readAsString();
    await expectLater(cache.read(file, 1024, 'contacts'),
        throwsA(isA<PhoneCacheUnavailable>()));
    expect(await file.readAsString(), original);
  });

  test(
      'legacy plaintext migrates before use; unavailable keys remove plaintext',
      () async {
    await file.writeAsString('legacy secret');
    expect(await testPhoneCache.read(file, 1024, 'contacts'), 'legacy secret');
    expect(await file.readAsString(), isNot(contains('legacy secret')));
    await file.writeAsString('old plaintext');
    await File('${file.path}.tmp').writeAsString('orphan plaintext');
    await expectLater(
        const EncryptedPhoneCache(keyProvider: _unavailable)
            .read(file, 1024, 'contacts'),
        throwsA(isA<PhoneCacheUnavailable>()));
    expect(await file.exists(), isFalse);
    expect(await File('${file.path}.tmp').exists(), isFalse);
  });

  test('startup migrates all phones, including unselected message caches',
      () async {
    final first = File('${directory.path}/aabb.json');
    final second = File('${directory.path}/ccdd.json');
    await first.writeAsString('legacy A');
    await second.writeAsString('legacy B');
    await File('${directory.path}/eeee.json.tmp').writeAsString('orphan');
    final store = MessageStore(directory, cache: testPhoneCache);
    await store
        .load('FF:FF'); // Joins startup migration without selecting A or B.
    expect(await first.readAsString(), isNot(contains('legacy A')));
    expect(await second.readAsString(), isNot(contains('legacy B')));
    expect(await File('${directory.path}/eeee.json.tmp').exists(), isFalse);
  });

  test(
      'contact startup clears legacy data when secure migration is unavailable',
      () async {
    await file.writeAsString('legacy contacts');
    final store = ContactStore(file,
        cache: const EncryptedPhoneCache(keyProvider: _unavailable));
    expect(await store.load('AA:BB'), isNull);
    expect(await file.exists(), isFalse);
  });

  test('bounded reads reject oversized plaintext before returning it',
      () async {
    await testPhoneCache.write(file, 'a' * 200, 'contacts');
    await expectLater(testPhoneCache.read(file, 10, 'contacts'),
        throwsA(isA<FileSystemException>()));
  });
}
