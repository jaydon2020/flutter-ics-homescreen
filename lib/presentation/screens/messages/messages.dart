import 'package:flutter_ics_homescreen/presentation/screens/media/segmented_buttons.dart';
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';
import 'package:intl/intl.dart';

class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});
  static Page<void> page() => const MaterialPage<void>(child: MessagesPage());
  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  final _draft = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _keyboardOpen = false;
  final _conversationScroll = ScrollController(keepScrollOffset: false);
  String? _scrollThread;
  String? _latestMessage;
  List<MessageItem>? _renderedMessages;
  final _replyKeyboard = GlobalKey();
  bool _hadKeyboard = false;
  bool _unseenMessages = false;

  bool get _atLatest =>
      !_conversationScroll.hasClients ||
      _conversationScroll.position.extentAfter < 80;

  void _showLatest() {
    if (!mounted || !_conversationScroll.hasClients) return;
    _conversationScroll.jumpTo(_conversationScroll.position.maxScrollExtent);
    if (_unseenMessages) setState(() => _unseenMessages = false);
  }

  @override
  void dispose() {
    _draft.dispose();
    _searchController.dispose();
    _conversationScroll.dispose();
    super.dispose();
  }

  void _showSearchKeyboard() => showAglTextKeyboard(
        context: context,
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
      );

  void _back() {
    if (ref.read(messagesProvider).selectedThreadId != null) {
      setState(() {
        _keyboardOpen = false;
        _draft.clear();
      });
      ref.read(messagesProvider.notifier).clearSelection();
    } else {
      ref.read(appProvider.notifier).update(AppState.apps);
    }
  }

  void _syncConversation(MessagesState state) {
    final thread = state.selectedThread;
    if (thread == null) {
      _scrollThread = null;
      _latestMessage = null;
      _renderedMessages = null;
      _hadKeyboard = _keyboardOpen;
      if (_unseenMessages && mounted) {
        setState(() => _unseenMessages = false);
      } else {
        _unseenMessages = false;
      }
      return;
    }
    final identity = '${state.deviceAddress}/${thread.id}';
    final latest = thread.messages.isEmpty ? null : thread.latest.cacheKey;
    final changedThread = identity != _scrollThread;
    final arrived = latest != _latestMessage;
    final openedKeyboard = _keyboardOpen && (changedThread || !_hadKeyboard);
    if (changedThread ||
        arrived ||
        !identical(_renderedMessages, thread.messages) ||
        _hadKeyboard != _keyboardOpen) {
      final follow = changedThread || _atLatest;
      final nextUnseen =
          changedThread ? false : _unseenMessages || (!follow && arrived);
      if (follow) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _showLatest());
      }
      _scrollThread = identity;
      _latestMessage = latest;
      _renderedMessages = thread.messages;
      _hadKeyboard = _keyboardOpen;
      if (nextUnseen != _unseenMessages && mounted) {
        setState(() => _unseenMessages = nextUnseen);
      } else {
        _unseenMessages = nextUnseen;
      }
    }
    if (openedKeyboard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final keyboardContext = _replyKeyboard.currentContext;
        if (mounted && keyboardContext != null) {
          Scrollable.ensureVisible(keyboardContext, alignment: 1);
        }
      });
    }
  }

  void _setKeyboardOpen(bool open) {
    setState(() => _keyboardOpen = open);
    _syncConversation(ref.read(messagesProvider));
  }

  @override
  void initState() {
    super.initState();
    _keyboardOpen = ref.read(messagesProvider).composeThread != null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncConversation(ref.read(messagesProvider));
      ref.read(messagesProvider.notifier).connect();
    });
  }

  Future<void> _send() async {
    final thread = ref.read(messagesProvider).selectedThread;
    final deviceAddress = ref.read(messagesProvider).deviceAddress;
    final body = _draft.text.trim();
    if (thread == null ||
        thread.address.isEmpty ||
        body.isEmpty ||
        ref.read(messagesProvider).sending) {
      setState(() => _keyboardOpen = false);
      return;
    }
    final unavailable = ref.read(messagesProvider).sendUnavailableReason;
    if (unavailable != null) {
      await _showSendError(unavailable);
      return;
    }
    final sent = await ref.read(messagesProvider.notifier).sendReply(
          recipientAddress: thread.address,
          body: body,
          messageType:
              thread.messages.isEmpty ? 'SMS_GSM' : thread.latest.props.type,
        );
    if (!mounted) return;
    if (!sent) {
      await _showSendError(ref.read(messagesProvider).error ??
          'The phone did not confirm sending. Check your phone before retrying.');
      return;
    }
    if (sent &&
        ref.read(messagesProvider).deviceAddress == deviceAddress &&
        ref.read(messagesProvider).selectedThreadId == thread.id &&
        _draft.text.trim() == body) {
      setState(() {
        _draft.clear();
        _keyboardOpen = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _showLatest());
    }
  }

  Future<void> _showSendError(String message) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
            title: const Text('Message not sent'),
            content: Text(message),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'))
            ],
          ));

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(messagesProvider);
    final phone = ref.watch(phoneDataProvider);
    final contactsByNumber = <String, PhoneContact>{
      if (state.deviceAddress != null &&
          phone.contactsAddress == state.deviceAddress)
        for (final contact in phone.contacts)
          for (final number in contact.numbers)
            if (_contactNumber(number).isNotEmpty)
              _contactNumber(number): contact,
    };
    ref.listen<MessagesState>(messagesProvider, (previous, next) {
      if (previous?.deviceAddress != next.deviceAddress) {
        setState(() {
          _draft.clear();
          _searchController.clear();
          _searchQuery = '';
          _keyboardOpen = false;
        });
      }
      _syncConversation(next);
    });
    final thread = state.selectedThread;
    return Column(children: [
      CommonTitle(title: 'Messages', hasBackButton: true, onPressed: _back),
      Expanded(child: LayoutBuilder(builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(20) / 20;
        // Keep the message viewport and every keyboard row reachable on short
        // displays. Scroll the whole content when its minimum height won't fit.
        final minimumHeight = thread == null
            ? 600 * scale
            : 700 * scale + (_keyboardOpen ? 560 : 0);
        return SingleChildScrollView(
            key: const ValueKey('messages-page-scroll'),
            child: SizedBox(
                height: constraints.maxHeight > minimumHeight
                    ? constraints.maxHeight
                    : minimumHeight,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    constraints.maxWidth >= 700 ? 120 : 24,
                    20,
                    28,
                    160,
                  ),
                  child: Column(children: [
                    Semantics(
                      key: const ValueKey('message-status'),
                      liveRegion: true,
                      label: state.syncing || state.loadingMore
                          ? 'Loading messages'
                          : state.status == MessagesConnectionStatus.connected
                              ? 'Messages loaded'
                              : 'Message access ${state.status.name}',
                      child: const SizedBox.shrink(),
                    ),
                    PhoneAppHeader(
                      icon: Icons.message_rounded,
                      deviceName: state.deviceName ?? 'Message',
                      ready: state.status == MessagesConnectionStatus.connected,
                      statusLabel: switch (state.status) {
                        MessagesConnectionStatus.connected => 'Connected',
                        MessagesConnectionStatus.connecting => 'Connecting',
                        MessagesConnectionStatus.error =>
                          'Messages unavailable',
                        MessagesConnectionStatus.disconnected => 'Disconnected',
                      },
                    ),
                    if (thread == null) ...[
                      LayoutBuilder(builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints:
                                BoxConstraints(minWidth: constraints.maxWidth),
                            child: SegmentedButtons(
                              navItems: const ['Inbox', 'Sent', 'All'],
                              selectedNav: const [
                                'Inbox',
                                'Sent',
                                'All'
                              ][state.folder.index],
                              onChanged: (label) => ref
                                  .read(messagesProvider.notifier)
                                  .setFolder(MessageFolder.values.firstWhere(
                                      (folder) =>
                                          folder.name == label.toLowerCase())),
                            ),
                          ),
                        );
                      }),
                    ],
                    if (state.error != null) ...[
                      const SizedBox(height: 12),
                      PhoneInlineError(
                        message: state.error!,
                        onRetry: () =>
                            state.status == MessagesConnectionStatus.connected
                                ? ref.read(messagesProvider.notifier).refresh()
                                : ref.read(messagesProvider.notifier).retry(),
                      ),
                    ],
                    if (thread == null) ...[
                      const SizedBox(height: 24),
                      PhoneSearchRefreshBar(
                        controller: _searchController,
                        hintText: 'Search messages',
                        onTapField: _showSearchKeyboard,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        refreshTooltip: state.syncing
                            ? 'Refreshing messages'
                            : state.status == MessagesConnectionStatus.connected
                                ? 'Refresh messages'
                                : 'Retry message connection',
                        refreshing: state.syncing || state.loadingMore,
                        onRefresh: state.status ==
                                MessagesConnectionStatus.connecting
                            ? null
                            : () => state.status ==
                                    MessagesConnectionStatus.connected
                                ? ref.read(messagesProvider.notifier).refresh()
                                : ref.read(messagesProvider.notifier).retry(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Expanded(
                      child: thread != null
                          ? _conversation(state, thread, contactsByNumber)
                          : state.threads.isNotEmpty
                              ? _threads(state, contactsByNumber)
                              : switch (state.status) {
                                  MessagesConnectionStatus.disconnected =>
                                    PhoneEmptyState(
                                      icon: Icons.message_rounded,
                                      title: 'No messages found',
                                      subtitle:
                                          'Connect a Bluetooth phone with Message Access enabled.',
                                      actionLabel: 'Retry',
                                      onAction: () => ref
                                          .read(messagesProvider.notifier)
                                          .retry(),
                                    ),
                                  MessagesConnectionStatus.connecting =>
                                    const PhoneEmptyState(
                                      icon: Icons.message_rounded,
                                      title: 'Connecting to messages…',
                                      subtitle:
                                          'Waiting for Message Access on the connected phone.',
                                    ),
                                  MessagesConnectionStatus.error =>
                                    PhoneEmptyState(
                                      icon: Icons.message_rounded,
                                      title: 'Message Access unavailable',
                                      subtitle:
                                          'Check Message Access permission on your phone.',
                                      actionLabel: 'Retry',
                                      onAction: () => ref
                                          .read(messagesProvider.notifier)
                                          .retry(),
                                    ),
                                  MessagesConnectionStatus.connected =>
                                    _threads(state, contactsByNumber),
                                },
                    ),
                  ]),
                )));
      })),
    ]);
  }

  bool _threadMatchesQuery(MessageThread thread, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    if (thread.name.toLowerCase().contains(normalized) ||
        thread.address.toLowerCase().contains(normalized)) {
      return true;
    }
    return thread.messages.any((item) =>
        (item.body ?? '').toLowerCase().contains(normalized) ||
        item.props.subject.toLowerCase().contains(normalized));
  }

  String _contactNumber(String number) =>
      normalizePhoneNumber(number).replaceFirst('+', '');

  Widget _contactAvatar(
      MessageThread thread, Map<String, PhoneContact> contactsByNumber) {
    final photo = contactsByNumber[_contactNumber(thread.address)]?.photo;
    final initials = Text(
      thread.name.trim().isEmpty ? '?' : thread.name.trim()[0].toUpperCase(),
      style: const TextStyle(
          color: Colors.white, fontSize: 22, fontWeight: FontWeight.normal),
    );
    return CircleAvatar(
      radius: 34,
      backgroundColor: const Color(0xFF244EAC),
      child: photo == null || photo.isEmpty
          ? initials
          : ClipOval(
              child: Image.memory(
                photo,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => initials,
              ),
            ),
    );
  }

  Widget _threads(
      MessagesState state, Map<String, PhoneContact> contactsByNumber) {
    final threads = [
      for (final thread in state.threads)
        if (state.folder == MessageFolder.all ||
            thread.messages.any((item) => state.folder == MessageFolder.sent
                ? item.outgoing
                : !item.outgoing))
          MessageThread(
            id: thread.id,
            address: thread.address,
            name: thread.name,
            messages: state.folder == MessageFolder.all
                ? thread.messages
                : [
                    for (final item in thread.messages)
                      if (state.folder == MessageFolder.sent
                          ? item.outgoing
                          : !item.outgoing)
                        item,
                  ],
          ),
    ].where((thread) => _threadMatchesQuery(thread, _searchQuery)).toList();
    final showLoadMore = state.hasMoreMessages &&
        state.status == MessagesConnectionStatus.connected;
    if (threads.isEmpty && !showLoadMore) {
      return PhoneEmptyState(
        icon: Icons.message_rounded,
        title: 'No messages found',
        subtitle: _searchQuery.trim().isEmpty
            ? 'Messages will sync from the connected phone.'
            : 'No messages match your search.',
      );
    }
    final itemCount = threads.length + 1;
    return PhoneScrollView(
      itemCount: itemCount,
      builder: (context, controller) => ListView.separated(
        controller: controller,
        padding: const EdgeInsets.only(right: 44),
        itemCount: itemCount,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == threads.length) {
            if (!showLoadMore) {
              final count = state.totalCount > 0
                  ? state.totalCount
                  : threads.fold<int>(0, (sum, t) => sum + t.messages.length);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  state.status == MessagesConnectionStatus.connected &&
                          !state.syncing &&
                          state.error == null
                      ? 'All available messages listed ($count total).'
                      : '$count messages currently listed.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AGLDemoColors.periwinkleColor,
                    fontSize: 16,
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (threads.isEmpty && _searchQuery.trim().isNotEmpty) ...[
                    const Text('No matches in the loaded messages.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AGLDemoColors.periwinkleColor)),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    'Showing up to ${state.perFolderLimit} newest messages per folder, regardless of age.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AGLDemoColors.periwinkleColor,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GenericButton(
                    key: const ValueKey('load-more-messages'),
                    height: 130,
                    width: 501,
                    text:
                        state.loadingMore ? 'Loading...' : 'Load more messages',
                    enabled: !state.syncing,
                    loading: state.loadingMore,
                    onTap: () {
                      if (state.syncing || state.loadingMore) return;
                      ref.read(messagesProvider.notifier).loadMore();
                    },
                  ),
                ],
              ),
            );
          }
          final thread = threads[index];
          return Material(
              color: AGLDemoColors.resolutionBlueColor,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => ref
                      .read(messagesProvider.notifier)
                      .selectThread(thread.id),
                  child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Row(children: [
                        _contactAvatar(thread, contactsByNumber),
                        const SizedBox(width: 18),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(thread.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.normal)),
                              const SizedBox(height: 5),
                              Text(
                                  thread.latest.body ??
                                      thread.latest.props.subject,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AGLDemoColors.periwinkleColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.normal)),
                            ])),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                  DateFormat('MMM d, HH:mm')
                                      .format(thread.latest.time),
                                  style: const TextStyle(
                                      color: AGLDemoColors.periwinkleColor,
                                      fontSize: 16)),
                              if (thread.unreadCount > 0)
                                Semantics(
                                  label:
                                      '${thread.unreadCount} unread messages',
                                  excludeSemantics: true,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 30,
                                      minHeight: 30,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${thread.unreadCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                            ]),
                      ]))));
        },
      ),
    );
  }

  Widget _conversation(MessagesState state, MessageThread thread,
      Map<String, PhoneContact> contactsByNumber) {
    final identity = '${state.deviceAddress}/${thread.id}';
    return Column(children: [
      Row(children: [
        _contactAvatar(thread, contactsByNumber),
        const SizedBox(width: 18),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(thread.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.normal)),
          Text(thread.address,
              style: const TextStyle(
                  color: AGLDemoColors.periwinkleColor, fontSize: 18)),
        ])),
      ]),
      const SizedBox(height: 12),
      Expanded(
        child: PhoneScrollView(
          itemCount: thread.messages.length,
          controller: _conversationScroll,
          builder: (context, controller) => ListView.builder(
              key: ValueKey('conversation-$identity'),
              controller: controller,
              padding: const EdgeInsets.only(right: 44),
              itemCount: thread.messages.length,
              itemBuilder: (context, index) {
                final item = thread.messages[index];
                return Align(
                    alignment: item.outgoing
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 650),
                        child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                                color: item.outgoing
                                    ? const Color(0xFF2464D0)
                                    : AGLDemoColors.resolutionBlueColor,
                                borderRadius: BorderRadius.circular(20)),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      item.body ??
                                          (item.props.subject.isEmpty
                                              ? 'Message not downloaded. Tap Refresh to retry.'
                                              : item.props.subject),
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 23)),
                                  const SizedBox(height: 6),
                                  Text(
                                      DateFormat('MMM d, HH:mm')
                                          .format(item.time),
                                      key: ValueKey(
                                          'message-time-${item.props.objectPath}'),
                                      style: TextStyle(
                                          color: item.outgoing
                                              ? Colors.white
                                              : AGLDemoColors.periwinkleColor,
                                          fontSize: 16)),
                                  Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (!item.outgoing)
                                          TextButton(
                                              onPressed: state.status !=
                                                          MessagesConnectionStatus
                                                              .connected ||
                                                      state.syncing
                                                  ? null
                                                  : () => ref
                                                      .read(messagesProvider
                                                          .notifier)
                                                      .toggleRead(
                                                          item.props.objectPath,
                                                          !item.props.read),
                                              child: Text(item.props.read
                                                  ? 'Mark unread'
                                                  : 'Mark read')),
                                        IconButton(
                                            tooltip: 'Delete message',
                                            onPressed: state.status !=
                                                        MessagesConnectionStatus
                                                            .connected ||
                                                    state.syncing
                                                ? null
                                                : () => ref
                                                    .read(messagesProvider
                                                        .notifier)
                                                    .deleteMessage(
                                                        item.props.objectPath),
                                            icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.white)),
                                      ]),
                                ]))));
              }),
        ),
      ),
      if (_unseenMessages)
        Semantics(
          liveRegion: true,
          child: TextButton(
            onPressed: _showLatest,
            child: const Text('New messages'),
          ),
        ),
      const SizedBox(height: 12),
      if (thread.address.isEmpty)
        const Text('Reply unavailable: this message has no sender address.',
            style: TextStyle(color: Colors.orangeAccent, fontSize: 20)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Semantics(
                textField: true,
                enabled: thread.address.isNotEmpty,
                label: 'Reply message',
                value: _draft.text,
                hint: 'Tap to type a reply',
                child: InkWell(
                    onTap: thread.address.isEmpty
                        ? null
                        : () => _setKeyboardOpen(true),
                    child: ExcludeSemantics(
                      child: Container(
                          padding: const EdgeInsets.all(18),
                          constraints: const BoxConstraints(minHeight: 70),
                          decoration: BoxDecoration(
                              color: AGLDemoColors.resolutionBlueColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: AGLDemoColors.periwinkleColor)),
                          child: Text(
                              _draft.text.isEmpty
                                  ? 'Tap to type a reply...'
                                  : '${_draft.text}${_keyboardOpen ? '│' : ''}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: _draft.text.isEmpty
                                      ? AGLDemoColors.periwinkleColor
                                      : Colors.white,
                                  fontSize: 23))),
                    )),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: 'Clear reply',
              constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
              padding: const EdgeInsets.all(12),
              onPressed:
                  _draft.text.isEmpty ? null : () => setState(_draft.clear),
              icon: const Icon(Icons.clear, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: state.sending ? 'Sending reply' : 'Send reply',
              constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
              padding: const EdgeInsets.all(14),
              style: IconButton.styleFrom(
                backgroundColor: AGLDemoColors.resolutionBlueColor,
                shape: const CircleBorder(),
              ),
              onPressed: _draft.text.trim().isEmpty ||
                      state.sending ||
                      thread.address.isEmpty
                  ? null
                  : _send,
              icon: state.sending
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        semanticsLabel: 'Sending reply',
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.greenAccent,
                      size: 32,
                    ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
      if (_keyboardOpen)
        Container(
            key: _replyKeyboard,
            margin: const EdgeInsets.only(top: 24, bottom: 16),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
                color: AGLDemoColors.resolutionBlueColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color:
                        AGLDemoColors.periwinkleColor.withValues(alpha: 0.35))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Text('Reply keyboard',
                        style: TextStyle(
                            color: AGLDemoColors.periwinkleColor,
                            fontSize: 18))),
                const Spacer(),
                IconButton(
                    tooltip: 'Hide reply keyboard',
                    onPressed: () => _setKeyboardOpen(false),
                    icon: const Icon(Icons.keyboard_hide, color: Colors.white)),
              ]),
              AglTextKeyboard(
                  height: 400,
                  controller: _draft,
                  onChanged: (_) => setState(() {}),
                  onSubmit: _send),
            ])),
    ]);
  }
}
