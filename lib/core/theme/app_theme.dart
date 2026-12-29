import 'package:material_ui/material_ui.dart';

/// Semantic color tokens designed around a calm, high-contrast
/// deep-graphite dark theme (default) and warm-porcelain light theme.
@immutable
class LifeColors extends ThemeExtension<LifeColors> {
  const LifeColors({
    required this.bg,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.border,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.emerald,
    required this.cobalt,
    required this.amber,
    required this.coral,
    required this.teal,
    required this.slate,
  });

  final Color bg;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceSubtle;
  final Color border;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color emerald; // Habits & completion
  final Color cobalt;  // Calendar & focus
  final Color amber;   // Reminders & deferred
  final Color coral;   // Overdue & reduce habits
  final Color teal;    // Learning & notes
  final Color slate;   // Neutral accents

  static const LifeColors dark = LifeColors(
    bg: Color(0xFF0E1116),
    surface: Color(0xFF151A22),
    surfaceElevated: Color(0xFF1C232E),
    surfaceSubtle: Color(0xFF11151B),
    border: Color(0xFF252D3A),
    ink: Color(0xFFF0F3F6),
    inkMuted: Color(0xFF9AA6B6),
    inkFaint: Color(0xFF667385),
    emerald: Color(0xFF10B981),
    cobalt: Color(0xFF3B82F6),
    amber: Color(0xFFF59E0B),
    coral: Color(0xFFEF4444),
    teal: Color(0xFF14B8A6),
    slate: Color(0xFF64748B),
  );

  static const LifeColors light = LifeColors(
    bg: Color(0xFFF7F7F5),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF1F2EF),
    surfaceSubtle: Color(0xFFECEEE9),
    border: Color(0xFFE3E6EA),
    ink: Color(0xFF14181F),
    inkMuted: Color(0xFF5A6577),
    inkFaint: Color(0xFF8C97A7),
    emerald: Color(0xFF059669),
    cobalt: Color(0xFF2563EB),
    amber: Color(0xFFD97706),
    coral: Color(0xFFDC2626),
    teal: Color(0xFF0D9488),
    slate: Color(0xFF475569),
  );

  Color noteTint(String key, bool isDark) {
    if (isDark) {
      return switch (key) {
        'emerald' => const Color(0xFF10251F),
        'cobalt' => const Color(0xFF111F33),
        'amber' => const Color(0xFF292012),
        'coral' => const Color(0xFF2A1618),
        'teal' => const Color(0xFF102325),
        _ => surface,
      };
    }
    return switch (key) {
      'emerald' => const Color(0xFFECFDF5),
      'cobalt' => const Color(0xFFEFF6FF),
      'amber' => const Color(0xFFFFFBEB),
      'coral' => const Color(0xFFFEF2F2),
      'teal' => const Color(0xFFF0FDFA),
      _ => surface,
    };
  }

  Color categoryColor(String category) {
    return switch (category.toLowerCase()) {
      'work' || 'deep work' => cobalt,
      'health' || 'fitness' || 'habits' => emerald,
      'learning' || 'study' || 'reading' => teal,
      'personal' || 'finance' || 'admin' => amber,
      'urgent' || 'reduce' => coral,
      _ => slate,
    };
  }

  @override
  LifeColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? border,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? emerald,
    Color? cobalt,
    Color? amber,
    Color? coral,
    Color? teal,
    Color? slate,
  }) {
    return LifeColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      emerald: emerald ?? this.emerald,
      cobalt: cobalt ?? this.cobalt,
      amber: amber ?? this.amber,
      coral: coral ?? this.coral,
      teal: teal ?? this.teal,
      slate: slate ?? this.slate,
    );
  }

  @override
  LifeColors lerp(covariant ThemeExtension<LifeColors>? other, double t) {
    if (other is! LifeColors) return this;
    return LifeColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      cobalt: Color.lerp(cobalt, other.cobalt, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      slate: Color.lerp(slate, other.slate, t)!,
    );
  }
}

extension LifeThemeContext on BuildContext {
  LifeColors get life => Theme.of(this).extension<LifeColors>() ?? LifeColors.dark;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final c = isDark ? LifeColors.dark : LifeColors.light;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.emerald,
      onPrimary: isDark ? const Color(0xFF062118) : Colors.white,
      secondary: c.cobalt,
      onSecondary: Colors.white,
      error: c.coral,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      extensions: [c],
      fontFamily: 'sans-serif',
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: c.ink,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceElevated,
        hintStyle: TextStyle(color: c.inkFaint, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.cobalt, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surfaceElevated,
        contentTextStyle: TextStyle(color: c.ink, fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          color: c.ink,
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        headlineSmall: TextStyle(
          color: c.ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: TextStyle(
          color: c.ink,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        bodyMedium: TextStyle(color: c.ink, fontSize: 14, height: 1.4),
        bodySmall: TextStyle(color: c.inkMuted, fontSize: 12, height: 1.35),
        labelSmall: TextStyle(
          color: c.inkFaint,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
