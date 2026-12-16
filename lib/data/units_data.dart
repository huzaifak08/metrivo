import 'package:flutter/material.dart';

import '../models/unit.dart';
import '../models/unit_category.dart';

/// Every category and unit Metrivo knows about.
///
/// To add a unit, append a [Unit] with its `factor` (how many base units one
/// of it equals). The base unit of each category has a factor of 1.
abstract final class UnitsData {
  // ---------------------------------------------------------------- Length
  // Base: metre.
  static const length = UnitCategory(
    id: 'length',
    name: 'Length',
    icon: Icons.straighten_rounded,
    defaultFromId: 'm',
    defaultToId: 'ft',
    units: [
      Unit(id: 'mm', name: 'Millimeter', symbol: 'mm', factor: 0.001),
      Unit(id: 'cm', name: 'Centimeter', symbol: 'cm', factor: 0.01),
      Unit(id: 'm', name: 'Meter', symbol: 'm'),
      Unit(id: 'km', name: 'Kilometer', symbol: 'km', factor: 1000),
      Unit(id: 'in', name: 'Inch', symbol: 'in', factor: 0.0254),
      Unit(id: 'ft', name: 'Foot', symbol: 'ft', factor: 0.3048),
      Unit(id: 'yd', name: 'Yard', symbol: 'yd', factor: 0.9144),
      Unit(id: 'mi', name: 'Mile', symbol: 'mi', factor: 1609.344),
      Unit(id: 'nmi', name: 'Nautical mile', symbol: 'nmi', factor: 1852),
    ],
  );

  // ---------------------------------------------------------------- Weight
  // Base: kilogram.
  static const weight = UnitCategory(
    id: 'weight',
    name: 'Weight',
    icon: Icons.scale_rounded,
    defaultFromId: 'kg',
    defaultToId: 'lb',
    units: [
      Unit(id: 'mg', name: 'Milligram', symbol: 'mg', factor: 1e-6),
      Unit(id: 'g', name: 'Gram', symbol: 'g', factor: 0.001),
      Unit(id: 'kg', name: 'Kilogram', symbol: 'kg'),
      Unit(id: 't', name: 'Tonne', symbol: 't', factor: 1000),
      Unit(id: 'oz', name: 'Ounce', symbol: 'oz', factor: 0.028349523125),
      Unit(id: 'lb', name: 'Pound', symbol: 'lb', factor: 0.45359237),
      Unit(id: 'st', name: 'Stone', symbol: 'st', factor: 6.35029318),
    ],
  );

  // ----------------------------------------------------------- Temperature
  // Base: kelvin. Uses offsets: K = °C + 273.15, K = (°F + 459.67) × 5/9.
  static const temperature = UnitCategory(
    id: 'temperature',
    name: 'Temperature',
    icon: Icons.thermostat_rounded,
    defaultFromId: 'c',
    defaultToId: 'f',
    allowsNegative: true,
    units: [
      Unit(id: 'c', name: 'Celsius', symbol: '°C', offset: 273.15),
      Unit(
        id: 'f',
        name: 'Fahrenheit',
        symbol: '°F',
        factor: 5 / 9,
        offset: 459.67 * 5 / 9,
      ),
      Unit(id: 'k', name: 'Kelvin', symbol: 'K'),
    ],
    formulas: {
      'c>f': '°F = °C × 9/5 + 32',
      'f>c': '°C = (°F − 32) × 5/9',
      'c>k': 'K = °C + 273.15',
      'k>c': '°C = K − 273.15',
      'f>k': 'K = (°F − 32) × 5/9 + 273.15',
      'k>f': '°F = (K − 273.15) × 9/5 + 32',
      'c>c': '°C = °C',
      'f>f': '°F = °F',
      'k>k': 'K = K',
    },
  );

  // ------------------------------------------------------------------ Area
  // Base: square metre. 1 marla = 272.25 ft², 1 kanal = 20 marla.
  static const _ft2 = 0.09290304;
  static const _marla = 272.25 * _ft2;

