import 'dart:convert';

import 'package:bluez_obex_native/bluez_obex_native.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';

enum MessagesConnectionStatus { disconnected, connecting, connected, error }

enum MessageFolder { inbox, sent, all }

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

  factory MessageItem.fromJson(Map<String, dynamic> value) {
    final objectPath = value['objectPath'];
    if (objectPath is! String) {
      throw const FormatException('Message item missing objectPath');
    }
    String readString(String key) {
      final raw = value[key];
      if (raw == null) return '';
      if (raw is String) return raw;
      throw FormatException('Invalid $key field');
    }

    int readInt(String key) {
      final raw = value[key];
      if (raw == null) return 0;
      if (raw is int) return raw;
      throw FormatException('Invalid $key field');
    }

    bool readBool(String key) {
      final raw = value[key];
      if (raw == null) return false;
      if (raw is bool) return raw;
      throw FormatException('Invalid $key field');
    }

    final body = value['body'];
    if (body != null && body is! String) {
      throw const FormatException('Invalid body field');
    }
    return MessageItem(
      props: BlueZObexMessageProps(
        objectPath: objectPath,
        folder: readString('folder'),
        subject: readString('subject'),
        timestamp: readString('timestamp'),
        sender: readString('sender'),
        senderAddress: readString('senderAddress'),
        replyTo: readString('replyTo'),
        recipient: readString('recipient'),
        recipientAddress: readString('recipientAddress'),
        type: readString('type'),
        size: readInt('size'),
        read: readBool('read'),
        sent: readBool('sent'),
        deleted: readBool('deleted'),
        direction: readString('direction'),
        conversationId: readInt('conversationId'),
      ),
      body: body as String?,
    );
  }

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
      this.sending = false,
      this.hasMoreMessages = false,
      this.loadingMore = false,
      this.perFolderLimit = maxMessagesPerFolder});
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
  final bool hasMoreMessages;
  final bool loadingMore;
  final int perFolderLimit;

  String? get sendUnavailableReason {
    if (loading || status == MessagesConnectionStatus.connecting) {
      return 'Message Access is still connecting. Wait for it to finish, then send your reply.';
    }
    if (status != MessagesConnectionStatus.connected) {
      return 'Connect your phone and allow Message Access before sending a reply.';
    }
    if (syncing || loadingMore) {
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
          bool? sending,
          bool? hasMoreMessages,
          bool? loadingMore,
          int? perFolderLimit}) =>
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
          sending: sending ?? this.sending,
          hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
          loadingMore: loadingMore ?? this.loadingMore,
          perFolderLimit: perFolderLimit ?? this.perFolderLimit);
}
