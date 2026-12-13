import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AppTheme {
  static const kThemeKey = 'themeKey';
  static const illustrated = 'ilustrada';
  static const garden = 'jardim';
  static const adventure = 'aventura';
  static const classic = 'classica';
  static const editorial = 'editorial';
  static const reading = 'leitura';
  static const brownWhite = illustrated;
  static String normalize(String? key) => [
        illustrated,
        garden,
        adventure,
        classic,
        editorial,
        reading
      ].contains(key)
          ? key!
          : illustrated;
  static Future<void> migrate(Box settings) async {
    final value = normalize(settings.get(kThemeKey)?.toString());
    if (settings.get(kThemeKey) != value) await settings.put(kThemeKey, value);
  }

  static List<Map<String, String>> themeOptions() => const [
        {'key': illustrated, 'name': 'Ilustrada'},
        {'key': garden, 'name': 'Jardim'},
        {'key': adventure, 'name': 'Aventura'},
        {'key': classic, 'name': 'Clássica'},
        {'key': editorial, 'name': 'Editorial'},
        {'key': reading, 'name': 'Leitura'},
      ];
  static Color primaryForKey(String key) => switch (normalize(key)) {
        classic || reading => const Color(0xFF304F43),
        editorial => const Color(0xFFA54E30),
        garden => const Color(0xFF355F49),
        adventure => const Color(0xFF354DA4),
        _ => const Color(0xFFA63D28),
      };
  static Color backgroundForKey(String key, Brightness b) =>
      b == Brightness.dark
          ? switch (normalize(key)) {
              garden => const Color(0xFF17241D),
              adventure => const Color(0xFF141D36),
              _ => const Color(0xFF27221E)
            }
          : switch (normalize(key)) {
              classic => const Color(0xFFF7F2E8),
              editorial => const Color(0xFFFCF9F4),
              reading => const Color(0xFFF3F6F0),
              garden => const Color(0xFFFAF8EF),
              adventure => const Color(0xFFF7F8FF),
              _ => const Color(0xFFFFFAF3)
            };
  static Color hero(String key) => switch (normalize(key)) {
        classic || reading => const Color(0xFFE2EADF),
        editorial => const Color(0xFF302720),
        garden => const Color(0xFFE0EBD6),
        adventure => const Color(0xFF354DA4),
        _ => const Color(0xFFFFDF83)
      };
  static Color ink(String key) => switch (normalize(key)) {
        classic || reading => const Color(0xFF2C4538),
        garden => const Color(0xFF213C2F),
        adventure => const Color(0xFF1D2956),
        _ => const Color(0xFF2B241F)
      };
  static Color panel(String key, {bool secondary = false}) => secondary
      ? switch (normalize(key)) {
          classic || reading => const Color(0xFFF1E5D7),
          editorial => const Color(0xFFF2E0D3),
          garden => const Color(0xFFF7E3D3),
          adventure => const Color(0xFFFFE7C0),
          _ => const Color(0xFFF7D5C6)
        }
      : switch (normalize(key)) {
          classic || reading => const Color(0xFFDFE7DC),
          editorial => const Color(0xFFEDE2D8),
          garden => const Color(0xFFDCE8D3),
          adventure => const Color(0xFFD9E2FC),
          _ => const Color(0xFFE4DAF5)
        };
  static String keyOf(BuildContext context) =>
      Theme.of(context).extension<ThemeIdentity>()?.key ?? illustrated;
  static List<Color> backgroundGradientForKey(String key, Brightness b) =>
      List.filled(2, backgroundForKey(key, b));
  static List<Color> glassGradientForKey(String key, Brightness b) =>
      List.filled(
          2, b == Brightness.dark ? backgroundForKey(key, b) : panel(key));
  static ThemeData lightFromKey(String key) =>
      _build(normalize(key), Brightness.light);
  static ThemeData darkFromKey(String key) =>
      _build(normalize(key), Brightness.dark);
  static ThemeData _build(String key, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final bg = backgroundForKey(key, brightness);
    final fg = dark ? const Color(0xFFF8F2E8) : ink(key);
    final cs = ColorScheme.fromSeed(
            seedColor: primaryForKey(key), brightness: brightness)
        .copyWith(
      primary: dark ? panel(key) : primaryForKey(key),
      onPrimary: dark ? ink(key) : Colors.white,
      primaryContainer: panel(key),
      onPrimaryContainer: ink(key),
      secondaryContainer: panel(key, secondary: true),
      onSecondaryContainer: ink(key),
      surface: bg,
      onSurface: fg,
      onSurfaceVariant:
          dark ? const Color(0xFFD0CCC4) : const Color(0xFF565B55),
      surfaceContainerHighest: dark
          ? Color.alphaBlend(Colors.white.withValues(alpha: .07), bg)
          : panel(key).withValues(alpha: .5),
      outline: dark ? const Color(0xFFB5B9B1) : const Color(0xFF62685F),
      outlineVariant: dark ? const Color(0xFF556055) : panel(key),
    );
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: cs,
      extensions: [ThemeIdentity(key)],
      scaffoldBackgroundColor: bg,
      textTheme: ThemeData(brightness: brightness)
          .textTheme
          .apply(bodyColor: fg, displayColor: fg)
          .copyWith(
              titleLarge: TextStyle(
                  fontSize: 23, fontWeight: FontWeight.w800, color: fg),
              titleMedium: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: fg)),
      appBarTheme: AppBarTheme(
          backgroundColor: bg,
          foregroundColor: fg,
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0),
      cardTheme: CardThemeData(
          color: cs.surfaceContainerHighest,
          elevation: 0,
          shape: shape,
          margin: const EdgeInsets.only(bottom: 12)),
      dialogTheme: DialogThemeData(backgroundColor: bg, shape: shape),
      bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: bg, showDragHandle: true, shape: shape),
      dividerTheme: DividerThemeData(color: cs.outlineVariant),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)))),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cs.surfaceContainerHighest,
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
      navigationBarTheme: NavigationBarThemeData(
          backgroundColor: bg, indicatorColor: cs.primaryContainer),
    );
  }
}

class ThemeIdentity extends ThemeExtension<ThemeIdentity> {
  final String key;
  const ThemeIdentity(this.key);
  @override
  ThemeIdentity copyWith({String? key}) => ThemeIdentity(key ?? this.key);
  @override
  ThemeIdentity lerp(covariant ThemeIdentity? other, double t) =>
      t < .5 ? this : other ?? this;
}
