import 'dart:async';

import 'phone_material.dart';
import 'phone_card.dart';
import 'phone_theme.dart';
import 'phone_text.dart';
import 'phone_inline_icon_button.dart';

class PhoneInlineError extends StatefulWidget {
  const PhoneInlineError({required this.message, this.onDismiss, super.key});
  final String message;
  final VoidCallback? onDismiss;

  @override
  State<PhoneInlineError> createState() => _PhoneInlineErrorState();
}

class _PhoneInlineErrorState extends State<PhoneInlineError> {
  Timer? _dismissTimer;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    _scheduleDismiss();
  }

  @override
  void didUpdateWidget(PhoneInlineError oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message) {
      _hidden = false;
      _scheduleDismiss();
    }
  }

  void _scheduleDismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = Timer(const Duration(seconds: 30), _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    _dismissTimer?.cancel();
    setState(() => _hidden = true);
    widget.onDismiss?.call();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _hidden
      ? const SizedBox.shrink()
      : ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 180),
          child: SingleChildScrollView(
              child: PhoneCard(
                  surface: PhoneSurface.error,
                  child: Semantics(
                      liveRegion: true,
                      child: Row(children: [
                        Icon(Icons.error_outline_rounded,
                            color: PhoneTheme.colors(context).missed),
                        const SizedBox(width: PhoneSpace.md),
                        Expanded(
                            child: PhoneText(widget.message,
                                role: PhoneTextRole.error,
                                tone: PhoneTone.primary)),
                        if (widget.onDismiss != null) ...[
                          const SizedBox(width: PhoneSpace.sm),
                          PhoneInlineIconButton(
                              label: 'Dismiss error',
                              icon: Icons.close_rounded,
                              tone: PhoneTone.primary,
                              onPressed: _dismiss),
                        ],
                      ])))));
}
