import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const alex = PhoneContact(
    id: '1',
    name: 'Alex Morgan',
    numbers: ['+60123456780'],
  );
  const sam = PhoneContact(
    id: '2',
    name: 'Sam Taylor',
    numbers: ['0198765432'],
  );
  const dupA = PhoneContact(
    id: '3',
    name: 'John',
    numbers: ['+60111111111'],
  );
  const dupB = PhoneContact(
    id: '4',
    name: 'John',
    numbers: ['+60222222222'],
  );
  const contacts = [alex, sam, dupA, dupB];

  test('phoneNumbersMatch handles +, country code, and trunk 0 prefixes', () {
    expect(phoneNumbersMatch('+60123456780', '60123456780'), isTrue);
    expect(phoneNumbersMatch('+60123456780', '0123456780'), isTrue);
    expect(phoneNumbersMatch('0198765432', '+60198765432'), isTrue);
    expect(phoneNumbersMatch('999', '0123456999'), isFalse);
    expect(phoneNumbersMatch('999', '999'), isTrue);
  });

  test('matchPhoneContact falls back to suffix match and unique name', () {
    expect(
      matchPhoneContact(contacts, number: '0123456780')?.id,
      equals('1'),
    );
    expect(
      matchPhoneContact(contacts, number: '+60198765432')?.id,
      equals('2'),
    );
    // Synthetic VoIP number with unique contact name still resolves.
    expect(
      matchPhoneContact(contacts, number: '10000000', name: 'alex morgan')?.id,
      equals('1'),
    );
    // Ambiguous duplicate name does not guess.
    expect(
      matchPhoneContact(contacts, number: '10000000', name: 'John'),
      isNull,
    );
  });
}
