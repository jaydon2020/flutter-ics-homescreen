import 'package:flutter_ics_homescreen/data/models/call_state.dart';
import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';

class PhoneBannerActionButton extends StatelessWidget {
  const PhoneBannerActionButton({
    required this.label,
    required this.icon,
    required this.tone,
    required this.onPressed,
    this.tooltip,
    this.filled = true,
    this.selected = false,
    this.toggled,
    super.key,
  });

  final String label;
  final String? tooltip;
  final IconData icon;
  final PhoneTone tone;
  final VoidCallback? onPressed;
  final bool filled;
  final bool selected;
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final style = filled
        ? PhoneTheme.actionStyle(context, tone, PhoneActionKind.callPrimary)
        : PhoneTheme.iconStyle(context, tone, selected, control: true).copyWith(
            backgroundColor: selected
                ? null
                : WidgetStatePropertyAll(
                    PhoneTheme.colors(context)
                        .scheme
                        .primary
                        .withValues(alpha: 0.14),
                  ),
            shape: const WidgetStatePropertyAll(StadiumBorder()),
          );
    final button = ElevatedButton(
      onPressed: onPressed,
      style: style,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: PhoneMetrics.bannerActionIcon),
        const SizedBox(width: PhoneSpace.md),
        Flexible(
          child: PhoneText(
            label,
            role: PhoneTextRole.primaryAction,
            tone: onPressed == null
                ? PhoneTone.muted
                : (filled ? PhoneTone.onAction : PhoneTone.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ]),
    );
    return Tooltip(
      message: tooltip ?? label,
      child: toggled == null
          ? button
          : Semantics(toggled: toggled, child: button),
    );
  }
}

class PhoneIncomingActions extends StatelessWidget {
  const PhoneIncomingActions({
    required this.onDecline,
    required this.onAnswer,
    super.key,
  });

  final VoidCallback? onDecline, onAnswer;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: PhoneMetrics.bannerActionHeight,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: PhoneBannerActionButton(
              key: const ValueKey('incoming-decline'),
              label: 'Decline',
              tooltip: 'Decline call',
              icon: Icons.call_end_rounded,
              tone: PhoneTone.negative,
              onPressed: onDecline,
            ),
          ),
          const SizedBox(width: PhoneSpace.lg),
          Expanded(
            child: PhoneBannerActionButton(
              key: const ValueKey('incoming-answer'),
              label: 'Answer',
              tooltip: 'Answer call',
              icon: Icons.call_rounded,
              tone: PhoneTone.positive,
              onPressed: onAnswer,
            ),
          ),
        ]),
      );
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
