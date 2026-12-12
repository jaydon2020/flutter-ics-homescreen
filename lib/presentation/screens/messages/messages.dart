import 'package:flutter_ics_homescreen/export.dart';
import 'package:intl/intl.dart';
import 'package:flutter_ics_homescreen/data/services/phone_data_limits.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';

class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});
  static Page<void> page() => const MaterialPage<void>(child: MessagesPage());
  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  final _draft = TextEditingController();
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
    _conversationScroll.dispose();
    super.dispose();
  }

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
    ref.listen<MessagesState>(messagesProvider, (previous, next) {
      if (previous?.deviceAddress != next.deviceAddress) {
        setState(() {
          _draft.clear();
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
                  padding: const EdgeInsets.fromLTRB(120, 20, 28, 150),
                  child: Column(children: [
                    Semantics(
                      key: const ValueKey('message-status'),
                      liveRegion: true,
                      label: state.syncing
                          ? 'Loading messages'
                          : state.status == MessagesConnectionStatus.connected
                              ? 'Messages loaded'
                              : 'Message access ${state.status.name}',
                      child: const SizedBox.shrink(),
                    ),
                    Row(children: [
                      const Icon(Icons.message,
                          color: AGLDemoColors.periwinkleColor, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(state.deviceName ?? 'No phone connected',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 26),
                              overflow: TextOverflow.ellipsis)),
                      IconButton(
                          tooltip:
                              state.status == MessagesConnectionStatus.connected
                                  ? 'Refresh messages'
                                  : 'Retry message connection',
                          onPressed: state.syncing ||
                                  state.status ==
                                      MessagesConnectionStatus.connecting
                              ? null
                              : () => state.status ==
                                      MessagesConnectionStatus.connected
                                  ? ref
                                      .read(messagesProvider.notifier)
                                      .refresh()
                                  : ref.read(messagesProvider.notifier).retry(),
                          icon: const Icon(Icons.refresh,
                              color: AGLDemoColors.periwinkleColor, size: 34)),
                    ]),
                    const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                            'Showing up to $maxMessagesPerFolder newest messages per folder, regardless of age.',
                            style: TextStyle(
                                color: AGLDemoColors.periwinkleColor,
                                fontSize: 18))),
                    if (state.threads.isNotEmpty &&
                        state.status != MessagesConnectionStatus.connected)
                      const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                              'Showing saved messages. Connect Message Access to send or change messages.',
                              style: TextStyle(
                                  color: AGLDemoColors.periwinkleColor,
                                  fontSize: 18))),
                    if (state.syncing) ...[
                      const LinearProgressIndicator(),
                      Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                              'Saving messages: ${state.loadedCount} / ${state.totalCount}',
                              style: const TextStyle(
                                  color: AGLDemoColors.periwinkleColor,
                                  fontSize: 18))),
                    ],
                    if (state.error != null)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.orangeAccent, size: 28),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Semantics(
                                        liveRegion: true,
                                        child: Text(state.error!,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: Colors.orangeAccent,
                                                fontSize: 20)))),
                                IconButton(
                                    tooltip: 'Dismiss message error',
                                    onPressed: () => ref
                                        .read(messagesProvider.notifier)
                                        .clearError(),
                                    icon: const Icon(Icons.close,
                                        color: Colors.white)),
                              ])),
                    const SizedBox(height: 16),
                    if ((state.status == MessagesConnectionStatus.connected ||
                            state.threads.isNotEmpty) &&
                        thread == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _FolderSelector(
                          selected: state.folder,
                          onChanged: (folder) => ref
                              .read(messagesProvider.notifier)
                              .setFolder(folder),
                        ),
                      ),
                    Expanded(
                        child: state.threads.isNotEmpty
                            ? (thread == null
                                ? _threads(state)
                                : _conversation(state, thread))
                            : switch (state.status) {
                                MessagesConnectionStatus.disconnected => _status(
                                    'Connect a Bluetooth phone with Message Access enabled.',
                                    true),
                                MessagesConnectionStatus.connecting =>
                                  _status('Connecting to messages…', false),
                                MessagesConnectionStatus.error => _status(
                                    'Message Access is unavailable. Check permission on your phone.',
                                    true),
                                MessagesConnectionStatus.connected =>
                                  thread == null
                                      ? _threads(state)
                                      : _conversation(state, thread),
                              }),
                  ]),
                )));
      })),
    ]);
  }

  Widget _status(String text, bool retry) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 26)),
        if (retry)
          Padding(
              padding: const EdgeInsets.only(top: 20),
              child: FilledButton(
                  onPressed: () => ref.read(messagesProvider.notifier).retry(),
                  child: const Text('Retry'))),
      ]));

  Widget _threads(MessagesState state) {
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
    ];
    if (threads.isEmpty) {
      return _status('No messages on this phone.', false);
    }
    final showLoadMore = state.hasMoreMessages &&
        state.status == MessagesConnectionStatus.connected;
    return ListView.separated(
        itemCount: threads.length + (showLoadMore ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (showLoadMore && index == threads.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: OutlinedButton(
                key: const ValueKey('load-more-messages'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: AGLDemoColors.periwinkleColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: state.syncing || state.loadingMore
                    ? null
                    : () => ref.read(messagesProvider.notifier).loadMore(),
                child: state.loadingMore
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              semanticsLabel: 'Loading more messages',
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Loading more messages…',
                            style: TextStyle(fontSize: 20),
                          ),
                        ],
                      )
                    : const Text(
                        'Load more messages',
                        style: TextStyle(fontSize: 20),
                      ),
              ),
            );
          }
          final thread = threads[index];
          final initials = thread.name.trim().isEmpty
              ? '?'
              : thread.name.trim()[0].toUpperCase();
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
                        CircleAvatar(
                            radius: 30,
                            backgroundColor: const Color(0xFF244EAC),
                            child: Text(initials,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 26))),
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
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold)),
                              Text(
                                  thread.latest.body ??
                                      thread.latest.props.subject,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: AGLDemoColors.periwinkleColor,
                                      fontSize: 20)),
                            ])),
                        Column(children: [
                          Text(
                              DateFormat('MMM d, HH:mm')
                                  .format(thread.latest.time),
                              style: const TextStyle(
                                  color: AGLDemoColors.periwinkleColor,
                                  fontSize: 17)),
                          if (thread.unreadCount > 0)
                            Semantics(
                              label: '${thread.unreadCount} unread messages',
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
        });
  }

  Widget _conversation(MessagesState state, MessageThread thread) {
    final identity = '${state.deviceAddress}/${thread.id}';
    return Column(children: [
      Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(thread.name,
              style: const TextStyle(color: Colors.white, fontSize: 26)),
          Text(thread.address,
              style: const TextStyle(
                  color: AGLDemoColors.periwinkleColor, fontSize: 18)),
        ])),
      ]),
      const SizedBox(height: 12),
      Expanded(
          child: ListView.builder(
              key: ValueKey('conversation-$identity'),
              controller: _conversationScroll,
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
              })),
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
      Row(children: [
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
                          border:
                              Border.all(color: AGLDemoColors.periwinkleColor)),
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
        IconButton(
            tooltip: 'Clear reply',
            onPressed:
                _draft.text.isEmpty ? null : () => setState(_draft.clear),
            icon: const Icon(Icons.clear, color: Colors.white, size: 30)),
        IconButton(
            tooltip: state.sending ? 'Sending reply' : 'Send reply',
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
                : const Icon(Icons.send, color: Colors.greenAccent, size: 34)),
      ]),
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

class _FolderSelector extends StatelessWidget {
  const _FolderSelector({required this.selected, required this.onChanged});

  final MessageFolder selected;
  final ValueChanged<MessageFolder> onChanged;

  String _label(MessageFolder folder) => switch (folder) {
        MessageFolder.all => 'All',
        MessageFolder.inbox => 'Inbox',
        MessageFolder.sent => 'Sent',
      };

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: AGLDemoColors.backgroundInsetColor.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(28),
        ),
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            for (final folder in MessageFolder.values)
              Expanded(
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    color: folder == selected
                        ? AGLDemoColors.buttonFillEnabledColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Semantics(
                      button: true,
                      selected: folder == selected,
                      child: InkWell(
                        key: ValueKey('messages-tab-${folder.name}'),
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => onChanged(folder),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          alignment: Alignment.center,
                          child: Text(
                            _label(folder),
                            style: TextStyle(
                              color: folder == selected
                                  ? Colors.white
                                  : AGLDemoColors.periwinkleColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}
