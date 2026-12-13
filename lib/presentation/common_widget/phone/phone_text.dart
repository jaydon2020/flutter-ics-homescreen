import 'phone_material.dart';
import 'phone_theme.dart';

class PhoneText extends StatelessWidget {
  const PhoneText(this.data,
      {this.role = PhoneTextRole.body,
      this.tone = PhoneTone.primary,
      this.maxLines,
      this.overflow,
      this.textAlign,
      super.key});
  final String data;
  final PhoneTextRole role;
  final PhoneTone tone;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  @override
  Widget build(BuildContext context) => Text(data,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: PhoneTheme.text(context, role)
          ?.copyWith(color: PhoneTheme.colors(context).tone(tone)));
}
