import 'phone_material.dart';
import 'phone_theme.dart';

/// Utility rows share columns; only primary actions are pinned to the bottom.
class PhoneCallControls extends StatelessWidget {
  const PhoneCallControls(
      {required this.firstRow,
      required this.secondRow,
      required this.destructive,
      this.answer,
      this.waitingAction,
      this.waitingHint,
      super.key})
      : assert(firstRow.length == secondRow.length);
  final List<Widget?> firstRow, secondRow;
  final Widget destructive;
  final Widget? answer, waitingAction, waitingHint;

  double preferredHeight(BuildContext context) =>
      PhoneMetrics.callPrimaryHeight * PhoneMetrics.callGridScale(context);

  Widget _centeredRow(List<Widget> items) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0) const SizedBox(width: PhoneMetrics.callUtilityRowGap),
            SizedBox(
                width: PhoneMetrics.controlWidth,
                child: Center(child: items[index])),
          ],
        ],
      );

  Widget utilities(BuildContext context) {
    final allItems = [...firstRow, ...secondRow].whereType<Widget>().toList();
    if (allItems.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final fourColumns =
            constraints.maxWidth >= PhoneMetrics.callUtilityFourColumnWidth;
        if (fourColumns) {
          return SizedBox(
            key: const ValueKey('call-control-row-1'),
            height: PhoneMetrics.callUtilityCellHeight(context),
            child: _centeredRow(allItems),
          );
        }
        final row1 = firstRow.whereType<Widget>().toList();
        final row2 = secondRow.whereType<Widget>().toList();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (row1.isNotEmpty)
              SizedBox(
                  key: const ValueKey('call-control-row-1'),
                  height: PhoneMetrics.callUtilityCellHeight(context),
                  child: _centeredRow(row1)),
            if (row1.isNotEmpty && row2.isNotEmpty)
              const SizedBox(height: PhoneSpace.lg),
            if (row2.isNotEmpty)
              SizedBox(
                  key: const ValueKey('call-control-row-2'),
                  height: PhoneMetrics.callUtilityCellHeight(context),
                  child: _centeredRow(row2)),
          ],
        );
      },
    );
  }

  Widget? waitingBanner(BuildContext context) {
    if (waitingAction == null && waitingHint == null) return null;
    final scale = PhoneMetrics.callGridScale(context);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (waitingHint != null) ...[
        SizedBox(
            key: const ValueKey('call-waiting-hint-slot'),
            height: PhoneMetrics.callProfileStatus * scale,
            child: Center(child: waitingHint)),
        if (waitingAction != null) const SizedBox(height: PhoneSpace.xs),
      ],
      if (waitingAction != null)
        SizedBox(
            key: const ValueKey('call-waiting-action-slot'),
            height: PhoneMetrics.callWaitingAction * scale,
            width: double.infinity,
            child: Center(child: waitingAction)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final scale = PhoneMetrics.callGridScale(context);
    return SizedBox(
        key: const ValueKey('call-primary-bar'),
        height: PhoneMetrics.callPrimaryHeight * scale,
        width: double.infinity,
        child: answer == null
            ? Center(
                child: SizedBox(
                    key: const ValueKey('call-destructive-slot'),
                    width: PhoneMetrics.callPrimaryWidth,
                    height: double.infinity,
                    child: destructive))
            : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                    child: SizedBox(
                        key: const ValueKey('call-destructive-slot'),
                        child: destructive)),
                const SizedBox(width: PhoneSpace.lg),
                Expanded(
                    child: SizedBox(
                        key: const ValueKey('call-answer-slot'),
                        child: answer)),
              ]));
  }
}
