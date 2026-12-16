import 'package:flutter_test/flutter_test.dart';
import 'package:metrivo/data/units_data.dart';
import 'package:metrivo/logic/converter.dart';
import 'package:metrivo/models/unit.dart';
import 'package:metrivo/models/unit_category.dart';

Unit u(UnitCategory c, String id) => c.unitById(id);

double conv(UnitCategory c, double v, String from, String to) =>
    Converter.convert(v, u(c, from), u(c, to));

void main() {
  const tol = 1e-9;
  const length = UnitsData.length;
  const weight = UnitsData.weight;
  const temp = UnitsData.temperature;
  const area = UnitsData.area;
  const data = UnitsData.data;

  group('Length', () {
    test('m ↔ ft', () {
      expect(conv(length, 1, 'm', 'ft'), closeTo(3.280839895, tol));
      expect(conv(length, 1, 'ft', 'm'), closeTo(0.3048, tol));
      expect(conv(length, 1, 'mi', 'km'), closeTo(1.609344, tol));
    });
  });

  group('Weight', () {
    test('kg ↔ lb', () {
      expect(conv(weight, 1, 'kg', 'lb'), closeTo(2.2046226218, tol));
      expect(conv(weight, 1, 'lb', 'kg'), closeTo(0.45359237, tol));
      expect(conv(weight, 1, 'st', 'lb'), closeTo(14, tol));
    });
  });

  group('Temperature', () {
    test('°C ↔ °F ↔ K', () {
      expect(conv(temp, 0, 'c', 'f'), closeTo(32, tol));
      expect(conv(temp, 100, 'c', 'f'), closeTo(212, tol));
      expect(conv(temp, 212, 'f', 'c'), closeTo(100, tol));
      expect(conv(temp, 0, 'c', 'k'), closeTo(273.15, tol));
      expect(conv(temp, 0, 'k', 'c'), closeTo(-273.15, tol));
      expect(conv(temp, 32, 'f', 'k'), closeTo(273.15, tol));
      expect(conv(temp, 0, 'k', 'f'), closeTo(-459.67, tol));
      expect(conv(temp, 37, 'c', 'f'), closeTo(98.6, tol));
    });

    test('-40 °C equals -40 °F', () {
      expect(conv(temp, -40, 'c', 'f'), closeTo(-40, tol));
      expect(conv(temp, -40, 'f', 'c'), closeTo(-40, tol));
    });

    test('temperature uses offset formula hints', () {
      expect(
        Converter.formulaHint(temp, u(temp, 'c'), u(temp, 'f')),
        '°F = °C × 9/5 + 32',
      );
    });
  });

  group('Area', () {
    test('marla ↔ ft² and kanal', () {
      expect(conv(area, 1, 'marla', 'ft2'), closeTo(272.25, tol));
      expect(conv(area, 272.25, 'ft2', 'marla'), closeTo(1, tol));
      expect(conv(area, 1, 'kanal', 'marla'), closeTo(20, tol));
      expect(conv(area, 1, 'kanal', 'ft2'), closeTo(5445, tol));
    });
  });

  group('Data (1024-based)', () {
    test('GB ↔ MB', () {
      expect(conv(data, 1, 'gb', 'mb'), closeTo(1024, tol));
      expect(conv(data, 2048, 'mb', 'gb'), closeTo(2, tol));
      expect(conv(data, 1, 'b', 'bit'), closeTo(8, tol));
    });
  });

  group('Round trips', () {
    test('A → B → A returns the original for every unit pair', () {
      const values = [0.0, 1.0, 123.456, 98765.4321, 0.000321];
      for (final category in UnitsData.categories) {
        for (final a in category.units) {
          for (final b in category.units) {
            for (final v in values) {
              final back = Converter.convert(Converter.convert(v, a, b), b, a);
              expect(
                back,
                closeTo(v, 1e-9 * (v.abs() + 1)),
                reason: '${category.id}: $v ${a.id} → ${b.id} → ${a.id}',
              );
            }
          }
        }
      }
    });
  });

  group('Edge values', () {
    test('zero converts to zero for scale units', () {
      for (final category in UnitsData.categories) {
        if (category.allowsNegative) continue;
        for (final a in category.units) {
          for (final b in category.units) {
            expect(Converter.convert(0, a, b), 0);
          }
        }
      }
    });

    test('very large and very small values', () {
      expect(conv(length, 1e20, 'km', 'm'), closeTo(1e23, 1e10));
      expect(conv(length, 1e-12, 'm', 'mm'), closeTo(1e-9, 1e-20));
      expect(conv(data, 1, 'tb', 'bit'), 8 * 1099511627776);
    });
  });

  group('parse', () {
    test('lenient parsing never throws', () {
      expect(Converter.parse(''), 0);
      expect(Converter.parse('   '), 0);
      expect(Converter.parse('-'), 0);
      expect(Converter.parse('.'), 0);
      expect(Converter.parse('-.'), 0);
      expect(Converter.parse('abc'), 0);
      expect(Converter.parse('1e'), 1);
      expect(Converter.parse('2e-'), 2);
      expect(Converter.parse('1,234.5'), 1234.5);
      expect(Converter.parse('-40'), -40);
      expect(Converter.parse('.5'), 0.5);
      expect(Converter.parse('1e3'), 1000);
    });
  });

  group('format', () {
    test('trims trailing zeros and limits decimals', () {
      expect(Converter.format(0), '0');
      expect(Converter.format(-0.0), '0');
      expect(Converter.format(1), '1');
      expect(Converter.format(2.5), '2.5');
      expect(Converter.format(3.280839895), '3.28084');
      expect(Converter.format(1.0000001), '1');
      expect(Converter.format(-40), '-40');
    });

    test('adds thousands separators', () {
      expect(Converter.format(1234567.891), '1,234,567.891');
      expect(Converter.format(1000), '1,000');
      expect(Converter.format(-1234.5), '-1,234.5');
      expect(Converter.format(1234.5, grouping: false), '1234.5');
    });

    test('keeps significant digits for small fractions', () {
      expect(Converter.format(0.000123456789), '0.000123457');
      expect(Converter.format(0.5), '0.5');
    });

    test('uses scientific notation for extremes', () {
      expect(Converter.format(1.5e20), '1.5e+20');
      expect(Converter.format(1e15), '1e+15');
      expect(Converter.format(1.23456789e-9), '1.23457e-9');
      expect(Converter.format(-2e-7), '-2e-7');
    });

    test('handles non-finite values', () {
      expect(Converter.format(double.nan), '—');
      expect(Converter.format(double.infinity), '∞');
    });

    test('formula hint for linear units', () {
      expect(
        Converter.formulaHint(length, u(length, 'm'), u(length, 'ft')),
        '1 m = 3.28084 ft',
      );
      expect(
        Converter.formulaHint(data, u(data, 'gb'), u(data, 'mb')),
        '1 GB = 1,024 MB',
      );
    });
  });
}
