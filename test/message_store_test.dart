import 'dart:io';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';

void main() {
  test(
      'persists complete Unicode bodies privately and removes only the forgotten phone',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('agl-message-store-test-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory);
    const item = MessageItem(
        props: BlueZObexMessageProps(
            objectPath: '/session/message1',
            folder: 'inbox',
            senderAddress: '+60123',
            subject: 'Hello'),
        body: 'José\n世界');
    await store.save('AA:BB', [item]);
    await store.save('CC:DD', [item.copyWith(body: 'Phone B')]);
    final reopened = MessageStore(directory);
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
