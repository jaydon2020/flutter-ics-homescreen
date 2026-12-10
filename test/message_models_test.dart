import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:intl/intl.dart';

void main() {
  test('UTC and explicit offsets use local time without changing the instant',
      () {
    final instant = DateTime.utc(2026, 12, 11, 1);
    for (final timestamp in ['20261211T010000Z', '2026-12-11T09:00:00+08:00']) {
      final item = MessageItem(
          props: BlueZObexMessageProps(
              objectPath: '/message', timestamp: timestamp));
      expect(item.time.isUtc, isFalse);
      expect(item.time.toUtc(), instant);
      expect(DateFormat('MMM d, HH:mm').format(item.time),
          DateFormat('MMM d, HH:mm').format(instant.toLocal()));
    }
  });
  test('timestamps without a zone stay local', () {
    const item = MessageItem(
        props: BlueZObexMessageProps(
            objectPath: '/message', timestamp: '20261211T090000'));
    expect(item.time, DateTime(2026, 12, 11, 9));
  });
}
