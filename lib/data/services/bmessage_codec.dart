import 'dart:convert';

class BMessage {
  const BMessage(
      {required this.body,
      this.senderName = '',
      this.senderAddress = '',
      this.recipientName = '',
      this.recipientAddress = '',
      this.type = 'SMS_GSM'});
  final String body;
  final String senderName;
  final String senderAddress;
  final String recipientName;
  final String recipientAddress;
  final String type;
}

class BMessageCodec {
  static BMessage parse(String payload) {
    final text = payload.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final lines = text.split('\n');
    String senderName = '',
        senderAddress = '',
        recipientName = '',
        recipientAddress = '',
        type = 'SMS_GSM';
    var inEnvelope = false, inCard = false, inBody = false;
    final body = <String>[];
    final fallbackBody = <String>[];
    var inMessage = false;
    for (final line in lines) {
      if (line == 'BEGIN:BENV') {
        inEnvelope = true;
        continue;
      }
      if (line == 'BEGIN:VCARD') {
        inCard = true;
        continue;
      }
      if (line == 'END:VCARD') {
        inCard = false;
        continue;
      }
      if (line == 'BEGIN:BBODY') {
        inBody = true;
        continue;
      }
      if (line == 'END:BBODY') {
        inBody = false;
        continue;
      }
      if (line == 'BEGIN:MSG') {
        inMessage = true;
        continue;
      }
      if (line == 'END:MSG') {
        inMessage = false;
        continue;
      }
      if (inMessage) {
        body.add(line);
        continue;
      }
      if (inBody &&
          line.isNotEmpty &&
          !RegExp(r'^(CHARSET|LENGTH|ENCODING|PARTID|LANGUAGE):',
                  caseSensitive: false)
              .hasMatch(line)) {
        fallbackBody.add(line);
        continue;
      }
      if (inCard) {
        final separator = line.indexOf(':');
        if (separator < 0) continue;
        final key = line.substring(0, separator).split(';').first.toUpperCase();
        final value = line.substring(separator + 1);
        if (inEnvelope) {
          if (key == 'FN') recipientName = value;
          if (key == 'TEL') recipientAddress = value;
        } else {
          if (key == 'FN') senderName = value;
          if (key == 'TEL') senderAddress = value;
        }
      } else if (line.startsWith('TYPE:')) {
        type = line.substring(5);
      }
    }
    // Some phones omit BEGIN:MSG and put plain content after BBODY headers.
    if (body.isEmpty) body.addAll(fallbackBody);
    return BMessage(
        body: body.join('\n'),
        senderName: senderName,
        senderAddress: senderAddress,
        recipientName: recipientName,
        recipientAddress: recipientAddress,
        type: type);
  }

  static String build(
      {required String recipientAddress,
      required String body,
      String type = 'SMS_GSM'}) {
    final safeAddress = recipientAddress.replaceAll(RegExp(r'[\r\n]'), '');
    final safeType =
        RegExp(r'^SMS_(GSM|CDMA)$').hasMatch(type) ? type : 'SMS_GSM';
    final normalized = body
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\n', '\r\n');
    final message = 'BEGIN:MSG\r\n$normalized\r\nEND:MSG\r\n';
    return 'BEGIN:BMSG\r\nVERSION:1.0\r\nSTATUS:READ\r\nTYPE:$safeType\r\n'
        'FOLDER:TELECOM/MSG/OUTBOX\r\nBEGIN:BENV\r\nBEGIN:VCARD\r\nVERSION:2.1\r\n'
        'TEL:$safeAddress\r\nEND:VCARD\r\nBEGIN:BBODY\r\nCHARSET:UTF-8\r\n'
        'LENGTH:${utf8.encode(message).length}\r\n$message'
        'END:BBODY\r\nEND:BENV\r\nEND:BMSG\r\n';
  }
}
