import 'package:flutter_ics_homescreen/presentation/common_widget/custom_title.dart';
import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_theme_scope.dart';
import 'phone_inline_error.dart';

class PhonePage extends StatelessWidget {
  const PhonePage(
      {required this.title,
      required this.onBack,
      required this.child,
      this.header,
      this.tabs,
      this.search,
      this.error,
      this.onDismissError,
      this.minimumHeight = 0,
      this.semanticStatus,
      super.key});
  final String title;
  final VoidCallback onBack;
  final Widget child;
  final Widget? header, tabs, search;
  final String? error, semanticStatus;
  final VoidCallback? onDismissError;
  final double minimumHeight;
  @override
  Widget build(BuildContext context) => PhoneThemeScope(
      child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context)
              .copyWith(scrollbars: false, overscroll: false),
          child: Column(children: [
                CommonTitle(
                    title: title, hasBackButton: true, onPressed: onBack),
                Expanded(
                    child: LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              key: const ValueKey('phone-page-scroll'),
                              child: SizedBox(
                                height: constraints.maxHeight < minimumHeight
                                    ? minimumHeight
                                    : constraints.maxHeight,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                      left: constraints.maxWidth >=
                                              PhoneMetrics.wide
                                          ? PhoneMetrics.pageLeft
                                          : PhoneSpace.xl,
                                      right: PhoneMetrics.pageRight,
                                      top: PhoneSpace.lg,
                                      bottom: MediaQuery.paddingOf(context)
                                                  .bottom >
                                              0
                                          ? MediaQuery.paddingOf(context).bottom
                                          : PhoneMetrics.dock),
                                  child: Column(children: [
                                    if (semanticStatus != null)
                                      Semantics(
                                          key: const ValueKey('message-status'),
                                          liveRegion: true,
                                          label: semanticStatus,
                                          child: const SizedBox.shrink()),
                                    if (header != null) header!,
                                    if (tabs != null) tabs!,
                                    if (error != null) ...[
                                      const SizedBox(height: PhoneSpace.md),
                                      PhoneInlineError(
                                          message: error!,
                                          onDismiss: onDismissError)
                                    ],
                                    if (search != null) ...[
                                      const SizedBox(height: PhoneSpace.xl),
                                      search!
                                    ],
                                    const SizedBox(height: PhoneSpace.xl),
                                    Expanded(child: child),
                                  ]),
                                ),
                              ),
                            ))),
              ])));
}
