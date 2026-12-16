import 'package:flutter/foundation.dart';

import '../data/units_data.dart';
import '../logic/converter.dart';
import '../models/unit.dart';
import '../models/unit_category.dart';

/// In-memory state for the converter screen. Nothing is persisted.
class ConverterController extends ChangeNotifier {
  ConverterController({UnitCategory? initialCategory})
    : _category = initialCategory ?? UnitsData.categories.first {
    _from = _category.defaultFrom;
    _to = _category.defaultTo;
  }

  UnitCategory _category;
  late Unit _from;
  late Unit _to;
  String _input = '1';

  /// Bumped on every swap so the UI can animate the swap button.
  int _swapCount = 0;

  UnitCategory get category => _category;
  Unit get from => _from;
  Unit get to => _to;
  String get input => _input;
  int get swapCount => _swapCount;

  double get value => Converter.parse(_input);
  double get result => Converter.convert(value, _from, _to);

  String get formattedResult => Converter.format(result);

  /// Result without thousands separators, for the clipboard.
  String get copyableResult => Converter.format(result, grouping: false);

  String get formulaHint => Converter.formulaHint(_category, _from, _to);

  /// The current input converted to every unit except the "From" unit.
  List<(Unit, double)> get quickReference => [
    for (final unit in _category.units)
      if (unit.id != _from.id) (unit, Converter.convert(value, _from, unit)),
  ];

  void setInput(String text) {
    final clean = _sanitize(text);
    if (clean == _input) return;
    _input = clean;
    notifyListeners();
  }

  void clear() => setInput('');

  /// Flips the sign of the input (only where negatives are allowed).
  void toggleSign() {
    if (!_category.allowsNegative) return;
    setInput(_input.startsWith('-') ? _input.substring(1) : '-$_input');
  }

  void selectCategory(UnitCategory category) {
    if (category.id == _category.id) return;
    _category = category;
    _from = category.defaultFrom;
    _to = category.defaultTo;
    _input = _sanitize(_input);
    notifyListeners();
  }

  void setFrom(Unit unit) {
    if (unit.id == _from.id) return;
    _from = unit;
    notifyListeners();
  }

  void setTo(Unit unit) {
    if (unit.id == _to.id) return;
    _to = unit;
    notifyListeners();
  }

  /// Swaps the units and moves the current result into the input.
  void swap() {
    final newInput = _input.trim().isEmpty ? '' : copyableResult;
    final oldFrom = _from;
    _from = _to;
    _to = oldFrom;
    _input = _sanitize(newInput);
    _swapCount++;
    notifyListeners();
  }

  /// Drops a leading minus sign for categories where negatives make no sense.
  String _sanitize(String text) {
    if (_category.allowsNegative) return text;
    return text.startsWith('-') ? text.substring(1) : text;
  }
}
