import 'package:flutter_ics_homescreen/export.dart'
    show MaterialApp, Scaffold, SizedBox, Icons;
import 'package:flutter_test/flutter_test.dart';
import 'dart:ui' show SemanticsAction;
import 'package:new_virtual_keyboard/virtual_keyboard.dart';

void main() {
  testWidgets('held backspace stops when the keyboard is removed',
      (tester) async {
    var presses = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: VirtualKeyboard(
                height: 400,
                type: VirtualKeyboardType.Alphanumeric,
                onKeyPress: (_) => presses++))));
    final gesture = await tester
        .startGesture(tester.getCenter(find.byIcon(Icons.backspace)));
    await tester.pump(const Duration(milliseconds: 700));
    final before = presses;
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox.shrink())));
    await tester.pump(const Duration(milliseconds: 500));
    expect(presses, before);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));
  });
  group('VirtualKeyboard', () {
    testWidgets('action keys can be identified and activated with semantics',
        (tester) async {
      final actions = <VirtualKeyboardKeyAction?>[];
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: VirtualKeyboard(
                  type: VirtualKeyboardType.Alphanumeric,
                  onKeyPress: (VirtualKeyboardKey key) =>
                      actions.add(key.action)))));
      final semantics = tester.ensureSemantics();
      await tester.pump();
      for (final label in ['Shift', 'Space', 'Return', 'Backspace']) {
        final node = tester.getSemantics(find.bySemanticsLabel(label).first);
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        node.owner!.performAction(node.id, SemanticsAction.tap);
        await tester.pump();
      }
      expect(actions, [
        VirtualKeyboardKeyAction.Shift,
        VirtualKeyboardKeyAction.Space,
        VirtualKeyboardKeyAction.Return,
        VirtualKeyboardKeyAction.Backspace
      ]);
      expect(find.text('Q'), findsOneWidget);
      semantics.dispose();
    });
  });
}
