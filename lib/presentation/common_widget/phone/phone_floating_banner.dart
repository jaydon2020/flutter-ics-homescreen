import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_theme_scope.dart';
import 'phone_card.dart';

class PhoneFloatingBanner extends StatelessWidget {
  const PhoneFloatingBanner(
      {required this.info,
      required this.actions,
      this.extra,
      this.semanticsLabel,
      super.key});
  final Widget info, actions;
  final Widget? extra;
  final String? semanticsLabel;
  @override
  Widget build(BuildContext context) => Positioned(
      top: PhoneMetrics.navigationTop + PhoneMetrics.bannerMargin,
      left: PhoneMetrics.bannerMargin,
      right: PhoneMetrics.bannerMargin,
      child: SafeArea(
          child: PhoneThemeScope(
              child: Semantics(
                  explicitChildNodes: true,
                  label: semanticsLabel,
                  child: FocusTraversalGroup(
                    child: ConstrainedBox(
                        constraints: BoxConstraints(
                            maxHeight: (MediaQuery.sizeOf(context).height -
                                    PhoneMetrics.dock -
                                    PhoneMetrics.navigationTop -
                                    2 * PhoneMetrics.bannerMargin)
                                .clamp(PhoneMetrics.hero, double.infinity)),
                        child: SingleChildScrollView(
                            child: PhoneCard(
                                surface: PhoneSurface.banner,
                                child: LayoutBuilder(
                                    builder: (context, constraints) {
                                  final compact = constraints.maxWidth <
                                          PhoneMetrics.bannerWide ||
                                      MediaQuery.textScalerOf(context)
                                              .scale(18) >
                                          27;
                                  return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (compact) ...[
                                          info,
                                          const SizedBox(height: PhoneSpace.lg),
                                          Align(
                                              alignment: Alignment.centerRight,
                                              child: actions)
                                        ] else
                                          Row(children: [
                                            Expanded(child: info),
                                            const SizedBox(
                                                width: PhoneSpace.xl),
                                            actions
                                          ]),
                                        if (extra != null) ...[
                                          const SizedBox(height: PhoneSpace.lg),
                                          extra!
                                        ],
                                      ]);
                                })))),
                  )))));
}
