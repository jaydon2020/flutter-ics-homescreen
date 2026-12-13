import 'phone_material.dart';
import 'phone_theme.dart';

class PhoneCard extends StatelessWidget {
  const PhoneCard(
      {required this.child,
      this.surface = PhoneSurface.card,
      this.padding = const EdgeInsets.all(PhoneSpace.lg),
      this.minHeight = 0,
      this.hovered = false,
      this.focused = false,
      super.key});
  final Widget child;
  final PhoneSurface surface;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final bool hovered, focused;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : PhoneTheme.feedbackDuration,
      curve: PhoneTheme.feedbackCurve,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: padding,
      decoration: PhoneTheme.decoration(context, surface,
          hovered: hovered, focused: focused),
      clipBehavior: Clip.antiAlias,
      child: Material(type: MaterialType.transparency, child: child));
}
