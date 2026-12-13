import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_card.dart';
import 'phone_text.dart';
import 'phone_inline_icon_button.dart';

/// One number display for the keypad, with its editing actions beside the digits.
class PhoneNumberDisplay extends StatelessWidget {
  const PhoneNumberDisplay(
      {required this.number, required this.onDelete, this.onClear, super.key});
  final String number;
  final VoidCallback onDelete;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => PhoneCard(
      surface: PhoneSurface.inset,
      padding: PhoneMetrics.inputPadding,
      minHeight: PhoneMetrics.inputHeight,
      child: Row(children: [
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: PhoneText(number.isEmpty ? 'Enter a number' : number,
                    key: const ValueKey('dialed-number'),
                    role: number.isEmpty
                        ? PhoneTextRole.section
                        : PhoneTextRole.number,
                    tone:
                        number.isEmpty ? PhoneTone.muted : PhoneTone.primary))),
        const SizedBox(width: PhoneSpace.md),
        if (onClear != null && number.isNotEmpty) ...[
          PhoneInlineIconButton(
              label: 'Clear number',
              icon: Icons.clear_rounded,
              tone: PhoneTone.muted,
              onPressed: onClear),
          const SizedBox(width: PhoneSpace.sm),
        ],
        PhoneInlineIconButton(
            label: 'Delete last digit',
            icon: Icons.backspace_outlined,
            onPressed: number.isEmpty ? null : onDelete),
      ]));
}
