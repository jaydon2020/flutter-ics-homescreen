import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';
import 'phone_avatar.dart';

class PhoneCallerInfo extends StatelessWidget {
  const PhoneCallerInfo(
      {required this.name,
      required this.number,
      this.photo,
      this.icon = Icons.person_rounded,
      this.status,
      this.onTap,
      this.tapLabel,
      this.hint,
      this.large = false,
      this.showStatusDot = false,
      this.animateAvatarGlow = false,
      this.avatarSize = PhoneMetrics.avatar,
      this.tone = PhoneTone.positive,
      super.key});
  final String name, number;
  final IconData icon;
  final String? status, tapLabel, hint;
  final Uint8List? photo;
  final VoidCallback? onTap;
  final bool large, showStatusDot, animateAvatarGlow;
  final double avatarSize;
  final PhoneTone tone;
  @override
  Widget build(BuildContext context) {
    final scale = PhoneMetrics.callGridScale(context);
    final toneColor = PhoneTheme.colors(context).tone(tone);
    final details = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            large ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          if (large) ...[
            SizedBox(
                key: const ValueKey('call-profile-status'),
                height: PhoneMetrics.callProfileStatus * scale,
                child: status == null
                    ? null
                    : Center(
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (showStatusDot) ...[
                          Icon(Icons.circle, size: 12, color: toneColor),
                          const SizedBox(width: PhoneSpace.sm),
                        ],
                        Flexible(
                            child: PhoneText(status!,
                                role: PhoneTextRole.title,
                                tone: tone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center)),
                      ]))),
            const SizedBox(height: PhoneSpace.lg),
          ],
          if (large) ...[
            SizedBox.square(
                key: const ValueKey('call-profile-avatar'),
                dimension: avatarSize,
                child: CallAvatar(
                    photo: photo,
                    icon: icon,
                    size: avatarSize,
                    borderTone: tone,
                    animateGlow: animateAvatarGlow)),
            const SizedBox(height: PhoneSpace.lg)
          ],
          SizedBox(
              key: large ? const ValueKey('call-profile-name') : null,
              height: large ? PhoneMetrics.callProfileName * scale : null,
              child: Align(
                  alignment: large ? Alignment.center : Alignment.centerLeft,
                  child: PhoneText(name.isEmpty ? 'Unknown caller' : name,
                      role: large
                          ? PhoneTextRole.caller
                          : avatarSize >= PhoneMetrics.bannerAvatar
                              ? PhoneTextRole.device
                              : PhoneTextRole.title,
                      tone: PhoneTone.primary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: large ? TextAlign.center : TextAlign.start))),
          const SizedBox(height: PhoneSpace.sm),
          if (!large && status != null)
            Row(children: [
              if (showStatusDot) ...[
                Icon(Icons.circle, size: 10, color: toneColor),
                const SizedBox(width: PhoneSpace.sm),
              ],
              Expanded(
                child: PhoneText(number.isEmpty ? status! : '$status • $number',
                    role: PhoneTextRole.subtitle,
                    tone: tone,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
            ])
          else
            SizedBox(
                key: large ? const ValueKey('call-profile-number') : null,
                height: large ? PhoneMetrics.callProfileNumber * scale : null,
                child: Align(
                    alignment: large ? Alignment.center : Alignment.centerLeft,
                    child: PhoneText(number,
                        role: PhoneTextRole.subtitle,
                        tone: PhoneTone.muted,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign:
                            large ? TextAlign.center : TextAlign.start))),
          if (hint != null) ...[
            const SizedBox(height: PhoneSpace.xs),
            PhoneText(hint!,
                role: PhoneTextRole.caption,
                tone: PhoneTone.muted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis)
          ],
        ]);
    return Semantics(
        button: onTap != null,
        label: onTap != null ? tapLabel : null,
        child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
                padding: const EdgeInsets.symmetric(vertical: PhoneSpace.xs),
                child: large
                    ? details
                    : Row(children: [
                        CallAvatar(
                            photo: photo,
                            icon: icon,
                            size: avatarSize,
                            borderTone: status == null ? null : tone),
                        SizedBox(
                            width: avatarSize >= PhoneMetrics.bannerAvatar
                                ? PhoneSpace.xl
                                : PhoneSpace.lg),
                        Expanded(child: details),
                        if (onTap != null) ...[
                          const SizedBox(width: PhoneSpace.md),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 32,
                            color: PhoneTheme.colors(context)
                                .scheme
                                .onSurfaceVariant,
                          ),
                        ],
                      ]))));
  }
}

String formatPhoneCallDuration(Duration duration) {
  String digits(int value) => value.toString().padLeft(2, '0');
  final time =
      '${digits(duration.inMinutes.remainder(60))}:${digits(duration.inSeconds.remainder(60))}';
  return duration.inHours == 0 ? time : '${digits(duration.inHours)}:$time';
}
