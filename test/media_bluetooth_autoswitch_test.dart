import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_media_notifier.dart';
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/screens/media/media_nav_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBluetoothMedia extends BluetoothMediaNotifier {
  _FakeBluetoothMedia(this._initial);

  final BluetoothMediaState _initial;

  @override
  BluetoothMediaState build() => _initial;

  void setConnected(bool connected) {
    state = state.copyWith(available: true, connected: connected);
  }
}

class _FakeBluetooth extends BluetoothNotifier {
  @override
  BluetoothState build() => const BluetoothState();
}

void main() {
  test('starts on Bluetooth tab when Bluetooth media is already connected', () {
    final container = ProviderContainer(
      overrides: [
        bluetoothProvider.overrideWith(_FakeBluetooth.new),
        bluetoothMediaProvider.overrideWith(
          () => _FakeBluetoothMedia(
            const BluetoothMediaState(
              loading: false,
              available: true,
              connected: true,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(mediaSourceTabProvider),
      equals(MediaSourceTab.bluetooth),
    );
  });

  test('auto-switches on connect, respects manual switch, and re-switches on reconnect',
      () async {
    late _FakeBluetoothMedia media;
    final container = ProviderContainer(
      overrides: [
        bluetoothProvider.overrideWith(_FakeBluetooth.new),
        bluetoothMediaProvider.overrideWith(() {
          media = _FakeBluetoothMedia(
            const BluetoothMediaState(
              loading: false,
              available: true,
              connected: false,
            ),
          );
          return media;
        }),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(mediaSourceTabProvider), equals(MediaSourceTab.usb));

    media.setConnected(true);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(mediaSourceTabProvider),
      equals(MediaSourceTab.bluetooth),
    );

    // User manually switches to USB while Bluetooth remains connected.
    container
        .read(mediaSourceTabProvider.notifier)
        .set(MediaSourceTab.usb, manual: true);
    expect(container.read(mediaSourceTabProvider), equals(MediaSourceTab.usb));

    // Disconnect and reconnect on separate events should auto-switch back.
    media.setConnected(false);
    await Future<void>.delayed(Duration.zero);
    media.setConnected(true);
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(mediaSourceTabProvider),
      equals(MediaSourceTab.bluetooth),
    );
  });
}
