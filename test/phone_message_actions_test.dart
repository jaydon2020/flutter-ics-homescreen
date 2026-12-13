import 'package:flutter/material.dart';
import 'package:flutter_ics_homescreen/data/data_providers/call_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/call_state.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/models/phone_models.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone/phone_list_tile.dart';
import 'package:flutter_ics_homescreen/presentation/screens/calls/calls.dart';
import 'package:flutter_ics_homescreen/presentation/screens/messages/messages.dart';
import 'package:flutter_ics_homescreen/presentation/screens/messages/message_contact_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _address = 'AA:BB:CC:DD:EE:FF';
const _contact = PhoneContact(
    id: 'alex', name: 'Alex Morgan', numbers: ['+60123456780', '+60111111111']);

class _PhoneData extends PhoneDataNotifier {
  @override
  PhoneDataState build() => const PhoneDataState(
      status: PhoneConnectionStatus.ready,
      deviceAddress: _address,
      contactsAddress: _address,
      contacts: [_contact]);
}

class _OfflinePhoneData extends PhoneDataNotifier {
  @override
  PhoneDataState build() =>
      const PhoneDataState(contactsAddress: _address, contacts: [_contact]);
}

class _Messages extends MessageNotifier {
  @override
  MessagesState build() => const MessagesState(
      status: MessagesConnectionStatus.connected,
      deviceAddress: _address,
      deviceName: 'Test phone');

  @override
  void connect() {}
}

class _Calls extends CallStateNotifier {
  String? dialed;

  @override
  CallState build() => const CallState.initial()
      .copyWith(connected: true, deviceAddress: _address);

  @override
  Future<void> startCall(String number, {String? name}) async {
    dialed = number;
  }
}

void main() {
  testWidgets('recipient picker hides cached contacts after disconnect',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [phoneDataProvider.overrideWith(_OfflinePhoneData.new)],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
              builder: (context) => TextButton(
                    onPressed: () => showDialog<PhoneContact>(
                        context: context,
                        builder: (_) =>
                            const MessageContactPicker(phoneAddress: _address)),
                    child: const Text('Choose contact'),
                  )),
        ),
      ),
    ));
    await tester.tap(find.text('Choose contact'));
    await tester.pumpAndSettle();
    expect(find.text('No contacts available'), findsOneWidget);
    expect(find.text('Alex Morgan'), findsNothing);
  });

  for (final screen in ['Phone', 'Messages']) {
    testWidgets('$screen contact action', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(overrides: [
        phoneDataProvider.overrideWith(_PhoneData.new),
        messagesProvider.overrideWith(_Messages.new),
        callStateProvider.overrideWith(_Calls.new),
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            home: Scaffold(
                body: screen == 'Phone'
                    ? const CallsPage()
                    : const MessagesPage())),
      ));
      await tester.pumpAndSettle();

      if (screen == 'Phone') {
        await tester.tap(find.text('Contacts'));
        await tester.pumpAndSettle();
        final row = find.ancestor(
            of: find.text('Alex Morgan'), matching: find.byType(PhoneListTile));
        expect(row, findsOneWidget);
        expect(
            find.descendant(
                of: row, matching: find.byTooltip('Call Alex Morgan')),
            findsNothing);
        expect(
            find.descendant(
                of: row, matching: find.byTooltip('Message Alex Morgan')),
            findsNothing);
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(find.text('Call Alex Morgan'), findsOneWidget);
        await tester.tap(find.text('+60111111111'));
        await tester.pumpAndSettle();
        expect((container.read(callStateProvider.notifier) as _Calls).dialed,
            '+60111111111');
      } else {
        await tester.tap(find.byKey(const ValueKey('new-message')));
        await tester.pumpAndSettle();
        expect(find.text('Choose a contact'), findsOneWidget);
        await tester.tap(find.text('Alex Morgan'));
        await tester.pumpAndSettle();
        expect(find.text('Message Alex Morgan'), findsOneWidget);
        await tester.tap(find.text('+60123456780'));
        await tester.pumpAndSettle();
        expect(
            container.read(messagesProvider).selectedThreadId, '+60123456780');
        expect(find.byType(AglTextKeyboard), findsOneWidget);
      }
    });
  }
}
