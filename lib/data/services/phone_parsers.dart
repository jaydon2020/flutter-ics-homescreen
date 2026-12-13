import 'dart:convert';
import 'dart:typed_data';

import '../models/phone_models.dart';
import 'phone_data_limits.dart';

List<PhoneContact> parseVCardContacts(String source) => _vCardBlocks(source)
    .map(_contactFromVCard)
    .whereType<PhoneContact>()
    .toList();

List<RecentCall> parseVCardRecents(String source) => _vCardBlocks(source)
    .take(maxRecentCalls)
    .map(_recentFromVCard)
    .whereType<RecentCall>()
    .toList();

Iterable<String> _vCardBlocks(String source) {
  final unfolded = _unfoldVCard(source);
  return RegExp(
    r'BEGIN:VCARD[\s\S]*?END:VCARD',
    caseSensitive: false,
  ).allMatches(unfolded).map((match) => match.group(0)!);
}

String _unfoldVCard(String source) {
  final unfolded = <String>[];
  StringBuffer? current;
  var currentQuotedPrintable = false;
  var currentEndsWithEquals = false;
  for (final line in source.split(RegExp(r'\r?\n'))) {
    if (current == null) {
      current = StringBuffer(line);
      currentQuotedPrintable = _isQuotedPrintableLine(line);
      currentEndsWithEquals = line.endsWith('=');
    } else if (line.startsWith(' ') || line.startsWith('\t')) {
      final chunk = line.substring(1);
      current.write(chunk);
      if (chunk.isNotEmpty) {
        currentEndsWithEquals = chunk.endsWith('=');
      }
    } else if (currentQuotedPrintable && currentEndsWithEquals) {
      final existing = current.toString();
      current = StringBuffer(existing.substring(0, existing.length - 1))
        ..write(line);
      currentEndsWithEquals = line.endsWith('=');
    } else {
      unfolded.add(current.toString());
      current = StringBuffer(line);
      currentQuotedPrintable = _isQuotedPrintableLine(line);
      currentEndsWithEquals = line.endsWith('=');
    }
  }
  if (current != null) unfolded.add(current.toString());
  return unfolded.join('\n');
}

bool _isQuotedPrintableLine(String line) {
  final separator = line.indexOf(':');
  return separator >= 0 &&
      line
          .substring(0, separator)
          .toUpperCase()
          .contains('ENCODING=QUOTED-PRINTABLE');
}

PhoneContact? _contactFromVCard(String card) {
  final values = _vCardValues(card);
  final numbers = values
      .where((entry) => entry.key == 'TEL')
      .map((entry) => entry.value)
      .where((value) => normalizePhoneNumber(value).isNotEmpty)
      .toSet()
      .toList();
  if (numbers.isEmpty) return null;
  final name = _firstNonEmpty(values, 'FN') ??
      _formatStructuredName(_firstNonEmpty(values, 'N'));
  final id = _firstNonEmpty(values, 'UID') ?? '${name ?? ''}:${numbers.first}';
  return PhoneContact(
    id: id,
    name: (name == null || name.trim().isEmpty) ? numbers.first : name.trim(),
    numbers: numbers,
    photo: _photo(values),
  );
}

