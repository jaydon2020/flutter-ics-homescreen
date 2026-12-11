import 'package:flutter_ics_homescreen/export.dart';

import '../../common_widget/voice_assistant_button.dart';
import '../settings/settings_screens/bluetooth/widgets/bluetooth_pairing_request.dart';
// import 'package:media_kit_video/media_kit_video.dart';

// Both backgrounds are authored at the 1080x1920 design resolution. They are
// laid out with Positioned.fill and drawn with BoxFit.cover so they still cover
// the view on a display of a different aspect: a bare Lottie/DecorationImage
// keeps the composition's aspect ratio, which on (say) a 1080x1440 view sizes
// the art to 810x1440 and leaves the right 270px of the Stack empty.
final bkgImageProvider = Provider((ref) {
  return const DecoratedBox(
    decoration: BoxDecoration(
      image: DecorationImage(
        image: AssetImage("assets/BG_Sequence_00000.png"),
        fit: BoxFit.cover,
      ),
    ),
  );
});

final bkgAnimationProvider = Provider((ref) {
  return Lottie.asset(
    'animations/BG-dotwaveform.json',
    fit: BoxFit.cover,
    repeat: true,
  );
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    ref.read(appLauncherProvider).run();
    super.initState();
  }

  @override
  void dispose() {
    // player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, child) {
      final appState = ref.watch(appProvider);
      final bool disableBkgAnimation =
          ref.watch(appConfigProvider).disableBkgAnimation ||
              MediaQuery.disableAnimationsOf(context);
      final bool plainBackground = ref.watch(appConfigProvider).plainBackground;
      return Stack(children: [
        Scaffold(
          key: homeScaffoldKey,
          extendBody: true,
          extendBodyBehindAppBar: true,
          appBar: const CustomTopBar(),
          body: Stack(
            children: [
              if (!disableBkgAnimation)
                Positioned.fill(child: ref.watch(bkgAnimationProvider))
              else if (!plainBackground)
                Positioned.fill(child: ref.watch(bkgImageProvider)),
              FlowBuilder<AppState>(
                state: appState,
                onGeneratePages: onGenerateAppViewPages,
                observers: [
                  HeroController(),
                ],
              ),
              if (appState != AppState.splash)
                Positioned(
                  top: 0,
                  bottom: 0,
                  child: Container(
                      padding: const EdgeInsets.only(left: 8),
                      height: 500,
                      child: const VolumeFanControl()),
                ),
              //   Voice Assistant Button
              if (appState != AppState.splash &&
                  ref.watch(voiceAssistantStateProvider
                      .select((value) => value.isVoiceAssistantEnable)))
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.82,
                  child: Container(
                      padding: const EdgeInsets.only(left: 8),
                      child: const VoiceAssistantButton()),
                ),
              const IncomingCallOverlay(),
              const OngoingCallOverlay(),
            ],
          ),
          bottomNavigationBar:
              appState == AppState.splash ? null : const CustomBottomBar(),
        ),
        const BluetoothPairingRequest(),
      ]);
    });
  }
}
