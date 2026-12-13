import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_card.dart';
import 'phone_text.dart';

class PhoneMessageBubble extends StatelessWidget {
  const PhoneMessageBubble(
      {required this.body,
      required this.timestamp,
      required this.outgoing,
      this.timestampKey,
      this.actions = const [],
      super.key});
  final String body, timestamp;
  final bool outgoing;
  final Key? timestampKey;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Align(
      alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Padding(
              padding: const EdgeInsets.symmetric(vertical: PhoneSpace.sm),
              child: PhoneCard(
                  surface: outgoing ? PhoneSurface.sent : PhoneSurface.card,
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PhoneText(body,
                            tone: outgoing
                                ? PhoneTone.onSent
                                : PhoneTone.primary),
                        const SizedBox(height: PhoneSpace.sm),
                        PhoneText(timestamp,
                            key: timestampKey,
                            role: PhoneTextRole.caption,
                            tone:
                                outgoing ? PhoneTone.onSent : PhoneTone.muted),
                        if (actions.isNotEmpty) ...[
                          const SizedBox(height: PhoneSpace.xs),
                          Wrap(
                            spacing: PhoneSpace.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: actions,
                          ),
                        ],
                      ])))));
}
