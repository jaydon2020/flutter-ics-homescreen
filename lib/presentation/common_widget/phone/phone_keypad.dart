import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_card.dart';
import 'phone_text.dart';

const phoneKeypadKeys = [
  ('1', ''),
  ('2', 'ABC'),
  ('3', 'DEF'),
  ('4', 'GHI'),
  ('5', 'JKL'),
  ('6', 'MNO'),
  ('7', 'PQRS'),
  ('8', 'TUV'),
  ('9', 'WXYZ'),
  ('*', ''),
  ('0', '+'),
  ('#', '')
];

class PhoneKeypad extends StatelessWidget {
  const PhoneKeypad(
      {required this.keyPrefix,
      required this.onKeyPressed,
      this.onZeroLongPress,
      this.keyHeight = PhoneMetrics.key,
      super.key});
  final String keyPrefix;
  final double keyHeight;
  final ValueChanged<String> onKeyPressed;
  final VoidCallback? onZeroLongPress;
  @override
  Widget build(BuildContext context) => GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: PhoneSpace.sm,
              crossAxisSpacing: PhoneSpace.sm,
              mainAxisExtent: keyHeight),
          children: [
            for (final (digit, letters) in phoneKeypadKeys)
              Semantics(
                  button: true,
                  label: switch (digit) {
                    '*' => 'Star',
                    '#' => 'Hash',
                    _ => digit
                  },
                  hint: digit == '0' && onZeroLongPress != null
                      ? 'Hold to enter plus'
                      : letters.isEmpty
                          ? null
                          : letters,
                  child: PhoneCard(
                      surface: PhoneSurface.key,
                      padding: EdgeInsets.zero,
                      child: InkWell(
                        key: ValueKey('$keyPrefix-$digit'),
                        onTap: () => onKeyPressed(digit),
                        onLongPress: digit == '0' ? onZeroLongPress : null,
                        child: ExcludeSemantics(
                            child: Center(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                              PhoneText(digit, role: PhoneTextRole.key),
                              if (letters.isNotEmpty) ...[
                                const SizedBox(height: PhoneSpace.xs),
                                PhoneText(letters,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    role: PhoneTextRole.keyHint,
                                    tone: PhoneTone.muted)
                              ],
                            ]))),
                      )))
          ]);
}
