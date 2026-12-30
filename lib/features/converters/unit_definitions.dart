import 'dart:math' as math;

import '../../core/models/converter_models.dart';

/// Complete unit conversion catalogue for Physical, Digital, Everyday,
/// Regional (Indian Land by state), and fallback offline Currency rates.
class UnitCatalog {
  UnitCatalog._();

  // ---- Physical (12 groups) ----
  static final length = UnitGroup(
    id: 'length',
    title: 'Length',
    defaultFromId: 'm',
    defaultToId: 'ft',
    units: const [
      UnitDefinition(id: 'mm', label: 'Millimetre', symbol: 'mm', toBaseFactor: 0.001),
      UnitDefinition(id: 'cm', label: 'Centimetre', symbol: 'cm', toBaseFactor: 0.01),
      UnitDefinition(id: 'm', label: 'Metre', symbol: 'm', toBaseFactor: 1.0),
      UnitDefinition(id: 'km', label: 'Kilometre', symbol: 'km', toBaseFactor: 1000.0),
      UnitDefinition(id: 'in', label: 'Inch', symbol: 'in', toBaseFactor: 0.0254),
      UnitDefinition(id: 'ft', label: 'Foot', symbol: 'ft', toBaseFactor: 0.3048),
      UnitDefinition(id: 'yd', label: 'Yard', symbol: 'yd', toBaseFactor: 0.9144),
      UnitDefinition(id: 'mi', label: 'Mile', symbol: 'mi', toBaseFactor: 1609.344),
      UnitDefinition(id: 'nmi', label: 'Nautical Mile', symbol: 'nmi', toBaseFactor: 1852.0),
    ],
  );

  static final area = UnitGroup(
    id: 'area',
    title: 'Area',
    defaultFromId: 'sqm',
    defaultToId: 'sqft',
    units: const [
      UnitDefinition(id: 'sqmm', label: 'Square mm', symbol: 'mm²', toBaseFactor: 1e-6),
      UnitDefinition(id: 'sqcm', label: 'Square cm', symbol: 'cm²', toBaseFactor: 1e-4),
      UnitDefinition(id: 'sqm', label: 'Square m', symbol: 'm²', toBaseFactor: 1.0),
      UnitDefinition(id: 'sqft', label: 'Square ft', symbol: 'ft²', toBaseFactor: 0.09290304),
      UnitDefinition(id: 'sqyd', label: 'Square yd (Gaj)', symbol: 'yd²', toBaseFactor: 0.83612736),
      UnitDefinition(id: 'acre', label: 'Acre', symbol: 'ac', toBaseFactor: 4046.8564224),
      UnitDefinition(id: 'ha', label: 'Hectare', symbol: 'ha', toBaseFactor: 10000.0),
      UnitDefinition(id: 'sqkm', label: 'Square km', symbol: 'km²', toBaseFactor: 1e6),
    ],
  );

  static final volume = UnitGroup(
    id: 'volume',
    title: 'Volume',
    defaultFromId: 'l',
    defaultToId: 'gal_us',
    units: const [
      UnitDefinition(id: 'ml', label: 'Millilitre', symbol: 'mL', toBaseFactor: 0.001),
      UnitDefinition(id: 'l', label: 'Litre', symbol: 'L', toBaseFactor: 1.0),
      UnitDefinition(id: 'cum', label: 'Cubic Metre', symbol: 'm³', toBaseFactor: 1000.0),
      UnitDefinition(id: 'tsp', label: 'Teaspoon (US)', symbol: 'tsp', toBaseFactor: 0.00492892),
      UnitDefinition(id: 'tbsp', label: 'Tablespoon (US)', symbol: 'tbsp', toBaseFactor: 0.01478676),
      UnitDefinition(id: 'cup', label: 'Cup (US)', symbol: 'cup', toBaseFactor: 0.23658824),
      UnitDefinition(id: 'gal_us', label: 'Gallon (US)', symbol: 'gal', toBaseFactor: 3.78541178),
      UnitDefinition(id: 'gal_uk', label: 'Gallon (UK)', symbol: 'gal UK', toBaseFactor: 4.54609),
    ],
  );

