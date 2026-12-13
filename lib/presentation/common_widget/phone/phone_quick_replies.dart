import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';
import 'phone_action_button.dart';

class PhoneQuickReplies extends StatelessWidget {
  const PhoneQuickReplies(
      {required this.onSelected, required this.enabled, super.key});
  final ValueChanged<String> onSelected;
  final bool enabled;
  static const replies = [
    'On my way',
    'Yes, sounds good',
    "I'm driving, talk soon",
    'Call you shortly'
  ];
  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const PhoneText('Quick replies • tap to add',
            role: PhoneTextRole.caption, tone: PhoneTone.muted),
        const SizedBox(height: PhoneSpace.sm),
        SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final reply in replies)
                Padding(
                    padding: const EdgeInsets.only(right: PhoneSpace.md),
                    child: PhoneActionButton(
                        label: reply,
                        kind: PhoneActionKind.pill,
                        onPressed: enabled ? () => onSelected(reply) : null))
            ])),
      ]));
}
