import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';
import 'package:intl/intl.dart';

enum _PhoneSection { recents, contacts, dial }

class CallsPage extends ConsumerStatefulWidget {
  const CallsPage({super.key});
  static Page<void> page() => const MaterialPage<void>(child: CallsPage());
  @override
  ConsumerState<CallsPage> createState() => _CallsPageState();
}

class _CallsPageState extends ConsumerState<CallsPage> {
  _PhoneSection _section = _PhoneSection.dial;
  String _number = '', _query = '';
  bool _addingCall = false;
  Set<String> _callsBeforeAdding = const {};

  void _returnToActiveCall() {
    if (_addingCall) setState(() => _addingCall = false);
    _callsBeforeAdding = const {};
  }

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(callStateProvider);
    ref.listen<CallState>(callStateProvider, (previous, next) {
      if (!_addingCall) return;
      if (!next.hasCall ||
          next.participants.any(
              (participant) => !_callsBeforeAdding.contains(participant.id))) {
        setState(() {
          _addingCall = false;
          _number = '';
          _callsBeforeAdding = const {};
        });
      }
    });
    if (call.hasCall && !_addingCall) {
      return ActiveCallScreen(
        onAddCall: () => setState(() {
          _callsBeforeAdding = call.participants.map((call) => call.id).toSet();
          _addingCall = true;
          _section = _PhoneSection.dial;
          _number = '';
        }),
      );
    }
    final phone = ref.watch(phoneDataProvider);
    return PhonePage(
      title: 'Phone',
      onBack: _addingCall && call.hasCall
          ? _returnToActiveCall
          : () => ref.read(appProvider.notifier).update(AppState.apps),
      minimumHeight: _section == _PhoneSection.dial ? 0 : PhoneMetrics.listPage,
      header: PhoneAppHeader(
          icon: Icons.smartphone_rounded,
          deviceName: phone.deviceName ?? 'Phone',
          ready: call.connected,
          statusLabel: call.connected
              ? 'Connected'
              : phone.deviceName == null
                  ? 'Disconnected'
                  : 'Calls unavailable'),
      tabs: PhoneTabs(
          items: const ['Recents', 'Contacts', 'Keypad'],
          selected: const ['Recents', 'Contacts', 'Keypad'][_section.index],
          onChanged: (label) => setState(() => _section = _PhoneSection.values
              .firstWhere((section) =>
                  section.name ==
                  (label == 'Keypad' ? 'dial' : label.toLowerCase())))),
      error: call.error ?? phone.error,
      onDismissError: () {
        ref.read(callStateProvider.notifier).clearError();
        ref.read(phoneDataProvider.notifier).clearError();
      },
      child: LayoutBuilder(
          builder: (context, constraints) => switch (_section) {
                _PhoneSection.recents => _RecentsView(items: phone.recents),
                _PhoneSection.contacts => _ContactsView(
                    contacts: phone.contacts,
                    query: _query,
                    onQueryChanged: (value) => setState(() => _query = value)),
                _PhoneSection.dial => _DialView(
                    number: _number,
                    contacts: phone.contacts,
                    landscape: constraints.maxWidth > constraints.maxHeight,
                    enabled: call.connected && !call.busy,
                    onDigit: (digit) {
                      if (_number.length < 32) setState(() => _number += digit);
                    },
                    onSelectNumber: (number) =>
                        setState(() => _number = number),
                    onClear: () => setState(() => _number = ''),
                    onDelete: () {
                      if (_number.isNotEmpty) {
                        setState(() =>
                            _number = _number.substring(0, _number.length - 1));
                      }
                    }),
              }),
    );
  }
}

