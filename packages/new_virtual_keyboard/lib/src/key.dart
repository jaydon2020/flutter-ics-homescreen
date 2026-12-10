part of virtual_keyboard;

/// Virtual Keyboard key
class VirtualKeyboardKey {
  late final String? text;
  late final String? capsText;
  late final VirtualKeyboardKeyType keyType;
  late final VirtualKeyboardKeyAction? action;

  VirtualKeyboardKey(
      {this.text, this.capsText, required this.keyType, this.action});
}
