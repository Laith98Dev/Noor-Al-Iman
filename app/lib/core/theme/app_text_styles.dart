import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Type scale from the design system: Inter, line height 1.4.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _inter(
    double size,
    FontWeight weight, {
    double spacing = 0,
    double height = 1.4,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    letterSpacing: spacing,
    height: height,
  );

  static TextStyle get display =>
      _inter(28, FontWeight.w700, spacing: -0.56, height: 1.15);
  static TextStyle get headline =>
      _inter(22, FontWeight.w700, spacing: -0.22, height: 1.3);
  static TextStyle get title => _inter(18, FontWeight.w600);
  static TextStyle get body => _inter(15, FontWeight.w400);
  static TextStyle get label => _inter(13, FontWeight.w500);
  static TextStyle get caption => _inter(11, FontWeight.w400);

  static TextTheme textTheme(Color color, Color muted) => TextTheme(
    displaySmall: display.copyWith(color: color),
    headlineSmall: headline.copyWith(color: color),
    titleLarge: title.copyWith(color: color),
    titleMedium: body.copyWith(color: color, fontWeight: FontWeight.w600),
    bodyLarge: body.copyWith(color: color),
    bodyMedium: body.copyWith(color: color),
    bodySmall: label.copyWith(color: muted, fontWeight: FontWeight.w400),
    labelLarge: label.copyWith(color: color),
    labelMedium: label.copyWith(color: color),
    labelSmall: caption.copyWith(color: muted),
  );
}
