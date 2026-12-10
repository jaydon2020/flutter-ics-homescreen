import 'support/phone_cache.dart';
import 'dart:io';
import 'dart:convert';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';

void main() {
  test('three calendar months clamps month-end and excludes invalid dates', () {
    expect(messageHistoryStart(DateTime(2026, 5, 31)), DateTime(2026, 2, 28));
    expect(messageHistoryStart(DateTime(2026, 1, 10)), DateTime(2025, 10, 10));
    expect(
        messageInHistory(
            const MessageItem(
                props: BlueZObexMessageProps(
                    objectPath: '/invalid', timestamp: 'invalid')),
            DateTime(2026, 12, 10)),
        isFalse);
  });

  test('prunes older cached messages from disk without changing the phone',
      () async {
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
    expect((await store.load('AA:BB')).single.props.objectPath, '/recent');
    expect(await file.readAsString(), isNot(contains('/old')));
    await store.save('AA:BB', [old, recent]);
    expect((await store.load('AA:BB')), hasLength(1));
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
