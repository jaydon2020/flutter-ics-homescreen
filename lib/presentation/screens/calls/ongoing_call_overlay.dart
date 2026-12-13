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
    final contacts = ref.watch(phoneDataProvider.select((p) => p.contacts));
    final participants = call.participants
        .where((participant) =>
            participant.status != CallStatus.idle &&
            participant.status != CallStatus.ended)
        .toList();
    final conference = participants.any((participant) =>
        participant.id == call.activeCallId && participant.multiparty);
    final conferenceCount =
        participants.where((participant) => participant.multiparty).length;
    final bannerParticipants = [
      for (final participant in participants)
        if ((conference && participant.multiparty) ||
            (participant.id != call.activeCallId &&
                participant.status == CallStatus.held))
          participant,
    ];
    final status = call.status == CallStatus.dialing
        ? 'Calling'
        : call.status == CallStatus.held
            ? 'On hold'
            : formatPhoneCallDuration(call.duration);
    return PhoneFloatingBanner(
      key: const ValueKey('ongoing-call-widget'),
      semanticsLabel: conference ? 'Conference call' : 'Ongoing call',
      info: PhoneCallerInfo(
          avatarSize: PhoneMetrics.bannerAvatar,
          key: const ValueKey('return-to-call'),
          name: conference
              ? 'Conference call'
              : call.name.isEmpty
                  ? call.number
                  : call.name,
          number: conference ? '$conferenceCount participants' : call.number,
          status: status,
          showStatusDot: call.status != CallStatus.dialing,
          tone: call.status == CallStatus.dialing
              ? PhoneTone.accent
              : call.status == CallStatus.held
                  ? PhoneTone.warning
                  : PhoneTone.positive,
          photo: conference ? null : call.photo,
          icon: conference
              ? Icons.groups_rounded
              : call.status == CallStatus.held
                  ? Icons.pause_rounded
                  : Icons.call_rounded,
          hint: call.status == CallStatus.held
              ? (conference
                  ? 'Return to held conference'
                  : 'Return to held call')
              : (conference
                  ? 'Return to conference call'
                  : 'Return to active call'),
          tapLabel: 'Return to active call',
          onTap: () => ref.read(appProvider.notifier).update(AppState.phone)),
      actions: SizedBox(
        height: PhoneMetrics.bannerActionHeight,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: PhoneBannerActionButton(
              key: const ValueKey('ongoing-hang-up'),
              label: call.canSwap ? 'End & swap' : 'End call',
              icon: Icons.call_end_rounded,
              tone: PhoneTone.negative,
              onPressed: call.busy
                  ? null
                  : call.canSwap
                      ? notifier.releaseAndSwap
                      : notifier.endCall,
            ),
          ),
          const SizedBox(width: PhoneSpace.lg),
          Expanded(
            child: PhoneBannerActionButton(
              label: call.isMuted ? 'Unmute' : 'Mute',
              icon: call.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
              tone: PhoneTone.warning,
              filled: false,
              selected: call.isMuted,
              toggled: call.isMuted,
              onPressed: call.busy || call.status == CallStatus.dialing
                  ? null
                  : notifier.toggleMute,
            ),
          ),
        ]),
      ),
      extra: bannerParticipants.isEmpty
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < bannerParticipants.length; i++) ...[
                  if (i > 0) const SizedBox(height: PhoneSpace.sm),
                  _ParticipantBannerRow(
                    participant: bannerParticipants[i],
                    photo: matchPhoneContact(
                      contacts,
                      number: bannerParticipants[i].number,
                      name: bannerParticipants[i].name,
                    )?.photo,
                    onTap: () =>
                        ref.read(appProvider.notifier).update(AppState.phone),
                  ),
                ],
              ],
            ),
    );
  }
}

class _ParticipantBannerRow extends StatelessWidget {
  const _ParticipantBannerRow({
    required this.participant,
    required this.onTap,
    this.photo,
  });

  final CallParticipant participant;
  final Uint8List? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = PhoneTheme.colors(context);
    final held = participant.status == CallStatus.held;
    final accent = colors.tone(held ? PhoneTone.warning : PhoneTone.muted);
    final name = participant.name.isNotEmpty
        ? participant.name
        : participant.number.isNotEmpty
            ? participant.number
            : 'Unknown caller';
    final statusLabel = held
        ? (participant.multiparty ? 'Conference on hold' : 'On hold')
        : 'In conference';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: PhoneSpace.md, vertical: PhoneSpace.sm),
          decoration: BoxDecoration(
            color: held ? accent.withValues(alpha: 0.14) : colors.scheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: held
                  ? accent.withValues(alpha: 0.55)
                  : colors.scheme.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              CallAvatar(
                photo: photo,
                size: 36,
                initials:
                    name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
              ),
              const SizedBox(width: PhoneSpace.md),
              Expanded(
                child: RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: PhoneTheme.text(context, PhoneTextRole.subtitle),
                    children: [
                      TextSpan(
                        text: '$name  •  ',
                        style: TextStyle(color: colors.scheme.onSurface),
                      ),
                      TextSpan(
                        text: statusLabel,
                        style: TextStyle(
                          color: held ? accent : colors.scheme.onSurfaceVariant,
                          fontWeight:
                              held ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: PhoneSpace.sm),
              Icon(
                held ? Icons.pause_rounded : Icons.groups_rounded,
                size: 22,
                color: held ? accent : colors.scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
