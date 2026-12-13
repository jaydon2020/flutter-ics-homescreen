import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';
import 'phone_keypad.dart';

class PhoneKeypadStage extends StatelessWidget {
  const PhoneKeypadStage(
      {required this.showKeypad,
      required this.caller,
      required this.digits,
      required this.onDigit,
      super.key});
  final bool showKeypad;
  final Widget caller;
  final String digits;
  final ValueChanged<String> onDigit;
  @override
  Widget build(BuildContext context) {
    if (!showKeypad) return caller;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    return ConstrainedBox(
        key: const ValueKey('in-call-keypad-space'),
        constraints: const BoxConstraints(minHeight: PhoneMetrics.keypadStage),
        child: Stack(alignment: Alignment.center, children: [
          ExcludeSemantics(
              excluding: showKeypad,
              child: AnimatedOpacity(
                  opacity: showKeypad ? 0 : 1,
                  duration: duration,
                  child: caller)),
          IgnorePointer(
              ignoring: !showKeypad,
              child: ExcludeFocus(
                  excluding: !showKeypad,
                  child: ExcludeSemantics(
                      excluding: !showKeypad,
                      child: AnimatedOpacity(
                          opacity: showKeypad ? 1 : 0,
                          duration: duration,
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            SizedBox(
                                height: PhoneSpace.xxxl,
                                child: digits.isEmpty
                                    ? null
                                    : FittedBox(
                                        child: PhoneText(digits,
                                            key: const ValueKey('dtmf-digits'),
                                            role: PhoneTextRole.number))),
                            const SizedBox(height: PhoneSpace.lg),
                            PhoneKeypad(
                                key: const ValueKey('in-call-keypad'),
                                keyPrefix: 'dtmf-key',
                                onKeyPressed: onDigit),
                          ]))))),
        ]));
  }
}
