Vendored from new_virtual_keyboard 0.1.4 (https://pub.dev/packages/new_virtual_keyboard).
The upstream MIT license is retained. Local patch cancels repeated Backspace
on gesture cancellation and disposal, and validates nullable action keys for Dart 3.

Local maintenance also removes duplicated widget state and row generation;
action keys include accessibility labels. Layouts and public callbacks are retained.
