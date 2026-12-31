import 'package:intl/intl.dart';

/// Plain numeric formatting utilities with zero currency symbols.
abstract final class NumberFormatter {
  static final NumberFormat _amountFormat = NumberFormat('#,##0.00');
  static final NumberFormat _compactFormat = NumberFormat('#,##0.##');
  static final NumberFormat _rateFineFormat = NumberFormat('#,##0.####');
  static final NumberFormat _percentFormat = NumberFormat('#,##0.#');

  /// Formats monetary/total amounts as plain numbers with 2 decimals (e.g. `1,250.00`).
  static String amount(double value) {
    final normalized = value.abs() < 1e-9 ? 0.0 : value;
    return _amountFormat.format(normalized);
  }

  /// Formats quantities or general numbers without unnecessary trailing zeroes (e.g. `2`, `1.5`, `330`).
  static String compact(double value) {
    final normalized = value.abs() < 1e-9 ? 0.0 : value;
    return _compactFormat.format(normalized);
  }

  /// Formats normalized unit rates with adaptive precision so small per-g/ml rates stay readable.
  static String unitRate(double value) {
    final normalized = value.abs() < 1e-9 ? 0.0 : value;
    if (normalized >= 1.0) {
      return _amountFormat.format(normalized);
    }
    return _rateFineFormat.format(normalized);
  }

  /// Formats percentage values (e.g. `18.4%`).
  static String percent(double value) {
    final normalized = value.abs() < 1e-9 ? 0.0 : value;
    return '${_percentFormat.format(normalized)}%';
  }

  /// Parses user numeric input, ignoring commas and surrounding whitespace.
  static double? parse(String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) return null;
    return parsed;
  }

  /// Returns an editable string representation suitable for pre-filling text fields.
  static String editable(double? value) {
    if (value == null) return '';
    final normalized = value.abs() < 1e-9 ? 0.0 : value;
    if (normalized == normalized.roundToDouble()) {
      return normalized.toInt().toString();
    }
    return normalized
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}
