import 'package:flutter/material.dart';
import 'package:flutter_ics_homescreen/core/constants/colors.dart';

class PhoneAppHeader extends StatelessWidget {
  const PhoneAppHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ready,
    required this.statusLabel,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool ready;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        ready ? AGLDemoColors.greenColor : AGLDemoColors.periwinkleColor;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AGLDemoColors.resolutionBlueColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              color: AGLDemoColors.jordyBlueColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AGLDemoColors.periwinkleColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                  size: 19,
                  color: statusColor,
                ),
                const SizedBox(width: 8),
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: AGLDemoColors.backgroundInsetColor.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(28),
        ),
        padding: const EdgeInsets.all(6),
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
                        key: ValueKey('$keyPrefix-${labelOf(value).toLowerCase()}'),
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => onChanged(value),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          alignment: Alignment.center,
                          child: Text(
                            labelOf(value),
                            style: TextStyle(
                              color: value == selected
                                  ? Colors.white
                                  : AGLDemoColors.periwinkleColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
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
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: const TextStyle(
                    color: AGLDemoColors.periwinkleColor,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AGLDemoColors.jordyBlueColor,
                  ),
                  suffixIcon: controller.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            controller.clear();
                            onChanged('');
                          },
                          icon: const Icon(
                            Icons.close_rounded,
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
          const SizedBox(width: 12),
          IconButton(
            tooltip: refreshTooltip,
            constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
            onPressed: refreshing ? null : onRefresh,
            icon: refreshing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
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
                fontWeight: FontWeight.w600,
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
