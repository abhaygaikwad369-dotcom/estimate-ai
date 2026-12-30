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

enum EstimateThemePreset {
  premiumLight(
    'Premium Light',
    'Crisp white canvas with refined navy accents',
    Brightness.light,
    Color(0xFFFFFFFF),
    Color(0xFFF1F5F9),
    Color(0xFF1D4ED8),
    Color(0xFF0F172A),
    Color(0xFFE2E8F0),
  ),
  premiumDark(
    'Premium Dark',
    'Deep charcoal & slate with calm blue accents',
    Brightness.dark,
    Color(0xFF12151C),
    Color(0xFF1B212E),
    Color(0xFF3B82F6),
    Color(0xFFF8FAFC),
    Color(0xFF2D3748),
  ),
  architectural(
    'Architectural',
    'Warm sandstone, beige & muted bronze aesthetic',
    Brightness.light,
    Color(0xFFF8F4EE),
    Color(0xFFEDE4D6),
    Color(0xFF9A6B3F),
    Color(0xFF292524),
    Color(0xFFD6C7B2),
  ),
  luxuryGold(
    'Luxury Gold',
    'Midnight navy-black with champagne gold',
    Brightness.dark,
    Color(0xFF061022),
    Color(0xFF10254D),
    Color(0xFFD4AF37),
    Color(0xFFFAF6EB),
    Color(0xFF473E23),
  ),
  modernBlue(
    'Modern Blue',
    'Executive royal blue & crisp slate dashboard',
    Brightness.light,
    Color(0xFFF4F8FF),
    Color(0xFFFFFFFF),
    Color(0xFF1E40AF),
    Color(0xFF0F172A),
    Color(0xFFBFDBFE),
  ),
  natureGreen(
    'Nature Green',
    'Forest green, soft cream & sage calm palette',
    Brightness.light,
    Color(0xFFF5F8F3),
    Color(0xFFE7EFE3),
    Color(0xFF1B4332),
    Color(0xFF1E2923),
    Color(0xFFC2D4BE),
  ),
  minimalGrey(
    'Minimal Grey',
    'Graphite ink, silver grey & ultra-clean contrast',
    Brightness.light,
    Color(0xFFFAFAFA),
    Color(0xFFFFFFFF),
    Color(0xFF374151),
    Color(0xFF111827),
    Color(0xFFD1D5DB),
  ),
  amoledBlack(
    'AMOLED Black',
    'True black background tuned for OLED displays',
    Brightness.dark,
    Color(0xFF000000),
    Color(0xFF0D0E12),
    Color(0xFF60A5FA),
    Color(0xFFFFFFFF),
    Color(0xFF27272A),
  );

  const EstimateThemePreset(
    this.label,
    this.description,
    this.brightness,
    this.background,
    this.card,
    this.accent,
    this.onSurface,
    this.border,
  );

  final String label;
  final String description;
  final Brightness brightness;
  final Color background;
  final Color card;
  final Color accent;
  final Color onSurface;
  final Color border;
}

enum AccentPaletteOption {
  presetDefault('Theme Default', null),
  champagneGold('Champagne Gold', Color(0xFFD4AF37)),
  royalBlue('Royal Blue', Color(0xFF2563EB)),
  bronze('Muted Bronze', Color(0xFF9A6B3F)),
  forest('Forest Green', Color(0xFF1B5E20)),
  emerald('Emerald', Color(0xFF10B981)),
  slate('Graphite Slate', Color(0xFF475569)),
  terracotta('Terracotta', Color(0xFFC2410C));

  const AccentPaletteOption(this.label, this.color);
  final String label;
  final Color? color;
}

enum FontScaleOption {
  compact('Compact', 0.90),
  normal('Default', 1.00),
  large('Large', 1.12),
  extraLarge('Extra Large', 1.24);

  const FontScaleOption(this.label, this.factor);
  final String label;
  final double factor;
}

