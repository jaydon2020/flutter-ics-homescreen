import 'dart:io';
import 'dart:async';

import 'package:bluez_native/bluez_native.dart';
import 'package:bluez_native/src/ffi/types.dart' show BlueZDeviceProps;
import 'package:bluez_obex_native/bluez_obex_native.dart'
    show
        BlueZObexEvent,
        BlueZObexMessageProps,
        BlueZObexTransferProps,
        BlueZObexTransferResult;
import 'package:flutter_ics_homescreen/data/data_providers/bluetooth_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/call_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/message_notifier.dart';
import 'package:flutter_ics_homescreen/data/data_providers/phone_data_notifier.dart';
import 'package:flutter_ics_homescreen/data/models/message_models.dart';
import 'package:flutter_ics_homescreen/data/services/map_obex_backend.dart';
import 'package:flutter_ics_homescreen/data/services/obex_backend.dart';
import 'package:flutter_ics_homescreen/data/models/call_state.dart';
import 'package:flutter_ics_homescreen/data/services/message_store.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';
import 'package:flutter_ics_homescreen/data/services/telephony_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pipewire_telephony_native/pipewire_telephony_native.dart';

class _TestBluetooth extends BluetoothNotifier {
  @override
  BluetoothState build() => BluetoothState(devices: [
        BlueZDevice.internal(
            Object(),
            const BlueZDeviceProps(
              objectPath: '/org/bluez/hci0/dev_AA_BB_CC_DD_EE_FF',
              address: 'AA:BB:CC:DD:EE:FF',
              paired: true,
              connected: true,
              uuids: [bluetoothHfpAudioGatewayUuid],
            )),
      ]);
}

class _HangingDialBackend implements TelephonyBackend {
  _HangingDialBackend({this.hangDial = true});
  final bool hangDial;
  final commands = <String>[];
  final _snapshots = StreamController<TelephonySnapshot>.broadcast();
  TelephonySnapshot _current = const TelephonySnapshot(
    clientState: PipeWireTelephonyClientState.ready,
    gatewayAddress: 'AA:BB:CC:DD:EE:FF',
    calls: [
      TelephonyCallInfo(
        id: 'first',
        number: '+60123456789',
        name: 'First caller',
        state: PipeWireCallState.active,
        multiparty: false,
      ),
    ],
  );

  @override
  TelephonySnapshot get current => _current;
  @override
  Stream<TelephonySnapshot> get snapshots => _snapshots.stream;
  @override
  Future<void> connect() async {}
  @override
  Future<void> refresh() async {}
  @override
  Future<void> close() => _snapshots.close();
  @override
  Future<void> swapCalls(String address) async {
    commands.add('hold');
  }

  @override
  Future<void> dial(String address, String number) async {
    commands.add('dial:$number');
    if (hangDial) {
      await Completer<void>().future;
    } else {
      emitCalls([
        const TelephonyCallInfo(
            id: 'first',
            number: '+60123456789',
            name: 'First caller',
            state: PipeWireCallState.held,
            multiparty: false),
        TelephonyCallInfo(
            id: 'second',
            number: number,
            name: 'Second caller',
            state: PipeWireCallState.dialing,
            multiparty: false),
      ]);
    }
  }

