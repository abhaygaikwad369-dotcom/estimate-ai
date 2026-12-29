import 'package:material_ui/material_ui.dart';

class EstimateColors {
  static const navyDeep = Color(0xFF061022);
  static const navyBase = Color(0xFF0B1B3A);
  static const navyCard = Color(0xFF10254D);
  static const goldLight = Color(0xFFF6DC8A);
  static const goldPrimary = Color(0xFFD4AF37);
  static const emerald = Color(0xFF10B981);
  static const amber = Color(0xFFF59E0B);
}

ThemeData buildEstimateTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: EstimateColors.goldPrimary,
    brightness: Brightness.dark,
    surface: EstimateColors.navyBase,
    primary: EstimateColors.goldPrimary,
    onPrimary: EstimateColors.navyDeep,
    secondary: EstimateColors.goldLight,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: EstimateColors.navyDeep,
    appBarTheme: const AppBarTheme(
      backgroundColor: EstimateColors.navyDeep,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: EstimateColors.navyCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: EstimateColors.goldPrimary.withValues(alpha: 0.25)),
      ),
    ),
  );
}
