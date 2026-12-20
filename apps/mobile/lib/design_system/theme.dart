import 'package:material_ui/material_ui.dart';

// Both themes share the same semantic roles, including dark ink on pastel cards.
enum AppColors {
  light,
  dark;

  Color get paper =>
      this == light ? const Color(0xFFFFF9F1) : const Color(0xFF1C1922);
  Color get ink =>
      this == light ? const Color(0xFF251F22) : const Color(0xFFFFF5E9);
  Color get muted =>
      this == light ? const Color(0xFF655E64) : const Color(0xFFCFC4CF);
  Color get edge =>
      this == light ? const Color(0xFFE1D9D3) : const Color(0xFF4B4350);
  Color get soft =>
      this == light ? const Color(0xFFF2ECE7) : const Color(0xFF332F3C);
  Color get surface =>
      this == light ? const Color(0xFFFFFDF9) : const Color(0xFF27232E);
  Color get lavender =>
      this == light ? const Color(0xFFDFC2FA) : const Color(0xFFC7A4EA);
  Color get mint =>
      this == light ? const Color(0xFFBCE6CF) : const Color(0xFF92D5B5);
  Color get pink =>
      this == light ? const Color(0xFFF9C4DD) : const Color(0xFFE6A2C2);
  Color get sun =>
      this == light ? const Color(0xFFFFE082) : const Color(0xFFF8CD66);
  Color get accent =>
      this == light ? const Color(0xFFB589DF) : const Color(0xFFD2A7FA);
  Color get cardInk =>
      this == light ? const Color(0xFF221D24) : const Color(0xFF211D21);
  Color get nav =>
      this == light ? const Color(0xFF262326) : const Color(0xFFFBF3EA);
  Color get navInk =>
      this == light ? const Color(0xFFFFFBF3) : const Color(0xFF211D24);

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  ThemeData get theme => ThemeData(
    fontFamily: 'DM Sans',
    scaffoldBackgroundColor: paper,
    colorScheme: ColorScheme.fromSeed(
      brightness: this == dark ? Brightness.dark : Brightness.light,
      seedColor: accent,
      surface: surface,
      onSurface: ink,
      primary: nav,
      onPrimary: navInk,
    ),
  );
}

abstract final class AppType {
  static TextStyle display(double size, double line, Color color) => TextStyle(
    color: color,
    fontFamily: 'Fraunces',
    fontSize: size,
    height: line / size,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.04 * size,
    fontVariations: const [
      FontVariation('wght', 900),
      FontVariation('opsz', 48),
    ],
  );

  static TextStyle body(
    double size,
    double line,
    Color color, {
    bool bold = true,
  }) => TextStyle(
    color: color,
    fontFamily: 'DM Sans',
    fontSize: size,
    height: line / size,
    fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    letterSpacing: -0.016 * size,
    fontVariations: [FontVariation('wght', bold ? 700 : 500)],
  );
}
