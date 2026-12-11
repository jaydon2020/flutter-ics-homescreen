import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';
import 'package:flutter_ics_homescreen/data/services/phone_parsers.dart';

void main() {
  test('bounded reads reject oversized files before parsing', () async {
    final directory = await Directory.systemTemp.createTemp('agl-limits-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/data');
    await file.writeAsString('123456789');
    await expectLater(
        readBoundedText(file, 8), throwsA(isA<FileSystemException>()));
    expect(await readBoundedText(file, 9), '123456789');
  });
  test('phonebook contact count and photo allocations are bounded', () {
    final card =
        'BEGIN:VCARD\nFN:Alice\nTEL:1234\nPHOTO;ENCODING=b:${'A' * (maxContactPhotoBytes * 2)}\nEND:VCARD\n';
    expect(parseVCardContacts(card).single.photo, isNull);
    const simple = 'BEGIN:VCARD\nFN:Alice\nTEL:1234\nEND:VCARD\n';
    expect(
        parseVCardContacts(simple * (maxContacts + 1)), hasLength(maxContacts));
    const history =
        'BEGIN:VCARD\nFN:Alice\nTEL:1234\nX-IRMC-CALL-DATETIME;RECEIVED:20261211T010000Z\nEND:VCARD\n';
    expect(parseVCardRecents(history * (maxRecentCalls + 1)),
        hasLength(maxRecentCalls));
  });
}
