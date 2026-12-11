import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

void main() {
  group(MessageItem, () {
    group('time', () {
      test(
          'uses local time for UTC and explicit offsets without changing the instant',
          () {
        final instant = DateTime.utc(2026, 12, 11, 1);
        for (final timestamp in [
          '20261211T010000Z',
          '2026-12-11T09:00:00+08:00',
        ]) {
          final item = MessageItem(
            props: BlueZObexMessageProps(
              objectPath: '/message',
              timestamp: timestamp,
            ),
          );
          expect(item.time.isUtc, isFalse);
          expect(item.time.toUtc(), instant);
          expect(
            DateFormat('MMM d, HH:mm').format(item.time),
            DateFormat('MMM d, HH:mm').format(instant.toLocal()),
          );
        }
      });

      test('keeps timestamps without a zone in local time', () {
        const item = MessageItem(
          props: BlueZObexMessageProps(
            objectPath: '/message',
            timestamp: '20261211T090000',
          ),
        );
        expect(item.time, DateTime(2026, 12, 11, 9));
      });
    });

    group('serialization and metadata', () {
      test('round-trips through toJson and fromJson and supports withRead', () {
        const original = MessageItem(
          props: BlueZObexMessageProps(
            objectPath: '/inbox/42',
            folder: 'inbox',
            subject: 'Greeting',
            timestamp: '20261211T090000',
            sender: 'Alex',
            senderAddress: '+601234',
            replyTo: '+609999',
            recipient: 'Me',
            recipientAddress: '+605678',
            type: 'SMS_GSM',
            size: 12,
            read: false,
            direction: 'incoming',
            conversationId: 7,
          ),
          body: 'Hello world',
        );
        final decoded = MessageItem.fromJson(original.toJson());
        expect(decoded.props.objectPath, original.props.objectPath);
        expect(decoded.body, original.body);
        expect(decoded.outgoing, isFalse);
        expect(decoded.peerAddress, '+609999');
        expect(decoded.withRead(true).props.read, isTrue);
      });

      test('throws $FormatException on malformed JSON fields', () {
        expect(
          () => MessageItem.fromJson({'objectPath': 123}),
          throwsFormatException,
        );
        expect(
          () => MessageItem.fromJson({'objectPath': '/a', 'size': 'bad'}),
          throwsFormatException,
        );
      });
    });
  });

  group(MessageThread, () {
    test('counts only unread incoming messages', () {
      const thread = MessageThread(
        id: '+601234',
        address: '+601234',
        name: 'Alex',
        messages: [
          MessageItem(
            props: BlueZObexMessageProps(
              objectPath: '/inbox/1',
              direction: 'incoming',
              read: false,
            ),
          ),
          MessageItem(
            props: BlueZObexMessageProps(
              objectPath: '/sent/2',
              direction: 'outgoing',
              sent: true,
              read: false,
            ),
          ),
          MessageItem(
            props: BlueZObexMessageProps(
              objectPath: '/inbox/3',
              direction: 'incoming',
              read: true,
            ),
          ),
        ],
      );
      expect(thread.unreadCount, 1);
    });
  });

  group(MessagesState, () {
    test('resolves selectedThread from threads or composeThread', () {
      const compose = MessageThread(
        id: '+601234',
        address: '+601234',
        name: 'Alex',
        messages: [],
      );
      const state = MessagesState(
        selectedThreadId: '+601234',
        composeThread: compose,
      );
      expect(state.selectedThread, same(compose));
    });
  });
}
