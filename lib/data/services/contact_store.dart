import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/data/services/phone_parsers.dart';
import 'phone_data_limits.dart';
import 'phone_cache.dart';

Future<dynamic> _decodeJson(String source) =>
    Isolate.run(() => jsonDecode(source));

void validatePhonebook(String source) {
  if (source.trim().isEmpty) return;
  final cards = RegExp(r'BEGIN:VCARD[\s\S]*?END:VCARD', caseSensitive: false);
  if (source.replaceAll(cards, '').trim().isNotEmpty) {
    throw const FormatException('Received an incomplete phonebook');
  }
}

List<PhoneContact> parseAndSortContacts(String source) =>
    parseVCardContacts(source)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

class CachedPhonebook {
  CachedPhonebook({
    required this.address,
    required this.source,
    this.revision,
    this.listing,
  });

  final String address;
  final String source;
  final String? revision;
  final String? listing;

  List<PhoneContact> get contacts => parseAndSortContacts(source);
}

class ContactStore {
  ContactStore(this.directory, {void Function(String)? onError}) {
    _writes = _removeInterruptedWrites().catchError((Object _) {
      onError?.call('Could not remove interrupted contact cache writes.');
    });
  }

  final Directory directory;
  Future<void> _writes = Future.value();

  static ContactStore? forCurrentUser() {
    final root = phoneDataDirectory();
    return root == null
        ? null
        : ContactStore(Directory('${root.path}/contacts'));
  }

  static String _key(String address) {
    final key = address.toLowerCase().replaceAll(RegExp(r'[^0-9a-f]'), '');
    if (key.isEmpty) throw ArgumentError('Missing Bluetooth address');
    return key;
  }

  File _file(String address) => File('${directory.path}/${_key(address)}.json');

  Future<void> _removeInterruptedWrites() async {
    if (!await directory.exists()) return;
    await for (final entry in directory.list(followLinks: false)) {
      if (entry is File &&
          entry.path.endsWith('.json.tmp') &&
          await entry.exists()) {
        await entry.delete();
      }
    }
  }

  CachedPhonebook _decode(Object? value) {
    if (value is! Map ||
        value['address'] is! String ||
        value['vcard'] is! String ||
        (value['revision'] != null && value['revision'] is! String) ||
        (value['listing'] != null && value['listing'] is! String)) {
      throw const FormatException('Invalid contact cache entry');
    }
    final address = value['address'] as String;
    _key(address);
    final source = value['vcard'] as String;
    if (utf8.encode(source).length > maxPhonebookBytes) {
      throw const FormatException(
          'Cached phonebook exceeds the supported size limit');
    }
    validatePhonebook(source);
    return CachedPhonebook(
        address: address,
        source: source,
        revision: value['revision'] as String?,
        listing: value['listing'] as String?);
  }

  Map<String, Object?> _encode(CachedPhonebook phonebook) => {
        'version': 1,
        'address': phonebook.address,
        'vcard': phonebook.source,
        'revision': phonebook.revision,
        'listing': phonebook.listing,
      };

  Future<CachedPhonebook?> _readPhone(String address) async {
    final source = await readPhoneCache(_file(address), maxContactCacheBytes);
    if (source == null) return null;
    final data = await _decodeJson(source);
    if (data is! Map || data['version'] != 1) {
      throw const FormatException('Unsupported contact cache format');
    }
    final phonebook = _decode(data);
    if (_key(phonebook.address) != _key(address)) {
      throw const FormatException('Contact cache does not match the phone');
    }
    return phonebook;
  }

  Future<void> _writePhone(CachedPhonebook phonebook) async {
    final source = jsonEncode(_encode(phonebook));
    if (utf8.encode(source).length > maxContactCacheBytes) {
      throw const FormatException(
          'Contact cache exceeds the supported size limit');
    }
    await writePhoneCache(_file(phonebook.address), source);
  }

  Future<T> _queue<T>(Future<T> Function() operation) {
    final task = _writes.then((_) => operation());
    _writes = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  Future<CachedPhonebook?> load(String address) =>
      _queue(() => _readPhone(address));

  Future<void> save(String address, String source,
          {String? revision, String? listing}) =>
      _queue(() => _writePhone(_decode({
            'address': address,
            'vcard': source,
            'revision': revision,
            'listing': listing
          })));

  Future<void> remove(String address) => _queue(() async {
        final file = _file(address);
        await removeInterruptedPhoneCache(file);
        if (await file.exists()) await file.delete();
      });
}
