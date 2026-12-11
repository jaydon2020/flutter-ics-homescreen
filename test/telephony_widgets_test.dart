import 'dart:ui' show SemanticsAction;

import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/volume_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

class _FakeCallNotifier extends CallStateNotifier {
  _FakeCallNotifier(this.initial);
  final CallState initial;
  int? lastSpeakerVolume;
  final tonesSent = <String>[];
  bool accepted = false;
  bool ended = false;
  bool mutedToggled = false;

  @override
  CallState build() => initial;

  @override
  Future<void> setSpeakerVolume(int volume) async {
    lastSpeakerVolume = volume;
    state = state.copyWith(speakerVolume: volume);
  }

  @override
  Future<void> sendTones(String tones) async {
    tonesSent.add(tones);
  }

  @override
  Future<void> acceptCall() async {
    accepted = true;
  }

  @override
  Future<void> endCall() async {
    ended = true;
  }

  @override
  Future<void> toggleMute() async {
    mutedToggled = true;
    state = state.copyWith(isMuted: !state.isMuted);
  }
}

void main() {
  group(PhoneKeypad, () {
    testWidgets('preserves tap semantics and invokes callbacks for keys',
        (tester) async {
      final pressed = <String>[];
      var longPressedZero = false;
      await tester.pumpApp(
        PhoneKeypad(
          keyPrefix: 'dial',
          onKeyPressed: pressed.add,
          onZeroLongPress: () => longPressedZero = true,
        ),
        surfaceSize: const Size(1080, 1920),
      );
      final semantics = tester.ensureSemantics();
      await tester.pump();

      final starNode = tester.getSemantics(find.bySemanticsLabel('Star').first);
      expect(starNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      starNode.owner!.performAction(starNode.id, SemanticsAction.tap);
      await tester.pump();
      expect(pressed, ['*']);

      await tester.longPress(find.byKey(const ValueKey('dial-0')));
      await tester.pump();
      expect(longPressedZero, isTrue);
      semantics.dispose();
    });
  });

  group(VolumeBar, () {
    testWidgets('exposes call volume tooltips and updates volume via slider',
        (tester) async {
      final notifier = _FakeCallNotifier(
        const CallState.initial().copyWith(
          status: CallStatus.active,
          connected: true,
          speakerVolume: 10,
        ),
      );
      final container = ProviderContainer(
        overrides: [callStateProvider.overrideWith(() => notifier)],
      );
      addTearDown(container.dispose);

      await tester.pumpApp(
        const VolumeBar(),
        container: container,
        surfaceSize: const Size(1080, 1920),
      );
      await tester.pump();

      expect(find.byTooltip('Increase call volume'), findsOneWidget);
      expect(find.byTooltip('Decrease call volume'), findsOneWidget);
      expect(find.byTooltip('Play'), findsOneWidget);

      await tester.tap(find.byTooltip('Increase call volume'));
      await tester.pump();
      expect(notifier.lastSpeakerVolume, 11);

      final slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChanged!(5);
      await tester.pump();
      expect(notifier.lastSpeakerVolume, 5);
    });
  });

  group(ActiveCallScreen, () {
    testWidgets('toggles keypad, sends DTMF tones, and announces errors',
        (tester) async {
      final notifier = _FakeCallNotifier(
        const CallState.initial().copyWith(
          status: CallStatus.active,
          name: 'Alex',
          number: '+601234',
          connected: true,
          activeCallId: '/call/1',
          error: 'Unable to complete call action.',
        ),
      );
      final container = ProviderContainer(
        overrides: [callStateProvider.overrideWith(() => notifier)],
      );
      addTearDown(container.dispose);

      await tester.pumpApp(
        const ActiveCallScreen(),
        container: container,
        surfaceSize: const Size(1080, 1920),
      );
      await tester.pump();

      expect(find.text('Alex'), findsOneWidget);
      expect(find.byTooltip('Mute'), findsOneWidget);
      expect(find.byTooltip('Keypad'), findsOneWidget);
      expect(find.text('Unable to complete call action.'), findsOneWidget);

      await tester.tap(find.byTooltip('Keypad'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('dtmf-key-5')));
      await tester.pump();
      expect(notifier.tonesSent, ['5']);
      expect(tester.takeException(), isNull);
    });
  });

  group(IncomingCallOverlay, () {
    testWidgets('renders incoming call actions without overflow at 2x text',
        (tester) async {
      final notifier = _FakeCallNotifier(
        const CallState.initial().copyWith(
          status: CallStatus.incoming,
          name: 'Jamie',
          number: '+609876',
          connected: true,
          activeCallId: '/call/2',
        ),
      );
      final container = ProviderContainer(
        overrides: [callStateProvider.overrideWith(() => notifier)],
      );
      addTearDown(container.dispose);

      await tester.pumpApp(
        const Stack(children: [IncomingCallOverlay()]),
        container: container,
        surfaceSize: const Size(1080, 1920),
        textScaleFactor: 2.0,
      );
      await tester.pump();

      expect(find.text('Jamie'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('incoming-answer')));
      await tester.pump();
      expect(notifier.accepted, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group(OngoingCallOverlay, () {
    testWidgets('renders active call banner and end-call action cleanly',
        (tester) async {
      final notifier = _FakeCallNotifier(
        const CallState.initial().copyWith(
          status: CallStatus.active,
          name: 'Taylor',
          number: '+605555',
          connected: true,
          activeCallId: '/call/3',
        ),
      );
      final container = ProviderContainer(
        overrides: [callStateProvider.overrideWith(() => notifier)],
      );
      addTearDown(container.dispose);

      await tester.pumpApp(
        const Stack(children: [OngoingCallOverlay()]),
        container: container,
        surfaceSize: const Size(1080, 1920),
      );
      await tester.pump();

      expect(find.text('Taylor'), findsOneWidget);
      await tester.tap(find.byTooltip('End call'));
      await tester.pump();
      expect(notifier.ended, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
