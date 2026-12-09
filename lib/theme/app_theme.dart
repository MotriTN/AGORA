import 'package:material_ui/material_ui.dart';

/// "Agora theme": marble, terracotta, olive, gold.
class AgoraColors {
  static const terracotta = Color(0xFFB5543A);
  static const terracottaDark = Color(0xFFE08A6E);
  static const olive = Color(0xFF6B7F3A);
  static const oliveDark = Color(0xFFA3B56B);
  static const gold = Color(0xFFC9A227);
  static const goldDark = Color(0xFFE3C35A);
  static const marble = Color(0xFFF7F3EE);
  static const marbleDark = Color(0xFF16130F);
  static const ink = Color(0xFF1F2328);
  static const inkDark = Color(0xFFEDE7DF);
}

class AppTheme {
  static const radius = 16.0;

  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: AgoraColors.terracotta,
        secondary: AgoraColors.olive,
        tertiary: AgoraColors.gold,
        background: AgoraColors.marble,
        ink: AgoraColors.ink,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: AgoraColors.terracottaDark,
        secondary: AgoraColors.oliveDark,
        tertiary: AgoraColors.goldDark,
        background: AgoraColors.marbleDark,
        ink: AgoraColors.inkDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color secondary,
    required Color tertiary,
    required Color background,
    required Color ink,
  }) {
    final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
      primary: primary,
      secondary: secondary,
      tertiary: tertiary,
      surface: background,
      onSurface: ink,
    );
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final textTheme = base.textTheme
        .copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        )
        .apply(bodyColor: ink, displayColor: ink);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        selectedColor: primary.withValues(alpha: 0.2),
        side: BorderSide(color: primary.withValues(alpha: 0.3)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: scheme.onPrimary,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