  static const area = UnitCategory(
    id: 'area',
    name: 'Area',
    icon: Icons.crop_square_rounded,
    defaultFromId: 'm2',
    defaultToId: 'ft2',
    units: [
      Unit(id: 'mm2', name: 'Square millimeter', symbol: 'mm²', factor: 1e-6),
      Unit(id: 'cm2', name: 'Square centimeter', symbol: 'cm²', factor: 1e-4),
      Unit(id: 'm2', name: 'Square meter', symbol: 'm²'),
      Unit(id: 'ha', name: 'Hectare', symbol: 'ha', factor: 1e4),
      Unit(id: 'km2', name: 'Square kilometer', symbol: 'km²', factor: 1e6),
      Unit(id: 'in2', name: 'Square inch', symbol: 'in²', factor: 0.00064516),
      Unit(id: 'ft2', name: 'Square foot', symbol: 'ft²', factor: _ft2),
      Unit(id: 'yd2', name: 'Square yard', symbol: 'yd²', factor: 0.83612736),
      Unit(id: 'ac', name: 'Acre', symbol: 'ac', factor: 4046.8564224),
      Unit(
        id: 'marla',
        name: 'Marla',
        symbol: 'marla',
        factor: _marla,
        note: '272.25 ft²',
      ),
      Unit(
        id: 'kanal',
        name: 'Kanal',
        symbol: 'kanal',
        factor: _marla * 20,
        note: '20 marla',
      ),
    ],
  );

  // ---------------------------------------------------------------- Volume
  // Base: litre. US customary units.
  static const volume = UnitCategory(
    id: 'volume',
    name: 'Volume',
    icon: Icons.water_drop_rounded,
    defaultFromId: 'l',
    defaultToId: 'gal',
    units: [
      Unit(id: 'ml', name: 'Milliliter', symbol: 'ml', factor: 0.001),
      Unit(id: 'l', name: 'Liter', symbol: 'L'),
      Unit(id: 'm3', name: 'Cubic meter', symbol: 'm³', factor: 1000),
      Unit(
        id: 'tsp',
        name: 'Teaspoon',
        symbol: 'tsp',
        factor: 0.00492892159375,
        note: 'US',
      ),
      Unit(
        id: 'tbsp',
        name: 'Tablespoon',
        symbol: 'tbsp',
        factor: 0.01478676478125,
        note: 'US',
      ),
      Unit(
        id: 'cup',
        name: 'Cup',
        symbol: 'cup',
        factor: 0.2365882365,
        note: 'US',
      ),
      Unit(
        id: 'floz',
        name: 'Fluid ounce',
        symbol: 'fl oz',
        factor: 0.0295735295625,
        note: 'US',
      ),
      Unit(
        id: 'pt',
        name: 'Pint',
        symbol: 'pt',
        factor: 0.473176473,
        note: 'US',
      ),
      Unit(
        id: 'gal',
        name: 'Gallon',
        symbol: 'gal',
        factor: 3.785411784,
        note: 'US',
      ),
    ],
  );

  // ----------------------------------------------------------------- Speed
  // Base: metre per second.
  static const speed = UnitCategory(
    id: 'speed',
    name: 'Speed',
    icon: Icons.speed_rounded,
    defaultFromId: 'kmh',
    defaultToId: 'mph',
    units: [
      Unit(id: 'ms', name: 'Meter per second', symbol: 'm/s'),
      Unit(
        id: 'kmh',
        name: 'Kilometer per hour',
        symbol: 'km/h',
        factor: 1 / 3.6,
      ),
      Unit(id: 'mph', name: 'Mile per hour', symbol: 'mph', factor: 0.44704),
      Unit(id: 'kn', name: 'Knot', symbol: 'kn', factor: 1852 / 3600),
    ],
  );

