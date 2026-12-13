import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';

class OngoingCallOverlay extends ConsumerWidget {
  const OngoingCallOverlay({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(callStateProvider);
    final visible = ref.watch(appProvider) != AppState.phone &&
        (call.status == CallStatus.dialing ||
            call.status == CallStatus.active ||
            call.status == CallStatus.held);
    if (!visible) return const SizedBox.shrink();
    final notifier = ref.read(callStateProvider.notifier);
    final status = call.status == CallStatus.dialing
        ? 'Calling'
        : call.status == CallStatus.held
            ? 'On hold'
            : formatPhoneCallDuration(call.duration);
    return PhoneFloatingBanner(
      key: const ValueKey('ongoing-call-widget'),
      semanticsLabel: 'Ongoing call',
      info: PhoneCallerInfo(
          avatarSize: PhoneMetrics.bannerAvatar,
          key: const ValueKey('return-to-call'),
          name: call.name.isEmpty ? call.number : call.name,
          number: call.number,
          status: status,
          showStatusDot: call.status != CallStatus.dialing,
          tone: call.status == CallStatus.dialing
              ? PhoneTone.accent
              : call.status == CallStatus.held
                  ? PhoneTone.warning
                  : PhoneTone.positive,
          photo: call.photo,
          icon: call.status == CallStatus.held
              ? Icons.pause_rounded
              : Icons.call_rounded,
          hint: 'Return to active call',
          tapLabel: 'Return to active call',
          onTap: () => ref.read(appProvider.notifier).update(AppState.phone)),
      actions: Row(mainAxisSize: MainAxisSize.min, children: [
        PhoneActionButton(
            label: call.isMuted ? 'Unmute' : 'Mute',
            icon: call.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            selected: call.isMuted,
            isToggle: true,
            tone: PhoneTone.warning,
            onPressed: call.busy || call.status == CallStatus.dialing
                ? null
                : notifier.toggleMute),
        const SizedBox(width: PhoneSpace.lg),
        PhoneActionButton(
            key: const ValueKey('ongoing-hang-up'),
            label: call.canSwap ? 'End & swap' : 'End call',
            icon: Icons.call_end_rounded,
            kind: PhoneActionKind.filledCircle,
            tone: PhoneTone.negative,
            onPressed: call.busy
                ? null
                : call.canSwap
                    ? notifier.releaseAndSwap
                    : notifier.endCall),
      ]),
    );
  }
}
