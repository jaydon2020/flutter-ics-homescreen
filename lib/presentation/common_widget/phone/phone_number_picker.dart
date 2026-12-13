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
                                    role: PhoneTextRole.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis))),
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