RecentCall? _recentFromVCard(String card) {
  final values = _vCardValues(card);
  final number = _firstNonEmpty(values, 'TEL');
  final callLine = card
      .split(RegExp(r'\r?\n'))
      .where((line) {
        final colon = line.indexOf(':');
        if (colon <= 0) return false;
        final key = line
            .substring(0, colon)
            .split(';')
            .first
            .split('.')
            .last
            .toUpperCase();
        return key == 'X-IRMC-CALL-DATETIME';
      })
      .firstOrNull;
  if (number == null || callLine == null) return null;
  final colon = callLine.indexOf(':');
  if (colon < 0) return null;
  final upper = callLine.toUpperCase();
  final value = callLine.substring(colon + 1).trim();
  final type = upper.contains('MISSED')
      ? RecentCallType.missed
      : upper.contains('DIALED') || upper.contains('OUTGOING')
          ? RecentCallType.outgoing
          : upper.contains('RECEIVED') || upper.contains('INCOMING')
              ? RecentCallType.incoming
              : RecentCallType.unknown;
  final timestamp =
      _parseBluetoothDate(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  final name = _firstNonEmpty(values, 'FN') ??
      _formatStructuredName(_firstNonEmpty(values, 'N')) ??
      number;
  return RecentCall(
    id: '${normalizePhoneNumber(number)}:${timestamp.millisecondsSinceEpoch}:${type.name}',
    name: name,
    number: number,
    timestamp: timestamp,
    type: type,
  );
}

List<_VCardValue> _vCardValues(String card) {
  final result = <_VCardValue>[];
  for (final line in card.split(RegExp(r'\r?\n'))) {
    final colon = line.indexOf(':');
    if (colon <= 0) continue;
    final header = line.substring(0, colon).split(';');
    final key = header.first.split('.').last.toUpperCase();
    final parameters = <String, String>{};
    for (final part in header.skip(1)) {
      final equals = part.indexOf('=');
      if (equals < 0) continue;
      parameters[part.substring(0, equals).toUpperCase()] =
          part.substring(equals + 1).replaceAll('"', '');
    }
    var value = line.substring(colon + 1);
    if (parameters['ENCODING']?.toUpperCase() == 'QUOTED-PRINTABLE') {
      value = _decodeQuotedPrintable(value, parameters['CHARSET']);
    }
    result.add(_VCardValue(key, _unescapeVCard(value)));
  }
  return result;
}

String? _firstNonEmpty(List<_VCardValue> values, String key) => values
    .where((entry) => entry.key == key)
    .map((entry) => entry.value.trim())
    .where((value) => value.isNotEmpty)
    .firstOrNull;

String? _formatStructuredName(String? value) {
  if (value == null) return null;
  final parts = value.split(';');
  final ordered = [
    if (parts.length > 1) parts[1],
    if (parts.isNotEmpty) parts[0],
  ].where((part) => part.trim().isNotEmpty);
  final name = ordered.join(' ').trim();
  return name.isEmpty ? null : name;
}

Uint8List? _photo(List<_VCardValue> values) {
  final raw = _firstNonEmpty(values, 'PHOTO');
  if (raw == null || raw.startsWith('http')) {
    return null;
  }
  final encoded = raw
      .replaceFirst(RegExp(r'^data:[^;]*;base64,', caseSensitive: false), '')
      .replaceAll(RegExp(r'\s+'), '');
  if (encoded.isEmpty) return null;
  if (encoded.length > (maxContactPhotoBytes * 4 ~/ 3) + 4) return null;
  try {
    return base64Decode(encoded);
  } on FormatException {
    return null;
  }
}

String _unescapeVCard(String value) => value
    .replaceAll(r'\n', '\n')
    .replaceAll(r'\N', '\n')
    .replaceAll(r'\,', ',')
    .replaceAll(r'\;', ';')
    .replaceAll(r'\\', '\\');

String _decodeQuotedPrintable(String value, String? charset) {
  final bytes = BytesBuilder(copy: false);
  for (var index = 0; index < value.length; index++) {
    if (value.codeUnitAt(index) == 0x3d && index + 2 < value.length) {
      final decoded = int.tryParse(
        value.substring(index + 1, index + 3),
        radix: 16,
      );
      if (decoded != null) {
        bytes.addByte(decoded);
        index += 2;
        continue;
      }
    }
    final codeUnit = value.codeUnitAt(index);
    if (codeUnit <= 0x7f) {
      bytes.addByte(codeUnit);
    } else if (codeUnit >= 0xd800 &&
        codeUnit <= 0xdbff &&
        index + 1 < value.length) {
      bytes.add(utf8.encode(value.substring(index, index + 2)));
      index++;
    } else {
      bytes.add(utf8.encode(value[index]));
    }
  }
  final decoded = bytes.takeBytes();
  final normalizedCharset =
      charset?.replaceAll(RegExp(r'[-_]'), '').toUpperCase();
  if (normalizedCharset == 'ISO88591' || normalizedCharset == 'LATIN1') {
    return latin1.decode(decoded);
  }
  if (normalizedCharset == 'USASCII' || normalizedCharset == 'ASCII') {
    return ascii.decode(decoded, allowInvalid: true);
  }
  return utf8.decode(decoded, allowMalformed: true);
}

DateTime? _parseBluetoothDate(String value) {
  final match = RegExp(
    r'^(\d{4})(\d{2})(\d{2})T?(\d{2})(\d{2})(\d{2})(Z|[+-]\d{2}:?\d{2})?',
    caseSensitive: false,
  ).firstMatch(value);
  if (match == null) return DateTime.tryParse(value);
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final hour = int.parse(match.group(4)!);
  final minute = int.parse(match.group(5)!);
  final second = int.parse(match.group(6)!);
  final zone = match.group(7);
  if (zone == null) return DateTime(year, month, day, hour, minute, second);
  var instant = DateTime.utc(year, month, day, hour, minute, second);
  if (zone.toUpperCase() != 'Z') {
    final digits = zone.substring(1).replaceAll(':', '');
    final offset = Duration(
      hours: int.parse(digits.substring(0, 2)),
      minutes: int.parse(digits.substring(2, 4)),
    );
    instant =
        zone.startsWith('+') ? instant.subtract(offset) : instant.add(offset);
  }
  return instant.toLocal();
}

class _VCardValue {
  const _VCardValue(this.key, this.value);

  final String key;
  final String value;
}
