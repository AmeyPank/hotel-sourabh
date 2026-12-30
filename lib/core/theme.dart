import 'package:material_ui/material_ui.dart';

/// Calm, clean, warm hospitality palette and Material 3 theme tokens.
class AppTheme {
  AppTheme._();

  static const Color canvas = Color(0xFFFBF9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceTintWarm = Color(0xFFF3ECE2);
  static const Color border = Color(0xFFE9E0D4);

  static const Color ink = Color(0xFF1C1512);
  static const Color inkMuted = Color(0xFF6B5E54);
  static const Color inkSubtle = Color(0xFF918377);

  static const Color gold = Color(0xFFB5862A);
  static const Color goldSoft = Color(0xFFF7EFE0);
  static const Color espresso = Color(0xFF1C1512);

  static const Color vegGreen = Color(0xFF2C6E49);
  static const Color vegGreenSoft = Color(0xFFE8F3EC);
  static const Color nonVegRed = Color(0xFF8F2D2D);
  static const Color nonVegRedSoft = Color(0xFFF8EAEA);
  static const Color barAmber = Color(0xFF8A5A1A);
  static const Color whatsappGreen = Color(0xFF1F7A4C);

  static const double maxContentWidth = 1120;
  static const double radiusLg = 18;
  static const double radiusMd = 14;
  static const double radiusSm = 10;

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.light,
      primary: espresso,
      onPrimary: Colors.white,
      secondary: gold,
      onSecondary: Colors.white,
      surface: surface,
      onSurface: ink,
      outline: border,
      surfaceContainerHighest: surfaceTintWarm,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      splashFactory: InkRipple.splashFactory,
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: const BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: espresso,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          side: const BorderSide(color: border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
        hintStyle: const TextStyle(color: inkSubtle, fontSize: 14),
        labelStyle: const TextStyle(color: inkMuted, fontSize: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: goldSoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? ink : inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? gold : inkMuted,
            size: 23,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: goldSoft,
        selectedIconTheme: const IconThemeData(color: gold, size: 24),
        unselectedIconTheme: const IconThemeData(color: inkMuted, size: 22),
        selectedLabelTextStyle: const TextStyle(
          color: ink,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: inkMuted,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }
}
