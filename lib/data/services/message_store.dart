import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'phone_data_limits.dart';

/// Private, atomic snapshots, isolated by Bluetooth address.
class MessageStore {
  MessageStore(this.directory);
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
    if (!await file.exists()) return [];
    final source = await readBoundedText(file, maxMessageCacheBytes);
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
      await directory.create(recursive: true);
      await _protect('700', directory.path);
      final file = _file(address);
      final temporary = File('${file.path}.tmp');
      await temporary.create();
      await _protect('600', temporary.path);
      await temporary.writeAsString(source, flush: true);
      await temporary.rename(file.path);
    });
  }

  Future<void> remove(String address) => _queue(() async {
        final file = _file(address);
        if (await file.exists()) await file.delete();
        final temporary = File('${file.path}.tmp');
        if (await temporary.exists()) await temporary.delete();
      });

  Future<void> _protect(String mode, String path) async {
    if (!Platform.isLinux) return;
    final result = await Process.run('chmod', [mode, path]);
    if (result.exitCode != 0) {
      throw FileSystemException('Cannot protect message cache', path);
    }
  }
}
