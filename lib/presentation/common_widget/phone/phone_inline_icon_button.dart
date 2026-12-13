import 'phone_material.dart';
import 'phone_theme.dart';

/// Borderless actions embedded inside an input, rather than a second card.
class PhoneInlineIconButton extends StatelessWidget {
  const PhoneInlineIconButton(
      {required this.label,
      required this.icon,
      required this.onPressed,
      this.busy = false,
      this.tone = PhoneTone.muted,
      super.key});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool busy;
  final PhoneTone tone;

  @override
  Widget build(BuildContext context) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onPressed == null || busy ? () {} : null,
      child: SizedBox.square(
          dimension: PhoneMetrics.searchAction,
          child: IconButton(
            tooltip: label,
            iconSize: PhoneMetrics.searchIcon,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(
                width: PhoneMetrics.searchAction,
                height: PhoneMetrics.searchAction),
            style: PhoneTheme.inlineIconStyle(context, tone),
            onPressed: busy ? null : onPressed,
            icon: busy
                ? SizedBox.square(
                    dimension: PhoneMetrics.searchIcon,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: MediaQuery.disableAnimationsOf(context)
                            ? .5
                            : null))
                : Icon(icon,
                    semanticLabel: label,
                    color: PhoneTheme.colors(context)
                        .tone(tone)
                        .withValues(alpha: onPressed == null ? .4 : 1)),
          )));
}