class _RecentsView extends ConsumerWidget {
  const _RecentsView({required this.items});
  final List<RecentCall> items;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return const PhoneEmptyState(
          icon: Icons.history_rounded,
          title: 'No recent calls',
          subtitle: 'Call history will sync from the connected phone.');
    }
    return PhoneScrollView(
        itemCount: items.length,
        builder: (context, controller) => RefreshIndicator(
              onRefresh: ref.read(phoneDataProvider.notifier).refreshRecents,
              child: ListView.separated(
                controller: controller,
                padding: PhoneMetrics.listInset,
                physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics()),
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: PhoneSpace.sm),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final (icon, statusLabel) = switch (item.type) {
                    RecentCallType.outgoing => (
                        Icons.call_made_rounded,
                        'Outgoing call'
                      ),
                    RecentCallType.missed => (
                        Icons.call_missed_rounded,
                        'Missed call'
                      ),
                    RecentCallType.incoming => (
                        Icons.call_received_rounded,
                        'Incoming call'
                      ),
                    RecentCallType.unknown => (Icons.call_rounded, 'Call'),
                  };
                  return PhoneListTile(
                      leading: CallAvatar(
                          photo: null,
                          initials: item.name.isEmpty
                              ? '?'
                              : item.name[0].toUpperCase()),
                      title: item.name,
                      subtitle: item.number,
                      metadata:
                          DateFormat('MMM d • h:mm a').format(item.timestamp),
                      statusIcon: icon,
                      statusLabel: statusLabel,
                      tone: item.type == RecentCallType.missed
                          ? PhoneTone.missed
                          : PhoneTone.primary,
                      actions: [
                        PhoneActionButton(
                            label: 'Call ${item.name}',
                            icon: Icons.call_rounded,
                            tone: PhoneTone.positive,
                            onPressed: () => ref
                                .read(callStateProvider.notifier)
                                .startCall(item.number, name: item.name))
                      ]);
                },
              ),
            ));
  }
}

class _ContactsView extends ConsumerStatefulWidget {
  const _ContactsView({
    required this.contacts,
    required this.query,
    required this.onQueryChanged,
  });
  final List<PhoneContact> contacts;
  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  ConsumerState<_ContactsView> createState() => _ContactsViewState();
}

