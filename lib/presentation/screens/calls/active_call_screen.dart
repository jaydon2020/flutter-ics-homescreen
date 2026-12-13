import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';

class ActiveCallScreen extends ConsumerStatefulWidget {
  const ActiveCallScreen({this.onAddCall, super.key});
  final VoidCallback? onAddCall;
  @override
  ConsumerState<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends ConsumerState<ActiveCallScreen> {
  bool _showKeypad = false;
  String _dtmfDigits = '';
  @override
  Widget build(BuildContext context) {
    final call = ref.watch(callStateProvider);
    final deviceName = ref.watch(bluetoothProvider.select((bluetooth) {
      final device = bluetooth.devices
          .where((device) =>
              device.connected && device.address == call.deviceAddress)
          .firstOrNull;
      return device == null
          ? null
          : device.alias.isNotEmpty
              ? device.alias
              : device.name;
    }));
    ref.listen<String?>(callStateProvider.select((c) => c.activeCallId),
        (previous, next) {
      if (previous != next && _dtmfDigits.isNotEmpty) {
        setState(() => _dtmfDigits = '');
      }
    });
    final notifier = ref.read(callStateProvider.notifier);
    final incoming = call.status == CallStatus.incoming;
    final dialing = call.status == CallStatus.dialing;
    final enabled = call.connected && !call.busy;
    final contacts = ref.watch(phoneDataProvider.select((p) => p.contacts));
    final participants = call.participants
        .where((participant) =>
            participant.status != CallStatus.idle &&
            participant.status != CallStatus.ended)
        .toList();
    final conference = !incoming &&
        participants.any((participant) =>
            participant.id == call.activeCallId && participant.multiparty);
    final secondaryParticipants = [
      for (final participant in participants)
        if (conference ||
            (incoming
                ? (participant.status == CallStatus.active ||
                    participant.status == CallStatus.held)
                : participant.id != call.activeCallId))
          participant,
    ];
    final statusTone = dialing
        ? PhoneTone.accent
        : incoming || call.isHeld
            ? PhoneTone.warning
            : PhoneTone.positive;
    final status = switch (call.status) {
      CallStatus.dialing => 'Calling…',
      CallStatus.held => 'On hold',
      CallStatus.incoming =>
        call.hasWaitingCall ? 'Call waiting' : 'Incoming call',
      CallStatus.ended => 'Call ended',
      _ => 'Connected',
    };
    return PhonePage(
      title: 'Phone',
      onBack: () => ref.read(appProvider.notifier).update(AppState.apps),
      header: SizedBox(
          key: const ValueKey('call-device-header'),
          height:
              PhoneMetrics.callDeviceBar * PhoneMetrics.callGridScale(context),
          child: PhoneAppHeader(
              icon: Icons.smartphone_rounded,
              deviceName:
                  deviceName?.isNotEmpty == true ? deviceName! : 'Phone',
              ready: call.connected,
              statusLabel: call.connected ? 'Connected' : 'Disconnected')),
      child: PhoneCallLayout(
        caller: Semantics(
          liveRegion: incoming || dialing,
          child: PhoneCallerInfo(
            large: true,
            showStatusDot:
                !incoming && !dialing && call.status != CallStatus.ended,
            animateAvatarGlow: call.status != CallStatus.ended,
            icon: conference ? Icons.groups_rounded : Icons.person_rounded,
            name: conference ? 'Conference call' : call.name,
            number: conference
                ? '${participants.length} participants'
                : call.number,
            photo: conference ? null : call.photo,
            status: incoming || dialing
                ? status
                : '$status • ${formatPhoneCallDuration(call.duration)}',
            avatarSize: PhoneMetrics.callProfileAvatarSize(context),
            tone: statusTone,
          ),
        ),
        participants: secondaryParticipants.isEmpty
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0;
                      index < secondaryParticipants.length;
                      index++) ...[
                    if (index > 0) const SizedBox(height: PhoneSpace.sm),
                    _ParticipantPill(
                      participant: secondaryParticipants[index],
                      photo: matchPhoneContact(
                        contacts,
                        number: secondaryParticipants[index].number,
                        name: secondaryParticipants[index].name,
                      )?.photo,
                    ),
                  ],
                ],
              ),
        error: call.error == null
            ? null
            : PhoneInlineError(
                message: call.error!, onDismiss: notifier.clearError),
        keypad: !_showKeypad || incoming
            ? null
            : LayoutBuilder(builder: (context, keypadSpace) {
                const headerHeight = 52.0;
                const spacing = PhoneSpace.sm;
                final keyHeight = ((keypadSpace.maxHeight -
                            headerHeight -
                            spacing -
                            3 * PhoneSpace.sm) /
                        4)
                    .clamp(68.0, 108.0);
                return SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(
                      height: headerHeight,
                      child: Row(children: [
                        Expanded(
                          child: PhoneText(
                            _dtmfDigits.isEmpty ? 'Enter digits' : _dtmfDigits,
                            key: const ValueKey('dtmf-digits'),
                            role: PhoneTextRole.title,
                            tone: _dtmfDigits.isEmpty
                                ? PhoneTone.muted
                                : PhoneTone.primary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => setState(() => _showKeypad = false),
                          icon:
                              const Icon(Icons.keyboard_hide_rounded, size: 24),
                          label: const Text('Hide keypad'),
                        ),
                      ]),
                    ),
                    const SizedBox(height: spacing),
                    PhoneKeypad(
                      key: const ValueKey('in-call-keypad'),
                      keyPrefix: 'dtmf-key',
                      keyHeight: keyHeight,
                      onKeyPressed: (digit) {
                        if (ref.read(callStateProvider).busy) return;
                        setState(() => _dtmfDigits += digit);
                        notifier.sendTones(digit);
                      },
                    ),
                  ]),
                );
              }),
        controls: PhoneCallControls(
          firstRow: incoming
              ? const [null, null]
              : [
                  PhoneActionButton(
                      label: call.isMuted ? 'Unmute' : 'Mute',
                      icon: call.isMuted
                          ? Icons.mic_off_rounded
                          : Icons.mic_rounded,
                      kind: PhoneActionKind.utility,
                      tone: PhoneTone.warning,
                      selected: call.isMuted,
                      isToggle: true,
                      onPressed:
                          enabled && !dialing ? notifier.toggleMute : null),
                  PhoneActionButton(
                      label: _showKeypad ? 'Hide keypad' : 'Keypad',
                      tooltip: _showKeypad ? 'Hide keypad' : 'Keypad',
                      icon: Icons.dialpad_rounded,
                      kind: PhoneActionKind.utility,
                      selected: _showKeypad,
                      isToggle: true,
                      onPressed: enabled && !dialing
                          ? () => setState(() => _showKeypad = !_showKeypad)
                          : null),
                ],
          secondRow: [
            if (!incoming && call.canSwap)
              PhoneActionButton(
                  label: 'Swap',
                  icon: Icons.swap_calls_rounded,
                  kind: PhoneActionKind.utility,
                  onPressed: enabled ? notifier.swapCalls : null)
            else if (!incoming && !conference)
              PhoneActionButton(
                  label: call.isHeld ? 'Resume' : 'Hold',
                  icon: call.isHeld
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  kind: PhoneActionKind.utility,
                  tone: PhoneTone.warning,
                  selected: call.isHeld,
                  isToggle: true,
                  onPressed: enabled && !dialing ? notifier.toggleHold : null)
            else
              null,
            if (!incoming && call.canMerge)
              PhoneActionButton(
                  label: 'Merge',
                  icon: Icons.call_merge_rounded,
                  kind: PhoneActionKind.utility,
                  onPressed: enabled ? notifier.createMultiparty : null)
            else if (!incoming && !conference && !call.canSwap)
              PhoneActionButton(
                  label: 'Add call',
                  icon: Icons.add_rounded,
                  kind: PhoneActionKind.utility,
                  onPressed: enabled && !dialing ? widget.onAddCall : null)
            else
              null,
          ],
          waitingHint: incoming && call.hasWaitingCall
              ? PhoneText(
                  callWaitingHint(call),
                  role: PhoneTextRole.caption,
                  tone: PhoneTone.muted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center)
              : null,
          waitingAction: incoming && call.hasActiveCall
              ? PhoneActionButton(
                  key: const ValueKey('call-end-active-answer'),
                  label: answerAndEndCallLabel(call),
                  icon: Icons.phone_forwarded_rounded,
                  kind: PhoneActionKind.secondary,
                  tone: PhoneTone.warning,
                  onPressed: enabled ? notifier.releaseAndAnswer : null)
              : null,
          destructive: PhoneActionButton(
              key: ValueKey(incoming ? 'incoming-decline' : 'call-end-action'),
              label: incoming
                  ? 'Decline'
                  : call.canSwap
                      ? 'End & swap'
                      : 'End call',
              tooltip: incoming ? 'Decline call' : null,
              icon: Icons.call_end_rounded,
              tone: PhoneTone.negative,
              kind: PhoneActionKind.callPrimary,
              onPressed: !enabled
                  ? null
                  : incoming
                      ? notifier.rejectCall
                      : call.canSwap
                          ? notifier.releaseAndSwap
                          : notifier.endCall),
          answer: incoming
              ? PhoneActionButton(
                  key: const ValueKey('incoming-answer'),
                  label: 'Answer',
                  tooltip: 'Answer call',
                  icon: Icons.call_rounded,
                  tone: PhoneTone.positive,
                  kind: PhoneActionKind.callPrimary,
                  onPressed: enabled && !call.requiresReleaseToAnswer
                      ? () {
                          setState(() => _showKeypad = false);
                          notifier.acceptCall();
                        }
                      : null)
              : null,
        ),
      ),
    );
  }
}

