import 'package:bluez_native/bluez_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_ics_homescreen/presentation/screens/settings/settings_screens/bluetooth/widgets/bluetooth_pairing_request.dart';
import 'package:new_virtual_keyboard/virtual_keyboard.dart';

class _PairingNotifier extends BluetoothNotifier {
  _PairingNotifier(this.request);
  final BlueZAgentRequest request;
  String? response;
  void show(BlueZAgentRequest? request) =>
      state = BluetoothState(pairingRequest: request);
  @override
  BluetoothState build() => BluetoothState(pairingRequest: request);
  @override
  BlueZDevice? deviceForPairingRequest(BlueZAgentRequest request) => null;
  @override
  Future<void> respondToPairing(
      {required bool accepted, String? response}) async {
    this.response = accepted ? response : null;
    state = const BluetoothState();
  }
}

void main() {
  testWidgets('shared text keyboard still accepts letters for contact search',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Builder(
                builder: (context) => TextButton(
                      onPressed: () => showAglTextKeyboard(
                          context: context, controller: controller),
                      child: const Text('Search keyboard'),
                    )))));
    await tester.tap(find.text('Search keyboard'));
    await tester.pumpAndSettle();
    expect(tester.widget<VirtualKeyboard>(find.byType(VirtualKeyboard)).type,
        VirtualKeyboardType.Alphanumeric);
    await tester.tap(find.text('q'));
    await tester.pump();
    expect(controller.text, 'q');
    await tester.tap(find.byIcon(Icons.keyboard_return));
    await tester.pumpAndSettle();
    expect(find.byType(VirtualKeyboard), findsNothing);
  });

  for (final type in [
    AgentRequestType.requestPinCode,
    AgentRequestType.requestPasskey
  ]) {
    testWidgets('$type uses a digits-only keypad and submits the entered code',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      GoogleFonts.config.allowRuntimeFetching = false;
      final notifier = _PairingNotifier(BlueZAgentRequest(
          requestId: 1,
          requestType: type,
          devicePath: '/org/bluez/hci0/dev_AA_BB_CC_DD_EE_FF'));
      final container = ProviderContainer(
          overrides: [bluetoothProvider.overrideWith(() => notifier)]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
              home: Stack(children: [
            Scaffold(
                bottomNavigationBar: SizedBox(
                    height: 150, child: Center(child: Text('Navigation')))),
            BluetoothPairingRequest(),
          ]))));
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pumpAndSettle();
      final keyboard = find.byKey(const ValueKey('agl-numeric-keyboard'));
      expect(keyboard, findsOneWidget);
      // The last row must receive taps even over the underlying navigation.
      expect(tester.getBottomRight(find.text('Done')).dy, lessThan(1920));
      await tester.tap(find.descendant(of: keyboard, matching: find.text('0')));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '0');
      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pump();
      expect(
          tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
          isTrue);
      expect(find.text('q'), findsNothing);
      expect(find.text('.'), findsNothing);
      final controller =
          tester.widget<TextField>(find.byType(TextField)).controller!;
      expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
      for (final digit in '001234'.split('')) {
        await tester
            .tap(find.descendant(of: keyboard, matching: find.text(digit)));
        await tester.pump();
      }
      expect(controller.text, '001234');
      final limit = type == AgentRequestType.requestPasskey ? 6 : 16;
      for (var index = 0; index < 20; index++) {
        await tester
            .tap(find.descendant(of: keyboard, matching: find.text('9')));
        await tester.pump();
      }
      expect(controller.text.length, limit);
      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pump();
      expect(controller.text.length, limit - 1);
      final expected = controller.text;
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(keyboard, findsNothing);
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(keyboard, findsOneWidget);
      // Confirm remains accessible while the keypad is open.
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(notifier.response, expected);
      expect(keyboard, findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'timeout closes the keypad and a new request refocuses an empty field',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    GoogleFonts.config.allowRuntimeFetching = false;
    final notifier = _PairingNotifier(const BlueZAgentRequest(
        requestId: 1, requestType: AgentRequestType.requestPinCode));
    final container = ProviderContainer(
        overrides: [bluetoothProvider.overrideWith(() => notifier)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
            home:
                Scaffold(body: Stack(children: [BluetoothPairingRequest()])))));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();
    final keyboard = find.byKey(const ValueKey('agl-numeric-keyboard'));
    await tester.tap(find.descendant(of: keyboard, matching: find.text('1')));
    await tester.pump();
    notifier.show(null);
    await tester.pumpAndSettle();
    expect(keyboard, findsNothing);
    notifier.show(const BlueZAgentRequest(
        requestId: 2, requestType: AgentRequestType.requestPasskey));
    await tester.pumpAndSettle();
    expect(keyboard, findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
    expect(field.focusNode!.hasFocus, isTrue);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(keyboard, findsNothing);
    expect(find.text('Pairing Request'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirmation requests do not open an input keypad',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    GoogleFonts.config.allowRuntimeFetching = false;
    final notifier = _PairingNotifier(const BlueZAgentRequest(
        requestId: 1,
        requestType: AgentRequestType.requestConfirmation,
        passkey: 123456));
    final container = ProviderContainer(
        overrides: [bluetoothProvider.overrideWith(() => notifier)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
            home:
                Scaffold(body: Stack(children: [BluetoothPairingRequest()])))));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pumpAndSettle();
    expect(find.text('123456'), findsOneWidget);
    expect(find.byKey(const ValueKey('agl-numeric-keyboard')), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });
}
