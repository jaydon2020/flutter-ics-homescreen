import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/screens/calls/call_avatar.dart';

class ActiveCallScreen extends ConsumerStatefulWidget {
  const ActiveCallScreen({super.key});

  @override
  ConsumerState<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends ConsumerState<ActiveCallScreen> {
  bool _showKeypad = false;
  String _dtmfDigits = '';

  String _formatDuration(Duration duration) {
    String digits(int value) => value.toString().padLeft(2, '0');
    final time =
        '${digits(duration.inMinutes.remainder(60))}:'
        '${digits(duration.inSeconds.remainder(60))}';
    return duration.inHours == 0 ? time : '${digits(duration.inHours)}:$time';
  }

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(callStateProvider);
    ref.listen<String?>(
      callStateProvider.select((c) => c.activeCallId),
      (previous, next) {
        if (previous != next && _dtmfDigits.isNotEmpty) {
          setState(() => _dtmfDigits = '');
        }
      },
    );
    final notifier = ref.read(callStateProvider.notifier);
    final incoming = call.status == CallStatus.incoming;
    final showKeypad = _showKeypad && !incoming;
    final status = switch (call.status) {
      CallStatus.dialing => 'Calling',
      CallStatus.held => 'On hold',
      CallStatus.incoming =>
        call.hasWaitingCall ? 'Call waiting' : 'Incoming call',
      CallStatus.ended => 'Call ended',
      _ => 'Connected',
    };
    final accent = call.isHeld
        ? AGLDemoColors.yellowColor
        : AGLDemoColors.jordyBlueColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final leftPadding = constraints.maxWidth >= 700 ? 120.0 : 28.0;
        final stage = ConstrainedBox(
          key: const ValueKey('in-call-keypad-space'),
          constraints: const BoxConstraints(minHeight: 488),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(
                excluding: showKeypad,
                child: AnimatedOpacity(
                  opacity: showKeypad ? 0 : 1,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CallAvatar(
                        photo: call.photo,
                        size: 144,
                        iconSize: 76,
                        backgroundColor: accent.withValues(alpha: 0.1),
                        borderColor: accent.withValues(alpha: 0.42),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        call.name.isEmpty ? 'Unknown caller' : call.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        call.number,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          color: AGLDemoColors.periwinkleColor.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        call.status == CallStatus.dialing || incoming
                            ? status
                            : '$status  •  ${_formatDuration(call.duration)}',
                        key: const ValueKey('call-status'),
                        style: TextStyle(
                          color: accent,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IgnorePointer(
                ignoring: !showKeypad,
                child: ExcludeFocus(
                  excluding: !showKeypad,
                  child: ExcludeSemantics(
                    excluding: !showKeypad,
                    child: AnimatedOpacity(
                      opacity: showKeypad ? 1 : 0,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 160),
                      curve: Curves.easeOutCubic,
                      child: _buildKeypad(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
        final actions = Column(
          key: const ValueKey('in-call-controls'),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 24,
              runSpacing: 16,
              children: [
                if (incoming) ...[
                  _CallAction(
                    icon: Icons.call_rounded,
                    label: 'Answer',
                    fillColor: AGLDemoColors.greenColor,
                    onPressed: () {
                      setState(() => _showKeypad = false);
                      notifier.acceptCall();
                    },
                  ),
                  _CallAction(
                    icon: Icons.call_end_rounded,
                    label: 'Reject',
                    fillColor: AGLDemoColors.redProgressStrokeColor,
                    onPressed: () {
                      setState(() => _showKeypad = false);
                      notifier.rejectCall();
                    },
                  ),
                ] else ...[
                  _CallAction(
                    icon: call.isMuted
                        ? Icons.mic_off_rounded
                        : Icons.mic_rounded,
                    label: call.isMuted ? 'Unmute' : 'Mute',
                    selected: call.isMuted,
                    isToggle: true,
                    selectedColor: AGLDemoColors.yellowColor,
                    onPressed: notifier.toggleMute,
                  ),
                  _CallAction(
                    icon: Icons.dialpad_rounded,
                    label: _showKeypad ? 'Hide keypad' : 'Keypad',
                    selected: _showKeypad,
                    isToggle: true,
                    onPressed: () =>
                        setState(() => _showKeypad = !_showKeypad),
                  ),
                  if (call.canSwap)
                    _CallAction(
                      icon: Icons.swap_calls_rounded,
                      label: 'Swap',
                      onPressed: notifier.swapCalls,
                    ),
                  if (call.canMerge)
                    _CallAction(
                      icon: Icons.call_merge_rounded,
                      label: 'Merge',
                      onPressed: notifier.createMultiparty,
                    ),
                ],
              ],
            ),
            if (call.error != null) ...[
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AGLDemoColors.redProgressStrokeColor.withValues(
                    alpha: .14,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    call.error!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
            if (!incoming) ...[
              const SizedBox(height: 20),
              _CallAction(
                icon: Icons.call_end_rounded,
                label: call.canSwap ? 'End & swap' : 'End call',
                fillColor: AGLDemoColors.redProgressStrokeColor,
                onPressed:
                    call.canSwap ? notifier.releaseAndSwap : notifier.endCall,
              ),
            ],
          ],
        );
        final controls = Column(
          mainAxisSize: MainAxisSize.min,
          children: [stage, const SizedBox(height: 24), actions],
        );

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            leftPadding,
            20,
            constraints.maxWidth >= 700 ? 72 : 28,
            160,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 980,
                minHeight: constraints.maxHeight > 180
                    ? constraints.maxHeight - 180
                    : 0,
              ),
              child: Center(child: controls),
            ),
          ),
        );
      },
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        SizedBox(
          height: 48,
          width: double.infinity,
          child: _dtmfDigits.isEmpty
              ? const SizedBox.shrink()
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _dtmfDigits,
                    key: const ValueKey('dtmf-digits'),
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 3,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 16),
        PhoneKeypad(
          key: const ValueKey('in-call-keypad'),
          keyPrefix: 'dtmf-key',
          onKeyPressed: (digit) {
            if (ref.read(callStateProvider).busy) return;
            setState(() => _dtmfDigits += digit);
            ref.read(callStateProvider.notifier).sendTones(digit);
          },
        ),
      ],
    );
  }
}

class _CallAction extends ConsumerWidget {
  const _CallAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.isToggle = false,
    this.selectedColor = AGLDemoColors.jordyBlueColor,
    this.fillColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool selected;
  final bool isToggle;
  final Color selectedColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(callStateProvider);
    final enabled = call.connected && !call.busy;
    final color = fillColor ?? selectedColor;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 104),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: label,
            toggled: isToggle ? selected : null,
            child: Tooltip(
              message: label,
              child: SizedBox.square(
                dimension: 96,
                child: ElevatedButton(
                  onPressed: enabled ? onPressed : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        fillColor ??
                        (selected
                            ? color.withValues(alpha: 0.24)
                            : AGLDemoColors.resolutionBlueColor),
                    foregroundColor: fillColor == null && !selected
                        ? Colors.white
                        : fillColor == null
                        ? color
                        : Colors.white,
                    elevation: fillColor == null ? 0 : 3,
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                    side: fillColor == null
                        ? BorderSide(
                            color: selected
                                ? color
                                : AGLDemoColors.jordyBlueColor.withValues(
                                    alpha: 0.22,
                                  ),
                          )
                        : BorderSide.none,
                  ),
                  child: Icon(icon, size: 57),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                color: selected
                    ? color
                    : AGLDemoColors.periwinkleColor.withValues(alpha: 0.86),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
