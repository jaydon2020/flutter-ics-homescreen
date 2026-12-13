import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_theme_scope.dart';
import 'phone_interactive_card.dart';
import 'phone_inline_icon_button.dart';

class PhoneSearchRefreshBar extends StatefulWidget {
  const PhoneSearchRefreshBar(
      {required this.controller,
      required this.hintText,
      required this.onTapField,
      required this.onChanged,
      required this.refreshTooltip,
      required this.refreshing,
      required this.onRefresh,
      super.key});
  final TextEditingController controller;
  final String hintText, refreshTooltip;
  final VoidCallback onTapField;
  final ValueChanged<String> onChanged;
  final bool refreshing;
  final VoidCallback? onRefresh;
  @override
  State<PhoneSearchRefreshBar> createState() => _PhoneSearchRefreshBarState();
}

class _PhoneSearchRefreshBarState extends State<PhoneSearchRefreshBar> {
  final _fieldFocus = FocusNode();

  @override
  void dispose() {
    _fieldFocus.dispose();
    super.dispose();
  }

  void _activateField() {
    _fieldFocus.requestFocus();
    widget.onTapField();
  }

  @override
  Widget build(BuildContext context) => PhoneThemeScope(
      child: Builder(
          builder: (context) => PhoneInteractiveCard(
              onTap: _activateField,
              canRequestFocus: false,
              surface: PhoneSurface.inset,
              padding: const EdgeInsets.only(right: PhoneMetrics.searchEndInset),
              minHeight: PhoneMetrics.inputHeight,
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                        padding: const EdgeInsets.only(
                            left: PhoneSpace.lg, right: PhoneSpace.md),
                        child: ExcludeSemantics(
                            child: Icon(Icons.search_rounded,
                                size: PhoneMetrics.searchIcon,
                                color: PhoneTheme.colors(context)
                                    .scheme
                                    .onSurfaceVariant))),
                    Expanded(
                        child: Semantics(
                            label: widget.hintText,
                            child: ValueListenableBuilder<TextEditingValue>(
                                valueListenable: widget.controller,
                                builder: (context, value, _) => TextField(
                                      controller: widget.controller,
                                      focusNode: _fieldFocus,
                                      keyboardType: TextInputType.none,
                                      showCursor: true,
                                      enableInteractiveSelection: false,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      contextMenuBuilder: (_, __) =>
                                          const SizedBox.shrink(),
                                      onTap: widget.onTapField,
                                      onChanged: widget.onChanged,
                                      style: PhoneTheme.text(
                                          context, PhoneTextRole.section),
                                      decoration: PhoneTheme.searchDecoration(
                                              context,
                                              hintText: widget.hintText,
                                              suffixIcon: value.text.isEmpty
                                                  ? null
                                                  : PhoneInlineIconButton(
                                                      label: 'Clear search',
                                                      icon: Icons.close_rounded,
                                                      onPressed: () {
                                                        widget.controller
                                                            .clear();
                                                        widget.onChanged('');
                                                      }))
                                          .copyWith(
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    )))),
                    PhoneInlineIconButton(
                        label: widget.refreshTooltip,
                        icon: Icons.refresh_rounded,
                        onPressed: widget.onRefresh,
                        busy: widget.refreshing),
                  ]))));
}
