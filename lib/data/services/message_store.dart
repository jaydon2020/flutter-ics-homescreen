import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'phone_data_limits.dart';
import 'encrypted_phone_cache.dart';

Future<dynamic> _decodeJson(String source) =>
    Isolate.run(() => jsonDecode(source));

/// Private, atomic snapshots, isolated by Bluetooth address.
class MessageStore {
  MessageStore(
    this.directory, {
    this.cache = const EncryptedPhoneCache(),
    void Function(String)? onError,
  }) : _onError = onError {
    _writes = _migrateLegacy().catchError((Object _) {
      _onError?.call('Could not inspect legacy message caches.');
    });
  }

  final void Function(String)? _onError;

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
          _onError?.call(
              'Legacy message cache could not be migrated to secure storage.');
        }
      }
    }
  }

  final EncryptedPhoneCache cache;
  final Directory directory;
  Future<void> _writes = Future.value();

  static MessageStore? forCurrentUser() {
    final directory = phoneDataDirectory();
    return directory == null
        ? null
        : MessageStore(Directory('${directory.path}/messages'));
  }

  File _file(String address) {
    final key = address.toLowerCase().replaceAll(RegExp(r'[^0-9a-f]'), '');
    if (key.isEmpty) throw ArgumentError('Missing Bluetooth address');
    return File('${directory.path}/$key.json');
  }

  Future<List<MessageItem>> load(String address) => _queue(() async {
        final file = _file(address);
<<<<<<< HEAD
        await cache.cleanInterrupted(file);
        if (!await file.exists()) return <MessageItem>[];
        final source = await cache.read(
            file, maxMessageCacheBytes, 'messages/${file.uri.pathSegments.last}');
        final decoded = await compute(jsonDecode, source);
=======
        final source = await readPhoneCache(file, maxMessageCacheBytes);
        if (source == null) return <MessageItem>[];
        final decoded = await _decodeJson(source);
>>>>>>> d6a319e (Decouple data services from Flutter SDK and Riverpod providers)
        if (decoded is! Map) {
          throw const FormatException('Message cache is corrupted');
        }
        final value = Map<String, dynamic>.from(decoded);
        if (value['version'] != 1 || value['address'] != address.toUpperCase()) {
          throw const FormatException('Message cache does not match the phone');
        }
        final rawMessages = value['messages'];
        if (rawMessages is! List) {
          throw const FormatException('Message cache is corrupted');
        }
        final stored = <MessageItem>[];
        for (final item in rawMessages) {
          if (item is! Map) {
            throw const FormatException('Message cache is corrupted');
          }
          stored.add(MessageItem.fromJson(Map<String, dynamic>.from(item)));
        }
        final limited = _latest(stored);
        var bodyBytes = 0;
        var trimmed = limited.length != stored.length;
        final recent = <MessageItem>[];
        for (final item in limited) {
          final size = item.body == null ? 0 : utf8.encode(item.body!).length;
          if (size > maxMessageBytes || bodyBytes + size > maxMessageBodyBytes) {
            recent.add(MessageItem(props: item.props));
            trimmed = true;
          } else {
            recent.add(item);
            bodyBytes += size;
          }
        }
        if (trimmed || recent.length != stored.length) {
          await _write(address, recent);
        }
        return recent;
      });

  Future<T> _queue<T>(Future<T> Function() operation) {
    final task = _writes.then((_) => operation());
    _writes = task.then((_) {}, onError: (Object _, StackTrace __) {});
    return task;
  }

  String _encode(String address, List<MessageItem> messages) {
    final source = jsonEncode({
      'version': 1,
      'address': address.toUpperCase(),
      'messages': _latest(messages).map((item) => item.toJson()).toList()
    });
    if (utf8.encode(source).length > maxMessageCacheBytes) {
      throw const FormatException(
          'Message cache exceeds the supported size limit');
    }
    return source;
  }

  Future<void> _write(String address, List<MessageItem> messages) async {
    final source = _encode(address, messages);
    final file = _file(address);
    await cache.write(file, source, 'messages/${file.uri.pathSegments.last}');
  }

  List<MessageItem> _latest(List<MessageItem> items) {
    final sorted = items
        .where((item) => !item.isLocal && !item.props.deleted)
        .toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    var inbox = 0, sent = 0;
    return [
      for (final item in sorted)
        if (item.outgoing
            ? sent++ < maxMessagesPerFolder
            : inbox++ < maxMessagesPerFolder)
          item
    ];
  }

  Future<void> save(String address, List<MessageItem> messages) {
    final String source;
    try {
      source = _encode(address, messages);
    } on FormatException catch (error) {
      return Future.error(error);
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
