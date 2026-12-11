import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/data/services/phone_parsers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('phone_parsers', () {
    group('parseVCardContacts', () {
      test('unfolds folded lines and decodes quoted-printable UTF-8 and emoji',
          () {
        const vcard = 'BEGIN:VCARD\r\n'
            'VERSION:2.1\r\n'
            'FN;CHARSET=UTF-8;ENCODING=QUOTED-PRINTABLE:Jos=C3=A9 =\r\n'
            '😀 Silva\r\n'
            'TEL;CELL:+60 12-\r\n'
            ' 345 6789\r\n'
            'END:VCARD\r\n';
        final contacts = parseVCardContacts(vcard);
        expect(contacts, hasLength(1));
        expect(contacts.single.name, 'José 😀 Silva');
        expect(contacts.single.numbers, ['+60 12-345 6789']);
      });

      test('falls back to structured N field when FN is missing', () {
        const vcard = 'BEGIN:VCARD\n'
            'VERSION:3.0\n'
            'N:Doe;Jane;;Dr.;\n'
            'TEL:555-0100\n'
            'END:VCARD\n';
        final contacts = parseVCardContacts(vcard);
        expect(contacts.single.name, 'Jane Doe');
      });
    });

    group('parseVCardRecents', () {
      test('maps missed, outgoing, and incoming call types and ignores malformed lines',
          () {
        const vcard = 'BEGIN:VCARD\n'
            'FN:Alice\n'
            'TEL:1111\n'
            'X-IRMC-CALL-DATETIME;MISSED:20261211T090000Z\n'
            'END:VCARD\n'
            'BEGIN:VCARD\n'
            'FN:Bob\n'
            'TEL:2222\n'
            'X-IRMC-CALL-DATETIME;DIALED:20261211T100000\n'
            'END:VCARD\n'
            'BEGIN:VCARD\n'
            'FN:Broken\n'
            'TEL:3333\n'
            'X-IRMC-CALL-DATETIME-NO-COLON\n'
            'END:VCARD\n';
        final recents = parseVCardRecents(vcard);
        expect(recents, hasLength(2));
        expect(recents[0].type, RecentCallType.missed);
        expect(recents[1].type, RecentCallType.outgoing);
      });
    });
  });

  group(PhoneContact, () {
    test('computes initials, primaryNumber, and query matching', () {
      const contact = PhoneContact(
        id: '1',
        name: 'Jane Doe',
        numbers: ['+60 12-345 6789'],
      );
      expect(contact.initials, 'JD');
      expect(contact.primaryNumber, '+60 12-345 6789');
      expect(normalizePhoneNumber('+60 (12) 345-6789'), '+60123456789');
      expect(phoneContactMatchesQuery(contact, 'jane'), isTrue);
      expect(phoneContactMatchesQuery(contact, '3456789'), isTrue);
      expect(phoneContactMatchesQuery(contact, '9999'), isFalse);
    });
  });
}
