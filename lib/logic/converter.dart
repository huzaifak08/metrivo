import 'dart:math' as math;

import '../models/unit.dart';
import '../models/unit_category.dart';

/// Pure conversion, parsing and formatting helpers. No Flutter UI code.
abstract final class Converter {
  /// Values at or above this magnitude are shown in scientific notation.
  static const double sciUpper = 1e15;

  /// Non-zero values below this magnitude are shown in scientific notation.
  static const double sciLower = 1e-6;

  /// Maximum digits after the decimal point for "normal" magnitudes.
  static const int maxDecimals = 6;

  /// Converts [value] from [from] to [to] through the category's base unit.
  static double convert(double value, Unit from, Unit to) {
    if (identical(from, to) || from.id == to.id) return value;
    return to.fromBase(from.toBase(value));
  }

  /// Parses free-form user input. Empty or partial input ("", "-", ".",
  /// "1e") is treated leniently; anything unparseable becomes `0`.
  /// Never throws.
  static double parse(String input) {
    var text = input.trim().replaceAll(',', '').replaceAll(' ', '');
    if (text.isEmpty) return 0;
    // Strip an incomplete exponent such as "1e" or "1e-".
    text = text.replaceFirst(RegExp(r'[eE][-+]?$'), '');
    if (text.isEmpty || text == '-' || text == '.' || text == '-.') return 0;
    final value = double.tryParse(text);
    if (value == null || value.isNaN || value.isInfinite) return 0;
    return value;
  }

  /// Formats [value] for display.
  ///
  /// * up to 6 decimals (more for values below 1, to keep ~6 significant
  ///   digits), with trailing zeros trimmed
  /// * thousands separators when [grouping] is true
  /// * scientific notation for very large or very small magnitudes
  static String format(double value, {bool grouping = true}) {
    if (value.isNaN) return '—';
    if (value.isInfinite) return value.isNegative ? '−∞' : '∞';
    if (value == 0) return '0';

    final abs = value.abs();
    if (abs >= sciUpper || abs < sciLower) {
      return _scientific(value);
    }

    // Keep about 6 significant digits for fractions, and never ask for more
    // digits than a double can faithfully hold (~15 significant).
    final intDigits = abs >= 1 ? (math.log(abs) / math.ln10).floor() + 1 : 0;
    var decimals = maxDecimals;
    if (abs < 1) {
      final leadingZeros = (-math.log(abs) / math.ln10).floor();
      decimals = maxDecimals + leadingZeros;
    }
    decimals = decimals.clamp(0, math.max(0, 15 - intDigits));

    var text = _trimZeros(abs.toStringAsFixed(decimals));
    if (text == '0') return '0';
    if (grouping) text = _group(text);
    return value.isNegative ? '-$text' : text;
  }

  /// A human formula hint for the pair, e.g. "1 m = 3.28084 ft" or
  /// "°F = °C × 9/5 + 32".
  static String formulaHint(UnitCategory category, Unit from, Unit to) {
    final custom = category.formulas['${from.id}>${to.id}'];
    if (custom != null) return custom;
    return '1 ${from.symbol} = ${format(convert(1, from, to))} ${to.symbol}';
  }

  static String _scientific(double value) {
    final raw = value.toStringAsExponential(5); // e.g. 1.23450e+20
    final parts = raw.split('e');
    final mantissa = _trimZeros(parts[0]);
    return '${mantissa}e${parts[1]}';
  }

  static String _trimZeros(String text) {
    if (!text.contains('.')) return text;
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
    return text;
  }

  static String _group(String text) {
    final dot = text.indexOf('.');
    final intPart = dot == -1 ? text : text.substring(0, dot);
    final fracPart = dot == -1 ? '' : text.substring(dot);
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buffer.write(',');
      buffer.write(intPart[i]);
    }
    return '$buffer$fracPart';
  }
}
