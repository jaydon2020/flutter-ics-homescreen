import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';

class PhoneActionButton extends StatelessWidget {
  const PhoneActionButton(
      {required this.label,
      required this.onPressed,
      this.icon,
      this.kind = PhoneActionKind.icon,
      this.tone = PhoneTone.accent,
      this.selected = false,
      this.isToggle = false,
      this.busy = false,
      this.tooltip,
      this.showTooltip = true,
      super.key});
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final PhoneActionKind kind;
  final PhoneTone tone;
  final bool selected, isToggle, busy, showTooltip;
  final String? tooltip;
  @override
  Widget build(BuildContext context) {
    final graphic = busy
        ? SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(
                color: kind == PhoneActionKind.filledCircle
                    ? PhoneTheme.colors(context).scheme.onSecondaryContainer
                    : null,
                value: MediaQuery.disableAnimationsOf(context) ? .5 : null))
        : Icon(icon,
            size: switch (kind) {
              PhoneActionKind.hero => 40,
              PhoneActionKind.utility => PhoneMetrics.callUtilityIcon,
              PhoneActionKind.callPrimary => PhoneMetrics.searchIcon,
              PhoneActionKind.icon ||
              PhoneActionKind.filledCircle =>
                PhoneMetrics.listIcon,
              _ => 32,
            });
    Widget button;
    if (kind == PhoneActionKind.icon || kind == PhoneActionKind.circle) {
      button = SizedBox.square(
          dimension: kind == PhoneActionKind.circle
              ? PhoneMetrics.action
              : PhoneMetrics.listAction,
          child: ElevatedButton(
              onPressed: busy ? null : onPressed,
              style: PhoneTheme.iconStyle(context, tone, selected,
                  control: kind == PhoneActionKind.circle),
              child: Semantics(
                  label: label,
                  toggled: isToggle ? selected : null,
                  child: graphic)));
      if (kind == PhoneActionKind.circle) {
        button = SizedBox(
            width: PhoneMetrics.controlWidth,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              button,
              const SizedBox(height: PhoneSpace.sm),
              ExcludeSemantics(
                  child: PhoneText(label,
                      role: PhoneTextRole.label,
                      tone: selected ? tone : PhoneTone.muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center))
            ]));
      }
    } else if (kind == PhoneActionKind.filledCircle) {
      button = SizedBox.square(
          dimension: PhoneMetrics.replyAction,
          child: ElevatedButton(
              onPressed: busy ? null : onPressed,
              style: PhoneTheme.filledIconStyle(context, tone),
              child: Semantics(
                  label: label,
                  toggled: isToggle ? selected : null,
                  child: graphic)));
    } else if (kind == PhoneActionKind.utility) {
      button = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(
            dimension: PhoneMetrics.callUtility,
            child: ElevatedButton(
                onPressed: busy ? null : onPressed,
                style: PhoneTheme.iconStyle(context, tone, selected,
                    control: true),
                child: Semantics(
                    label: label,
                    toggled: isToggle ? selected : null,
                    child: graphic))),
        const SizedBox(height: PhoneSpace.sm),
        ExcludeSemantics(
            child: PhoneText(label,
                role: PhoneTextRole.utility,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                tone: onPressed == null
                    ? PhoneTone.muted
                    : (tone == PhoneTone.positive || tone == PhoneTone.negative
                        ? PhoneTone.onAction
                        : PhoneTone.primary))),
      ]);
    } else {
      button = ElevatedButton(
          onPressed: busy ? null : onPressed,
          style: PhoneTheme.actionStyle(context, tone, kind),
          child: kind == PhoneActionKind.hero
              ? Column(mainAxisSize: MainAxisSize.min, children: [
                  graphic,
                  const SizedBox(height: PhoneSpace.sm),
                  PhoneText(label,
                      role: PhoneTextRole.button,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      tone: onPressed == null
                          ? PhoneTone.muted
                          : (tone == PhoneTone.positive ||
                                  tone == PhoneTone.negative
                              ? PhoneTone.onAction
                              : PhoneTone.primary))
                ])
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null || busy) ...[
                    graphic,
                    const SizedBox(width: PhoneSpace.md)
                  ],
                  Flexible(
                      child: PhoneText(label,
                          role: kind == PhoneActionKind.secondary
                              ? PhoneTextRole.secondary
                              : kind == PhoneActionKind.callPrimary
                                  ? PhoneTextRole.primaryAction
                                  : PhoneTextRole.label,
                          maxLines:
                              kind == PhoneActionKind.callPrimary ? 2 : null,
                          overflow: kind == PhoneActionKind.callPrimary
                              ? TextOverflow.ellipsis
                              : null,
                          tone: onPressed == null
                              ? PhoneTone.muted
                              : (tone == PhoneTone.positive ||
                                      tone == PhoneTone.negative
                                  ? PhoneTone.onAction
                                  : PhoneTone.primary),
                          textAlign: TextAlign.center))
                ]));
    }
    if (onPressed == null || busy) {
      button = GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () {},
          child: button);
    }
    return showTooltip
        ? Tooltip(message: tooltip ?? label, child: button)
        : button;
  }
}
