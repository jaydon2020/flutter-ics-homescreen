import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'phone_data_limits.dart';
import 'encrypted_phone_cache.dart';

/// Private, atomic snapshots, isolated by Bluetooth address.
class MessageStore {
  MessageStore(this.directory, {this.cache = const EncryptedPhoneCache()}) {
    _writes = _migrateLegacy().catchError((Object _) {
      debugPrint('Could not inspect legacy message caches.');
    });
  }

  Future<void> _migrateLegacy() async {
    if (!await directory.exists()) return;
    await for (final entry in directory.list(followLinks: false)) {
      if (entry is! File) continue;
      if (entry.path.endsWith('.json.tmp')) {
        if (await entry.exists()) await entry.delete();
      } else if (entry.path.endsWith('.json')) {
        try {
          await cache.migrate(entry, maxMessageCacheBytes,
              'messages/${entry.uri.pathSegments.last}');
        } catch (_) {
          debugPrint(
              'Legacy message cache could not be migrated to secure storage.');
        }
      }
    }
  }

  final EncryptedPhoneCache cache;
  final Directory directory;
  Future<void> _writes = Future.value();

  static MessageStore? forCurrentUser() {
    final home = Platform.environment['HOME'];
    final dataHome = Platform.environment['XDG_DATA_HOME'];
    final root = dataHome != null && dataHome.isNotEmpty
        ? dataHome
        : home != null && home.isNotEmpty
            ? '$home/.local/share'
            : null;
    return root == null
        ? null
        : MessageStore(Directory('$root/flutter-ics-homescreen/messages'));
  }

  File _file(String address) {
    final key = address.toLowerCase().replaceAll(RegExp(r'[^0-9a-f]'), '');
    if (key.isEmpty) throw ArgumentError('Missing Bluetooth address');
    return File('${directory.path}/$key.json');
  }

  Future<List<MessageItem>> load(String address) async {
    await _writes;
    final file = _file(address);
    await cache.cleanInterrupted(file);
    if (!await file.exists()) return [];
    final source = await cache.read(
        file, maxMessageCacheBytes, 'messages/${file.uri.pathSegments.last}');
    final value = await compute(jsonDecode, source) as Map<String, dynamic>;
    if (value['version'] != 1 || value['address'] != address.toUpperCase()) {
      throw const FormatException('Message cache does not match the phone');
    }
    final stored = (value['messages'] as List)
        .take(maxMessagesPerFolder * 2)
        .map((item) =>
            MessageItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final now = DateTime.now();
    var bodyBytes = 0;
    var trimmed = stored.length != (value['messages'] as List).length;
    final recent = <MessageItem>[];
    for (final item in stored
        .where((item) => !item.isLocal && messageInHistory(item, now))) {
      final size = item.body == null ? 0 : utf8.encode(item.body!).length;
      if (size > maxMessageBytes || bodyBytes + size > maxMessageBodyBytes) {
        recent.add(MessageItem(props: item.props));
        trimmed = true;
      } else {
        recent.add(item);
        bodyBytes += size;
      }
    }
    if (trimmed || recent.length != stored.length) await save(address, recent);
    return recent;
  }

  Future<void> _queue(Future<void> Function() operation) {
    final task = _writes.then((_) => operation());
    _writes = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  Future<void> save(String address, List<MessageItem> messages) {
    final now = DateTime.now();
    final source = jsonEncode({
      'version': 1,
      'address': address.toUpperCase(),
      'messages': messages
          .where((item) => !item.isLocal && messageInHistory(item, now))
          .map((item) => item.toJson())
          .toList()
    });
    if (utf8.encode(source).length > maxMessageCacheBytes) {
      return Future.error(const FormatException(
          'Message cache exceeds the supported size limit'));
    }
    return _queue(() async {
      final file = _file(address);
      await cache.write(file, source, 'messages/${file.uri.pathSegments.last}');
    });
  }

  Future<void> remove(String address) => _queue(() async {
        final file = _file(address);
        if (await file.exists()) await file.delete();
        final temporary = File('${file.path}.tmp');
        if (await temporary.exists()) await temporary.delete();
      });
}
