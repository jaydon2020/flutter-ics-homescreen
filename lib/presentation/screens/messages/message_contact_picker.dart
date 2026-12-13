import 'package:flutter_ics_homescreen/export.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/phone_ui.dart';

class MessageContactPicker extends ConsumerStatefulWidget {
  const MessageContactPicker({
    required this.phoneAddress,
    this.dismissWithoutActiveCall = false,
    super.key,
  });

  final String phoneAddress;
  final bool dismissWithoutActiveCall;

  @override
  ConsumerState<MessageContactPicker> createState() =>
      _MessageContactPickerState();
}

class _MessageContactPickerState extends ConsumerState<MessageContactPicker> {
  final _searchController = TextEditingController();
  final _keyboardController = AglTextKeyboardController();
  String _query = '';
  bool _keyboardOpen = false;
  bool _refreshing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_keyboardOpen) return;
    setState(() => _keyboardOpen = true);
    await showAglTextKeyboard(
        context: context,
        controller: _searchController,
        title: 'Search contacts',
        showInput: false,
        keyboardController: _keyboardController,
        onChanged: (value) {
          if (mounted) setState(() => _query = value);
        });
    if (mounted) setState(() => _keyboardOpen = false);
  }

  Future<void> _refresh() async {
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
    ref.listen<String?>(
      phoneDataProvider.select((phone) => phone.deviceAddress),
      (previous, next) {
        if (next != widget.phoneAddress && _keyboardOpen) {
          _keyboardController.close();
        }
      },
    );
    ref.listen<CallState>(
      callStateProvider,
      (previous, next) {
        final incomingArrived = next.status == CallStatus.incoming &&
            previous?.status != CallStatus.incoming;
        if (incomingArrived && _keyboardOpen) {
          _keyboardController.close();
        }
        if (widget.dismissWithoutActiveCall &&
            (!next.hasCall || incomingArrived)) {
          if (_keyboardOpen) _keyboardController.close();
          final route = ModalRoute.of(context);
          if (mounted && route != null && route.isActive) {
            Navigator.of(context).removeRoute(route);
          }
        }
      },
    );
    final phone = ref.watch(phoneDataProvider);
    final connected = phone.deviceAddress == widget.phoneAddress;
    final contacts = connected && phone.contactsAddress == widget.phoneAddress
        ? phone.contacts
            .where((contact) =>
                contact.numbers.any((number) => number.trim().isNotEmpty))
            .where((contact) => phoneContactMatchesQuery(contact, _query))
            .toList()
        : <PhoneContact>[];
    contacts
        .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return PhoneThemeScope(
      child: Dialog(
        backgroundColor: PhoneTheme.transparent,
        insetPadding: const EdgeInsets.all(PhoneSpace.xl),
        child: SizedBox(
          width: 760,
          height: MediaQuery.sizeOf(context).height * .8,
          child: PhoneCard(
            child: Column(children: [
              Row(children: [
                const Expanded(
                    child: PhoneText('Choose a contact',
                        role: PhoneTextRole.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis)),
                PhoneActionButton(
                    label: 'Close contact list',
                    icon: Icons.close_rounded,
                    onPressed: () => Navigator.of(context).pop()),
              ]),
              const SizedBox(height: PhoneSpace.lg),
              PhoneSearchRefreshBar(
                  controller: _searchController,
                  hintText: 'Search contacts',
                  onTapField: _search,
                  onChanged: (value) => setState(() => _query = value),
                  refreshTooltip: 'Refresh contacts',
                  refreshing: _refreshing || phone.busy,
                  onRefresh: connected && !phone.busy ? _refresh : null),
              const SizedBox(height: PhoneSpace.lg),
              Expanded(
                  child: contacts.isEmpty
                      ? PhoneEmptyState(
                          icon: Icons.contacts_rounded,
                          title: _query.isEmpty
                              ? 'No contacts available'
                              : 'No matching contacts',
                          subtitle: _query.isEmpty
                              ? 'Connect your phone and allow contact sharing.'
                              : 'Try another name or number.')
                      : PhoneScrollView(
                          itemCount: contacts.length,
                          builder: (context, controller) => ListView.separated(
                                controller: controller,
                                padding: PhoneMetrics.listInset,
                                itemCount: contacts.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: PhoneSpace.sm),
                                itemBuilder: (context, index) {
                                  final contact = contacts[index];
                                  return PhoneListTile(
                                      leading: CallAvatar(
                                          photo: contact.photo,
                                          size: PhoneMetrics.contactAvatar),
                                      title: contact.name,
                                      subtitle: contact.primaryNumber,
                                      onTap: () =>
                                          Navigator.of(context).pop(contact));
                                },
                              ))),
            ]),
          ),
        ),
      ),
    );
  }
}
