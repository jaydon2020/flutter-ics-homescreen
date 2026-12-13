import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';
import 'phone_interactive_card.dart';
import 'phone_action_button.dart';
import 'phone_inline_icon_button.dart';

class PhoneReplyComposer extends StatelessWidget {
  const PhoneReplyComposer(
      {required this.draft,
      required this.keyboardOpen,
      required this.sending,
      this.syncing = false,
      required this.dictating,
      required this.enabled,
      this.onVoice,
      this.onClear,
      required this.onDraftTap,
      required this.onKeyboardToggle,
      required this.onSend,
      super.key});
  final String draft;
  final bool keyboardOpen, sending, syncing, dictating, enabled;
  final VoidCallback? onVoice, onClear;
  final VoidCallback onDraftTap, onKeyboardToggle, onSend;
  @override
  Widget build(BuildContext context) => Row(children: [
        if (onVoice != null) ...[
          PhoneActionButton(
              label: dictating ? 'Listening for reply' : 'Voice reply',
              icon: dictating ? Icons.hearing_rounded : Icons.mic_rounded,
              onPressed: !enabled || sending || dictating ? null : onVoice),
          const SizedBox(width: PhoneSpace.md),
        ],
        Expanded(
            child: PhoneInteractiveCard(
                onTap: enabled ? onDraftTap : null,
                canRequestFocus: false,
                focused: keyboardOpen,
                surface: PhoneSurface.inset,
                minHeight: PhoneMetrics.inputHeight,
                padding: PhoneMetrics.inputPadding,
                child: Row(children: [
                  Expanded(
                      child: Semantics(
                          textField: true,
                          label: 'Reply message',
                          enabled: enabled,
                          value: draft,
                          hint: 'Tap to type a reply',
                          onTap: enabled ? onDraftTap : null,
                          child: ExcludeSemantics(
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: PhoneSpace.sm),
                                  child: PhoneText(
                                      draft.isEmpty
                                          ? (onVoice != null
                                              ? 'Reply or dictate...'
                                              : 'Tap to type a reply...')
                                          : '$draft${keyboardOpen ? '│' : ''}',
                                      role: PhoneTextRole.section,
                                      tone: draft.isEmpty
                                          ? PhoneTone.muted
                                          : PhoneTone.primary,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis))))),
                  if (onClear != null && draft.isNotEmpty) ...[
                    PhoneInlineIconButton(
                        label: 'Clear reply',
                        icon: Icons.clear_rounded,
                        tone: PhoneTone.muted,
                        onPressed: enabled && !sending ? onClear : null),
                    const SizedBox(width: PhoneSpace.sm),
                  ],
                  PhoneInlineIconButton(
                      label: keyboardOpen
                          ? 'Hide reply keyboard'
                          : 'Show reply keyboard',
                      icon: Icons.keyboard_rounded,
                      onPressed: enabled ? onKeyboardToggle : null),
                ]))),
        const SizedBox(width: PhoneSpace.md),
        PhoneActionButton(
            label: sending
                ? 'Sending reply'
                : syncing
                    ? 'Syncing messages'
                    : 'Send reply',
            icon: Icons.send_rounded,
            kind: PhoneActionKind.filledCircle,
            tone: PhoneTone.positive,
            busy: sending || syncing,
            onPressed: draft.trim().isEmpty || !enabled || sending || syncing
                ? null
                : onSend),
      ]);
}
