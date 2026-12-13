import 'package:flutter/material.dart';

class AppTheme {
  static const String kThemeKey = 'themeKey';

  static const String brownWhite = 'brown_white';
  static const String redWhite = 'red_white';
  static const String greenWhite = 'green_white';
  static const String blueWhite = 'blue_white';
  static const String liquidGlass = 'liquid_glass';
  static const String premiumGold = 'premium_gold';
  static const String premiumDiamond = 'premium_diamond';

  static ThemeData lightFromKey(String key) {
    return _lightSeed(key);
  }

  static ThemeData darkFromKey(String key) {
    return _darkSeed(key);
  }

  static List<Map<String, String>> themeOptions() => const [
        {'key': brownWhite, 'name': 'Marrom Premium'},
        {'key': redWhite, 'name': 'Vermelho Clássico'},
        {'key': greenWhite, 'name': 'Verde Esperança'},
        {'key': blueWhite, 'name': 'Azul Sereno'},
      ];

  static List<Map<String, String>> premiumThemeOptions() => const [
        {
          'key': liquidGlass,
          'name': 'iPhone Liquid Glass',
          'subtitle': 'Transparência, luz e azul-ciano',
        },
        {
          'key': premiumGold,
          'name': 'Premium Gold Edition',
          'subtitle': 'Preto ou branco com detalhes em ouro',
        },
        {
          'key': premiumDiamond,
          'name': 'Premium Diamond Edition',
          'subtitle': 'Azul profundo com brilho de diamante',
        },
      ];

  static Color primaryForKey(String key) {
    switch (key) {
      case redWhite:
        return const Color(0xFFB42318);
      case greenWhite:
        return const Color(0xFF1B7F4B);
      case blueWhite:
        return const Color(0xFF2563EB);
      case liquidGlass:
        return const Color(0xFF28B9E6);
      case premiumGold:
        return const Color(0xFFD8A84E);
      case premiumDiamond:
        return const Color(0xFF79B8FF);
      case brownWhite:
      default:
        return const Color(0xFF7A4E2D);
    }
  }

  static Color backgroundForKey(String key, Brightness brightness) {
    if (brightness == Brightness.light) {
      switch (key) {
        case liquidGlass:
          return const Color(0xFFF4FBFD);
        case premiumGold:
          return const Color(0xFFFCFAF5);
        case premiumDiamond:
          return const Color(0xFFF5FAFF);
        default:
          return Colors.white;
      }
    }

    switch (key) {
      case liquidGlass:
        return const Color(0xFF08171D);
      case premiumGold:
        return const Color(0xFF11100D);
      case premiumDiamond:
        return const Color(0xFF071321);
      default:
        return const Color(0xFF0B0F19);
    }
  }

  // Gradiente bem sutil de fundo (pra o blur "pegar" e ficar com cara de bolha)
  static List<Color> backgroundGradientForKey(
      String key, Brightness brightness) {
    final p = primaryForKey(key);

    if (brightness == Brightness.light) {
      return [
        p.withOpacity(0.10),
        Colors.white,
        p.withOpacity(0.06),
      ];
    } else {
      return [
        p.withOpacity(0.20),
        const Color(0xFF0B0F19),
        p.withOpacity(0.12),
      ];
    }
  }

  // Gradiente sutil do próprio glass card (muda por tema)
  static List<Color> glassGradientForKey(String key, Brightness brightness) {
    final p = primaryForKey(key);

    if (brightness == Brightness.light) {
      return [
        Colors.white.withOpacity(0.64),
        p.withOpacity(0.10),
      ];
    } else {
      return [
        Colors.white.withOpacity(0.10),
        p.withOpacity(0.14),
      ];
    }
  }

  static ThemeData _lightSeed(String key) {
    final seed = primaryForKey(key);
    final cs =
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: backgroundForKey(key, Brightness.light),

      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor:
            backgroundForKey(key, Brightness.light).withOpacity(0.0),
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      // Cards do Material ficam neutros; o "glass" mesmo é no nosso widget
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),

      dividerTheme:
          DividerThemeData(color: cs.outlineVariant.withOpacity(0.35)),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerHighest.withOpacity(0.55),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cs.outlineVariant.withOpacity(0.35)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cs.outlineVariant.withOpacity(0.35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:
              BorderSide(color: cs.primary.withOpacity(0.65), width: 1.2),
        ),
      ),
    );
  }

  static ThemeData _darkSeed(String key) {
    final seed = primaryForKey(key);
    final cs =
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: backgroundForKey(key, Brightness.dark),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor:
            backgroundForKey(key, Brightness.dark).withOpacity(0.0),
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      dividerTheme:
          DividerThemeData(color: cs.outlineVariant.withOpacity(0.22)),
    );
  }
}