  // ------------------------------------------------------------------ Time
  // Base: second.
  static const time = UnitCategory(
    id: 'time',
    name: 'Time',
    icon: Icons.schedule_rounded,
    defaultFromId: 'h',
    defaultToId: 'min',
    units: [
      Unit(id: 'msec', name: 'Millisecond', symbol: 'ms', factor: 0.001),
      Unit(id: 's', name: 'Second', symbol: 's'),
      Unit(id: 'min', name: 'Minute', symbol: 'min', factor: 60),
      Unit(id: 'h', name: 'Hour', symbol: 'h', factor: 3600),
      Unit(id: 'd', name: 'Day', symbol: 'd', factor: 86400),
      Unit(id: 'wk', name: 'Week', symbol: 'wk', factor: 604800),
      Unit(
        id: 'mo',
        name: 'Month',
        symbol: 'mo',
        factor: 30.0 * 86400,
        note: '30 days',
      ),
      Unit(
        id: 'yr',
        name: 'Year',
        symbol: 'yr',
        factor: 365.0 * 86400,
        note: '365 days',
      ),
    ],
  );

  // ------------------------------------------------------------------ Data
  // Base: byte. Binary (1024-based) multiples.
  static const data = UnitCategory(
    id: 'data',
    name: 'Data',
    icon: Icons.storage_rounded,
    defaultFromId: 'gb',
    defaultToId: 'mb',
    units: [
      Unit(id: 'bit', name: 'Bit', symbol: 'bit', factor: 1 / 8),
      Unit(id: 'b', name: 'Byte', symbol: 'B'),
      Unit(
        id: 'kb',
        name: 'Kilobyte',
        symbol: 'KB',
        factor: 1024,
        note: '1024-based · 1,024 B',
      ),
      Unit(
        id: 'mb',
        name: 'Megabyte',
        symbol: 'MB',
        factor: 1024.0 * 1024,
        note: '1024-based · 1,024 KB',
      ),
      Unit(
        id: 'gb',
        name: 'Gigabyte',
        symbol: 'GB',
        factor: 1024.0 * 1024 * 1024,
        note: '1024-based · 1,024 MB',
      ),
      Unit(
        id: 'tb',
        name: 'Terabyte',
        symbol: 'TB',
        factor: 1024.0 * 1024 * 1024 * 1024,
        note: '1024-based · 1,024 GB',
      ),
    ],
  );

  // -------------------------------------------------------------- Pressure
  // Base: pascal.
  static const pressure = UnitCategory(
    id: 'pressure',
    name: 'Pressure',
    icon: Icons.compress_rounded,
    defaultFromId: 'bar',
    defaultToId: 'psi',
    units: [
      Unit(id: 'pa', name: 'Pascal', symbol: 'Pa'),
      Unit(id: 'kpa', name: 'Kilopascal', symbol: 'kPa', factor: 1000),
      Unit(id: 'bar', name: 'Bar', symbol: 'bar', factor: 1e5),
      Unit(
        id: 'psi',
        name: 'Pound per square inch',
        symbol: 'psi',
        factor: 6894.757293168361,
      ),
      Unit(id: 'atm', name: 'Atmosphere', symbol: 'atm', factor: 101325),
    ],
  );

  // ---------------------------------------------------------------- Energy
  // Base: joule.
  static const energy = UnitCategory(
    id: 'energy',
    name: 'Energy',
    icon: Icons.bolt_rounded,
    defaultFromId: 'kcal',
    defaultToId: 'kj',
    units: [
      Unit(id: 'j', name: 'Joule', symbol: 'J'),
      Unit(id: 'kj', name: 'Kilojoule', symbol: 'kJ', factor: 1000),
      Unit(id: 'cal', name: 'Calorie', symbol: 'cal', factor: 4.184),
      Unit(id: 'kcal', name: 'Kilocalorie', symbol: 'kcal', factor: 4184),
      Unit(id: 'wh', name: 'Watt-hour', symbol: 'Wh', factor: 3600),
      Unit(id: 'kwh', name: 'Kilowatt-hour', symbol: 'kWh', factor: 3.6e6),
    ],
  );

  static const List<UnitCategory> categories = [
    length,
    weight,
    temperature,
    area,
    volume,
    speed,
    time,
    data,
    pressure,
    energy,
  ];
}
