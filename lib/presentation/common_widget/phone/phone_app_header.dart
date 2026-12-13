import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';

class PhoneAppHeader extends StatelessWidget {
  const PhoneAppHeader(
      {required this.icon,
      required this.deviceName,
      required this.ready,
      required this.statusLabel,
      super.key});
  final IconData icon;
  final String deviceName, statusLabel;
  final bool ready;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(PhoneSpace.lg),
      child: LayoutBuilder(
          builder: (context, constraints) => Row(children: [
                Icon(icon,
                    size: 40, color: PhoneTheme.colors(context).scheme.primary),
                const SizedBox(width: PhoneSpace.lg),
                Expanded(
                    child: PhoneText(deviceName,
                        role: PhoneTextRole.device,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis)),
                const SizedBox(width: PhoneSpace.lg),
                ConstrainedBox(
                    constraints:
                        BoxConstraints(maxWidth: constraints.maxWidth * .45),
                    child: Container(
                        decoration:
                            PhoneTheme.deviceBadgeDecoration(context, ready),
                        padding: const EdgeInsets.symmetric(
                            horizontal: PhoneSpace.lg, vertical: PhoneSpace.md),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              ready
                                  ? Icons.bluetooth_connected_rounded
                                  : Icons.bluetooth_disabled_rounded,
                              size: 24,
                              color: PhoneTheme.colors(context).tone(ready
                                  ? PhoneTone.positive
                                  : PhoneTone.muted)),
                          const SizedBox(width: PhoneSpace.sm),
                          Flexible(
                              child: PhoneText(statusLabel,
                                  role: PhoneTextRole.caption,
                                  tone: ready
                                      ? PhoneTone.positive
                                      : PhoneTone.muted,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                        ]))),
              ])));
}
