import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';

class IncomingCallOverlay extends ConsumerWidget {
  const IncomingCallOverlay({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(callStateProvider);
    if (call.status != CallStatus.incoming ||
        ref.watch(appProvider) == AppState.phone) {
      return const SizedBox.shrink();
    }
    final notifier = ref.read(callStateProvider.notifier);
    final enabled = call.connected && !call.busy;
    final hasExtra = call.hasWaitingCall || call.error != null;
    return PhoneFloatingBanner(
      key: const ValueKey('incoming-call-banner'),
      semanticsLabel: call.hasWaitingCall ? 'Call waiting' : 'Incoming call',
      info: PhoneCallerInfo(
          avatarSize: PhoneMetrics.bannerAvatar,
          tone: PhoneTone.warning,
          name: call.name,
          number: call.number,
          photo: call.photo,
          status: call.hasWaitingCall ? 'Call waiting' : 'Incoming call',
          tapLabel: 'Open Phone',
          onTap: () => ref.read(appProvider.notifier).update(AppState.phone)),
      actions: PhoneIncomingActions(
          onDecline: enabled ? notifier.rejectCall : null,
          onAnswer: enabled && !call.requiresReleaseToAnswer
              ? notifier.acceptCall
              : null),
      extra: !hasExtra
          ? null
          : Column(mainAxisSize: MainAxisSize.min, children: [
              if (call.hasWaitingCall) ...[
                PhoneText(callWaitingHint(call),
                    role: PhoneTextRole.subtitle,
                    tone: PhoneTone.muted,
                    textAlign: TextAlign.center),
              ],
              if (call.hasWaitingCall && call.hasActiveCall) ...[
                const SizedBox(height: PhoneSpace.sm),
                PhoneActionButton(
                    key: const ValueKey('incoming-end-other-answer'),
                    label: answerAndEndCallLabel(call),
                    tone: PhoneTone.warning,
                    icon: Icons.phone_forwarded_rounded,
                    kind: PhoneActionKind.secondary,
                    onPressed: enabled ? notifier.releaseAndAnswer : null),
              ],
              if (call.error != null) ...[
                if (call.hasWaitingCall) const SizedBox(height: PhoneSpace.sm),
                PhoneInlineError(
                    message: call.error!, onDismiss: notifier.clearError),
              ],
            ]),
    );
  }
}