  static final weight = UnitGroup(
    id: 'weight',
    title: 'Weight & Mass',
    defaultFromId: 'kg',
    defaultToId: 'lb',
    units: const [
      UnitDefinition(id: 'mg', label: 'Milligram', symbol: 'mg', toBaseFactor: 1e-6),
      UnitDefinition(id: 'g', label: 'Gram', symbol: 'g', toBaseFactor: 0.001),
      UnitDefinition(id: 'kg', label: 'Kilogram', symbol: 'kg', toBaseFactor: 1.0),
      UnitDefinition(id: 't', label: 'Metric Tonne', symbol: 't', toBaseFactor: 1000.0),
      UnitDefinition(id: 'oz', label: 'Ounce', symbol: 'oz', toBaseFactor: 0.02834952),
      UnitDefinition(id: 'lb', label: 'Pound', symbol: 'lb', toBaseFactor: 0.45359237),
      UnitDefinition(id: 'tola', label: 'Tola (India)', symbol: 'tola', toBaseFactor: 0.0116638),
      UnitDefinition(id: 'quintal', label: 'Quintal', symbol: 'q', toBaseFactor: 100.0),
    ],
  );

  static final temperature = UnitGroup(
    id: 'temperature',
    title: 'Temperature',
    defaultFromId: 'c',
    defaultToId: 'f',
    units: [
      const UnitDefinition(id: 'c', label: 'Celsius', symbol: '°C'),
      UnitDefinition(
        id: 'f',
        label: 'Fahrenheit',
        symbol: '°F',
        toBaseFn: (v) => (v - 32) * 5 / 9,
        fromBaseFn: (c) => c * 9 / 5 + 32,
      ),
      UnitDefinition(
        id: 'k',
        label: 'Kelvin',
        symbol: 'K',
        toBaseFn: (v) => v - 273.15,
        fromBaseFn: (c) => c + 273.15,
      ),
    ],
  );

  static final speed = UnitGroup(
    id: 'speed',
    title: 'Speed',
    defaultFromId: 'kmh',
    defaultToId: 'mph',
    units: const [
      UnitDefinition(id: 'mps', label: 'Metre / sec', symbol: 'm/s', toBaseFactor: 1.0),
      UnitDefinition(id: 'kmh', label: 'Kilometre / hr', symbol: 'km/h', toBaseFactor: 1 / 3.6),
      UnitDefinition(id: 'mph', label: 'Mile / hr', symbol: 'mph', toBaseFactor: 0.44704),
      UnitDefinition(id: 'kn', label: 'Knot', symbol: 'kn', toBaseFactor: 0.514444),
      UnitDefinition(id: 'mach', label: 'Mach (sea level)', symbol: 'Ma', toBaseFactor: 340.29),
    ],
  );

  static final pressure = UnitGroup(
    id: 'pressure',
    title: 'Pressure',
    defaultFromId: 'bar',
    defaultToId: 'psi',
    units: const [
      UnitDefinition(id: 'pa', label: 'Pascal', symbol: 'Pa', toBaseFactor: 1.0),
      UnitDefinition(id: 'hpa', label: 'Hectopascal (mbar)', symbol: 'hPa', toBaseFactor: 100.0),
      UnitDefinition(id: 'kpa', label: 'Kilopascal', symbol: 'kPa', toBaseFactor: 1000.0),
      UnitDefinition(id: 'bar', label: 'Bar', symbol: 'bar', toBaseFactor: 100000.0),
      UnitDefinition(id: 'atm', label: 'Atmosphere', symbol: 'atm', toBaseFactor: 101325.0),
      UnitDefinition(id: 'psi', label: 'PSI', symbol: 'psi', toBaseFactor: 6894.757),
      UnitDefinition(id: 'mmhg', label: 'mmHg (Torr)', symbol: 'mmHg', toBaseFactor: 133.322),
    ],
  );

