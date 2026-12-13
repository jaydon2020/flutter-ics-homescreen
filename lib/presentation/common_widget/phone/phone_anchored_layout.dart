import 'phone_material.dart';
import 'phone_theme.dart';

/// Keep actions at the bottom while changing content uses the space above them.
/// Short displays can scroll the whole layout without shrinking touch targets.
class PhoneAnchoredLayout extends StatelessWidget {
  const PhoneAnchoredLayout(
      {required this.content,
      required this.footer,
      required this.minimumHeight,
      this.header,
      super.key});
  final Widget content, footer;
  final Widget? header;
  final double minimumHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: SizedBox(
            height: constraints.maxHeight < minimumHeight + PhoneSpace.xl
                ? minimumHeight + PhoneSpace.xl
                : constraints.maxHeight,
            child: Column(children: [
              if (header != null) ...[
                header!,
                const SizedBox(height: PhoneSpace.xl)
              ],
              Expanded(child: content),
              const SizedBox(height: PhoneSpace.xl),
              footer,
            ]),
          ),
        ),
      );
}
