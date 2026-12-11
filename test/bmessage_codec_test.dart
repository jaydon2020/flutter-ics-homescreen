import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/services/bmessage_codec.dart';

void main() {
  test('literal envelope and MSG markers remain message text', () {
    const body =
        'Hello\nBEGIN:VCARD\nEND:VCARD\nEND:BBODY\nEND:MSG\nBEGIN:MSG\n世界\n';
    final payload = BMessageCodec.build(recipientAddress: '1234', body: body);
    expect(BMessageCodec.parse(payload).body, body);
  });
  test('truncated and inconsistent lengths are rejected', () {
    final payload = BMessageCodec.build(recipientAddress: '1234', body: '世界');
    expect(
        () => BMessageCodec.parse(
            payload.replaceFirst(RegExp(r'LENGTH:\d+'), 'LENGTH:1')),
        throwsFormatException);
    expect(
        () => BMessageCodec.parse(
            payload.substring(0, payload.indexOf('END:MSG'))),
        throwsFormatException);
  });
  test('parses CRLF, UTF-8, multiline body and sender vCard', () {
    const payload = 'BEGIN:BMSG\r\nVERSION:1.0\r\nTYPE:SMS_GSM\r\n'
        'BEGIN:VCARD\r\nVERSION:2.1\r\nFN:José\r\nTEL:+60123456789\r\nEND:VCARD\r\n'
        'BEGIN:BENV\r\nBEGIN:VCARD\r\nTEL:+60987654321\r\nEND:VCARD\r\n'
        'BEGIN:BBODY\r\nCHARSET:UTF-8\r\nBEGIN:MSG\r\nHello\r\n世界\r\nEND:MSG\r\n'
        'END:BBODY\r\nEND:BENV\r\nEND:BMSG\r\n';
    final message = BMessageCodec.parse(payload);
    expect(message.senderName, 'José');
    expect(message.senderAddress, '+60123456789');
    expect(message.recipientAddress, '+60987654321');
    expect(message.body, 'Hello\n世界');
  });

  test('builder uses exact UTF-8 byte count for body block', () {
    final payload =
        BMessageCodec.build(recipientAddress: '+60123456789', body: 'Café\n世界');
    final start = payload.indexOf('BEGIN:MSG\r\n');
    final end = payload.indexOf('END:MSG\r\n', start) + 'END:MSG\r\n'.length;
    final bytes = utf8.encode(payload.substring(start, end)).length;
    expect(payload, contains('LENGTH:$bytes\r\n'));
    expect(payload, contains('FOLDER:TELECOM/MSG/OUTBOX\r\n'));
    expect(payload, contains('TEL:+60123456789\r\n'));
    expect(BMessageCodec.parse(payload).body, 'Café\n世界');
  });

  test('accepts simplified BBODY without MSG markers', () {
    const payload =
        'BEGIN:BMSG\nBEGIN:BBODY\nCHARSET:UTF-8\nLENGTH:12\nHi there\nAgain\nEND:BBODY\nEND:BMSG';
    expect(BMessageCodec.parse(payload).body, 'Hi there\nAgain');
  });

  test('strips control characters and rejects empty or overlong recipients',
      () {
    final sanitized = BMessageCodec.build(
      recipientAddress: ' +601234\r\n\x00 ',
      body: 'Hi',
    );
    expect(sanitized, contains('TEL:+601234\r\n'));
    expect(
      () => BMessageCodec.build(recipientAddress: '\r\n\x00 ', body: 'Hi'),
      throwsFormatException,
    );
    expect(
      () => BMessageCodec.build(recipientAddress: '1' * 65, body: 'Hi'),
      throwsFormatException,
    );
  });
}
