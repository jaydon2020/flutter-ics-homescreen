import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_theme_scope.dart';
import 'phone_text.dart';
import 'phone_card.dart';
import 'phone_action_button.dart';

Future<String?> showPhoneNumberPickerDialog({
  required BuildContext context,
  required String title,
  required List<String> numbers,
  required IconData headerIcon,
  required IconData itemIcon,
  PhoneTone itemTone = PhoneTone.accent,
}) =>
    showDialog<String>(
        context: context,
        builder: (context) => PhoneThemeScope(
                child: Dialog(
              backgroundColor: PhoneTheme.transparent,
              insetPadding: const EdgeInsets.symmetric(
                  horizontal: PhoneSpace.xl, vertical: PhoneSpace.xxl),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: PhoneCard(
                      child: SingleChildScrollView(
                          child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Icon(headerIcon,
                            size: 32,
                            color: PhoneTheme.colors(context).tone(itemTone)),
                        const SizedBox(width: PhoneSpace.md),
                        Expanded(
                            child: Semantics(
                                header: true,
                                child: PhoneText(title,
                                    role: PhoneTextRole.title))),
                      ]),
                      const SizedBox(height: PhoneSpace.xl),
                      for (final number in numbers)
                        Padding(
                            padding:
                                const EdgeInsets.only(bottom: PhoneSpace.md),
                            child: PhoneActionButton(
                                label: number,
                                icon: itemIcon,
                                tone: itemTone,
                                kind: PhoneActionKind.pill,
                                onPressed: () =>
                                    Navigator.of(context).pop(number))),
                      const SizedBox(height: PhoneSpace.sm),
                      PhoneActionButton(
                          label: 'Cancel',
                          kind: PhoneActionKind.pill,
                          onPressed: () => Navigator.of(context).pop()),
                    ],
                  )))),
            )));

enum PhoneContactQuickActionType { call, message }

class PhoneContactQuickAction {
  const PhoneContactQuickAction(this.type, this.number);
  final PhoneContactQuickActionType type;
  final String number;
}

Future<PhoneContactQuickAction?> showPhoneContactActionsDialog({
  required BuildContext context,
  required String contactName,
  required List<String> numbers,
}) =>
    showDialog<PhoneContactQuickAction>(
        context: context,
        builder: (context) => PhoneThemeScope(
                child: Dialog(
              backgroundColor: PhoneTheme.transparent,
              insetPadding: const EdgeInsets.symmetric(
                  horizontal: PhoneSpace.xl, vertical: PhoneSpace.xxl),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: PhoneCard(
                      child: SingleChildScrollView(
                          child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Icon(Icons.person_rounded,
                            size: 32,
                            color: PhoneTheme.colors(context)
                                .tone(PhoneTone.accent)),
                        const SizedBox(width: PhoneSpace.md),
                        Expanded(
                            child: Semantics(
                                header: true,
                                child: PhoneText(contactName,
                                    role: PhoneTextRole.title))),
                      ]),
                      const SizedBox(height: PhoneSpace.xl),
                      for (final number in numbers)
                        Padding(
                            padding:
                                const EdgeInsets.only(bottom: PhoneSpace.md),
                            child: PhoneActionButton(
                                label: 'Call $number',
                                icon: Icons.call_rounded,
                                tone: PhoneTone.positive,
                                kind: PhoneActionKind.pill,
                                onPressed: () => Navigator.of(context).pop(
                                    PhoneContactQuickAction(
                                        PhoneContactQuickActionType.call,
                                        number)))),
                      if (numbers.isNotEmpty)
                        Padding(
                            padding:
                                const EdgeInsets.only(bottom: PhoneSpace.md),
                            child: PhoneActionButton(
                                label: 'Send Message',
                                icon: Icons.message_outlined,
                                tone: PhoneTone.accent,
                                kind: PhoneActionKind.pill,
                                onPressed: () => Navigator.of(context).pop(
                                    PhoneContactQuickAction(
                                        PhoneContactQuickActionType.message,
                                        numbers.first)))),
                      const SizedBox(height: PhoneSpace.sm),
                      PhoneActionButton(
                          label: 'Cancel',
                          kind: PhoneActionKind.pill,
                          onPressed: () => Navigator.of(context).pop()),
                    ],
                  )))),
            )));

Future<void> showPhoneNoticeDialog(
        {required BuildContext context,
        required String title,
        required String message}) =>
    showDialog<void>(
        context: context,
        builder: (context) => PhoneThemeScope(
                child: AlertDialog(
              title: PhoneText(title, role: PhoneTextRole.title),
              content: PhoneText(message),
              actions: [
                PhoneActionButton(
                    label: 'OK',
                    kind: PhoneActionKind.pill,
                    onPressed: () => Navigator.pop(context))
              ],
            )));