  static final force = UnitGroup(
    id: 'force',
    title: 'Force',
    defaultFromId: 'n',
    defaultToId: 'lbf',
    units: const [
      UnitDefinition(id: 'n', label: 'Newton', symbol: 'N', toBaseFactor: 1.0),
      UnitDefinition(id: 'kn', label: 'Kilonewton', symbol: 'kN', toBaseFactor: 1000.0),
      UnitDefinition(id: 'kgf', label: 'Kilogram-force', symbol: 'kgf', toBaseFactor: 9.80665),
      UnitDefinition(id: 'lbf', label: 'Pound-force', symbol: 'lbf', toBaseFactor: 4.448222),
      UnitDefinition(id: 'dyn', label: 'Dyne', symbol: 'dyn', toBaseFactor: 1e-5),
    ],
  );

  static final energy = UnitGroup(
    id: 'energy',
    title: 'Energy',
    defaultFromId: 'kcal',
    defaultToId: 'kj',
    units: const [
      UnitDefinition(id: 'j', label: 'Joule', symbol: 'J', toBaseFactor: 1.0),
      UnitDefinition(id: 'kj', label: 'Kilojoule', symbol: 'kJ', toBaseFactor: 1000.0),
      UnitDefinition(id: 'cal', label: 'Calorie (th)', symbol: 'cal', toBaseFactor: 4.184),
      UnitDefinition(id: 'kcal', label: 'Kilocalorie', symbol: 'kcal', toBaseFactor: 4184.0),
      UnitDefinition(id: 'wh', label: 'Watt-hour', symbol: 'Wh', toBaseFactor: 3600.0),
      UnitDefinition(id: 'kwh', label: 'Kilowatt-hour', symbol: 'kWh', toBaseFactor: 3.6e6),
      UnitDefinition(id: 'btu', label: 'BTU', symbol: 'BTU', toBaseFactor: 1055.056),
    ],
  );

  static final power = UnitGroup(
    id: 'power',
    title: 'Power',
    defaultFromId: 'hp',
    defaultToId: 'kw',
    units: const [
      UnitDefinition(id: 'w', label: 'Watt', symbol: 'W', toBaseFactor: 1.0),
      UnitDefinition(id: 'kw', label: 'Kilowatt', symbol: 'kW', toBaseFactor: 1000.0),
      UnitDefinition(id: 'mw', label: 'Megawatt', symbol: 'MW', toBaseFactor: 1e6),
      UnitDefinition(id: 'hp', label: 'Horsepower (mech)', symbol: 'hp', toBaseFactor: 745.6999),
      UnitDefinition(id: 'ps', label: 'Metric HP (PS)', symbol: 'PS', toBaseFactor: 735.4988),
      UnitDefinition(id: 'btuh', label: 'BTU / hr', symbol: 'BTU/h', toBaseFactor: 0.293071),
    ],
  );

  static final torque = UnitGroup(
    id: 'torque',
    title: 'Torque',
    defaultFromId: 'nm',
    defaultToId: 'ftlb',
    units: const [
      UnitDefinition(id: 'nm', label: 'Newton-metre', symbol: 'N·m', toBaseFactor: 1.0),
      UnitDefinition(id: 'kgcm', label: 'kgf·cm', symbol: 'kgf·cm', toBaseFactor: 0.0980665),
      UnitDefinition(id: 'kgm', label: 'kgf·m', symbol: 'kgf·m', toBaseFactor: 9.80665),
      UnitDefinition(id: 'ftlb', label: 'Pound-foot', symbol: 'lb·ft', toBaseFactor: 1.355818),
      UnitDefinition(id: 'inlb', label: 'Pound-inch', symbol: 'lb·in', toBaseFactor: 0.112985),
    ],
  );

  static final angle = UnitGroup(
    id: 'angle',
    title: 'Angle',
    defaultFromId: 'deg',
    defaultToId: 'rad',
    units: const [
      UnitDefinition(id: 'deg', label: 'Degree', symbol: '°', toBaseFactor: 1.0),
      UnitDefinition(id: 'rad', label: 'Radian', symbol: 'rad', toBaseFactor: 180.0 / math.pi),
      UnitDefinition(id: 'grad', label: 'Gradian', symbol: 'gon', toBaseFactor: 0.9),
      UnitDefinition(id: 'turn', label: 'Turn / Revolution', symbol: 'rev', toBaseFactor: 360.0),
      UnitDefinition(id: 'arcmin', label: 'Arcminute', symbol: '′', toBaseFactor: 1 / 60.0),
    ],
  );

