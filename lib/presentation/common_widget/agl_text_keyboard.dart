import 'package:flutter_ics_homescreen/export.dart';
import 'package:new_virtual_keyboard/virtual_keyboard.dart';

Future<void> showAglTextKeyboard({
  required BuildContext context,
  required TextEditingController controller,
  ValueChanged<String>? onChanged,
  VoidCallback? onSubmit,
  VirtualKeyboardType type = VirtualKeyboardType.Alphanumeric,
}) {
  var shiftEnabled = false;
  final rootContext = homeScaffoldKey.currentContext ?? context;

  return showModalBottomSheet<void>(
    context: rootContext,
    elevation: 0,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.transparent,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) {
        void updateText(String text) {
          controller.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          );
          onChanged?.call(text);
        }

        void handleKey(VirtualKeyboardKey key) {
          var text = controller.text;
          if (key.keyType == VirtualKeyboardKeyType.String) {
            updateText(text + (shiftEnabled ? key.capsText : key.text)!);
            return;
          }

          switch (key.action) {
            case VirtualKeyboardKeyAction.Backspace:
              if (text.isNotEmpty) {
                updateText(text.substring(0, text.length - 1));
              }
              break;
            case VirtualKeyboardKeyAction.Space:
              updateText('$text ');
              break;
            case VirtualKeyboardKeyAction.Return:
              onSubmit?.call();
              Navigator.of(sheetContext).pop();
              break;
            case VirtualKeyboardKeyAction.Shift:
              setSheetState(() => shiftEnabled = !shiftEnabled);
              break;
            default:
              break;
          }
        }

        return Container(
          height: 479,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AGLDemoColors.resolutionBlueColor,
            border: Border(
              top: BorderSide(color: Color(0xFF295EF7)),
            ),
          ),
          child: VirtualKeyboard(
            height: 478,
            textColor: AGLDemoColors.periwinkleColor,
            fontSize: 40,
            type: type,
            onKeyPress: handleKey,
          ),
        );
      },
    ),
  );
}
