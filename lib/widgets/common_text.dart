import 'package:material_ui/material_ui.dart';
import 'package:golden_price/core/constants/color_customs.dart';

class CommonText extends StatelessWidget {
  final String text;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final String? fontFamily;
  final TextAlign? textAlign;
  final TextOverflow? textOverflow;
  final bool? softWrap;
  final double? letterSpace;
  final TextDecoration? textDecoration;
  final FontStyle? fontStyle;

  const CommonText({
    super.key,
    required this.text,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.fontFamily,
    this.textAlign,
    this.textOverflow,
    this.softWrap,
    this.textDecoration,
    this.letterSpace,
    this.fontStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      overflow: textOverflow,
      text,
      textAlign: textAlign,
      softWrap: softWrap,
      style: TextStyle(
          decoration: textDecoration,
          color: color ??
              (CorePalette.of(context).isDark
                  ? CorePalette.of(context).text
                  : blackNavy),
          fontSize: fontSize,
          fontFamily: fontFamily,
          letterSpacing: letterSpace,
          fontWeight: fontWeight,
          fontStyle: fontStyle),
    );
  }
}