  // ---- Digital ----
  static final dataSize = UnitGroup(
    id: 'data_size',
    title: 'Data Size',
    defaultFromId: 'gb',
    defaultToId: 'gib',
    units: const [
      UnitDefinition(id: 'b', label: 'Byte', symbol: 'B', toBaseFactor: 1.0),
      UnitDefinition(id: 'kb', label: 'Kilobyte (1000)', symbol: 'KB', toBaseFactor: 1e3),
      UnitDefinition(id: 'mb', label: 'Megabyte (1000)', symbol: 'MB', toBaseFactor: 1e6),
      UnitDefinition(id: 'gb', label: 'Gigabyte (1000)', symbol: 'GB', toBaseFactor: 1e9),
      UnitDefinition(id: 'tb', label: 'Terabyte (1000)', symbol: 'TB', toBaseFactor: 1e12),
      UnitDefinition(id: 'kib', label: 'Kibibyte (1024)', symbol: 'KiB', toBaseFactor: 1024),
      UnitDefinition(id: 'mib', label: 'Mebibyte (1024)', symbol: 'MiB', toBaseFactor: 1048576),
      UnitDefinition(id: 'gib', label: 'Gibibyte (1024)', symbol: 'GiB', toBaseFactor: 1073741824),
    ],
  );

  static final dataRate = UnitGroup(
    id: 'data_rate',
    title: 'Data Rate',
    defaultFromId: 'mbps',
    defaultToId: 'mbs',
    units: const [
      UnitDefinition(id: 'bps', label: 'Bit / sec', symbol: 'bps', toBaseFactor: 1.0),
      UnitDefinition(id: 'kbps', label: 'Kilobit / sec', symbol: 'Kbps', toBaseFactor: 1e3),
      UnitDefinition(id: 'mbps', label: 'Megabit / sec', symbol: 'Mbps', toBaseFactor: 1e6),
      UnitDefinition(id: 'gbps', label: 'Gigabit / sec', symbol: 'Gbps', toBaseFactor: 1e9),
      UnitDefinition(id: 'kbs', label: 'Kilobyte / sec', symbol: 'KB/s', toBaseFactor: 8e3),
      UnitDefinition(id: 'mbs', label: 'Megabyte / sec', symbol: 'MB/s', toBaseFactor: 8e6),
    ],
  );

  // ---- Everyday ----
  static final time = UnitGroup(
    id: 'time',
    title: 'Time',
    defaultFromId: 'hr',
    defaultToId: 'min',
    units: const [
      UnitDefinition(id: 'ms', label: 'Millisecond', symbol: 'ms', toBaseFactor: 0.001),
      UnitDefinition(id: 's', label: 'Second', symbol: 's', toBaseFactor: 1.0),
      UnitDefinition(id: 'min', label: 'Minute', symbol: 'min', toBaseFactor: 60.0),
      UnitDefinition(id: 'hr', label: 'Hour', symbol: 'h', toBaseFactor: 3600.0),
      UnitDefinition(id: 'day', label: 'Day', symbol: 'd', toBaseFactor: 86400.0),
      UnitDefinition(id: 'wk', label: 'Week', symbol: 'wk', toBaseFactor: 604800.0),
    ],
  );

  static final fuelEconomy = UnitGroup(
    id: 'fuel_economy',
    title: 'Fuel Economy',
    defaultFromId: 'kml',
    defaultToId: 'mpg_us',
    units: [
      const UnitDefinition(id: 'kml', label: 'km / Litre', symbol: 'km/L', toBaseFactor: 1.0),
      const UnitDefinition(
          id: 'mpg_us', label: 'Miles / Gal (US)', symbol: 'MPG (US)', toBaseFactor: 0.425144),
      const UnitDefinition(
          id: 'mpg_uk', label: 'Miles / Gal (UK)', symbol: 'MPG (UK)', toBaseFactor: 0.354006),
      UnitDefinition(
        id: 'l100km',
        label: 'L / 100 km',
        symbol: 'L/100km',
        toBaseFn: (v) => v <= 0 ? 0 : 100.0 / v,
        fromBaseFn: (kml) => kml <= 0 ? 0 : 100.0 / kml,
      ),
    ],
  );

