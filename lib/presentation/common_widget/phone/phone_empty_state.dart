import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';

class PhoneEmptyState extends StatelessWidget {
  const PhoneEmptyState(
      {required this.icon,
      required this.title,
      required this.subtitle,
      super.key});
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Center(
          child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 64, color: PhoneTheme.colors(context).scheme.primary),
        const SizedBox(height: PhoneSpace.lg),
        PhoneText(title,
            role: PhoneTextRole.title, textAlign: TextAlign.center),
        const SizedBox(height: PhoneSpace.sm),
        PhoneText(subtitle,
            role: PhoneTextRole.caption,
            tone: PhoneTone.muted,
            textAlign: TextAlign.center),
      ])));
}
