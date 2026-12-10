import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ics_homescreen/export.dart';
import 'package:bluez_obex_native/bluez_obex_native.dart' hide BlueZDevice;

class _Messages extends MessageNotifier {
  _Messages(this.initial);
  final MessagesState initial;
  @override
  MessagesState build() => initial;
  @override
  void connect() {}
}

void main() {
  for (final spec in [
    (1080.0, 1920.0, 1.0),
    (1080.0, 1440.0, 1.0),
    (1920.0, 1080.0, 1.0),
    (1080.0, 1920.0, 2.0),
    (1080.0, 1440.0, 2.0)
  ]) {
    testWidgets('MAP UI ${spec.$1}x${spec.$2} text ${spec.$3}', (tester) async {
      tester.view.physicalSize = Size(spec.$1, spec.$2);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const thread = MessageThread(
          id: '1234',
          address: '+60123456789',
          name: 'Alex Morgan',
          messages: [
            MessageItem(
                props: BlueZObexMessageProps(
                    objectPath: '/inbox/1',
                    senderAddress: '1234',
                    timestamp: '20261211T010000',
                    read: true),
                body: 'First message'),
            MessageItem(
                props: BlueZObexMessageProps(
                    objectPath: '/inbox/2',
                    direction: 'outgoing',
                    senderAddress: '1234',
                    timestamp: '20261211T020000',
                    read: true),
                body: 'The latest message'),
          ]);
      final initial = MessagesState(
          status: MessagesConnectionStatus.connected,
          deviceName: 'Phone A',
          deviceAddress: 'AA:BB',
          syncing: true,
          threads: [thread],
          selectedThreadId: thread.id,
          composeThread: thread,
          totalCount: 500,
          loadedCount: 200,
          error:
              'Message limit reached: showing up to 500 messages per folder and 8 MiB of text. 20 messages could not be downloaded (maximum 1 MiB per message). Saved messages are available; tap Refresh to retry.');
      final container = ProviderContainer(
          overrides: [messagesProvider.overrideWith(() => _Messages(initial))]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
              theme: ThemeData(useMaterial3: false),
              home: MediaQuery(
                  data: MediaQueryData(
                      size: Size(spec.$1, spec.$2),
                      textScaler: TextScaler.linear(spec.$3)),
                  child: const Scaffold(
                      extendBody: true,
                      body: MessagesPage(),
                      bottomNavigationBar: SizedBox(height: 140))))));
      await tester.pump();
      final semantics = tester.ensureSemantics();
      await tester.pump();
      final status =
          tester.getSemantics(find.byKey(const ValueKey('message-status')));
      expect(status.getSemanticsData().label, 'Loading messages');
      expect(status.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      semantics.dispose();
      expect(tester.takeException(), isNull);
      final timestamp = tester
          .widget<Text>(find.byKey(const ValueKey('message-time-/inbox/2')));
      final foreground = timestamp.style!.color!.computeLuminance();
      final background = const Color(0xFF2464D0).computeLuminance();
      expect(
          (foreground + 0.05) / (background + 0.05), greaterThanOrEqualTo(4.5));
      await tester.ensureVisible(find.byTooltip('Hide reply keyboard'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