  static final cooking = UnitGroup(
    id: 'cooking',
    title: 'Cooking',
    defaultFromId: 'cup',
    defaultToId: 'ml',
    units: const [
      UnitDefinition(id: 'ml', label: 'Millilitre', symbol: 'mL', toBaseFactor: 1.0),
      UnitDefinition(id: 'tsp', label: 'Teaspoon', symbol: 'tsp', toBaseFactor: 4.92892),
      UnitDefinition(id: 'tbsp', label: 'Tablespoon', symbol: 'tbsp', toBaseFactor: 14.78676),
      UnitDefinition(id: 'cup', label: 'Cup', symbol: 'cup', toBaseFactor: 236.588),
      UnitDefinition(id: 'floz', label: 'Fluid Ounce', symbol: 'fl oz', toBaseFactor: 29.5735),
      UnitDefinition(id: 'pint', label: 'Pint (US)', symbol: 'pt', toBaseFactor: 473.176),
    ],
  );

  // ---- Regional: Indian Land Units by State (base = sq ft) ----
  static const Map<String, Map<String, double>> indianLandByStateSqFt = {
    'Maharashtra': {
      'Sq Ft': 1.0,
      'Sq M': 10.76391,
      'Guntha': 1089.0,
      'Bigha (MH)': 21780.0,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Uttar Pradesh': {
      'Sq Ft': 1.0,
      'Sq Gaj (yd²)': 9.0,
      'Biswa': 1350.0,
      'Bigha (Pucca)': 27225.0,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Rajasthan': {
      'Sq Ft': 1.0,
      'Sq Gaj': 9.0,
      'Biswa': 1361.25,
      'Bigha (Pucca)': 27225.0,
      'Bigha (Kachha)': 17424.0,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Bihar': {
      'Sq Ft': 1.0,
      'Dhur': 68.0625,
      'Katha': 1361.25,
      'Bigha': 27225.0,
      'Decimal (Dismil)': 435.6,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'West Bengal': {
      'Sq Ft': 1.0,
      'Chhatak': 45.0,
      'Katha': 720.0,
      'Bigha': 14400.0,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Gujarat': {
      'Sq Ft': 1.0,
      'Sq M': 10.76391,
      'Guntha': 1089.0,
      'Vigha (Saurashtra)': 17424.0,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Punjab / Haryana': {
      'Sq Ft': 1.0,
      'Marla': 272.25,
      'Kanal': 5445.0,
      'Bigha': 10890.0,
      'Killa / Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Tamil Nadu': {
      'Sq Ft': 1.0,
      'Cent': 435.6,
      'Ground': 2400.0,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Karnataka': {
      'Sq Ft': 1.0,
      'Guntha': 1089.0,
      'Cent': 435.6,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
    'Madhya Pradesh': {
      'Sq Ft': 1.0,
      'Sq M': 10.76391,
      'Biswa': 600.0,
      'Bigha': 12000.0,
      'Acre': 43560.0,
      'Hectare': 107639.1,
    },
  };

  /// Cached indicative fallback rates relative to 1 USD (used offline).
  static const Map<String, double> fallbackUsdRates = {
    'USD': 1.0,
    'INR': 84.50,
    'EUR': 0.92,
    'GBP': 0.79,
    'JPY': 152.40,
    'AED': 3.67,
    'SGD': 1.34,
    'AUD': 1.53,
    'CAD': 1.40,
    'CHF': 0.88,
    'CNY': 7.24,
  };

  static final List<UnitGroup> allStandardGroups = [
    length,
    area,
    volume,
    weight,
    temperature,
    speed,
    pressure,
    force,
    energy,
    power,
    torque,
    angle,
    dataSize,
    dataRate,
    time,
    fuelEconomy,
    cooking,
  ];
}
