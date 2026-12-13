import 'dart:ui';
import 'package:flutter/services.dart';

import 'package:bluez_native/bluez_native.dart';
import 'package:flutter_ics_homescreen/presentation/common_widget/agl_text_keyboard.dart';
import 'package:new_virtual_keyboard/virtual_keyboard.dart';

import '../../../../../../../export.dart';
import 'bluetooth_dialog.dart';

/// Full-screen overlay for incoming Bluetooth pairing requests.
///
/// Redesigned to follow native Android/iOS pairing dialog conventions:
///  - Device name displayed prominently at the top of the body
///  - PIN/passkey codes shown inside a distinct highlighted card
///    (matches Android's code-display container)
///  - Instruction text is secondary, below the code
///  - Input field for manual code entry uses native-style decoration
class BluetoothPairingRequest extends ConsumerStatefulWidget {
  const BluetoothPairingRequest({super.key});

  @override
  ConsumerState<BluetoothPairingRequest> createState() =>
      _BluetoothPairingRequestState();
}

class _BluetoothPairingRequestState
    extends ConsumerState<BluetoothPairingRequest>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final FocusScopeNode _pairingFocus = FocusScopeNode(
      debugLabel: 'Bluetooth pairing',
      traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop);
  late final AnimationController _popupController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    reverseDuration: const Duration(milliseconds: 200),
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _popupController,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeInCubic,
  );
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _popupController,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  bool _keyboardVisible = true;
  bool _dismissing = false;
  String? _inputError;

  @override
  void initState() {
    super.initState();
    if (ref.read(bluetoothProvider).pairingRequest != null) {
      _popupController.forward();
    }
    ref.listenManual<BlueZAgentRequest?>(
      bluetoothProvider.select((state) => state.pairingRequest),
      (previous, next) {
        if (next != null && next != previous) {
          _dismissing = false;
          _popupController.forward(from: 0);
        } else if (next == null) {
          _dismissing = false;
          _popupController.value = 0;
        }
        if (next != previous) {
          _inputError = null;
        }
        final isInput = next?.requestType == AgentRequestType.requestPinCode ||
            next?.requestType == AgentRequestType.requestPasskey;
        if (next != previous && isInput) {
          _controller.clear();
          _keyboardVisible = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && ref.read(bluetoothProvider).pairingRequest == next) {
              _inputFocus.requestFocus();
            }
          });
        }
      },
    );
  }

  Future<void> _animateCancel(
    BluetoothNotifier notifier,
    BlueZAgentRequest request,
  ) async {
    if (_dismissing) return;
    _dismissing = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      await _popupController.reverse();
    }
    if (!mounted ||
        !_dismissing ||
        ref.read(bluetoothProvider).pairingRequest?.requestId !=
            request.requestId) {
      return;
    }
    await notifier.respondToPairing(accepted: false);
  }

  @override
  void dispose() {
    _curved.dispose();
    _fade.dispose();
    _popupController.dispose();
    _inputFocus.dispose();
    _pairingFocus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = ref.watch(
      bluetoothProvider.select((state) => state.pairingRequest),
    );
    if (request == null) return const SizedBox.shrink();

    final notifier = ref.read(bluetoothProvider.notifier);
    final device = notifier.deviceForPairingRequest(request);
    final deviceName = device != null
        ? bluetoothDeviceName(device)
        : _addressFromPath(request.devicePath);

    final isInput = request.requestType == AgentRequestType.requestPinCode ||
        request.requestType == AgentRequestType.requestPasskey;
    final code = _pairingCode(request);

    return Positioned.fill(
      child: BlockSemantics(
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          namesRoute: true,
          label: 'Bluetooth pairing request',
          child: FadeTransition(
            opacity: _fade,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: FocusScope(
                autofocus: true,
                node: _pairingFocus,
                child: Material(
                  color: const Color(0xB20A1238),
                  child: Column(children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.06),
                              end: Offset.zero,
                            ).animate(_fade),
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.90, end: 1.0)
                                  .animate(_curved),
                              child: BluetoothDialog(
                  key: ValueKey(request.devicePath),
                  title: 'Pairing Request',
                  body: Column(
                    children: [
                      // ── Device name (most prominent, native convention) ──
                      Text(
                        deviceName,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Code display / input / switch description ──
                      if (isInput)
                        _PairingCodeInput(
                          controller: _controller,
                          focusNode: _inputFocus,
                          onTap: () {
                            _inputFocus.requestFocus();
                            setState(() => _keyboardVisible = true);
                          },
                          isPasskey: request.requestType ==
                              AgentRequestType.requestPasskey,
                        )
                      else if (code != null)
                        _PairingCodeCard(code: code),

                      if (isInput && _inputError != null) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(_inputError!,
                              style: const TextStyle(
                                  color: Colors.orangeAccent, fontSize: 22)),
                        ),
                      ],
                      if (isInput || code != null) const SizedBox(height: 20),

                      // ── Instruction text (secondary, below code) ──
                      Text(
                        isInput
                            ? request.requestType ==
                                    AgentRequestType.requestPasskey
                                ? 'Enter the six-digit passkey shown on your device.'
                                : 'Enter your device’s numeric pairing PIN.'
                            : code == null
                                ? 'Allow this device to pair?'
                                : !request.needsResponse
                                    ? 'Enter this code on your device.'
                                    : 'Confirm this code matches your device.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AGLDemoColors.periwinkleColor,
                          fontSize: 26,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  cancelLabel: 'Cancel',
                  onCancel: () => _animateCancel(notifier, request),
                  confirmLabel: request.needsResponse ? 'Confirm' : null,
                  onConfirm: request.needsResponse
                      ? () {
                          if (_dismissing) return;
                          final error = pairingInputError(
                              request.requestType, _controller.text);
                          if (error != null) {
                            setState(() {
                              _inputError = error;
                              _keyboardVisible = true;
                            });
                            _inputFocus.requestFocus();
                            return;
                          }
                          notifier.respondToPairing(
                              accepted: true,
                              response: isInput ? _controller.text : null);
                        }
                      : null,
                ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isInput && _keyboardVisible)
                  AglTextKeyboard(
                    controller: _controller,
                    type: VirtualKeyboardType.Numeric,
                    onChanged: (_) {
                      if (_inputError != null) setState(() => _inputError = null);
                    },
                    maxLength:
                        request.requestType == AgentRequestType.requestPasskey
                            ? 6
                            : 16,
                    onSubmit: () => setState(() => _keyboardVisible = false),
                  ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PIN/passkey code display card
// ---------------------------------------------------------------------------

/// Displays a pairing code inside a contained, highlighted card.
/// Matches native Android Bluetooth pairing which shows the passkey in a
/// distinct, centered container with monospace-like typography.
class _PairingCodeCard extends StatelessWidget {
  const _PairingCodeCard({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      decoration: BoxDecoration(
        color: AGLDemoColors.neonBlueColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AGLDemoColors.jordyBlueColor.withValues(alpha: 0.25),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          code,
          maxLines: 1,
          style: GoogleFonts.brunoAce(
            color: Colors.white,
            fontSize: 64,
            letterSpacing: 10,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PIN/passkey input field
// ---------------------------------------------------------------------------

/// Text field for manual code entry, styled to match the code card aesthetic.
class _PairingCodeInput extends StatelessWidget {
  const _PairingCodeInput(
      {required this.controller,
      required this.isPasskey,
      required this.focusNode,
      required this.onTap});

  final TextEditingController controller;
  final bool isPasskey;
  final FocusNode focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AGLDemoColors.neonBlueColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AGLDemoColors.jordyBlueColor.withValues(alpha: 0.3),
          ),
        ),
        child: Semantics(
          label: isPasskey ? 'Six-digit passkey' : 'Bluetooth PIN',
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            showCursor: true,
            onTap: onTap,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.none,
            maxLength: isPasskey ? 6 : 16,
            style: GoogleFonts.brunoAce(
              color: Colors.white,
              fontSize: 48,
              letterSpacing: 6,
            ),
            decoration: InputDecoration(
              hintText: isPasskey ? '000000' : 'Enter PIN',
              hintStyle: TextStyle(
                color: AGLDemoColors.periwinkleColor.withValues(alpha: 0.7),
                fontSize: isPasskey ? 40 : 28,
                letterSpacing: isPasskey ? 6 : 1,
              ),
              counterText: '',
              border: InputBorder.none,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String? _pairingCode(BlueZAgentRequest request) {
  switch (request.requestType) {
    case AgentRequestType.requestConfirmation:
    case AgentRequestType.displayPasskey:
      return request.passkey.toString().padLeft(6, '0');
    case AgentRequestType.displayPinCode:
      return request.pinCode;
    default:
      return null;
  }
}

String _addressFromPath(String path) =>
    path.split('/').last.replaceFirst('dev_', '').replaceAll('_', ':');
