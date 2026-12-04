import 'package:flutter/material.dart';

/// Identité Guinée Eco : couleurs du site guinee-eco.com en ligne.
/// Design 2 « Cartes » choisi par le client (4 décembre 2026).
class GE {
  static const blue = Color(0xFF082F87); // en-tête, pied de page, navigation
  static const blue2 = Color(0xFF1B3EA3); // rubriques, boutons, liens
  static const blueDeep = Color(0xFF061D52);
  static const blueLight = Color(0xFF8FA9FF); // accent en mode sombre
  static const red = Color(0xFFCE1126);
  static const yellow = Color(0xFFFCD116);
  static const flagGreen = Color(0xFF009460);
  static const ink = Color(0xFF121212);

  static const serif = 'Newsreader';
  static const sans = 'SourceSans3';
  static const display = 'Archivo';

  /// Liseré rouge, jaune, vert du site.
  static const flag = LinearGradient(colors: [red, red, yellow, yellow, flagGreen, flagGreen], stops: [0, .333, .333, .666, .666, 1]);
}

/// Couleurs qui changent entre clair et sombre.
class Pal extends ThemeExtension<Pal> {
  final Color bg, card, ink, mute, line, soft, accent, up, down;
  const Pal({required this.bg, required this.card, required this.ink, required this.mute, required this.line, required this.soft, required this.accent, required this.up, required this.down});

  static const light = Pal(
    bg: Color(0xFFF1F2EE),
    card: Colors.white,
    ink: GE.ink,
    mute: Color(0xFF5D5D5D),
    line: Color(0xFFE3E5EA),
    soft: Color(0xFFE8EDF8),
    accent: GE.blue2,
    up: Color(0xFF0A7D45),
    down: Color(0xFFC4122A),
  );
  static const dark = Pal(
    bg: Color(0xFF0E1320),
    card: Color(0xFF1A2033),
    ink: Color(0xFFF1F1F1),
    mute: Color(0xFFB3B8C6),
    line: Color(0xFF2C3449),
    soft: Color(0xFF222A40),
    accent: GE.blueLight,
    up: Color(0xFF3FCF8E),
    down: Color(0xFFFF6B6B),
  );

  @override
  Pal copyWith() => this;
  @override
  Pal lerp(ThemeExtension<Pal>? other, double t) => t < .5 ? this : (other as Pal);
}

extension PalX on BuildContext {
  Pal get pal => Theme.of(this).extension<Pal>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

const rCard = BorderRadius.all(Radius.circular(22));
const rSmall = BorderRadius.all(Radius.circular(14));
const pill = StadiumBorder();

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  final base = ThemeData(
    brightness: b,
    useMaterial3: true,
    fontFamily: GE.sans,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: GE.blue, brightness: b, primary: p.accent, surface: p.card),
    extensions: [p],
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: GE.blue,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 22, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    tabBarTheme: TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: const Color(0xFFB9C5EA),
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 14),
      unselectedLabelStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w600, fontSize: 14),
      tabAlignment: TabAlignment.start,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(20)),
      splashBorderRadius: BorderRadius.circular(20),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      border: OutlineInputBorder(
        borderRadius: rSmall,
        borderSide: BorderSide(color: p.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: rSmall,
        borderSide: BorderSide(color: p.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: rSmall,
        borderSide: BorderSide(color: p.accent, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GE.blue2,
        foregroundColor: Colors.white,
        shape: pill,
        minimumSize: const Size(48, 50),
        textStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.accent,
        side: BorderSide(color: p.accent, width: 1.5),
        shape: pill,
        minimumSize: const Size(48, 50),
        textStyle: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: pill,
      side: BorderSide.none,
      backgroundColor: p.card,
      selectedColor: GE.blue2,
      labelStyle: TextStyle(color: p.ink, fontWeight: FontWeight.w600),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? GE.blue2 : null),
    ),
    listTileTheme: ListTileThemeData(iconColor: p.ink),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: GE.blue,
      shape: const StadiumBorder(),
      contentTextStyle: const TextStyle(color: Colors.white, fontFamily: GE.sans),
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.card, surfaceTintColor: Colors.transparent),
    drawerTheme: DrawerThemeData(backgroundColor: p.bg),
  );
}

/// Styles de texte : titres Archivo serré, texte Source Sans.
class TS {
  static TextStyle kicker(BuildContext c) => TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 12.5, color: c.pal.accent, letterSpacing: .2);
  static TextStyle headline(BuildContext c, [double size = 26]) => TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: size, height: 1.08, color: c.pal.ink, letterSpacing: -.3);
  static TextStyle title(BuildContext c, [double size = 16.5]) => TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: size, height: 1.15, color: c.pal.ink);
  static TextStyle excerpt(BuildContext c, [double size = 15]) => TextStyle(fontFamily: GE.sans, fontSize: size, height: 1.42, color: c.isDark ? const Color(0xFFCDD2DE) : const Color(0xFF3A3A3A));
  static TextStyle meta(BuildContext c) => TextStyle(fontFamily: GE.sans, fontSize: 12.5, color: c.pal.mute);
  static TextStyle section(BuildContext c) => TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 21, color: c.pal.ink);
  static TextStyle body(BuildContext c, double scale) => TextStyle(fontFamily: GE.sans, fontSize: 17.5 * scale, height: 1.62, color: c.pal.ink);
}
