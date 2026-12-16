/// A single unit of measurement.
///
/// Every unit converts to and from its category's base unit with an affine
/// transform: `base = value * factor + offset`. Plain units (metres, grams…)
/// only need a [factor]; temperature scales also use an [offset].
class Unit {
  const Unit({
    required this.id,
    required this.name,
    required this.symbol,
    this.factor = 1,
    this.offset = 0,
    this.note,
  });

  /// Stable identifier, unique within its category.
  final String id;

  /// Full name, e.g. "Kilometer".
  final String name;

  /// Short symbol, e.g. "km".
  final String symbol;

  /// How many base units one of this unit is worth.
  final double factor;

  /// Added after scaling when converting to the base unit.
  final double offset;

  /// Optional clarifying note shown in pickers, e.g. "1024 bytes".
  final String? note;

  /// Converts a value in this unit to the category's base unit.
  double toBase(double value) => value * factor + offset;

  /// Converts a value in the category's base unit to this unit.
  double fromBase(double base) => (base - offset) / factor;

  /// "Kilometer · km"
  String get label => '$name · $symbol';

  @override
  String toString() => 'Unit($id)';
}
