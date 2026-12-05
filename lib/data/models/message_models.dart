import 'package:bluez_obex_native/bluez_obex_native.dart';

enum MessagesConnectionStatus { disconnected, connecting, connected, error }

enum MessageFolder { inbox, sent, all }

class MessageItem {
  const MessageItem({required this.props, this.body});
  final BlueZObexMessageProps props;
  final String? body;
  bool get outgoing =>
      props.sent ||
      props.folder.toLowerCase().contains('sent') ||
      props.direction.toLowerCase() == 'outgoing';
  String get peerAddress => outgoing
      ? props.recipientAddress
      : (props.replyTo.isNotEmpty ? props.replyTo : props.senderAddress);
  DateTime get time =>
      DateTime.tryParse(props.timestamp) ??
      DateTime.fromMillisecondsSinceEpoch(0);
  MessageItem copyWith({BlueZObexMessageProps? props, String? body}) =>
      MessageItem(props: props ?? this.props, body: body ?? this.body);
}

class MessageThread {
  const MessageThread(
      {required this.id,
      required this.address,
      required this.name,
      required this.messages});
  final String id;
  final String address;
  final String name;
  final List<MessageItem> messages;
  MessageItem get latest => messages.last;
  int get unreadCount =>
      messages.where((m) => !m.outgoing && !m.props.read).length;
}

class MessagesState {
  const MessagesState(
      {this.status = MessagesConnectionStatus.disconnected,
      this.deviceAddress,
      this.deviceName,
      this.loading = false,
      this.syncing = false,
      this.error,
      this.folder = MessageFolder.all,
      this.threads = const [],
      this.selectedThreadId,
      this.sending = false});
  final MessagesConnectionStatus status;
  final String? deviceAddress;
  final String? deviceName;
  final bool loading;
  final bool syncing;
  final String? error;
  final MessageFolder folder;
  final List<MessageThread> threads;
  final String? selectedThreadId;
  final bool sending;
  MessageThread? get selectedThread {
    for (final thread in threads) {
      if (thread.id == selectedThreadId) return thread;
    }
    return null;
  }

  MessagesState copyWith(
          {MessagesConnectionStatus? status,
          String? deviceAddress,
          String? deviceName,
          bool? loading,
          bool? syncing,
          String? error,
          bool clearError = false,
          MessageFolder? folder,
          List<MessageThread>? threads,
          String? selectedThreadId,
          bool clearSelection = false,
          bool? sending}) =>
      MessagesState(
          status: status ?? this.status,
          deviceAddress: deviceAddress ?? this.deviceAddress,
          deviceName: deviceName ?? this.deviceName,
          loading: loading ?? this.loading,
          syncing: syncing ?? this.syncing,
          error: clearError ? null : error ?? this.error,
          folder: folder ?? this.folder,
          threads: threads ?? this.threads,
          selectedThreadId:
              clearSelection ? null : selectedThreadId ?? this.selectedThreadId,
          sending: sending ?? this.sending);
}
