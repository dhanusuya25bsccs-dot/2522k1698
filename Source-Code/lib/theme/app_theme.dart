import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const primary = Color(0xFF246B4A);
  static const _lime = Color(0xFFD8F27A);

  static ThemeData get light => _createTheme(Brightness.light);

  static ThemeData get dark => _createTheme(Brightness.dark);

  static ThemeData _createTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      surface: brightness == Brightness.light
          ? const Color(0xFFF7F8F2)
          : const Color(0xFF151B18),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: brightness == Brightness.light
            ? Colors.white
            : const Color(0xFF202923),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: brightness == Brightness.light
            ? const Color(0xFFE3EDDA)
            : const Color(0xFF354238),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? const Color(0xFFF2F4EE)
            : const Color(0xFF242D27),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      extensions: const [
        SkillStreakColors(
          accent: _lime,
          hero: Color(0xFF173D2C),
          heroMuted: Color(0xFFBDD8C4),
        ),
      ],
    );
  }
}

@immutable
class SkillStreakColors extends ThemeExtension<SkillStreakColors> {
  const SkillStreakColors({
    required this.accent,
    required this.hero,
    required this.heroMuted,
  });

  final Color accent;
  final Color hero;
  final Color heroMuted;

  @override
  SkillStreakColors copyWith({
    Color? accent,
    Color? hero,
    Color? heroMuted,
  }) {
    return SkillStreakColors(
      accent: accent ?? this.accent,
      hero: hero ?? this.hero,
      heroMuted: heroMuted ?? this.heroMuted,
    );
  }

  @override
  SkillStreakColors lerp(
    covariant ThemeExtension<SkillStreakColors>? other,
    double t,
  ) {
    if (other is! SkillStreakColors) {
      return this;
    }
    return SkillStreakColors(
      accent: Color.lerp(accent, other.accent, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      heroMuted: Color.lerp(heroMuted, other.heroMuted, t)!,
    );
  }
}
