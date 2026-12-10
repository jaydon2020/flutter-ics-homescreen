import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/app_provider.dart';
import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/presentation/screens/calls/calls.dart';
import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/export.dart'
    show Size, MaterialApp, Scaffold, TextField, EditableText, Icons;
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/presentation/screens/messages/messages.dart';
import 'package:new_virtual_keyboard/virtual_keyboard.dart';

class FakeMessages extends MessageNotifier {
  String? sentBody;
  String? sentRecipient;
  bool failSend = false;
  void setSyncing(bool value) => state = state.copyWith(syncing: value);

  @override
  MessagesState build() => const MessagesState(
        status: MessagesConnectionStatus.connected,
        deviceName: 'Phone A',
        deviceAddress: 'AA:BB',
        threads: [
          MessageThread(
              id: '+60123',
              address: '+60123',
              name: 'Alex',
              messages: [
                MessageItem(
                  props: BlueZObexMessageProps(
                    objectPath: '/inbox/1',
                    folder: 'inbox',
                    senderAddress: '+60123',
                    subject: 'Hello',
                    timestamp: '2026-12-05T12:00:00',
                    read: true,
                  ),
                  body: 'Hello',
                ),
              ]),
        ],
      );

  @override
  void connect() {}

  @override
  Future<void> selectThread(String threadId) async {
    state = state.copyWith(selectedThreadId: threadId);
  }

  @override
  Future<bool> sendReply(
      {required String recipientAddress,
      required String body,
      String? messageType}) async {
    sentBody = body;
    sentRecipient = recipientAddress;
    if (failSend) {
      state = state.copyWith(
          error: 'Message not sent. Check your phone and retry.');
      return false;
    }
    return true;
  }
}

class _Contacts extends PhoneDataNotifier {
  @override
  PhoneDataState build() => const PhoneDataState(
          deviceAddress: 'AA:BB',
          contactsAddress: 'AA:BB',
          deviceName: 'Phone A',
          contacts: [
            PhoneContact(
                id: '1',
                name: 'New Contact',
                numbers: ['+60 12-345 6789', '+60 19-876 5432'])
          ]);
}

void main() {
  testWidgets(
      'contact Message button chooses a number and opens an empty composer',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: [
      messagesProvider.overrideWith(FakeMessages.new),
      phoneDataProvider.overrideWith(_Contacts.new),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: CallsPage()))));
    await tester.pump();
    await tester.tap(find.text('Contacts'));
    await tester.pump();
    expect(find.byTooltip('Call'), findsOneWidget);
    await tester.tap(find.byTooltip('Message New Contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+60 19-876 5432'));
    await tester.pumpAndSettle();
    expect(container.read(appProvider), AppState.messages);
    expect(container.read(messagesProvider).selectedThread!.address,
        '+60 19-876 5432');
    expect(container.read(messagesProvider).selectedThread!.messages, isEmpty);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MessagesPage()))));
    await tester.pumpAndSettle();
    expect(find.byType(VirtualKeyboard), findsOneWidget);
    expect(find.text('New Contact'), findsOneWidget);
    await tester.tap(find.text('h').last);
    await tester.pump();
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    expect(
        (container.read(messagesProvider.notifier) as FakeMessages)
            .sentRecipient,
        '+60 19-876 5432');
    expect(tester.takeException(), isNull);
  });

  test(
      'contact composer reuses formatted-number threads and rejects another phone',
      () {
    final container = ProviderContainer(
        overrides: [messagesProvider.overrideWith(FakeMessages.new)]);
    addTearDown(container.dispose);
    final notifier = container.read(messagesProvider.notifier);
    expect(
        notifier.composeMessage(
            phoneAddress: 'AA:BB', address: '+60 123', name: 'Alex'),
        isTrue);
    expect(container.read(messagesProvider).selectedThread!.messages,
        hasLength(1));
    notifier.clearSelection();
    expect(container.read(messagesProvider).composeThread, isNull);
    expect(
        notifier.composeMessage(
            phoneAddress: 'CC:DD', address: '+60123', name: 'Alex'),
        isFalse);
    expect(container.read(messagesProvider).selectedThread, isNull);
  });

  testWidgets('Send during loading explains why and keeps the draft',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
        overrides: [messagesProvider.overrideWith(FakeMessages.new)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MessagesPage()))));
    await tester.pump();
    await tester.tap(find.text('Alex'));
    await tester.pump();
    await tester.tap(find.text('Tap to type a reply...'));
    await tester.pump();
    await tester.tap(find.text('h').last);
    await tester.pump();
    final notifier = container.read(messagesProvider.notifier) as FakeMessages;
    notifier.setSyncing(true);
    await tester.pump();
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Message not sent'), findsOneWidget);
    expect(find.textContaining('Messages are still loading.'), findsOneWidget);
    expect(notifier.sentBody, isNull);
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(find.text('h│'), findsOneWidget);
    notifier.setSyncing(false);
    await tester.pumpAndSettle();
  });

  testWidgets('opens a thread, types through VirtualKeyboard, and sends',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
        overrides: [messagesProvider.overrideWith(FakeMessages.new)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: MessagesPage())),
    ));
    await tester.pump();
    expect(find.text('Alex'), findsOneWidget);
    await tester.tap(find.text('Alex'));
    await tester.pump();
    expect(find.text('Tap to type a reply...'), findsOneWidget);
    await tester.tap(find.text('Tap to type a reply...'));
    await tester.pump();
    expect(find.byType(VirtualKeyboard), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(EditableText), findsNothing);
    await tester.tap(find.text('h').last);
    await tester.pump();
    expect(find.text('h│'), findsOneWidget);
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    expect((container.read(messagesProvider.notifier) as FakeMessages).sentBody,
        'h');
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('Tap to type a reply...'), findsNothing);
  });

  testWidgets(
      'a failed reply stays a draft and displays an error without a sent bubble',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
        overrides: [messagesProvider.overrideWith(FakeMessages.new)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MessagesPage()))));
    await tester.pump();
    (container.read(messagesProvider.notifier) as FakeMessages).failSend = true;
    await tester.tap(find.text('Alex'));
    await tester.pump();
    await tester.tap(find.text('Tap to type a reply...'));
    await tester.pump();
    await tester.tap(find.text('h').last);
    await tester.pump();
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    expect(find.text('Message not sent. Check your phone and retry.'),
        findsWidgets);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('h│'), findsOneWidget);
    expect(container.read(messagesProvider).selectedThread!.messages,
        hasLength(1));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Hide reply keyboard'));
    await tester.pump();
    expect(find.byType(VirtualKeyboard), findsNothing);
  });
}
