import 'support/phone_cache.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';
import 'dart:io';
import 'dart:convert';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';

void main() {
  test('keeps old messages when they fit the count limit', () async {
    final directory =
        await Directory.systemTemp.createTemp('agl-message-retention-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory, cache: testPhoneCache);
    final now = DateTime.now();
    final recent = MessageItem(
        props: BlueZObexMessageProps(
            objectPath: '/recent',
            timestamp:
                now.subtract(const Duration(days: 1)).toIso8601String()));
    final old = MessageItem(
        props: BlueZObexMessageProps(
            objectPath: '/old',
            timestamp:
                now.subtract(const Duration(days: 120)).toIso8601String()));
    final file = File('${directory.path}/aabb.json');
    await file.writeAsString(jsonEncode({
      'version': 1,
      'address': 'AA:BB',
      'messages': [recent.toJson(), old.toJson()]
    }));
    expect((await store.load('AA:BB')).map((item) => item.props.objectPath),
        ['/recent', '/old']);
    await store.save('AA:BB', [old, recent]);
    expect((await store.load('AA:BB')), hasLength(2));
  });

  test('keeps only the newest messages per folder when saving and reopening',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('agl-message-count-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory, cache: testPhoneCache);
    final items = [
      for (final folder in ['inbox', 'sent'])
        for (var i = 0; i < maxMessagesPerFolder + 5; i++)
          MessageItem(
              props: BlueZObexMessageProps(
                  objectPath: '/$folder/$i',
                  folder: folder,
                  timestamp: DateTime(2020, 1, 1)
                      .add(Duration(minutes: i))
                      .toIso8601String()),
              body: 'old message $i')
    ];
    await store.save('AA:BB', items);
    final cached =
        await MessageStore(directory, cache: testPhoneCache).load('AA:BB');
    expect(cached, hasLength(maxMessagesPerFolder * 2));
    expect(
        cached.where((item) => item.outgoing), hasLength(maxMessagesPerFolder));
    expect(
        cached.every(
            (item) => int.parse(item.props.objectPath.split('/').last) >= 5),
        isTrue);
  });

  test(
      'persists complete Unicode bodies privately and removes only the forgotten phone',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('agl-message-store-test-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory, cache: testPhoneCache);
    final item = MessageItem(
        props: BlueZObexMessageProps(
            objectPath: '/session/message1',
            folder: 'inbox',
            senderAddress: '+60123',
            timestamp: DateTime.now().toIso8601String(),
            subject: 'Hello'),
        body: 'José\n世界');
    await store.save('AA:BB', [item]);
    await store.save('CC:DD', [item.copyWith(body: 'Phone B')]);
    final reopened = MessageStore(directory, cache: testPhoneCache);
    expect((await reopened.load('aa:bb')).single.body, 'José\n世界');
    if (Platform.isLinux) {
      expect((await File('${directory.path}/aabb.json').stat()).mode & 0x1ff,
          0x180);
      expect((await directory.stat()).mode & 0x1ff, 0x1c0);
    }
    final orphan = File('${directory.path}/aabb.json.tmp');
    await orphan.writeAsString('Interrupted save');
    await reopened.remove('AA:BB');
    expect(await reopened.load('AA:BB'), isEmpty);
    expect(await orphan.exists(), isFalse);
    expect((await reopened.load('CC:DD')).single.body, 'Phone B');
  });
}
