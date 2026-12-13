import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'phone_data_limits.dart';
import 'phone_cache.dart';

Future<dynamic> _decodeJson(String source) =>
    Isolate.run(() => jsonDecode(source));

/// Private, atomic snapshots, isolated by Bluetooth address.
class MessageStore {
  MessageStore(this.directory, {void Function(String)? onError}) {
    _writes = _removeInterruptedWrites().catchError((Object _) {
      onError?.call('Could not remove interrupted message cache writes.');
    });
  }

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

  final Directory directory;
  Future<void> _writes = Future.value();

  static MessageStore? forCurrentUser() {
    final directory = phoneDataDirectory();
    return directory == null
        ? null
        : MessageStore(Directory('${directory.path}/messages'));
  }

  File _file(String address) {
    final key = normalizeBluetoothAddress(address);
    if (key.isEmpty) throw ArgumentError('Missing Bluetooth address');
    return File('${directory.path}/$key.json');
  }

  Future<List<MessageItem>> load(String address) => _queue(() async {
        final file = _file(address);
        final source = await readPhoneCache(file, maxMessageCacheBytes);
        if (source == null) return <MessageItem>[];
        final decoded = await _decodeJson(source);
        if (decoded is! Map) {
          throw const FormatException('Message cache is corrupted');
        }
        final value = Map<String, dynamic>.from(decoded);
        if (value['version'] != 1 ||
            value['address'] is! String ||
            normalizeBluetoothAddress(value['address'] as String) !=
                normalizeBluetoothAddress(address)) {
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
          if (size > maxMessageBytes ||
              bodyBytes + size > maxMessageBodyBytes) {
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
    final recent = _limitBodies(_latest(messages));
    while (true) {
      final source = jsonEncode({
        'version': 1,
        'address': address.toUpperCase(),
        'messages': recent.map((item) => item.toJson()).toList()
      });
      if (utf8.encode(source).length <= maxMessageCacheBytes) return source;
      if (recent.isEmpty) {
        throw const FormatException(
            'Message cache exceeds the supported size limit');
      }
      recent.removeLast();
    }
  }

  Future<void> _write(String address, List<MessageItem> messages) async {
    final source = _encode(address, messages);
    final file = _file(address);
    await writePhoneCache(file, source);
  }

  List<MessageItem> _latest(List<MessageItem> items) {
    final sorted = items.where((item) => !item.props.deleted).toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    return sorted.take(maxCachedMessages).toList();
  }

  List<MessageItem> _limitBodies(List<MessageItem> items) {
    var bytes = 0;
    final limited = <MessageItem>[];
    for (final item in items) {
      final size = item.body == null ? 0 : utf8.encode(item.body!).length;
      if (size > maxMessageBytes || bytes + size > maxMessageBodyBytes) {
        limited.add(MessageItem(props: item.props));
      } else {
        limited.add(item);
        bytes += size;
      }
    }
    return limited;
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
      await writePhoneCache(file, source);
    });
  }

  Future<void> remove(String address) => _queue(() async {
        final file = _file(address);
        if (await FileSystemEntity.type(file.path, followLinks: false) !=
            FileSystemEntityType.notFound) {
          await file.delete();
        }
        await removeInterruptedPhoneCache(file);
      });
}
