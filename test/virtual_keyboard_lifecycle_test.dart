import 'package:flutter_ics_homescreen/export.dart'
    show MaterialApp, Scaffold, SizedBox, Icons;
import 'package:flutter_test/flutter_test.dart';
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
}
