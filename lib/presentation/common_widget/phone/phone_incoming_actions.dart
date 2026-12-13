import 'package:flutter_ics_homescreen/data/models/call_state.dart';
import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_action_button.dart';

class PhoneIncomingActions extends StatelessWidget {
  const PhoneIncomingActions(
      {required this.onDecline,
      required this.onAnswer,
      this.compact = false,
      super.key});
  final VoidCallback? onDecline, onAnswer;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        PhoneActionButton(
            key: const ValueKey('incoming-decline'),
            label: 'Decline',
            tooltip: 'Decline call',
            icon: Icons.call_end_rounded,
            kind: PhoneActionKind.filledCircle,
            tone: PhoneTone.negative,
            onPressed: onDecline),
        const SizedBox(width: PhoneSpace.lg),
        PhoneActionButton(
            key: const ValueKey('incoming-answer'),
            label: 'Answer',
            tooltip: 'Answer call',
            icon: Icons.call_rounded,
            kind: PhoneActionKind.filledCircle,
            tone: PhoneTone.positive,
            onPressed: onAnswer),
      ]);
    }
    return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Row(children: [
          Expanded(
              child: PhoneActionButton(
                  key: const ValueKey('incoming-decline'),
                  label: 'Decline',
                  showTooltip: false,
                  tooltip: 'Decline call',
                  icon: Icons.call_end_rounded,
                  kind: PhoneActionKind.hero,
                  tone: PhoneTone.negative,
                  onPressed: onDecline)),
          const SizedBox(width: PhoneSpace.xxl),
          Expanded(
              child: PhoneActionButton(
                  key: const ValueKey('incoming-answer'),
                  label: 'Answer',
                  showTooltip: false,
                  tooltip: 'Answer call',
                  icon: Icons.call_rounded,
                  kind: PhoneActionKind.hero,
                  tone: PhoneTone.positive,
                  onPressed: onAnswer)),
        ]));
  }
}

String callWaitingHint(CallState call) {
  if (call.requiresReleaseToAnswer) return 'One call is already on hold';
  return call.hasActiveCall
      ? 'Answering puts the active call on hold'
      : 'Answering keeps the other call on hold';
}

String answerAndEndCallLabel(CallState call) {
  final active = call.participants.where((p) => p.status == CallStatus.active);
  if (active.any((p) => p.multiparty)) return 'End conference and answer';
  if (call.requiresReleaseToAnswer || active.length != 1 ||
      active.single.name.trim().isEmpty) {
    return 'End active call and answer';
  }
  return "Answer and end ${active.single.name.trim()}'s call";
}
