import 'phone_material.dart';
import 'phone_theme.dart';
import 'phone_text.dart';

class CallAvatar extends StatefulWidget {
  const CallAvatar(
      {required this.photo,
      this.size = PhoneMetrics.avatar,
      this.icon = Icons.person_rounded,
      this.initials,
      this.tone = PhoneTone.muted,
      this.borderTone,
      this.animateGlow = false,
      super.key});
  final Uint8List? photo;
  final double size;
  final IconData icon;
  final String? initials;
  final PhoneTone tone;
  final PhoneTone? borderTone;
  final bool animateGlow;

  @override
  State<CallAvatar> createState() => _CallAvatarState();
}

class _CallAvatarState extends State<CallAvatar>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _pulse;

  void _syncAnimation(bool active) {
    if (active) {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2200),
      );
      _pulse ??= CurvedAnimation(
        parent: _controller!,
        curve: Curves.easeInOut,
      );
      if (!_controller!.isAnimating) {
        _controller!.repeat(reverse: true);
      }
    } else {
      _controller?.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation(widget.animateGlow &&
        widget.borderTone != null &&
        !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void didUpdateWidget(covariant CallAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation(widget.animateGlow &&
        widget.borderTone != null &&
        !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget fallback() => widget.initials == null
        ? Icon(widget.icon,
            size: widget.size * .52,
            color: PhoneTheme.colors(context).tone(widget.tone))
        : PhoneText(widget.initials!, role: PhoneTextRole.section);
    final core = Container(
        width: widget.size,
        height: widget.size,
        clipBehavior: Clip.antiAlias,
        decoration: PhoneTheme.decoration(context, PhoneSurface.key,
            round: true, borderTone: widget.borderTone),
        child: Center(
            child: widget.photo == null || widget.photo!.isEmpty
                ? fallback()
                : Image.memory(widget.photo!,
                    width: widget.size,
                    height: widget.size,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => fallback())));
    if (!widget.animateGlow || widget.borderTone == null) return core;
    final glowColor = PhoneTheme.colors(context).tone(widget.borderTone!);
    final haloExtent = widget.size * 1.45;
    Widget buildHalo(double t) {
      final innerAlpha = 0.20 + 0.16 * t;
      final midAlpha = 0.08 + 0.08 * t;
      final spread = 4.0 + 12.0 * t;
      final blur = 22.0 + 18.0 * t;
      return SizedBox.square(
        dimension: widget.size,
        child: OverflowBox(
          maxWidth: haloExtent,
          maxHeight: haloExtent,
          child: SizedBox(
            width: haloExtent,
            height: haloExtent,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                IgnorePointer(
                  child: Container(
                    width: haloExtent,
                    height: haloExtent,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          glowColor.withValues(alpha: innerAlpha),
                          glowColor.withValues(alpha: midAlpha),
                          Colors.transparent,
                        ],
                        stops: const [0.48, 0.74, 1.0],
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: glowColor.withValues(alpha: 0.18 + 0.14 * t),
                        blurRadius: blur,
                        spreadRadius: spread,
                      ),
                    ],
                  ),
                  child: core,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final pulse = _pulse;
    if (pulse == null || MediaQuery.disableAnimationsOf(context)) {
      return buildHalo(0.5);
    }
    return AnimatedBuilder(
      animation: pulse,
      builder: (_, __) => buildHalo(pulse.value),
    );
  }
}
