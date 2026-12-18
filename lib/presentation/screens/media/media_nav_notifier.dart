import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_media_notifier.dart';
import 'package:flutter_ics_homescreen/export.dart';

enum MediaNavState { media, fm, am, xm }

enum MediaSourceTab { usb, sd, bluetooth }

class MediaNavStateNotifier extends Notifier<MediaNavState> {
  @override
  MediaNavState build() {
    return MediaNavState.media;
  }

  set(MediaNavState value) {
    state = value;
  }
}

final mediaNavStateProvider =
    NotifierProvider<MediaNavStateNotifier, MediaNavState>(
        MediaNavStateNotifier.new);

final bluetoothAudioConnectedProvider = Provider<bool>((ref) {
  final mediaConnected = ref.watch(
    bluetoothMediaProvider.select((state) => state.connected),
  );
  if (mediaConnected) return true;
  return ref.watch(
    bluetoothProvider.select(
      (state) => state.devices.any(
        (device) =>
            device.connected && bluetoothDeviceSupportsMediaProfile(device),
      ),
    ),
  );
});

class MediaSourceTabNotifier extends Notifier<MediaSourceTab> {
  bool _manualSelection = false;

  @override
  MediaSourceTab build() {
    _manualSelection = false;
    ref.listen<bool>(bluetoothAudioConnectedProvider, (previous, next) {
      if (!next) {
        _manualSelection = false;
        return;
      }
      if (previous != true) {
        _manualSelection = false;
        state = MediaSourceTab.bluetooth;
      } else if (!_manualSelection && state != MediaSourceTab.bluetooth) {
        state = MediaSourceTab.bluetooth;
      }
    });
    return ref.read(bluetoothAudioConnectedProvider)
        ? MediaSourceTab.bluetooth
        : MediaSourceTab.usb;
  }

  void set(MediaSourceTab value, {bool manual = true}) {
    if (manual) {
      _manualSelection = value != MediaSourceTab.bluetooth;
    }
    state = value;
  }
}

final mediaSourceTabProvider =
    NotifierProvider<MediaSourceTabNotifier, MediaSourceTab>(
        MediaSourceTabNotifier.new);
