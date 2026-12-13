import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_card.dart';

/// One hover/focus surface, with ripple bounds that include the card padding.
class PhoneInteractiveCard extends StatefulWidget {
  const PhoneInteractiveCard(
      {required this.child,
      this.onTap,
      this.surface = PhoneSurface.card,
      this.padding = const EdgeInsets.all(PhoneSpace.lg),
      this.minHeight = 0,
      this.canRequestFocus = true,
      this.focused = false,
      super.key});
  final Widget child;
  final VoidCallback? onTap;
  final PhoneSurface surface;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final bool canRequestFocus, focused;

  @override
  State<PhoneInteractiveCard> createState() => _PhoneInteractiveCardState();
}

class _PhoneInteractiveCardState extends State<PhoneInteractiveCard> {
  final _focusNode = FocusNode(canRequestFocus: false);
  bool _hovered = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
        focusNode: _focusNode,
        onFocusChange: (_) => setState(() {}),
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: PhoneCard(
            surface: widget.surface,
            padding: EdgeInsets.zero,
            minHeight: widget.minHeight,
            hovered: _hovered,
            focused: widget.focused || _focusNode.hasFocus,
            child: InkWell(
              onTap: widget.onTap,
              // Informational cards still provide press feedback without a fake action.
              onTapDown: widget.onTap == null ? (_) {} : null,
              mouseCursor: widget.onTap == null
                  ? MouseCursor.defer
                  : SystemMouseCursors.click,
              canRequestFocus: widget.canRequestFocus && widget.onTap != null,
              excludeFromSemantics:
                  !widget.canRequestFocus || widget.onTap == null,
              borderRadius: PhoneTheme.cardRadius(widget.surface),
              hoverColor: PhoneTheme.transparent,
              focusColor: PhoneTheme.transparent,
              highlightColor: PhoneTheme.feedbackColor(context),
              splashColor: PhoneTheme.feedbackColor(context),
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      );
}
