import 'package:flutter/material.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (title, lines) in [
    ('Search contacts', 1),
    ('Search messages', 1),
    ('Reply message', 3),
  ]) {
    testWidgets('$title keyboard fills the screen and preserves typed text',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TextEditingController();
      final changes = <String>[];
      addTearDown(controller.dispose);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
              builder: (context) => TextButton(
                    onPressed: () => showAglTextKeyboard(
                        context: context,
                        controller: controller,
                        title: title,
                        inputLines: lines,
                        onChanged: changes.add),
                    child: const Text('Open keyboard'),
                  )),
        ),
      ));

      await tester.tap(find.text('Open keyboard'));
      await tester.pumpAndSettle();
      expect(find.byType(AglTextKeyboard), findsOneWidget);
      final size = tester.getSize(find.byType(AglTextKeyboard));
      expect(size.width, greaterThan(1000));
      expect(size.height, lessThan(600));

      await tester.tap(find.text('q'));
      await tester.pump();
      expect(controller.text, 'q');
      expect(changes, ['q']);
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();
      expect(find.byType(AglTextKeyboard), findsNothing);
      expect(controller.text, 'q');
    });
  }
}
