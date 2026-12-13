import 'package:flutter_ics_homescreen/core/constants/colors.dart';
import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';
import 'phone_empty_state.dart';

class PhonePaginationFooter extends StatelessWidget {
  const PhonePaginationFooter(
      {required this.limit,
      required this.loading,
      required this.enabled,
      required this.onLoad,
      this.noMatches = false,
      super.key});
  final int limit;
  final bool loading, enabled, noMatches;
  final VoidCallback onLoad;
  @override
  Widget build(BuildContext context) {
    final colors = PhoneTheme.colors(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: PhoneSpace.lg),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (noMatches) ...[
          const PhoneEmptyState(
              icon: Icons.message_rounded,
              title: 'No messages found',
              subtitle: 'No matches in the loaded messages.'),
          const SizedBox(height: PhoneSpace.lg)
        ],
        PhoneText(
            'Showing up to $limit newest messages per folder, regardless of age.',
            role: PhoneTextRole.caption,
            tone: PhoneTone.muted,
            textAlign: TextAlign.center),
        const SizedBox(height: PhoneSpace.lg),
        ElevatedButton(
          key: const ValueKey('load-more-messages'),
          onPressed: enabled && !loading ? onLoad : null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(320, 88),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
            backgroundColor: AGLDemoColors.buttonFillEnabledColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor:
                AGLDemoColors.buttonFillEnabledColor.withValues(alpha: .55),
            disabledForegroundColor: Colors.white.withValues(alpha: .85),
            side: BorderSide(
              color: colors.scheme.primary.withValues(alpha: .5),
            ),
            shape: const StadiumBorder(),
            elevation: 0,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (loading) ...[
              SizedBox.square(
                dimension: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                  value: MediaQuery.disableAnimationsOf(context) ? .5 : null,
                ),
              ),
              const SizedBox(width: PhoneSpace.md),
            ],
            Text(
              loading ? 'Loading...' : 'Load more messages',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
