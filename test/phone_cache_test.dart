import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';
import 'package:flutter_ics_homescreen/data/services/phone_cache.dart';

void main() {
  group('Phone cache without a keyring', () {
    late Directory directory;
    late File file;
    setUp(() async {
      directory = await Directory.systemTemp.createTemp('agl-phone-cache-');
      file = File('${directory.path}/contacts.json');
    });
    tearDown(() => directory.delete(recursive: true));

    test('writes readable Unicode JSON privately and atomically', () async {
      const source = '{"name":"José 世界","number":"+601234"}';
      await writePhoneCache(file, source);
      expect(await file.readAsString(), source);
      expect(await readPhoneCache(file, 1024), source);
      expect(await File('${file.path}.tmp').exists(), isFalse);
      if (Platform.isLinux || Platform.isMacOS) {
        expect((await file.stat()).mode & 0x1ff, 0x180);
        expect((await directory.stat()).mode & 0x1ff, 0x1c0);
      }
    });

    test(
        'keeps existing JSON and tightens its permissions instead of deleting it',
        () async {
      await file.writeAsString('{"phones":{}}');
      if (Platform.isLinux || Platform.isMacOS) {
        await Process.run('chmod', ['644', file.path]);
      }
      expect(await readPhoneCache(file, 1024), '{"phones":{}}');
      if (Platform.isLinux || Platform.isMacOS) {
        expect((await file.stat()).mode & 0x1ff, 0x180);
      }
    });

    test('a failed size-limited read leaves the source intact', () async {
      await file.writeAsString('x' * 100);
      await expectLater(
          readPhoneCache(file, 10), throwsA(isA<FileSystemException>()));
      expect(await file.readAsString(), 'x' * 100);
    });

    test(
        'old encrypted contact cache remains available for recovery while new per-phone files are saved',
        () async {
      const oldCache = 'AGL-PHONE-CACHE:1:old-encrypted-data';
      await file.writeAsString(oldCache);
      final contacts = ContactStore(Directory('${directory.path}/contacts'));
      expect(await contacts.load('AA:BB'), isNull);
      expect(await file.readAsString(), oldCache);
      const source = 'BEGIN:VCARD\nVERSION:3.0\nFN:Alice\nTEL:1234\nEND:VCARD';
      await contacts.save('AA:BB', source);
      expect((await contacts.load('AA:BB'))!.contacts.single.name, 'Alice');
      expect(await file.readAsString(), oldCache);
      expect(await File('${directory.path}/contacts/aabb.json').readAsString(),
          contains('Alice'));
    });

    test('failed replacement removes its temporary file', () async {
      await Directory(file.path).create();
      await expectLater(
          writePhoneCache(file, '{}'), throwsA(isA<FileSystemException>()));
      expect(await File('${file.path}.tmp').exists(), isFalse);
    });

    test('message startup removes interrupted writes for unselected phones',
        () async {
      final encrypted = File('${directory.path}/aabb.json');
      const source = 'AGL-PHONE-CACHE:1:old-encrypted-data';
      await encrypted.writeAsString(source);
      final interrupted = File('${directory.path}/ccdd.json.tmp');
      await interrupted.writeAsString('interrupted message body');
      final store = MessageStore(directory);
      expect(await store.load('AA:BB'), isEmpty);
      expect(await encrypted.readAsString(), source);
      expect(await interrupted.exists(), isFalse);
      await store.remove('AA:BB');
      expect(await encrypted.exists(), isFalse);
    });

    test('rejects symlinks before reading, writing, or chmodding cache files',
        () async {
      final target = File('${directory.path}/outside.txt');
      await target.writeAsString('sensitive');
      final link = Link(file.path);
      await link.create(target.path);
      await expectLater(
        readPhoneCache(file, 1024),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        writePhoneCache(file, '{"overwritten":true}'),
        throwsA(isA<FileSystemException>()),
      );
      expect(await target.readAsString(), 'sensitive');
    });
  });
}
