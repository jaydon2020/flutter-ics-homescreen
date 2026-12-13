import 'dart:convert';

class BMessageCodec {
  static String parse(String payload) {
    final bodyStart = RegExp(r'BEGIN:BBODY\r?\n').firstMatch(payload);
    if (bodyStart == null) throw const FormatException('Missing message body');
    final section = payload.substring(bodyStart.end);
    final marker =
        RegExp(r'^BEGIN:MSG\r?\n', multiLine: true).firstMatch(section);
    if (marker == null) {
      // Some phones omit MSG markers and use plain BBODY content.
      final end = section.indexOf('END:BBODY');
      if (end < 0) throw const FormatException('Incomplete message body');
      return section
          .substring(0, end)
          .replaceAll('\r\n', '\n')
          .split('\n')
          .where((line) =>
              line.isNotEmpty &&
              !RegExp(r'^(CHARSET|LENGTH|ENCODING|PARTID|LANGUAGE):',
                      caseSensitive: false)
                  .hasMatch(line))
          .join('\n');
    }
    final headers = section.substring(0, marker.start);
    final declared =
        RegExp(r'^LENGTH:([^\r\n]+)', multiLine: true).firstMatch(headers);
    String block;
    if (declared != null) {
      final length = int.tryParse(declared.group(1)!);
      final bytes = utf8.encode(section.substring(marker.start));
      if (length == null || length <= 0 || length > bytes.length) {
        throw const FormatException('Invalid message body length');
      }
      block = utf8.decode(bytes.sublist(0, length));
      if (!RegExp(r'END:MSG\r?\n$').hasMatch(block)) {
        throw const FormatException(
            'Message body length does not match its boundary');
      }
    } else {
      final end = section.lastIndexOf('END:MSG');
      if (end < marker.end) {
        throw const FormatException('Incomplete message body');
      }
      block = section.substring(marker.start, end + 'END:MSG'.length);
    }
    final text = block.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final end = text.lastIndexOf('END:MSG');
    var body = text.substring('BEGIN:MSG\n'.length, end);
    if (body.endsWith('\n')) body = body.substring(0, body.length - 1);
    return body;
  }

  static const int maxRecipientAddressLength = 64;

  static String sanitizeRecipientAddress(String recipientAddress) {
    final safe =
        recipientAddress.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
    if (safe.isEmpty || safe.length > maxRecipientAddressLength) {
      throw const FormatException('Invalid recipient address');
    }
    return safe;
  }

  static String build(
      {required String recipientAddress,
      required String body,
      String type = 'SMS_GSM'}) {
    final safeAddress = sanitizeRecipientAddress(recipientAddress);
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
