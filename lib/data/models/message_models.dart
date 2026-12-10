import 'dart:convert';

import 'package:bluez_obex_native/bluez_obex_native.dart';

enum MessagesConnectionStatus { disconnected, connecting, connected, error }

enum MessageFolder { inbox, sent, all }

DateTime messageHistoryStart(DateTime now) {
  final month = DateTime(now.year, now.month - 3);
  final lastDay = DateTime(month.year, month.month + 1, 0).day;
  return DateTime(
      month.year, month.month, now.day > lastDay ? lastDay : now.day);
}

bool messageInHistory(MessageItem item, DateTime now) =>
    !item.time.isBefore(messageHistoryStart(now)) && !item.time.isAfter(now);

class MessageItem {
  const MessageItem({required this.props, this.body});
  final BlueZObexMessageProps props;
  final String? body;
  // BlueZ session prefixes change on reconnect; the handle and metadata do not.
  String get cacheKey => jsonEncode([
        props.objectPath.split('/').last,
        props.folder,
        props.timestamp,
        props.senderAddress,
        props.recipientAddress,
        props.subject,
        props.type,
        props.size,
      ]);
  bool get isLocal => props.objectPath.startsWith('local:');
  bool get outgoing =>
      props.sent ||
      props.folder.toLowerCase().contains('sent') ||
      props.direction.toLowerCase() == 'outgoing';
  String get peerAddress => outgoing
      ? props.recipientAddress
      : (props.replyTo.isNotEmpty ? props.replyTo : props.senderAddress);
  DateTime get time =>
      DateTime.tryParse(props.timestamp)?.toLocal() ??
      DateTime.fromMillisecondsSinceEpoch(0);
  MessageItem copyWith({BlueZObexMessageProps? props, String? body}) =>
      MessageItem(props: props ?? this.props, body: body ?? this.body);

  Map<String, Object?> toJson() => {
        'objectPath': props.objectPath,
        'folder': props.folder,
        'subject': props.subject,
        'timestamp': props.timestamp,
        'sender': props.sender,
        'senderAddress': props.senderAddress,
        'replyTo': props.replyTo,
        'recipient': props.recipient,
        'recipientAddress': props.recipientAddress,
        'type': props.type,
        'size': props.size,
        'read': props.read,
        'sent': props.sent,
        'deleted': props.deleted,
        'direction': props.direction,
        'conversationId': props.conversationId,
        'body': body,
      };

  factory MessageItem.fromJson(Map<String, dynamic> value) => MessageItem(
        props: BlueZObexMessageProps(
          objectPath: value['objectPath'] as String,
          folder: value['folder'] as String? ?? '',
          subject: value['subject'] as String? ?? '',
          timestamp: value['timestamp'] as String? ?? '',
          sender: value['sender'] as String? ?? '',
          senderAddress: value['senderAddress'] as String? ?? '',
          replyTo: value['replyTo'] as String? ?? '',
          recipient: value['recipient'] as String? ?? '',
          recipientAddress: value['recipientAddress'] as String? ?? '',
          type: value['type'] as String? ?? '',
          size: value['size'] as int? ?? 0,
          read: value['read'] as bool? ?? false,
          sent: value['sent'] as bool? ?? false,
          deleted: value['deleted'] as bool? ?? false,
          direction: value['direction'] as String? ?? '',
          conversationId: value['conversationId'] as int? ?? 0,
        ),
        body: value['body'] as String?,
      );

  MessageItem withRead(bool read) =>
      MessageItem.fromJson({...toJson(), 'read': read});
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
      this.loadedCount = 0,
      this.totalCount = 0,
      this.error,
      this.folder = MessageFolder.all,
      this.threads = const [],
      this.selectedThreadId,
      this.composeThread,
      this.sending = false});
  final MessagesConnectionStatus status;
  final String? deviceAddress;
  final String? deviceName;
  final bool loading;
  final bool syncing;
  final int loadedCount;
  final int totalCount;
  final String? error;
  final MessageFolder folder;
  final List<MessageThread> threads;
  final String? selectedThreadId;
  final MessageThread? composeThread;
  final bool sending;

  String? get sendUnavailableReason {
    if (loading || status == MessagesConnectionStatus.connecting) {
      return 'Message Access is still connecting. Wait for it to finish, then send your reply.';
    }
    if (status != MessagesConnectionStatus.connected) {
      return 'Connect your phone and allow Message Access before sending a reply.';
    }
    if (syncing) {
      return 'Messages are still loading. Wait for the download to finish, then send your reply. Your draft has been kept.';
    }
    if (sending) return 'Another message is being sent. Please wait.';
    return null;
  }

  MessageThread? get selectedThread {
    for (final thread in threads) {
      if (thread.id == selectedThreadId) return thread;
    }
    return composeThread?.id == selectedThreadId ? composeThread : null;
  }

  MessagesState copyWith(
          {MessagesConnectionStatus? status,
          String? deviceAddress,
          String? deviceName,
          bool? loading,
          bool? syncing,
          int? loadedCount,
          int? totalCount,
          String? error,
          bool clearError = false,
          MessageFolder? folder,
          List<MessageThread>? threads,
          String? selectedThreadId,
          MessageThread? composeThread,
          bool clearSelection = false,
          bool? sending}) =>
      MessagesState(
          status: status ?? this.status,
          deviceAddress: deviceAddress ?? this.deviceAddress,
          deviceName: deviceName ?? this.deviceName,
          loading: loading ?? this.loading,
          syncing: syncing ?? this.syncing,
          loadedCount: loadedCount ?? this.loadedCount,
          totalCount: totalCount ?? this.totalCount,
          error: clearError ? null : error ?? this.error,
          folder: folder ?? this.folder,
          threads: threads ?? this.threads,
          selectedThreadId:
              clearSelection ? null : selectedThreadId ?? this.selectedThreadId,
          composeThread:
              clearSelection ? null : composeThread ?? this.composeThread,
          sending: sending ?? this.sending);
}
