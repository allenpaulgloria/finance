import 'package:flutter/material.dart';

/// Semantic status colors tailored for high-contrast outdoor legibility.
@immutable
class GastosColors extends ThemeExtension<GastosColors> {
  const GastosColors({
    required this.positive,
    required this.onPositive,
    required this.positiveContainer,
    required this.onPositiveContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.mutedText,
    required this.subtleBorder,
  });

  final Color positive;
  final Color onPositive;
  final Color positiveContainer;
  final Color onPositiveContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color mutedText;
  final Color subtleBorder;

  static const GastosColors light = GastosColors(
    positive: Color(0xFF15803D),
    onPositive: Colors.white,
    positiveContainer: Color(0xFFDCFCE7),
    onPositiveContainer: Color(0xFF14532D),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
    mutedText: Color(0xFF64748B),
    subtleBorder: Color(0xFFE2E8F0),
  );

  static const GastosColors dark = GastosColors(
    positive: Color(0xFF4ADE80),
    onPositive: Color(0xFF052E16),
    positiveContainer: Color(0xFF14532D),
    onPositiveContainer: Color(0xFFBBF7D0),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF451A03),
    onWarningContainer: Color(0xFFFDE68A),
    mutedText: Color(0xFF94A3B8),
    subtleBorder: Color(0xFF334155),
  );

  @override
  GastosColors copyWith({
    Color? positive,
    Color? onPositive,
    Color? positiveContainer,
    Color? onPositiveContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? mutedText,
    Color? subtleBorder,
  }) {
    return GastosColors(
      positive: positive ?? this.positive,
      onPositive: onPositive ?? this.onPositive,
      positiveContainer: positiveContainer ?? this.positiveContainer,
      onPositiveContainer: onPositiveContainer ?? this.onPositiveContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      mutedText: mutedText ?? this.mutedText,
      subtleBorder: subtleBorder ?? this.subtleBorder,
    );
  }

  @override
  GastosColors lerp(ThemeExtension<GastosColors>? other, double t) {
    if (other is! GastosColors) return this;
    return GastosColors(
      positive: Color.lerp(positive, other.positive, t)!,
      onPositive: Color.lerp(onPositive, other.onPositive, t)!,
      positiveContainer: Color.lerp(
        positiveContainer,
        other.positiveContainer,
        t,
      )!,
      onPositiveContainer: Color.lerp(
        onPositiveContainer,
        other.onPositiveContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
    );
  }
}

extension GastosThemeContext on BuildContext {
  GastosColors get gastosColors =>
      Theme.of(this).extension<GastosColors>() ?? GastosColors.light;
}

abstract final class AppTheme {
  static const Color seedColor = Color(0xFFD92D4B);

  static ThemeData light() => _build(Brightness.light, GastosColors.light);

  static ThemeData dark() => _build(Brightness.dark, GastosColors.dark);

  static ThemeData _build(Brightness brightness, GastosColors gastosColors) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      primary: isDark ? const Color(0xFFFF6B81) : const Color(0xFFD92D4B),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [gastosColors],
    );

    return base.copyWith(
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF0F1115)
          : const Color(0xFFF8F9FB),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: isDark ? const Color(0xFF151820) : Colors.white,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? const Color(0xFF181C24) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: gastosColors.subtleBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1F2430) : const Color(0xFFF1F5F9),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: gastosColors.subtleBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: gastosColors.subtleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 2,
        height: 68,
        backgroundColor: isDark ? const Color(0xFF151820) : Colors.white,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  /// Text style helper enforcing tabular figures for aligned numeric values.
  static TextStyle tabular(TextStyle? style) {
    return (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
