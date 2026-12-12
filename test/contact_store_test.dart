import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';

void main() {
  for (final otherPhone in [false, true]) {
    test(
        'Forget removes interrupted data and preserves other phone=$otherPhone',
        () async {
      final directory = await Directory.systemTemp.createTemp('agl-contacts-');
      addTearDown(() => directory.delete(recursive: true));
      final store = ContactStore(Directory('${directory.path}/contacts'));
      const source =
          'BEGIN:VCARD\nVERSION:3.0\nFN:Private Name\nTEL:1234\nEND:VCARD';
      await store.save('AA:BB', source);
      if (otherPhone) {
        await store.save('CC:DD', source.replaceAll('Private Name', 'Phone B'));
      }
      final contactFile = File('${store.directory.path}/aabb.json');
      final temporary = File('${contactFile.path}.tmp');
      await temporary.writeAsString(await contactFile.readAsString());
      await store.remove('AA:BB');
      expect(await store.load('AA:BB'), isNull);
      expect(await temporary.exists(), isFalse);
      if (otherPhone) {
        expect((await store.load('CC:DD'))!.contacts.single.name, 'Phone B');
      }
      // Also clean up an orphan when the phone has no entry in the main cache.
      await temporary.writeAsString(source);
      await store.remove('AA:BB');
      expect(await temporary.exists(), isFalse);
    });
  }
  group('Per-phone contact storage', () {
    late Directory root;
    late ContactStore store;
    const alice = 'BEGIN:VCARD\nVERSION:3.0\nFN:Alice\nTEL:1234\nEND:VCARD';
    setUp(() async {
      root = await Directory.systemTemp.createTemp('agl-per-phone-contacts-');
      store = ContactStore(Directory('${root.path}/contacts'));
    });
    tearDown(() => root.delete(recursive: true));

    for (final (format, oldSource) in [
      (
        'JSON',
        jsonEncode({
          'version': 2,
          'phones': {
            'aabb': {'address': 'AA:BB', 'vcard': alice}
          }
        })
      ),
      ('encrypted', 'AGL-PHONE-CACHE:1:old-encrypted-data'),
      ('malformed', 'malformed old cache'),
    ]) {
      test(
          'ignores the old combined cache throughout load, save and forget ($format)',
          () async {
        final oldFile = File('${root.path}/contacts.json');
        final oldTemporary = File('${oldFile.path}.tmp');
        await oldFile.writeAsString(oldSource);
        await oldTemporary.writeAsString(oldSource);
        expect(await store.load('AA:BB'), isNull);
        await store.save('AA:BB', alice);
        expect((await store.load('AA:BB'))!.contacts.single.name, 'Alice');
        await store.remove('AA:BB');
        expect(await store.load('AA:BB'), isNull);
        expect(await oldFile.readAsString(), oldSource);
        expect(await oldTemporary.readAsString(), oldSource);
      });
    }

    test('reopens separate phone files and preserves all snapshot metadata',
        () async {
      await Future.wait([
        store.save('AA:BB', alice,
            revision: 'revision-A', listing: 'listing-A'),
        store.save('CC:DD', alice.replaceAll('Alice', 'Bob')),
      ]);
      final reopened = ContactStore(store.directory);
      final cached = await reopened.load('aa:bb');
      expect(cached!.source, alice);
      expect(cached.revision, 'revision-A');
      expect(cached.listing, 'listing-A');
      final bobFile = File('${store.directory.path}/ccdd.json');
      final bobContents = await bobFile.readAsString();
      final timestamp = DateTime(2000, 1, 1);
      await bobFile.setLastModified(timestamp);
      await reopened.save('AA:BB', alice.replaceAll('Alice', 'Updated Alice'));
      expect(await bobFile.readAsString(), bobContents);
      expect(await bobFile.lastModified(), timestamp);
      expect((await reopened.load('CC:DD'))!.contacts.single.name, 'Bob');
    });

    test('rejects a per-phone file containing another device identity',
        () async {
      await store.save('AA:BB', alice);
      final file = File('${store.directory.path}/aabb.json');
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      data['address'] = 'CC:DD';
      await file.writeAsString(jsonEncode(data));
      await expectLater(store.load('AA:BB'), throwsFormatException);
    });

    test(
        'a corrupt phone cache does not affect another phone or block forgetting it',
        () async {
      await store.save('AA:BB', alice);
      await store.save('CC:DD', alice.replaceAll('Alice', 'Bob'));
      await File('${store.directory.path}/aabb.json')
          .writeAsString('broken JSON');
      await expectLater(store.load('AA:BB'), throwsFormatException);
      expect((await store.load('CC:DD'))!.contacts.single.name, 'Bob');
      await store.remove('AA:BB');
      expect(await store.load('AA:BB'), isNull);
    });
  });
}
