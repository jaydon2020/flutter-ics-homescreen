import 'package:flutter_ics_homescreen/export.dart';

class GenericButton extends StatefulWidget {
  final double height;
  final double width;
  final String text;
  final Function onTap;
  final bool enabled;
  final bool loading;

  const GenericButton({
    super.key,
    required this.height,
    required this.width,
    required this.text,
    required this.onTap,
    this.enabled = true,
    this.loading = false,
  });

  @override
  State<GenericButton> createState() => _GenericButtonState();
}

class _GenericButtonState extends State<GenericButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    LinearGradient gradientEnable1 = const LinearGradient(colors: <Color>[
      Color(0xFF2962FF),
      Color(0x802962FF),
    ]);
    LinearGradient gradientEnable2 = const LinearGradient(colors: <Color>[
      Color(0xFF1A237E),
      Color(0xFF141F64),
    ]);
    final canTap = widget.enabled && !widget.loading;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_pressed && canTap) {
      gradientEnable1 = const LinearGradient(colors: <Color>[
        Color(0x802962FF),
        Color(0xFF2962FF),
      ]);
      gradientEnable2 = const LinearGradient(colors: <Color>[
        Color(0xFF1A237E),
        Color(0xFF1C2D92),
      ]);
    }

    return Semantics(
      button: true,
      enabled: canTap,
      liveRegion: widget.loading,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: canTap ? () => widget.onTap() : null,
          onFocusChange: (focused) => setState(() => _focused = focused),
          onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
          child: Opacity(
            opacity: widget.enabled || widget.loading ? 1 : 0.55,
            child: Container(
              constraints: BoxConstraints(minHeight: widget.height),
              width: widget.width,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: Gradient.lerp(gradientEnable1, gradientEnable2, 0.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black,
                    blurRadius: 2,
                    offset: Offset(0, 2), // Shadow position
                  ),
                ],
                border: Border.all(
                  color: _focused && canTap
                      ? const Color(0xFFC1D8FF)
                      : const Color(0xFF285DF4),
                  width: _focused && canTap ? 3 : 1,
                ),
                borderRadius: const BorderRadius.all(
                  Radius.circular(4),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading) ...[
                    ExcludeSemantics(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          value: reduceMotion ? 0.5 : null,
                          color: const Color(0xFFC1D8FF),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Flexible(
                    child: Text(
                      widget.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFC1D8FF),
                        fontSize: 44,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
