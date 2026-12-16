import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand colours and extra tokens that Material's [ColorScheme] doesn't cover.
@immutable
class MetrivoColors extends ThemeExtension<MetrivoColors> {
  const MetrivoColors({
    required this.accent,
    required this.onAccent,
    required this.cardGradient,
    required this.cardShadow,
    required this.muted,
  });

  /// Bright highlight colour (cyan) used by the swap button and accents.
  final Color accent;
  final Color onAccent;
  final List<Color> cardGradient;
  final Color cardShadow;

  /// Secondary, low-emphasis text.
  final Color muted;

  @override
  MetrivoColors copyWith({
    Color? accent,
    Color? onAccent,
    List<Color>? cardGradient,
    Color? cardShadow,
    Color? muted,
  }) {
    return MetrivoColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      cardGradient: cardGradient ?? this.cardGradient,
      cardShadow: cardShadow ?? this.cardShadow,
      muted: muted ?? this.muted,
    );
  }

  @override
  MetrivoColors lerp(MetrivoColors? other, double t) {
    if (other == null) return this;
    return MetrivoColors(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      cardGradient: [
        for (var i = 0; i < cardGradient.length; i++)
          Color.lerp(cardGradient[i], other.cardGradient[i], t)!,
      ],
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
    );
  }
}

abstract final class AppTheme {
  static const Color seed = Color(0xFF5B4BDB);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color cyanDeep = Color(0xFF0891B2);

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: seed,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        ).copyWith(
          tertiary: isDark ? cyan : cyanDeep,
          surface: isDark ? const Color(0xFF0F0D1A) : const Color(0xFFF7F6FD),
        );

    final metrivo = MetrivoColors(
      accent: cyan,
      onAccent: const Color(0xFF042F36),
      cardGradient: isDark
          ? const [Color(0xFF2A2357), Color(0xFF1A1636)]
          : const [Color(0xFFEDEAFF), Color(0xFFE0F7FB)],
      cardShadow: isDark
          ? Colors.black.withValues(alpha: 0.45)
          : seed.withValues(alpha: 0.16),
      muted: scheme.onSurfaceVariant.withValues(alpha: isDark ? 0.8 : 0.85),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );

    final text = base.textTheme;
    final textTheme = text.copyWith(
      displaySmall: text.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        fontFeatures: tabular,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      labelMedium: text.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
      bodyMedium: text.bodyMedium?.copyWith(fontFeatures: tabular),
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: [metrivo],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: overlayStyle(brightness),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? scheme.inverseSurface
            : const Color(0xFF1E1A3A),
        contentTextStyle: TextStyle(
          color: isDark ? scheme.onInverseSurface : Colors.white,
          fontWeight: FontWeight.w500,
          fontFeatures: tabular,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
    );
  }

  /// Transparent, edge-to-edge system bars with icons that suit the theme.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
  }
}

extension MetrivoThemeX on BuildContext {
  MetrivoColors get metrivo => Theme.of(this).extension<MetrivoColors>()!;
}