  void emitCalls(List<TelephonyCallInfo> calls) {
    _current = TelephonySnapshot(
        clientState: PipeWireTelephonyClientState.ready,
        gatewayAddress: 'AA:BB:CC:DD:EE:FF',
        calls: calls);
    _snapshots.add(_current);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReconnectedMapBackend implements MapObexBackend {
  _ReconnectedMapBackend()
      : inbox = [
          for (var i = 0; i < 100; i++)
            _message('/new-session/recent$i', i + 1).props,
          _message('/new-session/target', 0).props,
        ];

  final List<BlueZObexMessageProps> inbox;
  final _events = StreamController<BlueZObexEvent>.broadcast();
  String? deletedPath;
  int listRequests = 0;
  @override
  String? get sessionPath => '/new-session';
  @override
  Stream<BlueZObexEvent> get events => _events.stream;
  @override
  Future<void> open(String address) async {}
  @override
  Future<void> close() => _events.close();
  @override
  Future<void> updateInbox() async {}
  @override
  Future<void> setFolder(String folder) async {}
  @override
  Future<List<BlueZObexMessageProps>> listMessages(String folder,
      {Map<String, Object?> filters = const {}}) async {
    listRequests++;
    if (folder != 'inbox') return [];
    final offset = filters['Offset'] as int? ?? 0;
    final count = filters['MaxCount'] as int? ?? 100;
    return inbox.skip(offset).take(count).toList();
  }

  @override
  Future<void> setMessageDeleted(String messagePath, bool deleted) async {
    deletedPath = messagePath;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PartialHistoryBackend implements ObexBackend {
  final _events = StreamController<BlueZObexEvent>.broadcast();
  String folder = '';
  @override
  String? get sessionPath => '/history-session';
  @override
  Stream<BlueZObexEvent> get events => _events.stream;
  @override
  Future<void> open(String address) async {}
  @override
  Future<void> close() => _events.close();
  @override
  Future<void> selectPhonebook(String location, String phonebook) async {
    folder = phonebook;
    if (phonebook != 'ich' && phonebook != 'mch') {
      throw StateError('Unsupported folder');
    }
  }

  @override
  Future<BlueZObexTransferResult> pullAllPhonebook(String targetFile,
      {Map<String, Object?> filters = const {}}) async {
    await File(targetFile).writeAsString('BEGIN:VCARD\nVERSION:3.0\n'
        'FN:${folder == 'ich' ? 'Incoming' : 'Missed'} Caller\n'
        'TEL:+60123456789\n'
        'X-IRMC-CALL-DATETIME:20261201T${folder == 'ich' ? '120000' : '130000'}Z\nEND:VCARD\n');
    return const BlueZObexTransferResult(transferPath: '/history-session/1');
  }

  @override
  Future<BlueZObexTransferProps> transferProperties(String path) async =>
      BlueZObexTransferProps(objectPath: path, status: 'complete');
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MessageItem _message(String path, int minute) => MessageItem.fromJson({
      'objectPath': path,
      'folder': 'inbox',
      'timestamp': DateTime.utc(2026, 12, 1)
          .add(Duration(minutes: minute))
          .toIso8601String(),
      'senderAddress': '+60123456789',
      'subject': 'Message $minute',
    });

void main() {
  test('passkey requires exactly six numeric digits, including leading zero',
      () {
    expect(
        pairingInputError(AgentRequestType.requestPasskey, '000123'), isNull);
    expect(
        pairingInputError(AgentRequestType.requestPasskey, '12345'), isNotNull);
    expect(pairingInputError(AgentRequestType.requestPasskey, '1234567'),
        isNotNull);
    expect(pairingInputError(AgentRequestType.requestPasskey, '12a456'),
        isNotNull);
    expect(pairingInputError(AgentRequestType.requestPinCode, '1234'), isNull);
  });

  test('data-only OBEX device can be used when connected but not initiated',
      () {
    final device = BlueZDevice.internal(
        Object(),
        const BlueZDeviceProps(
            objectPath: '/org/bluez/hci0/dev_00_11_22_33_44_55',
            address: '00:11:22:33:44:55',
            paired: true,
            connected: true,
            uuids: [bluetoothPbapPhonebookServerUuid]));
    expect(bluetoothDeviceIsSupported(device), isTrue);
    expect(bluetoothDeviceCanConnect(device), isFalse);
    expect(bluetoothSupportsMediaProfile([bluetoothMapMessageAccessServerUuid]),
        isTrue);
  });

  test('message cache retains newest bounded window across restart', () async {
    final directory = await Directory.systemTemp.createTemp('agl-map-test-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory);
    final messages = [
      for (var i = 0; i < maxCachedMessages + 25; i++)
        MessageItem.fromJson({
          'objectPath': '/old-session/message$i',
          'folder': 'inbox',
          'timestamp': DateTime.utc(2026, 1, 1)
              .add(Duration(minutes: i))
              .toIso8601String(),
          'senderAddress': '+60123456789',
          'subject': 'Message $i',
        }),
    ];
    const address = 'AA:BB:CC:DD:EE:FF';
    await store.save(address, messages);
    final loaded = await MessageStore(directory).load(address);
    expect(loaded, hasLength(maxCachedMessages));
    expect(loaded.first.props.objectPath, '/old-session/message1024');
    expect(loaded.last.props.objectPath, '/old-session/message25');
  });

  test('second dial times out without swapping the existing call',
      () async {
    final backend = _HangingDialBackend();
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(_TestBluetooth.new),
      telephonyBackendFactoryProvider.overrideWithValue((_) => backend),
      callStateProvider.overrideWith(() =>
          CallStateNotifier(commandTimeout: const Duration(milliseconds: 30))),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(callStateProvider.notifier);
    notifier.connect();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(callStateProvider).status, CallStatus.active);
    await notifier.startCall('+60129876543');
    expect(backend.commands, ['dial:+60129876543']);
    expect(container.read(callStateProvider).busy, isFalse);
    expect(container.read(callStateProvider).error, contains('timed out'));
  });

  test('second outgoing call becomes primary, then exposes two-call controls',
      () async {
    final backend = _HangingDialBackend(hangDial: false);
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(_TestBluetooth.new),
      telephonyBackendFactoryProvider.overrideWithValue((_) => backend),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(callStateProvider.notifier);
    notifier.connect();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await notifier.startCall('+60129876543');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(callStateProvider).status, CallStatus.dialing);
    expect(container.read(callStateProvider).number, '+60129876543');
    backend.emitCalls(const [
      TelephonyCallInfo(
          id: 'first',
          number: '+60123456789',
          name: 'First caller',
          state: PipeWireCallState.held,
          multiparty: false),
      TelephonyCallInfo(
          id: 'second',
          number: '+60129876543',
          name: 'Second caller',
          state: PipeWireCallState.active,
          multiparty: false),
    ]);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(callStateProvider).canSwap, isTrue);
  });

  test('stale MAP action returns promptly until its page is reloaded',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('agl-map-reconnect-');
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageStore(directory);
    const address = 'AA:BB:CC:DD:EE:FF';
    await store.save(address, [_message('/old-session/target', 0)]);
    final backend = _ReconnectedMapBackend();
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(_TestBluetooth.new),
      messageStoreProvider.overrideWithValue(store),
      mapObexBackendFactoryProvider.overrideWithValue(() => backend),
      messagesProvider
          .overrideWith(() => MessageNotifier(bodySyncBudget: Duration.zero)),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(messagesProvider.notifier);
    notifier.connect();
    for (var i = 0; i < 100; i++) {
      final state = container.read(messagesProvider);
      if (state.status == MessagesConnectionStatus.connected &&
          !state.syncing &&
          state.totalCount > 0) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    final ready = container.read(messagesProvider);
    expect(ready.status, MessagesConnectionStatus.connected,
        reason: ready.error);
    expect(
        ready.threads
            .expand((thread) => thread.messages)
            .any((item) => item.props.objectPath == '/old-session/target'),
        isTrue,
        reason: ready.error);
    final requestsBeforeAction = backend.listRequests;
    await notifier.deleteMessage('/old-session/target');
    expect(backend.deletedPath, isNull);
    expect(backend.listRequests, requestsBeforeAction);
    expect(container.read(messagesProvider).error, contains('Load older messages'));

    await notifier.loadMore();
    await notifier.deleteMessage('/new-session/target');
    expect(backend.deletedPath, '/new-session/target',
        reason: container.read(messagesProvider).error);
    expect(
        container
            .read(messagesProvider)
            .threads
            .expand((thread) => thread.messages)
            .any((item) => item.props.objectPath.endsWith('/target')),
        isFalse);
    expect(
        (await store.load(address))
            .any((item) => item.props.objectPath.endsWith('/target')),
        isFalse);
  });

  test('PBAP keeps available history when another folder is unsupported',
      () async {
    final backend = _PartialHistoryBackend();
    final container = ProviderContainer(overrides: [
      bluetoothProvider.overrideWith(_TestBluetooth.new),
      contactStoreProvider.overrideWithValue(null),
      obexBackendFactoryProvider.overrideWithValue(() => backend),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(phoneDataProvider.notifier);
    notifier.connect();
    for (var i = 0; i < 100; i++) {
      if (container.read(phoneDataProvider).recents.isNotEmpty) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    final state = container.read(phoneDataProvider);
    expect(state.recents, hasLength(2), reason: state.error);
    expect(state.error, contains('Some call history folders'));
  });
}
