import 'package:flutter_ics_homescreen/export.dart';
import 'package:new_virtual_keyboard/virtual_keyboard.dart';

class AglTextKeyboardController {
  VoidCallback? _close;

  void close() => _close?.call();
}

Future<void> showAglTextKeyboard({
  required BuildContext context,
  required TextEditingController controller,
  required String title,
  int inputLines = 1,
  bool showInput = true,
  Color? barrierColor,
  ValueChanged<String>? onChanged,
  VoidCallback? onSubmit,
  VirtualKeyboardType type = VirtualKeyboardType.Alphanumeric,
  int? maxLength,
  AglTextKeyboardController? keyboardController,
}) {
  return showDialog<void>(
    context: context,
    useSafeArea: false,
    barrierDismissible: true,
    barrierColor:
        barrierColor ?? (showInput ? Colors.black54 : Colors.transparent),
    builder: (dialogContext) {
      keyboardController?._close = () {
        final route = ModalRoute.of(dialogContext);
        if (dialogContext.mounted && route != null && route.isActive) {
          Navigator.of(dialogContext).removeRoute(route);
        }
      };
      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: AGLDemoColors.gradientBackgroundDarkColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  16, showInput ? 12 : 4, 16, showInput ? 16 : 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showInput) ...[
                    Row(children: [
                      IconButton(
                        tooltip: 'Close keyboard',
                        icon: const Icon(Icons.close_rounded),
                        color: AGLDemoColors.periwinkleColor,
                        iconSize: 32,
                        constraints: const BoxConstraints.tightFor(
                            width: 76, height: 76),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 28)),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      readOnly: true,
                      autofocus: true,
                      showCursor: true,
                      keyboardType: TextInputType.none,
                      enableInteractiveSelection: false,
                      contextMenuBuilder: (_, __) => const SizedBox.shrink(),
                      maxLines: inputLines,
                      minLines: inputLines,
                      style: const TextStyle(color: Colors.white, fontSize: 28),
                      decoration: InputDecoration(
                        hintText: title,
                        hintStyle: const TextStyle(
                            color: AGLDemoColors.periwinkleColor),
                        filled: true,
                        fillColor: AGLDemoColors.backgroundInsetColor,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  AglTextKeyboard(
                    controller: controller,
                    onChanged: onChanged,
                    onSubmit: () {
                      onSubmit?.call();
                      Navigator.of(dialogContext).pop();
                    },
                    type: type,
                    maxLength: maxLength,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  ).whenComplete(() {
    keyboardController?._close = null;
  });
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
      this.expanded = false});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmit;
  final VirtualKeyboardType type;
  final int? maxLength;
  final bool expanded;
  static const double height = 400;

  @override
  State<AglTextKeyboard> createState() => _AglTextKeyboardState();
}

class _AglTextKeyboardState extends State<AglTextKeyboard> {
  bool shiftEnabled = false;
  int _textPage = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final type = widget.type;
    final maxLength = widget.maxLength;
    final numeric = type == VirtualKeyboardType.Numeric;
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
      if (!mounted) return;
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
        ? LayoutBuilder(builder: (context, constraints) => GridView(
            key: const ValueKey('agl-numeric-keyboard'),
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                mainAxisExtent: (constraints.maxHeight - 12) / 4),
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
                TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: AGLDemoColors.backgroundInsetColor,
                      foregroundColor: Colors.white,
                      overlayColor:
                          AGLDemoColors.jordyBlueColor.withValues(alpha: .14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                              color: AGLDemoColors.jordyBlueColor
                                  .withValues(alpha: .28))),
                      textStyle: TextStyle(
                          fontSize: label == 'Done' ? 26 : 30,
                          height: 1,
                          fontWeight: FontWeight.w500),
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
            ],
          ))
        : Column(
            children: [
              for (final row in [
                if (_textPage == 0) ...[
                  'q w e r t y u i o p',
                  'a s d f g h j k l',
                  'Shift z x c v b n m Backspace',
                ] else ...[
                  _textPage == 1
                      ? '1 2 3 4 5 6 7 8 9 0'
                      : '[ ] { } # % ^ * + =',
                  _textPage == 1
                      ? '- / : ; ( ) \$ & @ "'
                      : '_ \\ | ~ < > € £ ¥ •',
                  "Symbols . , ? ! ' ${_textPage == 1 ? '# %' : '` °'} Backspace",
                ],
                'Toggle , Space . Return',
              ])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: row.startsWith('a ') ? 24 : 4),
                    child: Row(
                      children: [
                        for (final value in row.split(' '))
                          Expanded(
                            flex: value == 'Space'
                                ? 8
                                : ['Shift', 'Backspace'].contains(value)
                                    ? 3
                                    : ['Toggle', 'Return', 'Symbols']
                                            .contains(value)
                                        ? 4
                                        : 2,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Builder(builder: (context) {
                                final action = switch (value) {
                                  'Backspace' =>
                                    VirtualKeyboardKeyAction.Backspace,
                                  'Shift' => VirtualKeyboardKeyAction.Shift,
                                  'Space' => VirtualKeyboardKeyAction.Space,
                                  'Return' => VirtualKeyboardKeyAction.Return,
                                  _ => null,
                                };
                                final icon = switch (action) {
                                  VirtualKeyboardKeyAction.Backspace =>
                                    Icons.backspace_outlined,
                                  VirtualKeyboardKeyAction.Shift => shiftEnabled
                                      ? Icons.keyboard_capslock
                                      : Icons.arrow_upward,
                                  VirtualKeyboardKeyAction.Space =>
                                    Icons.space_bar,
                                  VirtualKeyboardKeyAction.Return =>
                                    Icons.check,
                                  _ => null,
                                };
                                final label = switch (value) {
                                  'Toggle' => _textPage == 0 ? '123' : 'ABC',
                                  'Symbols' => _textPage == 1 ? '#+=' : '123',
                                  _ => shiftEnabled && _textPage == 0
                                      ? value.toUpperCase()
                                      : value,
                                };
                                return SizedBox.expand(
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.all(4),
                                      minimumSize: Size.zero,
                                      foregroundColor:
                                          AGLDemoColors.periwinkleColor,
                                      backgroundColor: action != null ||
                                              value == 'Toggle' ||
                                              value == 'Symbols'
                                          ? AGLDemoColors.neonBlueColor
                                              .withValues(alpha: .3)
                                          : AGLDemoColors.backgroundInsetColor,
                                      overlayColor: AGLDemoColors.jordyBlueColor
                                          .withValues(alpha: .2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                            color: AGLDemoColors.jordyBlueColor
                                                .withValues(alpha: .28)),
                                      ),
                                    ),
                                    onPressed: () {
                                      if (value == 'Toggle') {
                                        setState(() =>
                                            _textPage = _textPage == 0 ? 1 : 0);
                                      } else if (value == 'Symbols') {
                                        setState(() =>
                                            _textPage = _textPage == 1 ? 2 : 1);
                                      } else {
                                        handleKey(VirtualKeyboardKey(
                                          keyType: action == null
                                              ? VirtualKeyboardKeyType.String
                                              : VirtualKeyboardKeyType.Action,
                                          action: action,
                                          text: value,
                                          capsText: _textPage == 0
                                              ? value.toUpperCase()
                                              : value,
                                        ));
                                      }
                                    },
                                    child: icon != null
                                        ? Icon(icon,
                                            semanticLabel: value == 'Return'
                                                ? 'Done'
                                                : value,
                                            size: 28)
                                        : FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(label,
                                                style: const TextStyle(
                                                    fontSize: 28))),
                                  ),
                                );
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );

    return Container(
      height: widget.expanded
          ? null
          : numeric
              ? 480
              : AglTextKeyboard.height + 25,
      margin: widget.expanded || numeric
          ? null
          : const EdgeInsets.only(top: 24, bottom: 16),
      width: double.infinity,
      padding: numeric
          ? const EdgeInsets.symmetric(vertical: 16)
          : const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 16),
      decoration: numeric
          ? const BoxDecoration(
              color: AGLDemoColors.resolutionBlueColor,
              border: Border(
                top: BorderSide(color: Color(0xFF295EF7)),
              ),
            )
          : BoxDecoration(
              color: AGLDemoColors.resolutionBlueColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AGLDemoColors.periwinkleColor.withValues(alpha: .35)),
            ),
      child: numeric
          ? Center(
              child: LayoutBuilder(
                  builder: (context, constraints) => Padding(
                        padding: EdgeInsets.only(
                          left: constraints.maxWidth >= 700 ? 120 : 24,
                          right: 28,
                        ),
                        child: keyboard,
                      )))
          : keyboard,
    );
  }
}
