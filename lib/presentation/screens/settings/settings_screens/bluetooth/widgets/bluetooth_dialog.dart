import 'dart:ui';

import 'package:bluez_native/bluez_native.dart';

import '../../../../../../../export.dart';

Future<bool> showBluetoothConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xB20A1238),
      builder: (dialogContext) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: BluetoothDialog(
            title: title,
            body: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AGLDemoColors.periwinkleColor,
                fontSize: 28,
              ),
            ),
            cancelLabel: 'Cancel',
            onCancel: () => Navigator.of(dialogContext).pop(false),
            confirmLabel: confirmLabel,
            onConfirm: () => Navigator.of(dialogContext).pop(true),
          ),
        ),
      ),
    ) ??
    false;

Future<void> connectBluetoothDevice(
  WidgetRef ref,
  BlueZDevice device,
) async {
  await ref.read(bluetoothProvider.notifier).pairAndConnect(device);
}

/// Reusable dialog shell for Bluetooth pairing and confirmation flows.
///
/// Layout follows native Android/iOS Bluetooth pairing sheet conventions:
///  - Bluetooth icon + title header (matches Android's system dialog)
///  - Centered body region with generous but proportional padding
///  - Cancel (outline/text) vs Confirm (filled primary) button pair,
///    right-aligned confirm following Material 3 dialog button placement
///
/// Retains the AGL glassmorphic visual identity (gradient border, radial
/// background, backdrop blur) while adopting native-style interaction layout.
class BluetoothDialog extends StatelessWidget {
  const BluetoothDialog({
    super.key,
    required this.title,
    required this.body,
    required this.cancelLabel,
    this.confirmLabel,
    this.onConfirm,
    this.onCancel,
  });

  final String title;
  final Widget body;

  /// `null` renders a single confirmation action.
  final String? cancelLabel;
  final String? confirmLabel;

  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
        // ponytail: one-pixel gradient border, same as before
        gradient: LinearGradient(
          colors: [
            AGLDemoColors.periwinkleColor.withValues(alpha: 0.2),
            AGLDemoColors.periwinkleColor,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 16,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(1),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: const RadialGradient(
            radius: 1,
            colors: [AGLDemoColors.backgroundInsetColor, Colors.black],
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogHeader(title: title),
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 32, 40, 40),
              child: body,
            ),
            _DialogActions(
              cancelLabel: cancelLabel,
              confirmLabel: confirmLabel,
              onCancel: onCancel,
              onConfirm: onConfirm,
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Header with Bluetooth icon + title, matching native Android pairing sheets
/// which always show the system Bluetooth icon alongside the dialog title.
class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.center,
          colors: [
            AGLDemoColors.jordyBlueColor.withValues(alpha: 0.15),
            AGLDemoColors.jordyBlueColor.withValues(alpha: 0),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: AGLDemoColors.jordyBlueColor.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.bluetooth,
            color: AGLDemoColors.jordyBlueColor,
            size: 36,
          ),
          const SizedBox(width: 14),
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Button bar matching the Time screen's AGL gradient Confirm/Cancel buttons.
class _DialogActions extends StatelessWidget {
  const _DialogActions({
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onConfirm,
    this.onCancel,
  });

  final String? cancelLabel;
  final String? confirmLabel;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        border: Border(
          top: BorderSide(
            color: AGLDemoColors.periwinkleColor.withValues(alpha: 0.12),
          ),
        ),
      ),
      child: Row(
        children: [
          if (cancelLabel != null) ...[
            Expanded(
              child: _TimeStyleButton(
                label: cancelLabel!,
                onTap: onCancel,
              ),
            ),
            if (confirmLabel != null) const SizedBox(width: 20),
          ],
          if (confirmLabel != null)
            Expanded(
              child: _TimeStyleButton(
                label: confirmLabel!,
                onTap: onConfirm,
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeStyleButton extends StatelessWidget {
  const _TimeStyleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(3),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 80),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.7),
                  blurRadius: 1.5,
                  offset: const Offset(1, 2),
                ),
              ],
              gradient: LinearGradient(colors: [
                AGLDemoColors.resolutionBlueColor,
                AGLDemoColors.neonBlueColor.withValues(alpha: 0.15),
              ]),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(
                color: AGLDemoColors.neonBlueColor.withValues(alpha: 0.20),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AGLDemoColors.periwinkleColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 40,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
