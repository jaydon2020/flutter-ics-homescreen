part of virtual_keyboard;

/// The default keyboard height. Can we overriden by passing
///  `height` argument to `VirtualKeyboard` widget.
const double _virtualKeyboardDefaultHeight = 300;

const int _virtualKeyboardBackspaceEventPerioud = 250;

/// Virtual Keyboard widget.
class VirtualKeyboard extends StatefulWidget {
  /// Keyboard Type: Should be inited in creation time.
  final VirtualKeyboardType type;

  /// Callback for Key press event. Called with pressed `Key` object.
  final ValueChanged<VirtualKeyboardKey> onKeyPress;

  /// Virtual keyboard height. Default is 300
  final double height;

  /// Color for key texts and icons.
  final Color textColor;

  /// Font size for keyboard keys.
  final double fontSize;

  /// The builder function will be called for each Key object.
  final Widget Function(BuildContext context, VirtualKeyboardKey key)? builder;

  /// Set to true if you want only to show Caps letters.
  final bool alwaysCaps;

  VirtualKeyboard(
      {Key? key,
      required this.type,
      required this.onKeyPress,
      this.builder,
      this.height = _virtualKeyboardDefaultHeight,
      this.textColor = Colors.black,
      this.fontSize = 14,
      this.alwaysCaps = false})
      : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _VirtualKeyboardState();
  }
}

/// Holds the state for Virtual Keyboard class.
class _VirtualKeyboardState extends State<VirtualKeyboard> {
  bool isShiftEnabled = false;

  TextStyle get textStyle =>
      TextStyle(fontSize: widget.fontSize, color: widget.textColor);

  @override
  Widget build(BuildContext context) => SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _rows(),
        ),
      );

  /// Returns the rows for keyboard.
  List<Widget> _rows() => [
        for (final row in widget.type == VirtualKeyboardType.Numeric
            ? _getKeyboardRowsNumeric()
            : _getKeyboardRows())
          Material(
            color: Colors.transparent,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final key in row)
                    widget.builder?.call(context, key) ??
                        switch (key.keyType) {
                          VirtualKeyboardKeyType.String =>
                            _keyboardDefaultKey(key),
                          VirtualKeyboardKeyType.Action =>
                            _keyboardDefaultActionKey(key),
                        },
                ]),
          ),
      ];

  Timer? _backspaceTimer;

  void _stopBackspace() {
    _backspaceTimer?.cancel();
    _backspaceTimer = null;
  }

  @override
  void dispose() {
    _stopBackspace();
    super.dispose();
  }

  double get _rowHeight =>
      widget.height /
      (widget.type == VirtualKeyboardType.Numeric
          ? _keyRowsNumeric.length
          : _keyRows.length);

  /// Creates default UI element for keyboard Key.
  Widget _keyboardDefaultKey(VirtualKeyboardKey key) {
    return Expanded(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () {
            widget.onKeyPress(key);
          },
          child: Container(
            height: _rowHeight,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.alwaysCaps
                      ? key.capsText!
                      : (isShiftEnabled ? key.capsText! : key.text!),
                  style: textStyle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Creates default UI element for keyboard Action Key.
  Widget _keyboardDefaultActionKey(VirtualKeyboardKey key) {
    late Widget actionKey;

    switch (key.action) {
      case null:
        throw ArgumentError('An action key requires an action');
      case VirtualKeyboardKeyAction.Backspace:
        actionKey = GestureDetector(
            onLongPress: () {
              _stopBackspace();
              _backspaceTimer = Timer.periodic(
                  const Duration(
                      milliseconds: _virtualKeyboardBackspaceEventPerioud),
                  (_) {
                if (mounted) widget.onKeyPress(key);
              });
            },
            onLongPressUp: _stopBackspace,
            onLongPressCancel: _stopBackspace,
            onLongPressEnd: (_) => _stopBackspace(),
            child: Container(
              height: double.infinity,
              width: double.infinity,
              child: Icon(
                Icons.backspace,
                color: widget.textColor,
                semanticLabel: 'Backspace',
              ),
            ));
        break;
      case VirtualKeyboardKeyAction.Shift:
        actionKey = Icon(Icons.arrow_upward,
            color: widget.textColor, semanticLabel: 'Shift');
        break;
      case VirtualKeyboardKeyAction.Space:
        actionKey = Icon(Icons.space_bar,
            color: widget.textColor, semanticLabel: 'Space');
        break;
      case VirtualKeyboardKeyAction.Return:
        actionKey = Icon(
          Icons.keyboard_return,
          semanticLabel: 'Return',
          color: widget.textColor,
        );
        break;
    }

    final isShift = key.action == VirtualKeyboardKeyAction.Shift;
    return Expanded(
      child: Semantics(
        button: true,
        toggled: isShift ? (widget.alwaysCaps || isShiftEnabled) : null,
        child: InkWell(
          onTap: () {
            if (isShift) {
              if (!widget.alwaysCaps) {
                setState(() {
                  isShiftEnabled = !isShiftEnabled;
                });
              }
            }

            widget.onKeyPress(key);
          },
          child: Container(
            alignment: Alignment.center,
            height: _rowHeight,
            decoration: isShift && (widget.alwaysCaps || isShiftEnabled)
                ? BoxDecoration(
                    color: widget.textColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  )
                : null,
            child: actionKey,
          ),
        ),
      ),
    );
  }
}
