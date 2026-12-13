import 'phone_material.dart';
import 'package:flutter_ics_homescreen/presentation/screens/media/segmented_buttons.dart';

class PhoneTabs extends StatelessWidget {
  const PhoneTabs(
      {required this.items,
      required this.selected,
      required this.onChanged,
      super.key});
  final List<String> items;
  final String selected;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: SegmentedButtons(
                  navItems: items,
                  selectedNav: selected,
                  onChanged: onChanged))));
}
