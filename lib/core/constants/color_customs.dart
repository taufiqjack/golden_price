import 'package:material_ui/material_ui.dart';

const white = Color(0xFFFFFFFF);
const colorPrimary = Color(0xFF45CF8C);
const colorDarkGreen = Color(0xFF32B770);
const colorDarkGreenTwo = Color(0xFF60C78F);
const colorDarkGreenThree = Color(0xFF49BF80);
const colorGreen = Color(0xFF1FB790);
const colorGreenTwo = Color(0xFF1CAF60);
const colorGreenThree = Color(0xffD2EFDF);
const colorGreenLight = Color(0xFFA4DFBF);
const colorGreenLightTwo = Color(0xFF60C78F);
const colorGreenLightThree = Color(0xFFE8F7EF);
const colorGreenLightFour = Color(0xFFBAE7CF);
const colorGreenLightFive = Color(0xffE8F7EF);
const colorGrey = Color(0xFFCCCCCC);
const colorGreyTwo = Color(0xFFEDEDED);
const colorGreyThree = Color(0xFF929292);
const colorGreyFour = Color(0xFFA4A4A4);
const colorGreyFive = Color(0xFF5C5C5C);
const colorGreySix = Color(0xFFDBDBDB);
const colorGreySeven = Color(0xFFAFAFAF);
const colorGreyLight = Color(0xFFC4C4C4);
const colorLightGrey = Color(0xFFC8C8C8);
const colorLightGreyTwo = Color(0xFFF2F2F2);
const colorLightGreyThree = Color(0xFFE7E7E7);
const colorLightGreyFour = Color(0xFFB7B7B7);
const colorLightGreyFive = Color(0xFFF6F6F6);
const colorLightGreySix = Color(0xFF707170);
const colorBlack = Color(0xFF111211);
const colorBlackTwo = Color(0xFF414141);
const textPrimary = Color(0xFF888888);
const colorRed = Color(0xFFE65E5E);
const colorRedTwo = Color(0xFFDF3030);
const colorRedThree = Color(0xFFDC1919);
const colorYellow = Color(0xFFFFBB03);
const colorYellowLight = Color(0xFFFFE49A);
const colorYellowTwo = Color(0xFFFFC21C);
const colorPurple = Color(0xFFB3CAFF);
const colorPurpleTwo = Color(0xFF9AC8FF);
const greenOne = Color(0xFF109A57);
const greenTwo = Color(0xFF0D8D4F);
const greenThree = Color(0xFF07713E);
const greenFour = Color(0xFF00552C);
const Color whiteTwo = Color(0xFFFAFAFA);
const Color black = Color(0xFF000000);
const Color blackNavy = Color(0xFF0C1A30);
const Color blackTwo = Color(0xFF111111);
const Color blackThree = Color(0xFF161616);
const Color grey = Color(0xFFD3D3D3);
const Color greyLight = Color(0xFFEFEFEF);
const Color greyLightTwo = Color(0xFFA4A4A4);
const Color greyLightThree = Color(0xFFE9FFE9);
const Color greyLightFour = Color(0xFFDDDDDD);
const Color greyLightFive = Color(0xFFEDEDED);
const Color greyLightSix = Color(0xFFB2B2B2);
const Color greyLightSeven = Color(0xFFA5A5A5);
const Color greyLightEight = Color(0xFF777777);
const Color greyLightNine = Color(0xFFCFCFCF);
const Color greyTwo = Color(0xFF838589);
const Color greyThree = Color(0xFFC4C5C4);
const Color greyFour = Color(0xFFD9D9D9);
const Color greyFive = Color(0xFF545454);
const Color greySix = Color(0xFF787878);
const Color greySeven = Color(0xFF858389);
const Color greyEight = Color(0xFF8391A1);
const Color greyNine = Color(0xFFEAEAEA);
const Color greyTen = Color(0xFF828282);
const Color red = Color(0xFFE50102);
const Color redThree = Color(0xFFE10102);
const Color blueTosca = Color(0xFF00868F);
const Color yellow = Color(0xFFFFD700);
const Color yellowTwo = Color(0xFFFFE17D);
const Color yellowDark = Color(0xFF8C5E09);
const Color green = Color(0xFF23C123);
const Color greeTwo = Color(0xFF008000);
const Color greenLight = Color(0xFF008000);
const Color greenLightTwo = Color(0xFFCFFFCF);
const Color greenLightThree = Color(0xFFE9FFE9);
const Color purple = Color(0xFF800080);
const Color redTwo = Color(0xFFFF0000);
const Color orange = Color(0xFFFFA500);
const Color orangeTwo = Color(0xFF93681A);
const Color blue = Color(0xFF3669C9);
const Color transparent = Colors.transparent;

