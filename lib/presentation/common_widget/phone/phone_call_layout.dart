import 'dart:math' as math;
import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_call_controls.dart';

/// Every anchor depends only on viewport and text scale, never on call state.
class PhoneCallLayout extends StatelessWidget {
  const PhoneCallLayout(
      {required this.caller,
      required this.controls,
      this.participants,
      this.error,
      this.keypad,
      super.key});
  final Widget caller;
  final PhoneCallControls controls;
  final Widget? participants, error, keypad;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, space) {
        final scale = PhoneMetrics.callGridScale(context);
        final profileHeight = PhoneMetrics.callProfileHeight(context);
        final participantsHeight = PhoneMetrics.callParticipants * scale;
        final utilityHeight =
            2 * PhoneMetrics.callUtilityCellHeight(context) + PhoneSpace.lg;
        final actionHeight =
            controls.preferredHeight(context) + PhoneMetrics.callBottomMargin;
        final minimumBody = profileHeight +
            participantsHeight +
            utilityHeight +
            4 * PhoneSpace.lg;
        final minimumHeight = minimumBody + actionHeight;
        final height = math.max(space.maxHeight, minimumHeight);
        final bodyHeight = height - actionHeight;
        final top = PhoneSpace.sm +
            ((bodyHeight - minimumBody) * .12).clamp(0.0, 32.0).roundToDouble();
        // Use the existing space below the number so errors never resize the keypad.
        final details = Column(mainAxisSize: MainAxisSize.min, children: [
          if (error != null)
            SizedBox(key: const ValueKey('call-error-slot'), child: error),
          if (error != null && participants != null)
            const SizedBox(height: PhoneSpace.sm),
          if (participants != null) participants!,
        ]);
        return SingleChildScrollView(
          key: const ValueKey('call-fixed-grid-scroll'),
          child: SizedBox(
              height: height,
              child: Column(children: [
                SizedBox(
                    height: bodyHeight,
                    child: Column(children: [
                      SizedBox(height: top),
                      SizedBox(
                          key: const ValueKey('call-profile-slot'),
                          height: profileHeight,
                          width: double.infinity,
                          child: caller),
                      const SizedBox(height: PhoneSpace.sm),
                      SizedBox(
                          key: const ValueKey('call-participants-slot'),
                          height: participantsHeight,
                          width: double.infinity,
                          child: Align(
                            alignment: error == null
                                ? Alignment.center
                                : Alignment.topCenter,
                            child: SingleChildScrollView(child: details),
                          )),
                      Expanded(
                          child: SizedBox(
                              key: const ValueKey('call-utilities-slot'),
                              width: double.infinity,
                              child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Padding(
                                      padding: const EdgeInsets.only(
                                          bottom: PhoneSpace.xl),
                                      child: keypad ??
                                          controls.waitingBanner(context) ??
                                          controls.utilities(context))))),
                    ])),
                controls,
                const SizedBox(height: PhoneMetrics.callBottomMargin),
              ])),
        );
      });
}
