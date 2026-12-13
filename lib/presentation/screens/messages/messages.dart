import 'package:flutter_ics_homescreen/data/services/message_speech.dart';
import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';
import 'package:intl/intl.dart';

import 'message_contact_picker.dart';

final messageSpeechProvider = Provider((ref) {
  final speech = MessageSpeech();
  ref.onDispose(() => speech.stop());
  return speech;
});
final messageReadAloudProvider = Provider<Future<void> Function(String)?>(
    (ref) => ref.watch(messageSpeechProvider).read);
final messageStopReadingProvider = Provider<Future<void> Function()>(
    (ref) => ref.watch(messageSpeechProvider).stop);

final messageDictationProvider =
    Provider<Future<String> Function()?>((ref) => null);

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
  String? _readingThreadId;
  int _readingGeneration = 0;
  Future<void> Function()? _stopReading;
  String? _readError;
  bool _keyboardOpen = false;
  int _replyKeyboardGeneration = 0;
  final _keyboardController = AglTextKeyboardController();
  final _refreshKey = GlobalKey<RefreshIndicatorState>();
  bool _dictating = false;
  bool _searchKeyboardOpen = false;
  final _conversationScroll = ScrollController(keepScrollOffset: false);
  String? _scrollThread;
  String? _latestMessage;
  List<MessageItem>? _renderedMessages;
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
    ++_readingGeneration;
    _stopReading?.call();
    _draft.dispose();
    _searchController.dispose();
    _conversationScroll.dispose();
    super.dispose();
  }

  Future<void> _showSearchKeyboard() async {
    if (_searchKeyboardOpen) return;
    setState(() => _searchKeyboardOpen = true);
    await showAglTextKeyboard(
        context: context,
        controller: _searchController,
        title: 'Search messages',
        showInput: false,
        keyboardController: _keyboardController,
        onChanged: (value) {
          if (mounted) setState(() => _searchQuery = value);
        });
    if (mounted) setState(() => _searchKeyboardOpen = false);
  }

  void _dismissError() {
    ref.read(messagesProvider.notifier).clearError();
    if (_readError != null) setState(() => _readError = null);
  }

  Future<void> _refreshMessages() async {
    final state = ref.read(messagesProvider);
    if (state.status == MessagesConnectionStatus.connecting) return;
    if (state.status == MessagesConnectionStatus.connected) {
      await ref.read(messagesProvider.notifier).refresh();
    } else {
      await ref.read(messagesProvider.notifier).retry();
    }
  }

  void _triggerRefresh() {
    final indicator = _refreshKey.currentState;
    if (indicator != null) {
      indicator.show();
    } else {
      _refreshMessages();
    }
  }

  Future<void> _newMessage() async {
    final state = ref.read(messagesProvider);
    final address = state.deviceAddress;
    if (address == null ||
        state.status != MessagesConnectionStatus.connected) {
      setState(() => _readError =
          'Connect your phone and allow Message Access before writing a message.');
      return;
    }
    final picked = await showDialog<PhoneContact>(
        context: context,
        builder: (_) => MessageContactPicker(phoneAddress: address));
    if (!mounted || picked == null) return;
    final current = ref.read(messagesProvider);
    final phone = ref.read(phoneDataProvider);
    if (current.deviceAddress != address ||
        current.status != MessagesConnectionStatus.connected ||
        phone.deviceAddress != address ||
        phone.contactsAddress != address) {
      setState(() => _readError =
          'The connected phone changed. Choose a contact from the current phone.');
      return;
    }
    final contact = phone.contacts
        .where((contact) => contact.id == picked.id)
        .firstOrNull;
    if (contact == null) {
      setState(() => _readError =
          'This contact is no longer available. Refresh contacts and try again.');
      return;
    }
    final numbers = contact.numbers
        .where((number) => number.trim().isNotEmpty)
        .toSet()
        .toList();
    if (numbers.isEmpty) {
      setState(() => _readError = 'This contact has no phone number.');
      return;
    }
    final number = numbers.length == 1
        ? numbers.single
        : await showPhoneNumberPickerDialog(
            context: context,
            title: 'Message ${contact.name}',
            numbers: numbers,
            headerIcon: Icons.message_rounded,
            itemIcon: Icons.message_outlined);
    if (!mounted || number == null) return;
    final selectedPhone = ref.read(phoneDataProvider);
    if (selectedPhone.deviceAddress != address ||
        selectedPhone.contactsAddress != address) {
      setState(() => _readError =
          'The connected phone changed. Choose a contact from the current phone.');
      return;
    }
    if (!ref.read(messagesProvider.notifier).composeMessage(
        phoneAddress: address, address: number, name: contact.name)) {
      setState(() => _readError = ref.read(messagesProvider).error);
    } else {
      setState(() => _readError = null);
    }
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
  }

  void _setKeyboardOpen(bool open) {
    if (!open) {
      if (_keyboardOpen) {
        ++_replyKeyboardGeneration;
        setState(() => _keyboardOpen = false);
        _keyboardController.close();
      }
      return;
    }
    if (_keyboardOpen) return;
    final generation = ++_replyKeyboardGeneration;
    setState(() => _keyboardOpen = true);
    _syncConversation(ref.read(messagesProvider));
    showAglTextKeyboard(
        context: context,
        controller: _draft,
        title: 'Reply message',
        inputLines: 3,
        keyboardController: _keyboardController,
        onChanged: (_) {
          if (mounted) setState(() {});
        }).whenComplete(() {
      if (mounted && generation == _replyKeyboardGeneration) {
        setState(() => _keyboardOpen = false);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _stopReading = ref.read(messageStopReadingProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncConversation(ref.read(messagesProvider));
      ref.read(messagesProvider.notifier).connect();
      if (ref.read(messagesProvider).composeThread != null) {
        _setKeyboardOpen(true);
      }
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
    final sent = await ref.read(messagesProvider.notifier).sendReply(
          recipientAddress: thread.address,
          body: body,
          messageType:
              thread.messages.isEmpty ? 'SMS_GSM' : thread.latest.props.type,
        );
    if (!mounted) return;
    if (!sent) return;
    if (ref.read(messagesProvider).deviceAddress == deviceAddress &&
        ref.read(messagesProvider).selectedThreadId == thread.id &&
        _draft.text.trim() == body) {
      setState(() {
        _draft.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _showLatest());
    }
  }

  void _insertQuickReply(String body) {
    final state = ref.read(messagesProvider);
    final thread = state.selectedThread;
    if (thread == null || thread.address.isEmpty || state.sending) return;
    final separator =
        _draft.text.isEmpty || _draft.text.endsWith(' ') ? '' : ' ';
    final text = '${_draft.text}$separator$body';
    setState(() => _draft.value = TextEditingValue(
        text: text, selection: TextSelection.collapsed(offset: text.length)));
  }

  Future<void> _dictate() async {
    final dictate = ref.read(messageDictationProvider);
    if (dictate == null) {
      setState(() => _readError = 'Voice reply unavailable.');
      return;
    }
    if (_dictating) return;
    final state = ref.read(messagesProvider);
    final draft = _draft.text;
    setState(() {
      _dictating = true;
      _readError = null;
    });
    try {
      final text = (await dictate()).trim();
      if (!mounted ||
          ref.read(messagesProvider).deviceAddress != state.deviceAddress ||
          ref.read(messagesProvider).selectedThreadId !=
              state.selectedThreadId) {
        return;
      }
      if (_draft.text != draft) {
        setState(() =>
            _readError = 'Your draft changed. Voice text was not inserted.');
      } else if (text.isNotEmpty) {
        setState(
            () => _draft.text = draft.trim().isEmpty ? text : '$draft $text');
      }
    } catch (_) {
      if (mounted &&
          ref.read(messagesProvider).deviceAddress == state.deviceAddress &&
          ref.read(messagesProvider).selectedThreadId ==
              state.selectedThreadId) {
        setState(() => _readError = 'Voice reply unavailable.');
      }
    } finally {
      if (mounted) setState(() => _dictating = false);
    }
  }

  Future<void> _callContact(MessageThread thread, String? address) async {
    await ref
        .read(callStateProvider.notifier)
        .startCall(thread.address, name: thread.name);
    if (!mounted ||
        ref.read(messagesProvider).deviceAddress != address ||
        ref.read(messagesProvider).selectedThreadId != thread.id) {
      return;
    }
    final call = ref.read(callStateProvider);
    if (call.hasCall) {
      ref.read(appProvider.notifier).update(AppState.phone);
    } else {
      setState(() => _readError = call.error ??
          'Unable to start the call. Check your phone connection.');
    }
  }

  Future<void> _stopReadAloud() async {
    ++_readingGeneration;
    await _stopReading?.call();
    if (mounted) setState(() => _readingThreadId = null);
  }

  Future<void> _readAloud(MessageThread thread) async {
    final reader = ref.read(messageReadAloudProvider);
    if (reader == null || _readingThreadId != null || thread.messages.isEmpty) {
      return;
    }
    final item = thread.messages
            .where((item) => !item.outgoing && !item.props.read)
            .lastOrNull ??
        thread.latest;
    if (item.body == null) {
      setState(() => _readError =
          'Message text is still loading. Please try again shortly.');
      return;
    }
    if (item.body!.length > 2000) {
      setState(() => _readError =
          'This message is too long to read aloud. Park to read the conversation.');
      return;
    }
    final address = ref.read(messagesProvider).deviceAddress;
    final generation = ++_readingGeneration;
    setState(() {
      _readingThreadId = thread.id;
      _readError = null;
    });
    try {
      await reader('${thread.name}. ${item.body}');
    } catch (_) {
      if (mounted &&
          generation == _readingGeneration &&
          ref.read(messagesProvider).deviceAddress == address) {
        setState(() => _readError = 'Read aloud unavailable.');
      }
    } finally {
      if (mounted && generation == _readingGeneration) {
        setState(() => _readingThreadId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(messagesProvider);
    ref.listen<CallState>(callStateProvider, (previous, next) {
      if (next.hasCall && previous?.hasCall != true) _stopReadAloud();
    });
    final phone = ref.watch(phoneDataProvider);
    final contactsByNumber = <String, PhoneContact>{
      if (state.deviceAddress != null &&
          phone.contactsAddress == state.deviceAddress)
        for (final contact in phone.contacts)
          for (final number in contact.numbers)
            if (_contactNumber(number).isNotEmpty)
              _contactNumber(number): contact,
    };
    ref.listen<CallStatus>(
      callStateProvider.select((call) => call.status),
      (previous, next) {
        if (next == CallStatus.incoming &&
            previous != CallStatus.incoming &&
            (_keyboardOpen || _searchKeyboardOpen)) {
          ++_replyKeyboardGeneration;
          _keyboardController.close();
        }
      },
    );
    ref.listen<MessagesState>(messagesProvider, (previous, next) {
      if ((previous?.deviceAddress != next.deviceAddress ||
              next.selectedThreadId != previous?.selectedThreadId) &&
          (_keyboardOpen || _searchKeyboardOpen)) {
        ++_replyKeyboardGeneration;
        _keyboardController.close();
      }
      if (previous?.deviceAddress != next.deviceAddress) {
        _stopReadAloud();
        setState(() {
          _draft.clear();
          _searchController.clear();
          _searchQuery = '';
          _readError = null;
          _searchKeyboardOpen = false;
          _keyboardOpen = false;
        });
      }
      if (next.selectedThreadId != previous?.selectedThreadId) {
        final composeSelected = next.composeThread != null &&
            next.selectedThreadId == next.composeThread!.id;
        setState(() {
          _searchKeyboardOpen = false;
          _keyboardOpen = false;
          _draft.clear();
          _readError = null;
        });
        if (composeSelected) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _setKeyboardOpen(true);
          });
        }
      }
      _syncConversation(next);
    });
    final thread = state.selectedThread;
    final scale = PhoneMetrics.textScale(context);
    final minimumHeight = thread == null
        ? PhoneMetrics.messagePage * scale
        : PhoneMetrics.conversationPage * scale;
    return PhonePage(
      title: 'Messages',
      onBack: _back,
      minimumHeight: minimumHeight,
      semanticStatus: state.syncing || state.loadingMore
          ? 'Loading messages'
          : state.status == MessagesConnectionStatus.connected
              ? 'Messages loaded'
              : 'Message access ${state.status.name}',
      header: PhoneAppHeader(
          icon: Icons.smartphone_rounded,
          deviceName: state.deviceName ?? 'Message',
          ready: state.status == MessagesConnectionStatus.connected,
          statusLabel: switch (state.status) {
            MessagesConnectionStatus.connected => 'Connected',
            MessagesConnectionStatus.connecting => 'Connecting',
            MessagesConnectionStatus.error => 'Messages unavailable',
            MessagesConnectionStatus.disconnected => 'Disconnected'
          }),
      tabs: thread != null
          ? null
          : PhoneTabs(
              items: const ['Inbox', 'Sent', 'All'],
              selected: switch (state.folder) {
                MessageFolder.inbox => 'Inbox',
                MessageFolder.sent => 'Sent',
                MessageFolder.all => 'All',
              },
              onChanged: (label) =>
                  ref.read(messagesProvider.notifier).setFolder(switch (label) {
                        'Inbox' => MessageFolder.inbox,
                        'Sent' => MessageFolder.sent,
                        _ => MessageFolder.all,
                      })),
      error: thread == null ? (state.error ?? _readError) : null,
      onDismissError: _dismissError,
      search: thread != null
          ? null
          : PhoneSearchRefreshBar(
              controller: _searchController,
              hintText: 'Search messages',
              onTapField: _showSearchKeyboard,
              onChanged: (value) => setState(() => _searchQuery = value),
              refreshTooltip: state.syncing
                  ? 'Refreshing messages'
                  : state.status == MessagesConnectionStatus.connected
                      ? 'Refresh messages'
                      : 'Retry message connection',
              refreshing: state.syncing || state.loadingMore,
              onRefresh: state.status == MessagesConnectionStatus.connecting
                  ? null
                  : _triggerRefresh),
      child: Stack(children: [
        Positioned.fill(
            child: thread != null
                ? _conversation(state, thread, contactsByNumber)
                : state.threads.isNotEmpty
                    ? _threads(state, contactsByNumber)
                    : switch (state.status) {
                        MessagesConnectionStatus.disconnected =>
                          const PhoneEmptyState(
                              icon: Icons.message_rounded,
                              title: 'No messages found',
                              subtitle:
                                  'Connect a Bluetooth phone with Message Access enabled.'),
                        MessagesConnectionStatus.connecting =>
                          const PhoneEmptyState(
                              icon: Icons.message_rounded,
                              title: 'Connecting to messages…',
                              subtitle:
                                  'Waiting for Message Access on the connected phone.'),
                        MessagesConnectionStatus.error => const PhoneEmptyState(
                            icon: Icons.message_rounded,
                            title: 'Messages unavailable',
                            subtitle: 'Check Message Access on your phone.'),
                        MessagesConnectionStatus.connected =>
                          const PhoneEmptyState(
                              icon: Icons.message_rounded,
                              title: 'No messages found',
                              subtitle:
                                  'Messages will sync from the connected phone.'),
                      }),
        if (thread == null)
          Positioned(
            right: 56,
            bottom: PhoneSpace.lg,
            child: SizedBox.square(
              dimension: PhoneMetrics.action,
              child: FloatingActionButton(
                key: const ValueKey('new-message'),
                tooltip: 'New message',
                backgroundColor: AGLDemoColors.periwinkleColor,
                foregroundColor: AGLDemoColors.resolutionBlueColor,
                elevation: 6,
                shape: const CircleBorder(),
                onPressed: _newMessage,
                child: const Icon(Icons.add_rounded, size: 40),
              ),
            ),
          ),
      ]),
    );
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
          MessageThread thread, Map<String, PhoneContact> contactsByNumber) =>
      CallAvatar(
          photo: contactsByNumber[_contactNumber(thread.address)]?.photo,
          initials: thread.name.trim().isEmpty
              ? '?'
              : thread.name.trim()[0].toUpperCase());

  Widget _threads(
      MessagesState state, Map<String, PhoneContact> contactsByNumber) {
    final reader = ref.watch(callStateProvider.select((call) => call.hasCall))
        ? null
        : ref.watch(messageReadAloudProvider);
    final threads = state.threads
        .where((thread) =>
            switch (state.folder) {
              MessageFolder.inbox => thread.messages.any((m) => !m.outgoing),
              MessageFolder.sent => thread.messages.any((m) => m.outgoing),
              MessageFolder.all => true,
            } &&
            _threadMatchesQuery(thread, _searchQuery))
        .toList();
    final showLoadMore = state.hasMoreMessages &&
        state.status == MessagesConnectionStatus.connected;
    if (threads.isEmpty && !showLoadMore) {
      return PhoneEmptyState(
        icon: Icons.message_rounded,
        title: 'No messages found',
        subtitle: _searchQuery.trim().isNotEmpty
            ? 'No messages match your search.'
            : 'Messages will sync from the connected phone.',
      );
    }
    final itemCount = threads.length + 1;
    return PhoneScrollView(
      itemCount: itemCount,
      builder: (context, controller) => RefreshIndicator(
        key: _refreshKey,
        color: Colors.white,
        backgroundColor: AGLDemoColors.buttonFillEnabledColor,
        onRefresh: _refreshMessages,
        child: ListView.separated(
          controller: controller,
          padding: PhoneMetrics.listInset.copyWith(
            bottom: PhoneMetrics.action + 2 * PhoneSpace.xl,
          ),
          physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics()),
          itemCount: itemCount,
        separatorBuilder: (context, index) =>
            const SizedBox(height: PhoneSpace.md),
        itemBuilder: (context, index) {
          if (index == threads.length) {
            if (!showLoadMore) {
              final count = state.totalCount;
              return Padding(
                  padding: const EdgeInsets.symmetric(vertical: PhoneSpace.lg),
                  child: PhoneText(
                      state.status == MessagesConnectionStatus.connected &&
                              !state.syncing &&
                              state.error == null
                          ? 'All available messages listed ($count total).'
                          : '$count messages currently listed.',
                      role: PhoneTextRole.caption,
                      tone: PhoneTone.muted,
                      textAlign: TextAlign.center));
            }
            return PhonePaginationFooter(
                limit: state.perFolderLimit,
                loading: state.loadingMore || state.syncing,
                enabled: !state.syncing && !state.loadingMore,
                noMatches: threads.isEmpty && _searchQuery.trim().isNotEmpty,
                onLoad: () {
                  if (state.syncing || state.loadingMore) return;
                  ref.read(messagesProvider.notifier).loadMore();
                });
          }
          final thread = threads[index];
          return PhoneListTile(
              leading: _contactAvatar(thread, contactsByNumber),
              title: thread.name,
              subtitle: thread.latest.body ?? thread.latest.props.subject,
              metadata: DateFormat('MMM d, HH:mm').format(thread.latest.time),
              unreadCount: thread.unreadCount,
              onTap: () =>
                  ref.read(messagesProvider.notifier).selectThread(thread.id),
              actions: [
                if (reader != null)
                  PhoneActionButton(
                      tone: PhoneTone.muted,
                      label: _readingThreadId == thread.id
                          ? 'Stop reading ${thread.name}'
                          : 'Read aloud from ${thread.name}',
                      icon: _readingThreadId == thread.id
                          ? Icons.hearing_rounded
                          : Icons.volume_up_rounded,
                      onPressed: _readingThreadId == thread.id
                          ? _stopReadAloud
                          : _readingThreadId != null
                              ? null
                              : () => _readAloud(thread)),
              ]);
        },
      ),
      ),
    );
  }

  Widget _conversation(MessagesState state, MessageThread thread,
      Map<String, PhoneContact> contactsByNumber) {
    final identity = '${state.deviceAddress}/${thread.id}';
    final call = ref.watch(callStateProvider);
    final reader = ref.watch(callStateProvider.select((call) => call.hasCall))
        ? null
        : ref.watch(messageReadAloudProvider);
    final error = state.error ?? _readError;
    final canCall = call.connected &&
        !call.busy &&
        thread.address.isNotEmpty &&
        call.deviceAddress?.toUpperCase() == state.deviceAddress?.toUpperCase();
    return Column(children: [
      PhoneListTile(
          leading: _contactAvatar(thread, contactsByNumber),
          title: thread.name,
          subtitle: thread.address,
          actions: [
            if (reader != null)
              PhoneActionButton(
                  label: _readingThreadId == thread.id
                      ? 'Stop reading'
                      : 'Read aloud conversation',
                  icon: _readingThreadId == thread.id
                      ? Icons.hearing_rounded
                      : Icons.volume_up_rounded,
                  onPressed: _readingThreadId == thread.id
                      ? _stopReadAloud
                      : _readingThreadId != null || thread.messages.isEmpty
                          ? null
                          : () => _readAloud(thread)),
            PhoneActionButton(
                label: canCall
                    ? 'Call ${thread.name}'
                    : 'Calls unavailable for this phone',
                icon: Icons.call_rounded,
                tone: PhoneTone.positive,
                onPressed: canCall
                    ? () => _callContact(thread, state.deviceAddress)
                    : null),
          ]),
      const SizedBox(height: PhoneSpace.md),
      Expanded(
          child: PhoneScrollView(
              itemCount: thread.messages.length,
              controller: _conversationScroll,
              builder: (context, controller) => ListView.builder(
                  key: ValueKey('conversation-$identity'),
                  controller: controller,
                  padding: PhoneMetrics.listInset,
                  itemCount: thread.messages.length,
                  itemBuilder: (context, index) {
                    final item = thread.messages[index];

                    return PhoneMessageBubble(
                      body: item.body ??
                          (item.props.subject.isEmpty
                              ? 'Message not downloaded. Tap Refresh to retry.'
                              : item.props.subject),
                      timestamp: DateFormat('MMM d, HH:mm').format(item.time),
                      outgoing: item.outgoing,
                      timestampKey:
                          ValueKey('message-time-${item.props.objectPath}'),
                    );
                  }))),
      if (_unseenMessages)
        Semantics(
            liveRegion: true,
            child: PhoneActionButton(
                label: 'New messages',
                icon: Icons.arrow_downward,
                onPressed: _showLatest)),
      const SizedBox(height: PhoneSpace.md),
      if (error != null) ...[
        PhoneInlineError(message: error, onDismiss: _dismissError),
        const SizedBox(height: PhoneSpace.md),
      ],
      if (thread.address.isEmpty)
        const PhoneText(
            'Reply unavailable: this message has no sender address.',
            role: PhoneTextRole.subtitle,
            tone: PhoneTone.warning),
      PhoneQuickReplies(
          enabled: thread.address.isNotEmpty && !state.sending,
          onSelected: _insertQuickReply),
      const SizedBox(height: PhoneSpace.lg),
      PhoneReplyComposer(
          draft: _draft.text,
          keyboardOpen: _keyboardOpen,
          sending: state.sending,
          syncing: state.syncing || state.loadingMore,
          dictating: _dictating,
          enabled: thread.address.isNotEmpty,
          onVoice: _dictate,
          onClear: () => setState(_draft.clear),
          onDraftTap: () => _setKeyboardOpen(true),
          onKeyboardToggle: () => _setKeyboardOpen(!_keyboardOpen),
          onSend: _send),
    ]);
  }
}
