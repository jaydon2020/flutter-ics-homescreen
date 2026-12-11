import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/screens/calls/call_avatar.dart';

/// Full-width, glanceable incoming-call banner.
class IncomingCallOverlay extends ConsumerWidget {
  const IncomingCallOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(callStateProvider);
    if (call.status != CallStatus.incoming) return const SizedBox.shrink();

    final notifier = ref.read(callStateProvider.notifier);
    return Positioned(
      top: 8,
      left: 12,
      right: 12,
      child: SafeArea(
        child: FocusTraversalGroup(
          child: Semantics(
            explicitChildNodes: true,
            label: call.hasWaitingCall ? 'Call waiting' : 'Incoming call',
            child: Material(
          color: Colors.transparent,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 600;
              return Container(
                key: const ValueKey('incoming-call-banner'),
                constraints: BoxConstraints(
                  minHeight: call.hasWaitingCall ? 200 : 132,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 22,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: [0, 0.5, 1],
                    colors: [
                      Colors.black,
                      AGLDemoColors.gradientBackgroundDarkColor,
                      Colors.black,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.55),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        _NotifierAction(
                            label: 'Decline',
                            icon: Icons.call_end_rounded,
                            color: AGLDemoColors.redProgressStrokeColor,
                            compact: compact,
                            onPressed: call.busy ? null : notifier.rejectCall,
                          ),
                          Expanded(
                            child: Center(
                              child: _CallerDetails(
                                call: call,
                                compact: compact,
                              ),
                            ),
                          ),
                          _NotifierAction(
                            label: 'Answer',
                            icon: Icons.call_rounded,
                            color: AGLDemoColors.greenColor,
                            compact: compact,
                            darkForeground: true,
                            onPressed: call.busy
                                ? null
                                : call.hasWaitingCall
                                    ? notifier.holdAndAnswer
                                    : notifier.acceptCall,
                          ),
                        ],
                      ),
                    if (call.hasWaitingCall) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: compact ? double.infinity : 320,
                        child: OutlinedButton.icon(
                          key: const ValueKey('incoming-end-other-answer'),
                          onPressed:
                              call.busy ? null : notifier.releaseAndAnswer,
                          icon: const Icon(Icons.phone_forwarded_rounded),
                          label: const Text('Answer and end other call'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            foregroundColor:
                                AGLDemoColors.redProgressStrokeColor,
                            backgroundColor: AGLDemoColors
                                .redProgressStrokeColor
                                .withValues(alpha: 0.12),
                            side: BorderSide(
                              color: call.busy
                                  ? AGLDemoColors.redProgressStrokeColor
                                      .withValues(alpha: 0.3)
                                  : AGLDemoColors.redProgressStrokeColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (call.error != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          call.error!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
          ),
        ),
      ),
    );
  }
}

class _CallerDetails extends StatelessWidget {
  const _CallerDetails({required this.call, required this.compact});

  final CallState call;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          call.name.isEmpty ? 'Unknown caller' : call.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: compact ? 18 : 24,
            height: 1.1,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          compact ? call.number : 'Incoming call  •  ${call.number}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: compact ? 12 : 15,
            color: AGLDemoColors.periwinkleColor.withValues(alpha: 0.8),
          ),
        ),
      ],
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CallAvatar(
          photo: call.photo,
          size: compact ? 44 : 64,
          iconSize: compact ? 26 : 38,
        ),
        SizedBox(width: compact ? 8 : 18),
        Flexible(child: details),
      ],
    );
  }
}

class _NotifierAction extends StatelessWidget {
  const _NotifierAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.compact,
    required this.onPressed,
    this.darkForeground = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool compact;
  final VoidCallback? onPressed;
  final bool darkForeground;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: label.replaceAll('\n', ' '),
        child: InkWell(
          key: ValueKey('incoming-${label.toLowerCase()}'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: compact ? 72 : 112,
                minHeight: 88,
              ),
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: compact ? 50 : 58,
                height: compact ? 50 : 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      onPressed == null ? color.withValues(alpha: 0.3) : color,
                ),
                child: Icon(
                  icon,
                  size: compact ? 23 : 27,
                  color: darkForeground
                      ? AGLDemoColors.backgroundInsetColor
                      : Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.fade,
                style: TextStyle(
                  height: 1.05,
                  fontSize: compact ? 10 : 12,
                  color: onPressed == null
                      ? AGLDemoColors.periwinkleColor.withValues(alpha: 0.35)
                      : AGLDemoColors.periwinkleColor,
                ),
              ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}
