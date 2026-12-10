import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_ics_homescreen/export.dart'
    show MaterialApp, Scaffold, Size, ListView, ValueKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/presentation/screens/messages/messages.dart';

class _Messages extends MessageNotifier {
  int count = 30;
  bool longBody = false;
  MessagesState snapshot() => MessagesState(
          status: MessagesConnectionStatus.connected,
          deviceAddress: 'AA:BB',
          selectedThreadId: '123',
          threads: [
            MessageThread(id: '123', address: '123', name: 'Alex', messages: [
              for (var i = 0; i < count; i++)
                MessageItem(
                    props: BlueZObexMessageProps(
                        objectPath: '/$i',
                        read: true,
                        timestamp:
                            DateTime(2026, 12, 11, 0, i).toIso8601String()),
                    body: longBody && i == count - 1
                        ? 'Long downloaded text ' * 80
                        : 'Message $i')
            ])
          ]);
  void receive() {
    count++;
    state = snapshot();
  }

  void completeBody() {
    longBody = true;
    state = snapshot();
  }

  @override
  MessagesState build() => snapshot();
  @override
  void connect() {}
}

void main() {
  testWidgets(
      'opens latest, follows new replies, preserves history while reading',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final notifier = _Messages();
    final container = ProviderContainer(
        overrides: [messagesProvider.overrideWith(() => notifier)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MessagesPage()))));
    await tester.pumpAndSettle();
    expect(find.text('Message 29').hitTestable(), findsOneWidget);
    notifier.receive();
    await tester.pumpAndSettle();
    expect(find.text('Message 30').hitTestable(), findsOneWidget);
    final list = find.byKey(const ValueKey('conversation-AA:BB/123'));
    final controller = tester.widget<ListView>(list).controller!;
    controller.jumpTo(300);
    await tester.pumpAndSettle();
    final offset = controller.offset;
    notifier.receive();
    await tester.pumpAndSettle();
    expect(controller.offset, offset);
    expect(find.text('New messages'), findsOneWidget);
    await tester.tap(find.text('New messages'));
    await tester.pumpAndSettle();
    expect(find.text('Message 31').hitTestable(), findsOneWidget);
    expect(find.text('New messages'), findsNothing);
    await tester.tap(find.text('Tap to type a reply...'));
    await tester.pumpAndSettle();
    expect(controller.position.extentAfter, lessThan(1));
    notifier.completeBody();
    await tester.pumpAndSettle();
    expect(controller.position.extentAfter, lessThan(1));
    expect(tester.takeException(), isNull);
  });
}
