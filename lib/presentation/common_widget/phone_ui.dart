import 'package:flutter/material.dart';
import 'package:flutter_ics_homescreen/core/constants/colors.dart';

class PhoneAppHeader extends StatelessWidget {
  const PhoneAppHeader({
    required this.icon,
    required this.deviceName,
    required this.ready,
    required this.statusLabel,
    super.key,
  });

  final IconData icon;
  final String? deviceName;
  final bool ready;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        ready ? AGLDemoColors.greenColor : AGLDemoColors.periwinkleColor;
    return LayoutBuilder(builder: (context, constraints) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 80),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AGLDemoColors.resolutionBlueColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: AGLDemoColors.jordyBlueColor, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                deviceName?.trim().isNotEmpty == true
                    ? deviceName!
                    : 'No phone connected',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(width: 16),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * .45),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      ready
                          ? Icons.bluetooth_connected_rounded
                          : Icons.bluetooth_disabled_rounded,
                      size: 24,
                      color: statusColor,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        statusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 16,
                            fontWeight: FontWeight.normal),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class PhoneSegmentedTabs<T> extends StatelessWidget {
  const PhoneSegmentedTabs({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.keyPrefix,
    required this.onChanged,
    super.key,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final String keyPrefix;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 88),
        decoration: BoxDecoration(
          color: AGLDemoColors.backgroundInsetColor.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(28),
        ),
        padding: const EdgeInsets.all(6),
        child: LayoutBuilder(builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: IntrinsicWidth(
                child: Row(
                  children: [
                    for (final value in values)
                      Expanded(
                        child: AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 160),
                          decoration: BoxDecoration(
                            color: value == selected
                                ? AGLDemoColors.buttonFillEnabledColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: Semantics(
                              button: true,
                              selected: value == selected,
                              child: InkWell(
                                key: ValueKey(
                                    '$keyPrefix-${labelOf(value).toLowerCase()}'),
                                borderRadius: BorderRadius.circular(22),
                                onTap: () => onChanged(value),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 76),
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 16),
                                  child: Text(
                                    labelOf(value),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      color: value == selected
                                          ? Colors.white
                                          : AGLDemoColors.periwinkleColor,
                                      fontSize: 22,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      );
}

class PhoneSearchRefreshBar extends StatelessWidget {
  const PhoneSearchRefreshBar({
    required this.controller,
    required this.hintText,
    required this.onTapField,
    required this.onChanged,
    required this.refreshTooltip,
    required this.refreshing,
    required this.onRefresh,
    super.key,
  });

  final TextEditingController controller;
  final String hintText;
  final VoidCallback onTapField;
  final ValueChanged<String> onChanged;
  final String refreshTooltip;
  final bool refreshing;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Semantics(
              label: hintText,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.none,
                showCursor: true,
                enableInteractiveSelection: false,
                onTap: onTapField,
                onChanged: onChanged,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.normal),
                decoration: InputDecoration(
                  constraints: const BoxConstraints(minHeight: 80),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  hintText: hintText,
                  hintStyle: const TextStyle(
                    color: AGLDemoColors.periwinkleColor,
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 64, minHeight: 64),
                  suffixIconConstraints:
                      const BoxConstraints(minWidth: 64, minHeight: 64),
                  prefixIcon: IconButton(
                    tooltip: hintText,
                    onPressed: onTapField,
                    constraints:
                        const BoxConstraints(minWidth: 64, minHeight: 64),
                    icon: const Icon(Icons.search_rounded,
                        size: 32, color: AGLDemoColors.jordyBlueColor),
                  ),
                  suffixIcon: controller.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          constraints:
                              const BoxConstraints(minWidth: 64, minHeight: 64),
                          onPressed: () {
                            controller.clear();
                            onChanged('');
                          },
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 32,
                            color: AGLDemoColors.periwinkleColor,
                          ),
                        ),
                  filled: true,
                  fillColor: AGLDemoColors.gradientBackgroundDarkColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            tooltip: refreshTooltip,
            constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
            onPressed: refreshing ? null : onRefresh,
            icon: refreshing
                ? SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: MediaQuery.disableAnimationsOf(context)
                            ? .5
                            : null),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    color: AGLDemoColors.periwinkleColor,
                    size: 32,
                  ),
          ),
        ],
      );
}

class PhoneEmptyState extends StatelessWidget {
  const PhoneEmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AGLDemoColors.jordyBlueColor, size: 64),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.normal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AGLDemoColors.periwinkleColor,
                fontSize: 16,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      );
}

class PhoneInlineError extends StatelessWidget {
  const PhoneInlineError({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.only(left: 16),
        decoration: BoxDecoration(
          color: AGLDemoColors.redProgressStrokeColor.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AGLDemoColors.redProgressStrokeColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
}

class PhoneScrollView extends StatefulWidget {
  const PhoneScrollView({
    required this.itemCount,
    required this.builder,
    this.controller,
    super.key,
  });

  final int itemCount;
  final ScrollController? controller;
  final Widget Function(BuildContext, ScrollController) builder;

  @override
  State<PhoneScrollView> createState() => _PhoneScrollViewState();
}

class _PhoneScrollViewState extends State<PhoneScrollView> {
  ScrollController? _ownedController;

  ScrollController get _controller =>
      widget.controller ?? (_ownedController ??= ScrollController());

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: LayoutBuilder(
          builder: (context, constraints) => RawScrollbar(
            controller: _controller,
            thickness: 32,
            thumbVisibility: widget.itemCount * 136 > constraints.maxHeight,
            interactive: true,
            thumbColor: AGLDemoColors.periwinkleColor,
            radius: const Radius.circular(10),
            minThumbLength: 60,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false, overscroll: false),
              child: widget.builder(context, _controller),
            ),
          ),
        ),
      );
}

Future<String?> showPhoneNumberPickerDialog({
  required BuildContext context,
  required String title,
  required List<String> numbers,
  required IconData headerIcon,
  required IconData itemIcon,
  Color itemIconColor = AGLDemoColors.jordyBlueColor,
}) =>
    showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AGLDemoColors.periwinkleColor.withValues(alpha: 0.25),
                  AGLDemoColors.periwinkleColor,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 16,
                  offset: const Offset(1, 2),
                ),
              ],
            ),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AGLDemoColors.gradientBackgroundDarkColor,
                borderRadius: BorderRadius.circular(27),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 24,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                        colors: [
                          AGLDemoColors.jordyBlueColor.withValues(alpha: 0.15),
                          AGLDemoColors.jordyBlueColor.withValues(alpha: 0),
                        ],
                      ),
                      border: Border(
                        bottom: BorderSide(
                          color: AGLDemoColors.jordyBlueColor
                              .withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          headerIcon,
                          color: AGLDemoColors.jordyBlueColor,
                          size: 32,
                        ),
                        const SizedBox(width: 14),
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(28, 20, 28, 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final number in numbers) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AGLDemoColors.resolutionBlueColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AGLDemoColors.jordyBlueColor
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => Navigator.pop(context, number),
                                  child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(minHeight: 68),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 22,
                                        vertical: 16,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            itemIcon,
                                            color: itemIconColor,
                                            size: 26,
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Text(
                                              number,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 22,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      border: Border(
                        top: BorderSide(
                          color: AGLDemoColors.periwinkleColor
                              .withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(64),
                        foregroundColor: AGLDemoColors.periwinkleColor,
                        side: const BorderSide(
                          color: AGLDemoColors.periwinkleColor,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
