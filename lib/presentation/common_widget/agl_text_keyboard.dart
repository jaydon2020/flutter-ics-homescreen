import 'package:flutter_ics_homescreen/export.dart';
import 'package:new_virtual_keyboard/virtual_keyboard.dart';

Future<void> showAglTextKeyboard({
  required BuildContext context,
  required TextEditingController controller,
  ValueChanged<String>? onChanged,
  VoidCallback? onSubmit,
  VirtualKeyboardType type = VirtualKeyboardType.Alphanumeric,
  int? maxLength,
}) {
  final rootContext = homeScaffoldKey.currentContext ?? context;

  return showModalBottomSheet<void>(
    context: rootContext,
    elevation: 0,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.transparent,
    builder: (sheetContext) => AglTextKeyboard(
      controller: controller,
      onChanged: onChanged,
      onSubmit: () {
        onSubmit?.call();
        Navigator.of(sheetContext).pop();
      },
      type: type,
      maxLength: maxLength,
    ),
  );
}

/// Can be embedded in an overlay so its lifetime follows the owning request.
class AglTextKeyboard extends StatefulWidget {
  const AglTextKeyboard(
      {super.key,
      required this.controller,
      this.onChanged,
      this.onSubmit,
      this.type = VirtualKeyboardType.Alphanumeric,
      this.maxLength,
      this.height = 478});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmit;
  final VirtualKeyboardType type;
  final int? maxLength;
  final double height;

  @override
  State<AglTextKeyboard> createState() => _AglTextKeyboardState();
}

class _AglTextKeyboardState extends State<AglTextKeyboard> {
  bool shiftEnabled = false;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final type = widget.type;
    final maxLength = widget.maxLength;
    final numeric = type == VirtualKeyboardType.Numeric;
    final keyboardHeight = numeric ? 448.0 : widget.height;
    void updateText(String text) {
      if (numeric && !RegExp(r'^[0-9]*$').hasMatch(text)) return;
      if (maxLength != null && text.length > maxLength) return;
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      widget.onChanged?.call(text);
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
          if (!numeric) updateText('$text ');
          break;
        case VirtualKeyboardKeyAction.Return:
          widget.onSubmit?.call();
          break;
        case VirtualKeyboardKeyAction.Shift:
          if (!numeric) setState(() => shiftEnabled = !shiftEnabled);
          break;
        default:
          break;
      }
    }

    final keyboard = numeric
        ? GridView(
            key: const ValueKey('agl-numeric-keyboard'),
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, mainAxisExtent: keyboardHeight / 4),
            children: [
              for (final label in [
                '1',
                '2',
                '3',
                '4',
                '5',
                '6',
                '7',
                '8',
                '9',
                'Done',
                '0',
                'Backspace'
              ])
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: AGLDemoColors.backgroundInsetColor,
                      foregroundColor: AGLDemoColors.periwinkleColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      textStyle: TextStyle(fontSize: label == 'Done' ? 26 : 40),
                    ),
                    onPressed: () {
                      if (label == 'Done') {
                        widget.onSubmit?.call();
                      } else if (label == 'Backspace') {
                        if (controller.text.isNotEmpty) {
                          updateText(controller.text
                              .substring(0, controller.text.length - 1));
                        }
                      } else {
                        updateText(controller.text + label);
                      }
                    },
                    child: label == 'Backspace'
                        ? const Icon(Icons.backspace_outlined,
                            semanticLabel: 'Backspace', size: 32)
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(label),
                          ),
                  ),
                ),
            ],
          )
        : VirtualKeyboard(
            height: keyboardHeight,
            textColor: AGLDemoColors.periwinkleColor,
            fontSize: 40,
            type: type,
            onKeyPress: handleKey);

    return Container(
      height: numeric ? 480 : widget.height + 1,
      width: double.infinity,
      padding: numeric
          ? const EdgeInsets.symmetric(horizontal: 24, vertical: 16)
          : EdgeInsets.zero,
      decoration: const BoxDecoration(
        color: AGLDemoColors.resolutionBlueColor,
        border: Border(
          top: BorderSide(color: Color(0xFF295EF7)),
        ),
      ),
      child: numeric
          ? Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: keyboard))
          : keyboard,
    );
  }
}