enum TextAppearanceOption {
  standard('Clean Standard', FontWeight.w400, FontWeight.w700, 0.0),
  crispBold('Crisp High-Legibility', FontWeight.w500, FontWeight.w800, 0.15),
  architectural('Architectural Spaced', FontWeight.w400, FontWeight.w700, 0.45);

  const TextAppearanceOption(
    this.label,
    this.bodyWeight,
    this.headingWeight,
    this.letterSpacing,
  );

  final String label;
  final FontWeight bodyWeight;
  final FontWeight headingWeight;
  final double letterSpacing;
}

EstimateThemePreset themePresetFromName(String name, {bool fallbackDark = true}) =>
    EstimateThemePreset.values.firstWhere(
      (p) => p.name == name,
      orElse: () => fallbackDark
          ? EstimateThemePreset.luxuryGold
          : EstimateThemePreset.premiumLight,
    );

AccentPaletteOption accentOptionFromName(String name) =>
    AccentPaletteOption.values.firstWhere(
      (a) => a.name == name,
      orElse: () => AccentPaletteOption.presetDefault,
    );

FontScaleOption fontScaleFromName(String name) =>
    FontScaleOption.values.firstWhere(
      (f) => f.name == name,
      orElse: () => FontScaleOption.normal,
    );

TextAppearanceOption textAppearanceFromName(String name) =>
    TextAppearanceOption.values.firstWhere(
      (t) => t.name == name,
      orElse: () => TextAppearanceOption.standard,
    );

ThemeData buildEstimateTheme({
  Brightness brightness = Brightness.dark,
  EstimateThemePreset? preset,
  AccentPaletteOption accentOverride = AccentPaletteOption.presetDefault,
  TextAppearanceOption textAppearance = TextAppearanceOption.standard,
}) {
  final effectivePreset = preset ??
      (brightness == Brightness.dark
          ? EstimateThemePreset.luxuryGold
          : EstimateThemePreset.premiumLight);
  final isDark = effectivePreset.brightness == Brightness.dark;
  final accent = accentOverride.color ?? effectivePreset.accent;
  final onAccent =
      ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
          ? Colors.white
          : const Color(0xFF0A0F1A);

  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: effectivePreset.brightness,
    surface: effectivePreset.card,
    primary: accent,
    onPrimary: onAccent,
    secondary: isDark
        ? Color.lerp(accent, Colors.white, 0.25)!
        : Color.lerp(accent, Colors.black, 0.15)!,
    onSurface: effectivePreset.onSurface,
  );

  final baseText = isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
  final themedText = baseText.copyWith(
    titleLarge: baseText.titleLarge?.copyWith(
      fontWeight: textAppearance.headingWeight,
      letterSpacing: textAppearance.letterSpacing,
      color: effectivePreset.onSurface,
    ),
    titleMedium: baseText.titleMedium?.copyWith(
      fontWeight: textAppearance.headingWeight,
      letterSpacing: textAppearance.letterSpacing * 0.6,
      color: effectivePreset.onSurface,
    ),
    bodyMedium: baseText.bodyMedium?.copyWith(
      fontWeight: textAppearance.bodyWeight,
      letterSpacing: textAppearance.letterSpacing * 0.3,
      color: effectivePreset.onSurface,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: effectivePreset.brightness,
    colorScheme: scheme,
    textTheme: themedText,
    scaffoldBackgroundColor: effectivePreset.background,
    appBarTheme: AppBarTheme(
      backgroundColor: effectivePreset.background,
      foregroundColor: effectivePreset.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: effectivePreset.card,
      elevation: isDark ? 0 : 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: effectivePreset.border),
      ),
    ),
    dividerTheme: DividerThemeData(color: effectivePreset.border),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: effectivePreset.card,
      indicatorColor: accent.withValues(alpha: isDark ? 0.24 : 0.16),
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: effectivePreset.onSurface,
        ),
      ),
    ),
  );
}
