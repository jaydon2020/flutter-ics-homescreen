import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_interactive_card.dart';
import 'phone_text.dart';

/// One adaptive row for recents, contacts, keypad suggestions and conversations.
/// The whole card responds to its existing action; trailing buttons stay independent.
class PhoneListTile extends StatelessWidget {
  const PhoneListTile(
      {required this.leading,
      required this.title,
      required this.subtitle,
      this.metadata,
      this.statusIcon,
      this.statusLabel,
      this.tone = PhoneTone.primary,
      this.onTap,
      this.actions = const [],
      this.unreadCount = 0,
      super.key});
  final Widget leading;
  final String title, subtitle;
  final String? metadata, statusLabel;
  final IconData? statusIcon;
  final PhoneTone tone;
  final VoidCallback? onTap;
  final List<Widget> actions;
  final int unreadCount;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final inlineMetadata = constraints.maxWidth >= PhoneMetrics.wide &&
            MediaQuery.textScalerOf(context).scale(16) <= 24;
        return PhoneInteractiveCard(
            onTap: onTap,
            minHeight: PhoneMetrics.row,
            child: Row(children: [
              Expanded(
                  child: Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: PhoneSpace.sm),
                      child: Row(children: [
                        Stack(clipBehavior: Clip.none, children: [
                          leading,
                          if (unreadCount > 0)
                            Positioned(
                                top: -4,
                                right: -4,
                                child: Semantics(
                                    label: '$unreadCount unread messages',
                                    child: ExcludeSemantics(
                                      child: Container(
                                        constraints: const BoxConstraints(
                                            minWidth: 28, minHeight: 28),
                                        padding: PhoneMetrics.badgePadding,
                                        alignment: Alignment.center,
                                        decoration:
                                            PhoneTheme.unreadBadgeDecoration(
                                                context),
                                        child: PhoneText(
                                          unreadCount > 99
                                              ? '99+'
                                              : '$unreadCount',
                                          role: PhoneTextRole.badge,
                                        ),
                                      ),
                                    ))),
                        ]),
                        const SizedBox(width: PhoneSpace.lg),
                        Expanded(
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              PhoneText(title,
                                  role: PhoneTextRole.section,
                                  tone: tone,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: PhoneSpace.xs),
                              Row(children: [
                                if (statusIcon != null) ...[
                                  Icon(statusIcon,
                                      semanticLabel: statusLabel,
                                      size: 24,
                                      color: PhoneTheme.colors(context)
                                          .tone(tone)),
                                  const SizedBox(width: PhoneSpace.sm)
                                ],
                                Expanded(
                                    child: PhoneText(subtitle,
                                        role: PhoneTextRole.subtitle,
                                        tone: PhoneTone.muted,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis)),
                              ]),
                              if (metadata != null && !inlineMetadata) ...[
                                const SizedBox(height: PhoneSpace.sm),
                                PhoneText(metadata!,
                                    role: PhoneTextRole.caption,
                                    tone: PhoneTone.muted,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis)
                              ],
                            ])),
                      ]))),
              if (metadata != null && inlineMetadata) ...[
                const SizedBox(width: PhoneSpace.lg),
                PhoneText(metadata!,
                    role: PhoneTextRole.caption, tone: PhoneTone.muted)
              ],
              for (final action in actions) ...[
                const SizedBox(width: PhoneSpace.md),
                action
              ],
            ]));
      });
}
