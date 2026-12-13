import 'package:flutter/foundation.dart';

enum PhoneConnectionStatus { disconnected, connecting, ready, error }

enum RecentCallType { incoming, outgoing, missed, unknown }

@immutable
class PhoneContact {
  const PhoneContact({
    required this.id,
    required this.name,
    required this.numbers,
    this.photo,
  });

  final String id;
  final String name;
  final List<String> numbers;
  final Uint8List? photo;

  String get primaryNumber => numbers.isEmpty ? '' : numbers.first;
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}

@immutable
class RecentCall {
  const RecentCall({
    required this.id,
    required this.name,
    required this.number,
    required this.timestamp,
    required this.type,
  });

  final String id;
  final String name;
  final String number;
  final DateTime timestamp;
  final RecentCallType type;
}

@immutable
class PhoneDataState {
  const PhoneDataState({
    this.status = PhoneConnectionStatus.disconnected,
    this.deviceAddress,
    this.deviceName,
    this.contacts = const [],
    this.contactsAddress,
    this.recents = const [],
    this.busy = false,
    this.error,
    this.pbapAvailable = false,
  });

  final PhoneConnectionStatus status;
  final String? deviceAddress;
  final String? deviceName;
  final List<PhoneContact> contacts;
  final String? contactsAddress;
  final List<RecentCall> recents;
  final bool busy;
  final String? error;
  final bool pbapAvailable;

  PhoneDataState copyWith({
    PhoneConnectionStatus? status,
    String? deviceAddress,
    String? deviceName,
    List<PhoneContact>? contacts,
    String? contactsAddress,
    List<RecentCall>? recents,
    bool? busy,
    String? error,
    bool clearError = false,
    bool? pbapAvailable,
  }) =>
      PhoneDataState(
        status: status ?? this.status,
        deviceAddress: deviceAddress ?? this.deviceAddress,
        deviceName: deviceName ?? this.deviceName,
        contacts: contacts ?? this.contacts,
        contactsAddress: contactsAddress ?? this.contactsAddress,
        recents: recents ?? this.recents,
        busy: busy ?? this.busy,
        error: clearError ? null : error ?? this.error,
        pbapAvailable: pbapAvailable ?? this.pbapAvailable,
      );
}

String normalizeBluetoothAddress(String address) =>
    address.toLowerCase().replaceAll(RegExp(r'[^0-9a-f]'), '');

String normalizePhoneNumber(String value) {
  final trimmed = value.trim();
  final plus = trimmed.startsWith('+');
  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  return plus && digits.isNotEmpty ? '+$digits' : digits;
}

String _stripLeadingZeros(String digits) {
  var start = 0;
  while (start < digits.length && digits.codeUnitAt(start) == 0x30) {
    start++;
  }
  return digits.substring(start);
}

/// Returns whether two phone numbers refer to the same line, tolerating
/// missing `+`, country codes, or leading trunk `0`s for numbers >= 7 digits.
bool phoneNumbersMatch(String a, String b) {
  final na = normalizePhoneNumber(a).replaceFirst('+', '');
  final nb = normalizePhoneNumber(b).replaceFirst('+', '');
  if (na.isEmpty || nb.isEmpty) return false;
  if (na == nb) return true;
  final sa = _stripLeadingZeros(na);
  final sb = _stripLeadingZeros(nb);
  if (sa.isEmpty || sb.isEmpty) return false;
  if (sa == sb) return true;
  final shorter = sa.length <= sb.length ? sa : sb;
  final longer = sa.length <= sb.length ? sb : sa;
  return shorter.length >= 7 && longer.endsWith(shorter);
}

/// Finds a matching [PhoneContact] by exact normalized number, then flexible
/// suffix/prefix number matching, and finally unique case-insensitive name.
PhoneContact? matchPhoneContact(
  List<PhoneContact> contacts, {
  String number = '',
  String name = '',
}) {
  final normalized = normalizePhoneNumber(number);
  if (normalized.isNotEmpty) {
    for (final contact in contacts) {
      if (contact.numbers.any((c) => normalizePhoneNumber(c) == normalized)) {
        return contact;
      }
    }
    for (final contact in contacts) {
      if (contact.numbers.any((c) => phoneNumbersMatch(c, number))) {
        return contact;
      }
    }
  }
  final trimmedName = name.trim().toLowerCase();
  if (trimmedName.isNotEmpty) {
    final matches = contacts
        .where((contact) => contact.name.trim().toLowerCase() == trimmedName)
        .toList(growable: false);
    if (matches.length == 1) return matches.first;
  }
  return null;
}

bool phoneContactMatchesQuery(PhoneContact contact, String query) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return true;
  if (contact.name.toLowerCase().contains(text)) return true;
  final number = normalizePhoneNumber(query);
  return number.isNotEmpty &&
      contact.numbers.any(
        (candidate) => normalizePhoneNumber(candidate).contains(number),
      );
}
