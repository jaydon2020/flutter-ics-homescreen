part of virtual_keyboard;

const _keyRows = [
  '1234567890',
  'qwertyuiop',
  "asdfghjkl;'",
  'zxcvbnm,./',
  '@_'
];
const _keyRowsNumeric = ['123', '456', '789', '.0'];

VirtualKeyboardKey _action(VirtualKeyboardKeyAction action, [String? text]) =>
    VirtualKeyboardKey(
        keyType: VirtualKeyboardKeyType.Action,
        action: action,
        text: text,
        capsText: text);

List<VirtualKeyboardKey> _letters(String row) => [
      for (final letter in row.split(''))
        VirtualKeyboardKey(
            text: letter,
            capsText: letter.toUpperCase(),
            keyType: VirtualKeyboardKeyType.String),
    ];

List<List<VirtualKeyboardKey>> _getKeyboardRows() => [
      _letters(_keyRows[0]),
      [..._letters(_keyRows[1]), _action(VirtualKeyboardKeyAction.Backspace)],
      [
        ..._letters(_keyRows[2]),
        _action(VirtualKeyboardKeyAction.Return, '\n')
      ],
      [
        _action(VirtualKeyboardKeyAction.Shift),
        ..._letters(_keyRows[3]),
        _action(VirtualKeyboardKeyAction.Shift)
      ],
      _letters(_keyRows[4])
        ..insert(1, _action(VirtualKeyboardKeyAction.Space, ' ')),
    ];

List<List<VirtualKeyboardKey>> _getKeyboardRowsNumeric() => [
      for (var i = 0; i < _keyRowsNumeric.length; i++)
        [
          ..._letters(_keyRowsNumeric[i]),
          if (i == 3) _action(VirtualKeyboardKeyAction.Backspace)
        ],
    ];
