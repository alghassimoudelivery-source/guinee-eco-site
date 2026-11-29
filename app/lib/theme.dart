import 'package:flutter/material.dart';

/// Identité Guinée Eco (reprise du site) : design 1 « Le Quotidien ».
class GE {
  static const green = Color(0xFF00804F);
  static const greenDark = Color(0xFF3FCF8E);
  static const red = Color(0xFFCE1126);
  static const yellow = Color(0xFFFCD116);
  static const flagGreen = Color(0xFF009460);
  static const ink = Color(0xFF121212);
  static const down = Color(0xFFC4122A);
  static const downDark = Color(0xFFFF6B6B);

  static const serif = 'Newsreader';
  static const sans = 'SourceSans3';
  static const display = 'Archivo';
}

/// Couleurs qui changent entre clair et sombre.
class Pal extends ThemeExtension<Pal> {
  final Color bg, ink, mute, line, soft, accent, up, down;
  const Pal({required this.bg, required this.ink, required this.mute, required this.line, required this.soft, required this.accent, required this.up, required this.down});

  static const light = Pal(bg: Colors.white, ink: GE.ink, mute: Color(0xFF5D5D5D), line: Color(0xFFE2E2E2), soft: Color(0xFFF4F4F4), accent: GE.green, up: GE.green, down: GE.down);
  static const dark = Pal(bg: Color(0xFF1E1E1E), ink: Color(0xFFF1F1F1), mute: Color(0xFFB3B3B3), line: Color(0xFF3A3A3A), soft: Color(0xFF2A2A2A), accent: GE.greenDark, up: GE.greenDark, down: GE.downDark);

  @override
  Pal copyWith() => this;
  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) => t < .5 ? this : (other as Pal);
}

extension PalX on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  final base = ThemeData(
    brightness: b,
    useMaterial3: true,
    fontFamily: GE.sans,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: GE.green, brightness: b, primary: p.accent, surface: p.bg),
    extensions: [p],
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 19, color: p.ink),
      shape: Border(bottom: BorderSide(color: p.line)),
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      height: 64,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(fontSize: 11, fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w400, color: s.contains(WidgetState.selected) ? p.accent : p.mute)),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? p.accent : p.mute, size: 24)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: p.ink,
      unselectedLabelColor: p.mute,
      indicatorColor: p.accent,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: p.line,
      labelStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 14),
      unselectedLabelStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w600, fontSize: 14),
      tabAlignment: TabAlignment.start,
      indicator: UnderlineTabIndicator(borderSide: BorderSide(color: p.accent, width: 3)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: p.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: p.mute.withValues(alpha: .5))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: p.accent, width: 2)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: p.ink, foregroundColor: p.bg, shape: const RoundedRectangleBorder(), minimumSize: const Size(48, 50), textStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 15))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: p.ink, side: BorderSide(color: p.ink), shape: const RoundedRectangleBorder(), minimumSize: const Size(48, 50), textStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 15))),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.accent : null),
    ),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: p.ink, contentTextStyle: TextStyle(color: p.bg, fontFamily: GE.sans)),
  );
}

/// Styles de texte du quotidien.
class TS {
  static TextStyle kicker(BuildContext c) => TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 13, color: c.pal.accent);
  static TextStyle headline(BuildContext c, [double size = 26]) => TextStyle(fontFamily: GE.serif, fontWeight: FontWeight.w700, fontSize: size, height: 1.12, color: c.pal.ink, letterSpacing: -.2);
  static TextStyle title(BuildContext c, [double size = 17]) => TextStyle(fontFamily: GE.serif, fontWeight: FontWeight.w700, fontSize: size, height: 1.2, color: c.pal.ink);
  static TextStyle excerpt(BuildContext c, [double size = 15]) => TextStyle(fontFamily: GE.sans, fontSize: size, height: 1.4, color: c.isDark ? const Color(0xFFD0D0D0) : const Color(0xFF3A3A3A));
  static TextStyle meta(BuildContext c) => TextStyle(fontFamily: GE.sans, fontSize: 12.5, color: c.pal.mute);
  static TextStyle section(BuildContext c) => TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 18, color: c.pal.ink);
  static TextStyle body(BuildContext c, double scale) => TextStyle(fontFamily: GE.serif, fontWeight: FontWeight.w500, fontSize: 18 * scale, height: 1.6, color: c.pal.ink);
}
