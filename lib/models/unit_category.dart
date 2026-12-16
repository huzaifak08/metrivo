import 'package:flutter/widgets.dart';

import 'unit.dart';

/// A group of interchangeable units, such as Length or Temperature.
class UnitCategory {
  const UnitCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.units,
    required this.defaultFromId,
    required this.defaultToId,
    this.allowsNegative = false,
    this.formulas = const {},
  });

  final String id;
  final String name;
  final IconData icon;
  final List<Unit> units;
  final String defaultFromId;
  final String defaultToId;

  /// Whether negative input values make physical sense (temperature only).
  final bool allowsNegative;

  /// Custom formula hints keyed by `'fromId>toId'`, used for scales where a
  /// "1 a = x b" hint would be misleading (e.g. temperature offsets).
  final Map<String, String> formulas;

  Unit get defaultFrom => unitById(defaultFromId);
  Unit get defaultTo => unitById(defaultToId);

  Unit unitById(String id) => units.firstWhere((u) => u.id == id);

  @override
  String toString() => 'UnitCategory($id)';
}