class _ParticipantPill extends StatelessWidget {
  const _ParticipantPill({required this.participant, this.photo});
  final CallParticipant participant;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final colors = PhoneTheme.colors(context);
    final name = participant.name.isNotEmpty
        ? participant.name
        : participant.number.isNotEmpty
            ? participant.number
            : 'Unknown caller';
    final statusLabel = switch (participant.status) {
      CallStatus.incoming => 'Incoming',
      CallStatus.held =>
        participant.multiparty ? 'Conference on hold' : 'On hold',
      CallStatus.active =>
        participant.multiparty ? 'In conference' : 'Active',
      CallStatus.dialing => 'Calling…',
      _ => '',
    };
    final accentTone = participant.status == CallStatus.held
        ? PhoneTone.warning
        : participant.status == CallStatus.active && !participant.multiparty
            ? PhoneTone.positive
            : PhoneTone.muted;
    final accentColor = colors.tone(accentTone);
    final tinted = accentTone != PhoneTone.muted;
    return Container(
      padding: const EdgeInsets.fromLTRB(
          PhoneSpace.sm, PhoneSpace.xs, PhoneSpace.lg, PhoneSpace.xs),
      decoration: BoxDecoration(
        color: tinted
            ? accentColor.withValues(alpha: 0.14)
            : colors.scheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: tinted
              ? accentColor.withValues(alpha: 0.55)
              : colors.scheme.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CallAvatar(
            photo: photo,
            size: 36,
            initials: name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
          ),
          const SizedBox(width: PhoneSpace.sm),
          Flexible(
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
                      color:
                          tinted ? accentColor : colors.scheme.onSurfaceVariant,
                      fontWeight: tinted ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
