import 'helpers/phone_cache.dart';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/contact_store.dart';

void main() {
  for (final otherPhone in [false, true]) {
    test(
        'Forget removes interrupted data and preserves other phone=$otherPhone',
        () async {
      final directory = await Directory.systemTemp.createTemp('agl-contacts-');
      addTearDown(() => directory.delete(recursive: true));
      final store = ContactStore(File('${directory.path}/contacts.json'),
          cache: testPhoneCache);
      const source =
          'BEGIN:VCARD\nVERSION:3.0\nFN:Private Name\nTEL:1234\nEND:VCARD';
      await store.save('AA:BB', source);
      if (otherPhone) {
        await store.save('CC:DD', source.replaceAll('Private Name', 'Phone B'));
      }
      final temporary = File('${store.file.path}.tmp');
      await temporary.writeAsString(await store.file.readAsString());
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
}
