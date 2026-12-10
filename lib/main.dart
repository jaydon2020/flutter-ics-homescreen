import 'package:device_preview/device_preview.dart';

import 'export.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Start asynchronously connecting to API provider backends
  final container = ProviderContainer();
  container.read(storageClientProvider).connect();
  container.read(valClientProvider).connect();
  container.read(radioClientProvider).connect();
  container.read(mpdClientProvider).connect();
  container.read(bluetoothProvider.notifier).connect();
  container.read(phoneDataProvider.notifier).connect();
  container.read(messagesProvider.notifier).connect();
  container.read(callStateProvider.notifier).connect();

  // Pass the container to ProviderScope and then run the app.
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: DevicePreview(
        enabled: debugDisplay,
        tools: const [
          ...DevicePreview.defaultTools,
        ],
        builder: (context) => const App(),
      ),
    ),
  );
}
