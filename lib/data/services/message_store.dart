import 'dart:convert';
import 'dart:io';

import 'package:flutter_ics_homescreen/data/models/message_models.dart';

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
    final value = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    if (value['version'] != 1 || value['address'] != address.toUpperCase()) {
      throw const FormatException('Message cache does not match the phone');
    }
    final stored = (value['messages'] as List)
        .map((item) =>
            MessageItem.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final now = DateTime.now();
    final recent = stored
        .where((item) => !item.isLocal && messageInHistory(item, now))
        .toList();
    if (recent.length != stored.length) await save(address, recent);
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