class _ContactsViewState extends ConsumerState<_ContactsView> {
  late final TextEditingController _searchController;
  bool _refreshing = false;
  bool _keyboardOpen = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(covariant _ContactsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSearchKeyboard() => setState(() => _keyboardOpen = true);

  Future<void> _refreshContacts() async {
    setState(() => _refreshing = true);
    try {
      final notifier = ref.read(phoneDataProvider.notifier);
      if (ref.read(phoneDataProvider).status == PhoneConnectionStatus.ready) {
        await notifier.refreshContacts(force: true);
      } else {
        await notifier.retry();
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canRefresh = ref.watch(phoneDataProvider.select((phone) =>
        phone.deviceAddress != null &&
        !phone.busy &&
        (phone.status == PhoneConnectionStatus.ready ||
            phone.status == PhoneConnectionStatus.error)));
    final filtered = widget.contacts
        .where((contact) => phoneContactMatchesQuery(contact, widget.query))
        .toList()
      ..sort((a, b) =>
          a.name.trim().toLowerCase().compareTo(b.name.trim().toLowerCase()));
    return LayoutBuilder(builder: (context, constraints) {
      final minimumHeight =
          PhoneMetrics.searchWithKeyboard * PhoneMetrics.textScale(context);
      return SingleChildScrollView(
          child: SizedBox(
        height: _keyboardOpen && constraints.maxHeight < minimumHeight
            ? minimumHeight
            : constraints.maxHeight,
        child: Column(children: [
          PhoneSearchRefreshBar(
              controller: _searchController,
              hintText: 'Search contacts',
              onTapField: _showSearchKeyboard,
              onChanged: widget.onQueryChanged,
              refreshTooltip:
                  _refreshing ? 'Refreshing contacts' : 'Refresh contacts',
              refreshing: _refreshing,
              onRefresh: canRefresh ? _refreshContacts : null),
          const SizedBox(height: PhoneSpace.lg),
          Expanded(
            child: filtered.isEmpty
                ? const PhoneEmptyState(
                    icon: Icons.contacts_rounded,
                    title: 'No contacts found',
                    subtitle: 'Connect a phone with contact sharing enabled.')
                : PhoneScrollView(
                    itemCount: filtered.length,
                    builder: (context, controller) => ListView.separated(
                          controller: controller,
                          padding: PhoneMetrics.listInset,
                          physics: const ClampingScrollPhysics(),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: PhoneSpace.sm),
                          itemBuilder: (context, index) {
                            final contact = filtered[index];
                            final letter = contact.name.trim().isEmpty
                                ? '#'
                                : contact.name.trim()[0].toUpperCase();
                            final previousLetter = index == 0
                                ? null
                                : filtered[index - 1].name.trim().isEmpty
                                    ? '#'
                                    : filtered[index - 1]
                                        .name
                                        .trim()[0]
                                        .toUpperCase();
                            return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (letter != previousLetter)
                                    Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: PhoneSpace.lg,
                                            vertical: PhoneSpace.sm),
                                        child: Semantics(
                                            header: true,
                                            child: PhoneText(letter,
                                                role: PhoneTextRole.subtitle,
                                                tone: PhoneTone.accent))),
                                  PhoneListTile(
                                      leading: CallAvatar(
                                          photo: contact.photo,
                                          size: PhoneMetrics.contactAvatar),
                                      title: contact.name,
                                      subtitle: contact.primaryNumber,
                                      actions: [
                                        if (contact.numbers.any((number) =>
                                            number.trim().isNotEmpty))
                                          PhoneActionButton(
                                              label: 'Message ${contact.name}',
                                              icon: Icons.message_outlined,
                                              onPressed: () => _messageContact(
                                                  context, contact)),
                                        if (contact.numbers.any((number) =>
                                            number.trim().isNotEmpty))
                                          PhoneActionButton(
                                              label: 'Call ${contact.name}',
                                              icon: Icons.call_rounded,
                                              tone: PhoneTone.positive,
                                              onPressed: () => _callContact(
                                                  context, contact)),
                                      ]),
                                ]);
                          },
                        )),
          ),
          if (_keyboardOpen)
            AglTextKeyboard(
                controller: _searchController,
                onChanged: widget.onQueryChanged,
                onSubmit: () => setState(() => _keyboardOpen = false)),
        ]),
      ));
    });
  }

  Future<void> _messageContact(
      BuildContext context, PhoneContact contact) async {
    final phoneAddress = ref.read(phoneDataProvider).contactsAddress;
    final numbers = contact.numbers
        .where((number) => number.trim().isNotEmpty)
        .toSet()
        .toList();
    final number = numbers.length == 1
        ? numbers.single
        : await showPhoneNumberPickerDialog(
            context: context,
            title: 'Message ${contact.name}',
            numbers: numbers,
            headerIcon: Icons.message_rounded,
            itemIcon: Icons.message_outlined,
          );
    if (!mounted || !context.mounted || number == null) return;
    final notifier = ref.read(messagesProvider.notifier);
    notifier.connect();
    if (phoneAddress == null ||
        !notifier.composeMessage(
            phoneAddress: phoneAddress, address: number, name: contact.name)) {
      await showPhoneNoticeDialog(
          context: context,
          title: 'Messages unavailable',
          message: ref.read(messagesProvider).error ??
              'Connect your phone and allow Message Access, then try again.');
      return;
    }
    ref.read(appProvider.notifier).update(AppState.messages);
  }

  Future<void> _callContact(BuildContext context, PhoneContact contact) async {
    final numbers = contact.numbers
        .where((number) => number.trim().isNotEmpty)
        .toSet()
        .toList();
    if (numbers.isEmpty) return;
    final number = numbers.length == 1
        ? numbers.single
        : await showPhoneNumberPickerDialog(
            context: context,
            title: 'Call ${contact.name}',
            numbers: numbers,
            headerIcon: Icons.call_rounded,
            itemIcon: Icons.call_rounded,
          );
    if (!mounted || !context.mounted || number == null) return;
    await ref
        .read(callStateProvider.notifier)
        .startCall(number, name: contact.name);
  }
}