// Adobe Spectrum Colors
const Color spectrumGray50 = Color(0xFFF8F8F8); // App Background
const Color spectrumGray100 = Color(0xFFFFFFFF); // Card Background
const Color spectrumGray200 = Color(0xFFEAEAEA); // Borders
const Color spectrumGray300 = Color(0xFFD5D5D5);
const Color spectrumGray400 = Color(0xFFB3B3B3);
const Color spectrumGray500 = Color(0xFF909090); // Icons
const Color spectrumGray600 = Color(0xFF6E6E6E);
const Color spectrumGray700 = Color(0xFF4B4B4B); // Secondary Text
const Color spectrumGray800 = Color(0xFF2C2C2C);
const Color spectrumGray900 = Color(0xFF151515); // Primary Text

const Color spectrumBlue900 = Color(0xFF005AA3); // Primary Action
const Color spectrumBlue1000 = Color(0xFF00447C); // Primary Action Hover/Active

const Color spectrumGreen = Color(0xFF2D9D78); // Success
const Color spectrumRed = Color(0xFFE34850); // Error/Negative
const Color spectrumOrange = Color(0xFFF1802C); // Warning

// Core Dashboard Colors
const Color coreBgColor = Color(0xFFF5F6FA);
const Color coreSecondaryColor = Color(0xFFFFFFFF);
const Color corePrimaryColor = Color(0xFF3461E4);
const Color coreTextColor = Color(0xFF14161F);
const Color coreGrayColor = Color(0xFF8A8FA3);
const Color coreBorderColor = Color(0xFFE8EAF0);
const Color coreSkeletonColor = Color(0xFFE3E6EE);
const Color coreGreenColor = Color(0xFF1DB66B);
const Color coreRedColor = Color(0xFFEF3E5C);

/// Dashboard palette that follows the app brightness (light / dark).
class CorePalette extends ThemeExtension<CorePalette> {
  final Color bg;
  final Color card;
  final Color primary;
  final Color header;
  final Color text;
  final Color gray;
  final Color border;
  final Color skeleton;
  final Color green;
  final Color red;
  final Color shadow;
  final bool isDark;

  const CorePalette({
    required this.bg,
    required this.card,
    required this.primary,
    required this.header,
    required this.text,
    required this.gray,
    required this.border,
    required this.skeleton,
    required this.green,
    required this.red,
    required this.shadow,
    required this.isDark,
  });

  static const light = CorePalette(
    bg: coreBgColor,
    card: coreSecondaryColor,
    primary: corePrimaryColor,
    header: corePrimaryColor,
    text: coreTextColor,
    gray: coreGrayColor,
    border: coreBorderColor,
    skeleton: coreSkeletonColor,
    green: coreGreenColor,
    red: coreRedColor,
    shadow: Color(0xFF1B2A5C),
    isDark: false,
  );

  static const dark = CorePalette(
    bg: Color(0xFF0F1117),
    card: Color(0xFF1A1D27),
    primary: Color(0xFF6B8CFF),
    header: Color(0xFF1E2A5A),
    text: Color(0xFFF2F3F7),
    gray: Color(0xFF8E94A8),
    border: Color(0xFF2A2E3B),
    skeleton: Color(0xFF262A36),
    green: Color(0xFF2FD283),
    red: Color(0xFFFF5C77),
    shadow: Color(0xFF000000),
    isDark: true,
  );

  static CorePalette of(BuildContext context) =>
      Theme.of(context).extension<CorePalette>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  CorePalette copyWith() => this;

  @override
  CorePalette lerp(CorePalette? other, double t) {
    if (other == null) return this;
    return CorePalette(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      header: Color.lerp(header, other.header, t)!,
      text: Color.lerp(text, other.text, t)!,
      gray: Color.lerp(gray, other.gray, t)!,
      border: Color.lerp(border, other.border, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      green: Color.lerp(green, other.green, t)!,
      red: Color.lerp(red, other.red, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}
