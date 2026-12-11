import 'dart:async';
import 'dart:io';
import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/bmessage_codec.dart';
import 'wait_for_provider.dart';

class FakeBluetooth extends BluetoothNotifier {
  @override
  BluetoothState build() => const BluetoothState();
  void publish(BluetoothState next) => state = next;
}

class FakeMap implements MapObexBackend {
  @override
  String? get sessionPath => '/map';
  final controller = StreamController<BlueZObexEvent>.broadcast();
  final syncStarted = Completer<void>();
  final openStarted = Completer<void>();
  final didClose = Completer<void>();
  Future<void>? openGate;
  Future<void>? listGate;
  final filtersSeen = <Map<String, Object?>>[];
  final inbox = <BlueZObexMessageProps>[];
  final sent = <BlueZObexMessageProps>[];
  final readPaths = <String>[];
  final deletedPaths = <String>[];
  final downloads = <String>[];
  final offsets = <int>[];
  bool failSend = false;
  bool removedTransfer = false;
  bool completeEvent = false;
  String transferStatus = 'complete';
  String? address;
  String? pushed;
  bool closed = false;
  @override
  Stream<BlueZObexEvent> get events => controller.stream;
  @override
  Future<void> open(String address) async {
    this.address = address;
    if (!openStarted.isCompleted) openStarted.complete();
    await openGate;
  }

  @override
  Future<void> close() async {
    closed = true;
    await controller.close();
    if (!didClose.isCompleted) didClose.complete();
  }

  @override
  Future<BlueZObexMessageAccessProps> messageAccessProperties() async =>
      const BlueZObexMessageAccessProps(objectPath: '/map');
  @override
  Future<void> setFolder(String folder) async {}
  @override
  Future<List<BlueZObexMessageFolder>> listFolders(
          {Map<String, Object?> filters = const {}}) async =>
      [];
  @override
  Future<List<BlueZObexMessageProps>> listMessages(String folder,
      {Map<String, Object?> filters = const {}}) async {
    filtersSeen.add(filters);
    await listGate;
    final offset = filters['Offset'] as int? ?? 0;
    offsets.add(offset);
    return (folder == 'inbox' ? inbox : sent)
        .skip(offset)
        .take(filters['MaxCount'] as int? ?? 200)
        .toList();
  }

  @override
  Future<void> updateInbox() async {
    if (!syncStarted.isCompleted) syncStarted.complete();
  }

  @override
  Future<BlueZObexTransferResult> getMessage(
      String messagePath, String targetFile,
      {bool attachment = false}) async {
    downloads.add(messagePath);
    await File(targetFile).writeAsString(
        'BEGIN:BMSG\r\nBEGIN:BBODY\r\nBEGIN:MSG\r\nHello from phone\r\nEND:MSG\r\nEND:BBODY\r\nEND:BMSG\r\n');
    if (completeEvent) {
      controller.add(const BlueZObexEvent(
          BlueZObexEventType.transfer,
          BlueZObexTransferProps(
              objectPath: '/map/transfer', status: 'complete')));
    }
    return BlueZObexTransferResult(transferPath: '/map/transfer', properties: [
      if (removedTransfer && !completeEvent)
        const BlueZObexProperty(key: 'Status', value: 'complete'),
    ]);
  }

  @override
  Future<void> setMessageRead(String messagePath, bool read) async {
    readPaths.add(messagePath);
    for (var i = 0; i < inbox.length; i++) {
      final old = inbox[i];
      if (old.objectPath == messagePath) {
        inbox[i] = MessageItem(props: old).withRead(read).props;
      }
    }
  }

  @override
  Future<void> setMessageDeleted(String messagePath, bool deleted) async {
    deletedPaths.add(messagePath);
    inbox.removeWhere((m) => m.objectPath == messagePath);
  }

  @override
  Future<BlueZObexTransferResult> pushMessage(String sourceFile, String folder,
      {Map<String, Object?> args = const {}}) async {
    pushed = await File(sourceFile).readAsString();
    if (failSend) throw StateError('Phone rejected PushMessage');
    if (transferStatus == 'complete') {
      final message = BMessageCodec.parse(pushed!);
      sent.add(BlueZObexMessageProps(
          objectPath: '/sent/${sent.length + 1}',
          folder: 'sent',
          recipientAddress: message.recipientAddress,
          timestamp: DateTime.now().toIso8601String(),
          subject: message.body,
          sent: true,
          read: true));
    }
    if (completeEvent) {
      controller.add(BlueZObexEvent(
          BlueZObexEventType.transfer,
          BlueZObexTransferProps(
              objectPath: '/map/transfer', status: transferStatus)));
    }
    return const BlueZObexTransferResult(transferPath: '/map/transfer');
  }

  @override
  Future<BlueZObexTransferProps> transferProperties(String path) async {
    if (removedTransfer) throw StateError('UnknownObject');
    return BlueZObexTransferProps(
        objectPath: '/map/transfer', status: transferStatus);
  }

  @override
  Future<void> cancelTransfer(String path) async {}
}

Future<void> waitForMap(ProviderContainer container, FakeMap backend) async {
  await backend.syncStarted.future.timeout(const Duration(seconds: 10));
  await waitForProvider(
      container,
      messagesProvider,
      (state) =>
          state.status == MessagesConnectionStatus.connected && !state.syncing);
}