class _DialView extends ConsumerWidget {
  const _DialView(
      {required this.number,
      required this.contacts,
      required this.landscape,
      required this.enabled,
      required this.onDigit,
      required this.onSelectNumber,
      required this.onClear,
      required this.onDelete});
  final String number;
  final List<PhoneContact> contacts;
  final bool landscape, enabled;
  final ValueChanged<String> onDigit, onSelectNumber;
  final VoidCallback onClear, onDelete;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = _matchingContactNumbers(contacts, number);
    final normalized = _dialMatchNumber(number);
    final exactMatch = matches
        .where((match) => _dialMatchNumber(match.number) == normalized)
        .firstOrNull;
    final numberArea = PhoneNumberDisplay(
        number: number, onDelete: onDelete, onClear: onClear);
    final suggestions = matches.isEmpty
        ? const SizedBox.shrink()
        : ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: landscape
                    ? PhoneMetrics.suggestionsLandscape
                    : PhoneMetrics.suggestionsPortrait),
            child: ListView.separated(
                key: const ValueKey('dial-contact-suggestions'),
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: PhoneSpace.sm),
                itemCount: matches.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: PhoneSpace.sm),
                itemBuilder: (context, index) {
                  final match = matches[index];
                  return Semantics(
                      button: true,
                      label: 'Use ${match.contact.name}, ${match.number}',
                      child: ExcludeSemantics(
                        child: PhoneListTile(
                            key: ValueKey(
                                'dial-suggestion-${match.contact.id}-${match.number}'),
                            leading: CallAvatar(photo: match.contact.photo, size: PhoneMetrics.contactAvatar),
                            title: match.contact.name,
                            subtitle: match.number,
                            onTap: () => onSelectNumber(match.number),
                            actions: const [Icon(Icons.north_west_rounded)]),
                      ));
                }));
    Widget keypad({double keyHeight = PhoneMetrics.key}) => PhoneKeypad(
        keyHeight: keyHeight,
        key: const ValueKey('dial-keypad'),
        keyPrefix: 'dial-key',
        onKeyPressed: onDigit,
        onZeroLongPress: () => onDigit('+'));
    final actions = SizedBox(
        width: PhoneMetrics.primaryActionWidth,
        child: PhoneActionButton(
            key: const ValueKey('dial-call'),
            label: 'Call',
            icon: Icons.call_rounded,
            kind: PhoneActionKind.pill,
            tone: PhoneTone.positive,
            onPressed: !enabled || number.isEmpty
                ? null
                : () => ref
                    .read(callStateProvider.notifier)
                    .startCall(number, name: exactMatch?.contact.name)));
    if (landscape) {
      return Row(children: [
        Expanded(
            child: PhoneAnchoredLayout(
          minimumHeight:
              PhoneMetrics.action + PhoneMetrics.suggestionsLandscape,
          header: numberArea,
          content: suggestions,
          footer: const SizedBox.shrink(),
        )),
        const SizedBox(width: PhoneSpace.xxl),
        Expanded(
            flex: 2,
            child: PhoneAnchoredLayout(
              minimumHeight: PhoneMetrics.dialFooterHeight(PhoneMetrics.key,
                  textScale: PhoneMetrics.textScale(context)),
              content: const SizedBox.shrink(),
              footer: Column(mainAxisSize: MainAxisSize.min, children: [
                keypad(),
                const SizedBox(height: PhoneSpace.lg),
                actions,
                const SizedBox(height: PhoneSpace.xxl),
              ]),
            )),
      ]);
    }
    return LayoutBuilder(builder: (context, constraints) {
      // Reserve suggestion space even before a number matches a contact.
      final keyHeight =
          PhoneMetrics.dialKeyHeight(constraints.maxHeight, suggestions: true);
      return PhoneAnchoredLayout(
        minimumHeight: PhoneMetrics.action +
            PhoneSpace.xl +
            PhoneMetrics.suggestionsPortrait +
            PhoneSpace.xl +
            PhoneMetrics.dialFooterHeight(keyHeight,
                textScale: PhoneMetrics.textScale(context)),
        header: numberArea,
        content: suggestions,
        footer: Column(mainAxisSize: MainAxisSize.min, children: [
          keypad(keyHeight: keyHeight),
          const SizedBox(height: PhoneSpace.lg),
          actions,
          const SizedBox(height: PhoneSpace.xxl),
        ]),
      );
    });
  }
}

typedef _DialMatch = ({PhoneContact contact, String number});

String _dialMatchNumber(String value) =>
    normalizePhoneNumber(value).replaceFirst('+', '');

List<_DialMatch> _matchingContactNumbers(
  List<PhoneContact> contacts,
  String input,
) {
  final query = _dialMatchNumber(input);
  if (query.length < 2) return const [];
  final matches = <_DialMatch>[];
  for (final contact in contacts) {
    for (final number in contact.numbers) {
      if (_dialMatchNumber(number).contains(query)) {
        matches.add((contact: contact, number: number));
      }
    }
  }
  matches.sort((left, right) {
    final leftNumber = _dialMatchNumber(left.number);
    final rightNumber = _dialMatchNumber(right.number);
    final leftRank = leftNumber == query
        ? 0
        : leftNumber.startsWith(query)
            ? 1
            : 2;
    final rightRank = rightNumber == query
        ? 0
        : rightNumber.startsWith(query)
            ? 1
            : 2;
    return leftRank != rightRank
        ? leftRank.compareTo(rightRank)
        : left.contact.name.compareTo(right.contact.name);
  });
  return matches.take(3).toList(growable: false);
}
