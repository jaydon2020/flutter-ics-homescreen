import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';
import 'package:intl/intl.dart';

import 'call_avatar.dart';

enum _PhoneSection { recents, contacts, dial }

class CallsPage extends ConsumerStatefulWidget {
  const CallsPage({super.key});
  static Page<void> page() => const MaterialPage<void>(child: CallsPage());

  @override
  ConsumerState<CallsPage> createState() => _CallsPageState();
}

class _CallsPageState extends ConsumerState<CallsPage> {
  _PhoneSection _section = _PhoneSection.dial;
  String _number = '';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(callStateProvider);
    if (call.hasCall) {
      return Column(
        children: [
          CommonTitle(
            title: 'Phone',
            hasBackButton: true,
            onPressed: () =>
                ref.read(appProvider.notifier).update(AppState.apps),
          ),
          const Expanded(child: ActiveCallScreen()),
        ],
      );
    }
    final phone = ref.watch(phoneDataProvider);
    return Column(
      children: [
        CommonTitle(
          title: 'Phone',
          hasBackButton: true,
          onPressed: () => ref.read(appProvider.notifier).update(AppState.apps),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final landscape = constraints.maxWidth > constraints.maxHeight;
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  constraints.maxWidth >= 700 ? 120 : 24,
                  20,
                  28,
                  160,
                ),
                child: Column(
                  children: [
                    PhoneAppHeader(
                      icon: Icons.phone_rounded,
                      title: 'Phone',
                      subtitle: phone.deviceName ?? 'No phone connected',
                      ready: call.connected,
                      statusLabel: call.connected
                          ? 'Ready'
                          : phone.deviceName == null
                              ? 'Disconnected'
                              : 'Calls unavailable',
                    ),
                    const SizedBox(height: 16),
                    PhoneSegmentedTabs<_PhoneSection>(
                      values: _PhoneSection.values,
                      selected: _section,
                      labelOf: (section) =>
                          section.name[0].toUpperCase() +
                          section.name.substring(1),
                      keyPrefix: 'phone-tab',
                      onChanged: (section) =>
                          setState(() => _section = section),
                    ),
                    if (call.error != null || phone.error != null) ...[
                      const SizedBox(height: 12),
                      PhoneInlineError(
                        message: call.error ?? phone.error!,
                        onRetry: () {
                          ref.read(callStateProvider.notifier).retry();
                          ref.read(phoneDataProvider.notifier).retry();
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    Expanded(
                      child: switch (_section) {
                        _PhoneSection.recents => _RecentsView(
                            items: phone.recents,
                          ),
                        _PhoneSection.contacts => _ContactsView(
                            contacts: phone.contacts,
                            query: _query,
                            onQueryChanged: (value) =>
                                setState(() => _query = value),
                          ),
                        _PhoneSection.dial => _DialView(
                            number: _number,
                            contacts: phone.contacts,
                            landscape: landscape,
                            enabled: call.connected && !call.busy,
                            onDigit: (digit) {
                              if (_number.length < 32) {
                                setState(() => _number += digit);
                              }
                            },
                            onClear: () => setState(() => _number = ''),
                            onSelectNumber: (number) =>
                                setState(() => _number = number),
                            onDelete: () {
                              if (_number.isNotEmpty) {
                                setState(
                                  () => _number = _number.substring(
                                    0,
                                    _number.length - 1,
                                  ),
                                );
                              }
                            },
                          ),
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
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
        subtitle: 'Call history will sync from the connected phone.',
      );
    }
    return PhoneScrollView(
      itemCount: items.length,
      builder: (context, controller) => RefreshIndicator(
        onRefresh: ref.read(phoneDataProvider.notifier).refreshRecents,
        child: ListView.separated(
          controller: controller,
          padding: const EdgeInsets.only(right: 44),
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final item = items[index];
            final missed = item.type == RecentCallType.missed;
            final (icon, statusLabel) = switch (item.type) {
              RecentCallType.outgoing => (
                  Icons.call_made_rounded,
                  'Outgoing call'
                ),
              RecentCallType.missed => (
                  Icons.call_missed_rounded,
                  'Missed call'
                ),
              _ => (Icons.call_received_rounded, 'Incoming call'),
            };
            return _PhoneRow(
              leading: _InitialAvatar(name: item.name),
              title: item.name,
              subtitle: item.number,
              meta: DateFormat('MMM d  •  h:mm a').format(item.timestamp),
              statusIcon: icon,
              statusLabel: statusLabel,
              statusColor: missed
                  ? AGLDemoColors.redProgressStrokeColor
                  : AGLDemoColors.jordyBlueColor,
              primaryIcon: Icons.call_rounded,
              onPrimary: () => ref
                  .read(callStateProvider.notifier)
                  .startCall(item.number, name: item.name),
            );
          },
        ),
      ),
    );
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

  Future<void> _showSearchKeyboard() async {
    if (_keyboardOpen) return;
    _keyboardOpen = true;
    try {
      await showAglTextKeyboard(
        context: context,
        controller: _searchController,
        onChanged: widget.onQueryChanged,
      );
    } finally {
      _keyboardOpen = false;
    }
  }

  Future<void> _refreshContacts() async {
    setState(() => _refreshing = true);
    try {
      await ref.read(phoneDataProvider.notifier).refreshContacts(force: true);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canRefresh = ref.watch(
      phoneDataProvider.select(
        (phone) => phone.status == PhoneConnectionStatus.ready && !phone.busy,
      ),
    );
    final filtered = widget.contacts
        .where((contact) => phoneContactMatchesQuery(contact, widget.query))
        .toList();
    return Column(
      children: [
        PhoneSearchRefreshBar(
          controller: _searchController,
          hintText: 'Search contacts',
          onTapField: _showSearchKeyboard,
          onChanged: widget.onQueryChanged,
          refreshTooltip:
              _refreshing ? 'Refreshing contacts' : 'Refresh contacts',
          refreshing: _refreshing,
          onRefresh: canRefresh ? _refreshContacts : null,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: filtered.isEmpty
              ? const PhoneEmptyState(
                  icon: Icons.contacts_rounded,
                  title: 'No contacts found',
                  subtitle: 'Connect a phone with contact sharing enabled.',
                )
              : PhoneScrollView(
                  itemCount: filtered.length,
                  builder: (context, controller) => ListView.separated(
                    controller: controller,
                    padding: const EdgeInsets.only(right: 44),
                    physics: const ClampingScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final contact = filtered[index];
                      final letter = contact.name.isEmpty
                          ? '#'
                          : contact.name[0].toUpperCase();
                      final previousLetter = index == 0
                          ? null
                          : filtered[index - 1].name.isEmpty
                              ? '#'
                              : filtered[index - 1].name[0].toUpperCase();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (letter != previousLetter)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                              child: Semantics(
                                header: true,
                                child: Text(
                                  letter,
                                  style: const TextStyle(
                                    color: AGLDemoColors.jordyBlueColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          _PhoneRow(
                            wifiGradient: true,
                            leading: _ContactAvatar(contact: contact),
                            title: contact.name,
                            subtitle: contact.primaryNumber,
                            primaryIcon: Icons.call_rounded,
                            onPrimary: () =>
                                _callContact(context, ref, contact),
                            onMessage: contact.numbers
                                    .any((number) => number.trim().isNotEmpty)
                                ? () => _messageContact(context, contact)
                                : null,
                          ),
                        ],
                      );
                    },
                  ),
                ),
        ),
      ],
    );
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
        : await showDialog<String>(
            context: context,
            builder: (context) => SimpleDialog(
                  title: Text('Message ${contact.name}'),
                  children: [
                    for (final number in numbers)
                      SimpleDialogOption(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 18,
                          ),
                          onPressed: () => Navigator.pop(context, number),
                          child: Text(number))
                  ],
                ));
    if (!mounted || !context.mounted || number == null) return;
    final notifier = ref.read(messagesProvider.notifier);
    notifier.connect();
    if (phoneAddress == null ||
        !notifier.composeMessage(
            phoneAddress: phoneAddress, address: number, name: contact.name)) {
      await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
                title: const Text('Messages unavailable'),
                content: Text(ref.read(messagesProvider).error ??
                    'Connect your phone and allow Message Access, then try again.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'))
                ],
              ));
      return;
    }
    ref.read(appProvider.notifier).update(AppState.messages);
  }

  Future<void> _callContact(
    BuildContext context,
    WidgetRef ref,
    PhoneContact contact,
  ) async {
    if (contact.numbers.length == 1) {
      await ref
          .read(callStateProvider.notifier)
          .startCall(contact.primaryNumber, name: contact.name);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: AGLDemoColors.gradientBackgroundDarkColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Call ${contact.name}'),
        children: [
          for (final number in contact.numbers)
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              onPressed: () {
                Navigator.pop(context);
                ref
                    .read(callStateProvider.notifier)
                    .startCall(number, name: contact.name);
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.call_rounded,
                    color: AGLDemoColors.greenColor,
                  ),
                  const SizedBox(width: 16),
                  Text(number, style: const TextStyle(fontSize: 18)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DialView extends ConsumerWidget {
  const _DialView({
    required this.number,
    required this.contacts,
    required this.landscape,
    required this.enabled,
    required this.onDigit,
    required this.onClear,
    required this.onSelectNumber,
    required this.onDelete,
  });
  final String number;
  final List<PhoneContact> contacts;
  final bool landscape;
  final bool enabled;
  final ValueChanged<String> onDigit;
  final VoidCallback onClear;
  final ValueChanged<String> onSelectNumber;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = _matchingContactNumbers(contacts, number);
    final normalized = _dialMatchNumber(number);
    final exactMatch = matches
        .where((match) => _dialMatchNumber(match.number) == normalized)
        .firstOrNull;
    final numberArea = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Center(
        child: number.isEmpty
            ? const Text(
                'Enter a number',
                style: TextStyle(
                  color: AGLDemoColors.periwinkleColor,
                  fontSize: 18,
                ),
              )
            : FittedBox(
                child: Text(
                  number,
                  key: const ValueKey('dialed-number'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
      ),
    );
    final suggestions = matches.isEmpty
        ? const SizedBox.shrink()
        : ConstrainedBox(
            constraints: BoxConstraints(maxHeight: landscape ? 240 : 180),
            child: ListView.separated(
              key: const ValueKey('dial-contact-suggestions'),
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: matches.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final match = matches[index];
                return Semantics(
                  button: true,
                  label: 'Use ${match.contact.name}, ${match.number}',
                  child: Material(
                    color: AGLDemoColors.resolutionBlueColor,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: ValueKey(
                        'dial-suggestion-${match.contact.id}-${match.number}',
                      ),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onSelectNumber(match.number),
                      child: ExcludeSemantics(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 64),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                CallAvatar(
                                  photo: match.contact.photo,
                                  size: 44,
                                  backgroundColor:
                                      AGLDemoColors.backgroundInsetColor,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        match.contact.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        match.number,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AGLDemoColors.periwinkleColor,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.north_west_rounded,
                                  color: AGLDemoColors.jordyBlueColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
    final keypad = PhoneKeypad(
      key: const ValueKey('dial-keypad'),
      keyPrefix: 'dial-key',
      onKeyPressed: onDigit,
      onZeroLongPress: () => onDigit('+'),
    );
    final actions = Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: number.isEmpty ? null : onClear,
            child: const Text('Clear', style: TextStyle(fontSize: 17)),
          ),
        ),
        Expanded(
          child: Center(
            child: SizedBox.square(
              dimension: 96,
              child: ElevatedButton(
                key: const ValueKey('dial-call'),
                onPressed: !enabled || number.isEmpty
                    ? null
                    : () => ref
                        .read(callStateProvider.notifier)
                        .startCall(number, name: exactMatch?.contact.name),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AGLDemoColors.greenColor,
                  disabledBackgroundColor: AGLDemoColors.resolutionBlueColor,
                  foregroundColor: AGLDemoColors.backgroundInsetColor,
                  shape: const CircleBorder(),
                ),
                child: const Tooltip(
                  message: 'Call',
                  child: Icon(
                    Icons.call_rounded,
                    size: 42,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: IconButton(
            tooltip: 'Delete last digit',
            onPressed: number.isEmpty ? null : onDelete,
            icon: const Icon(Icons.backspace_outlined),
            color: AGLDemoColors.periwinkleColor,
            iconSize: 30,
          ),
        ),
      ],
    );
    if (landscape) {
      return Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: suggestions),
                numberArea,
              ],
            ),
          ),
          const SizedBox(width: 40),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  keypad,
                  const SizedBox(height: 16),
                  actions,
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < 680) {
          return SingleChildScrollView(
            child: Column(
              children: [
                suggestions,
                numberArea,
                const SizedBox(height: 4),
                keypad,
                const SizedBox(height: 16),
                actions,
                const SizedBox(height: 32),
              ],
            ),
          );
        }
        return Column(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: suggestions,
              ),
            ),
            numberArea,
            const SizedBox(height: 4),
            keypad,
            const SizedBox(height: 16),
            actions,
            const SizedBox(height: 32),
          ],
        );
      },
    );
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

class _PhoneRow extends StatelessWidget {
  const _PhoneRow({
    this.wifiGradient = false,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.primaryIcon,
    required this.onPrimary,
    this.onMessage,
    this.meta,
    this.statusIcon,
    this.statusLabel,
    this.statusColor,
  });
  final Widget leading;
  final bool wifiGradient;
  final String title;
  final String subtitle;
  final String? meta;
  final IconData? statusIcon;
  final String? statusLabel;
  final Color? statusColor;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final VoidCallback? onMessage;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 128),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          gradient: wifiGradient
              ? const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xff2388e8),
                    AGLDemoColors.buttonFillEnabledColor
                  ],
                )
              : const LinearGradient(
                  colors: [
                    Colors.black,
                    AGLDemoColors.gradientBackgroundDarkColor
                  ],
                ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      if (statusIcon != null) ...[
                        Icon(
                          statusIcon,
                          size: 17,
                          color: statusColor,
                          semanticLabel: statusLabel,
                        ),
                        const SizedBox(width: 7),
                      ],
                      Flexible(
                        child: Text(
                          subtitle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AGLDemoColors.periwinkleColor,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (meta != null) ...[
              Text(
                meta!,
                style: const TextStyle(
                  color: AGLDemoColors.periwinkleColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 16),
            ],
            if (onMessage != null) ...[
              SizedBox.square(
                  dimension: 64,
                  child: IconButton(
                      tooltip: 'Message $title',
                      onPressed: onMessage,
                      icon: const Icon(Icons.message_outlined),
                      color: AGLDemoColors.periwinkleColor,
                      iconSize: 30)),
              const SizedBox(width: 8),
            ],
            SizedBox.square(
              dimension: 64,
              child: IconButton(
                onPressed: onPrimary,
                tooltip: 'Call $title',
                icon: Icon(primaryIcon),
                color: AGLDemoColors.greenColor,
                iconSize: 30,
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      );
}

class _ContactAvatar extends StatelessWidget {
  const _ContactAvatar({required this.contact});
  final PhoneContact contact;
  @override
  Widget build(BuildContext context) => CallAvatar(
        photo: contact.photo,
        size: 68,
      );
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: 34,
        backgroundColor: AGLDemoColors.resolutionBlueColor,
        child: Text(
          name.isEmpty ? '?' : name[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
