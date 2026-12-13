import 'package:flutter_ics_homescreen/core/constants/colors.dart';
import 'phone_material.dart';

class PhoneScrollView extends StatefulWidget {
  const PhoneScrollView(
      {required this.itemCount,
      required this.builder,
      this.controller,
      super.key});
  final int itemCount;
  final ScrollController? controller;
  final Widget Function(BuildContext, ScrollController) builder;
  @override
  State<PhoneScrollView> createState() => _PhoneScrollViewState();
}

class _PhoneScrollViewState extends State<PhoneScrollView> {
  ScrollController? _ownedController;
  bool _hasOverflow = false;
  ScrollController get _controller =>
      widget.controller ?? (_ownedController ??= ScrollController());

  void _syncOverflow() {
    if (!mounted || !_controller.hasClients) return;
    final overflow = _controller.position.maxScrollExtent > 0;
    if (overflow != _hasOverflow) {
      setState(() => _hasOverflow = overflow);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncOverflow());
  }

  @override
  void didUpdateWidget(covariant PhoneScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount != widget.itemCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncOverflow());
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        final overflow = notification.metrics.maxScrollExtent > 0;
        if (overflow != _hasOverflow) {
          setState(() => _hasOverflow = overflow);
        }
        return false;
      },
      child: RawScrollbar(
        controller: _controller,
        thickness: 32,
        thumbVisibility: _hasOverflow,
        interactive: true,
        thumbColor: AGLDemoColors.periwinkleColor,
        radius: const Radius.circular(10),
        minThumbLength: 60,
        child: Padding(
          padding: const EdgeInsets.only(right: 44),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false, overscroll: false),
            child: widget.builder(context, _controller),
          ),
        ),
      ),
    );
  }
}
