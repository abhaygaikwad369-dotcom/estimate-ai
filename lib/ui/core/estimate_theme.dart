import 'package:material_ui/material_ui.dart';

class EstimateColors {
  static const navyDeep = Color(0xFF061022);
  static const navyBase = Color(0xFF0B1B3A);
  static const navyCard = Color(0xFF10254D);
  static const goldLight = Color(0xFFF6DC8A);
  static const goldPrimary = Color(0xFFD4AF37);
  static const goldDeep = Color(0xFF8C6E10);
  static const lightBg = Color(0xFFF5F7FB);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFD6DFEE);
  static const emerald = Color(0xFF10B981);
  static const amber = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
}

ThemeData buildEstimateTheme({Brightness brightness = Brightness.dark}) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: EstimateColors.goldPrimary,
    brightness: brightness,
    surface: isDark ? EstimateColors.navyBase : EstimateColors.lightCard,
    primary: isDark ? EstimateColors.goldPrimary : EstimateColors.navyBase,
    onPrimary: isDark ? EstimateColors.navyDeep : Colors.white,
    secondary: isDark ? EstimateColors.goldLight : EstimateColors.goldDeep,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        isDark ? EstimateColors.navyDeep : EstimateColors.lightBg,
    appBarTheme: AppBarTheme(
      backgroundColor:
          isDark ? EstimateColors.navyDeep : EstimateColors.lightCard,
      foregroundColor: isDark ? Colors.white : EstimateColors.navyBase,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: isDark ? EstimateColors.navyCard : EstimateColors.lightCard,
      elevation: isDark ? 0 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isDark
              ? EstimateColors.goldPrimary.withValues(alpha: 0.25)
              : EstimateColors.lightBorder,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor:
          isDark ? EstimateColors.navyBase : EstimateColors.lightCard,
      indicatorColor: isDark
          ? EstimateColors.goldPrimary.withValues(alpha: 0.24)
          : EstimateColors.goldPrimary.withValues(alpha: 0.22),
    ),
  );
}
