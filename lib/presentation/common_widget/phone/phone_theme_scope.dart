import 'phone_material.dart';
import 'phone_theme.dart';

class PhoneThemeScope extends StatelessWidget {
  const PhoneThemeScope({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      Theme(data: PhoneTheme.data(Theme.of(context)), child: child);
}
