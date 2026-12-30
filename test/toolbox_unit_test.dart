import 'package:all_in_one_toolbox/core/catalog/tool_catalog.dart';
import 'package:all_in_one_toolbox/core/hardware/mock_hardware.dart';
import 'package:all_in_one_toolbox/core/models/sensor_models.dart';
import 'package:all_in_one_toolbox/core/models/test_result.dart';
import 'package:all_in_one_toolbox/core/utils/csv_exporter.dart';
import 'package:all_in_one_toolbox/core/utils/decimal_math.dart';
import 'package:all_in_one_toolbox/core/utils/expression_parser.dart';
import 'package:all_in_one_toolbox/core/utils/number_to_words.dart';
import 'package:all_in_one_toolbox/core/utils/pdf_report_generator.dart';
import 'package:all_in_one_toolbox/features/calculators/calculator_engines.dart';
import 'package:all_in_one_toolbox/features/converters/unit_definitions.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpressionParser', () {
    test('evaluates precedence, parentheses and implicit multiply', () {
      final p = ExpressionParser();
      expect(p.evaluate('2 + 3 * 4'), 14);
      expect(p.evaluate('(2 + 3) * 4'), 20);
      expect(p.evaluate('2(3 + 4)'), 14);
      expect(p.evaluate('2^3^2'), 512);
      expect(p.evaluate('5!'), 120);
      expect(p.evaluate('sqrt(81) + log(100)'), 11);
    });

    test('supports degrees and variables', () {
      final deg = ExpressionParser(useDegrees: true);
      expect(deg.evaluate('sin(30)'), closeTo(0.5, 1e-9));
      expect(deg.evaluate('cos(60)'), closeTo(0.5, 1e-9));

      final withVar = ExpressionParser(variables: {'x': 3});
      expect(withVar.evaluate('x^2 + 2x + 1'), 16);
    });

    test('throws on invalid expressions and division by zero', () {
      final p = ExpressionParser();
      expect(() => p.evaluate('1 / 0'), throwsFormatException);
      expect(() => p.evaluate('(2 + 3'), throwsFormatException);
      expect(p.tryEvaluate('bad('), isNull);
    });
  });

  group('DecimalMath', () {
    test('avoids floating point errors on GST and discount', () {
      final gst = DecimalMath.calculateGst(
        amount: Decimal.parse('1000'),
        gstPercent: Decimal.parse('18'),
        inclusive: false,
      );
      expect(gst.baseAmount, Decimal.parse('1000'));
      expect(gst.gstAmount, Decimal.parse('180'));
      expect(gst.cgst, Decimal.parse('90'));
      expect(gst.sgst, Decimal.parse('90'));
      expect(gst.totalAmount, Decimal.parse('1180'));

      final gstIncl = DecimalMath.calculateGst(
        amount: Decimal.parse('1180'),
        gstPercent: Decimal.parse('18'),
        inclusive: true,
      );
      expect(gstIncl.baseAmount, Decimal.parse('1000'));
      expect(gstIncl.gstAmount, Decimal.parse('180'));
    });

    test('computes EMI, SI, CI, SIP, Margin and Indian grouping', () {
      final emi = DecimalMath.calculateEmi(
        principal: Decimal.parse('100000'),
        annualRatePercent: Decimal.parse('12'),
        tenureMonths: 12,
      );
      expect(emi.monthlyEmi, Decimal.parse('8884.88'));

      final si = DecimalMath.calculateSimpleInterest(
        principal: Decimal.parse('10000'),
        annualRatePercent: Decimal.parse('10'),
        years: Decimal.parse('2'),
      );
      expect(si.interest, Decimal.parse('2000'));
      expect(si.total, Decimal.parse('12000'));

      final ci = DecimalMath.calculateCompoundInterest(
        principal: Decimal.parse('10000'),
        annualRatePercent: Decimal.parse('10'),
        years: 2,
      );
      expect(ci.total, Decimal.parse('12100'));

      final sip = DecimalMath.calculateSip(
        monthlyInvestment: Decimal.parse('1000'),
        annualReturnPercent: Decimal.parse('12'),
        months: 12,
      );
      expect(sip.principal, Decimal.parse('12000'));
      expect(sip.total > Decimal.parse('12000'), isTrue);

      final m = DecimalMath.calculateMargin(
        costPrice: Decimal.parse('750'),
        sellingPrice: Decimal.parse('1000'),
      );
      expect(m.profit, Decimal.parse('250'));
      expect(m.marginPercent, Decimal.parse('25'));

      expect(
        DecimalMath.formatIndian(Decimal.parse('12345678.5')),
        '1,23,45,678.50',
      );
    });
  });

  group('NumberToWords', () {
    test('formats English, Hindi and Marathi correctly', () {
      expect(
        NumberToWords.toEnglishIndian(125430),
        'One Lakh Twenty Five Thousand Four Hundred and Thirty',
      );
      expect(
        NumberToWords.toEnglishInternational(125430),
        'One Hundred Twenty Five Thousand Four Hundred Thirty',
      );
      expect(NumberToWords.toHindi(105), 'एक सौ पाँच');
      expect(NumberToWords.toMarathi(125), 'एक शे पंचवीस');
    });
  });

  group('CalculatorEngines', () {
    test('simplifies fractions and solves quadratics', () {
      final f = CalculatorEngines.fractionOp(1, 2, 1, 3, '+');
      expect(f.num, 5);
      expect(f.den, 6);

      final q = CalculatorEngines.solveQuadratic(1, -5, 6);
      expect(q.realRoots, [3.0, 2.0]);
    });

    test('matrix, statistics, health, date diff and LED resistor', () {
      expect(CalculatorEngines.det2x2([4, 7, 2, 6]), 10);
      final inv = CalculatorEngines.inv2x2([4, 7, 2, 6]);
      expect(inv, isNotNull);
      expect(inv![0], closeTo(0.6, 1e-9));

      final stats = CalculatorEngines.computeStats([10, 20, 20, 30, 40]);
      expect(stats.mean, 24);
      expect(stats.median, 20);
      expect(stats.modes, [20]);

      final bmi = CalculatorEngines.calculateBmi(weightKg: 70, heightCm: 175);
      expect(bmi.bmi, closeTo(22.86, 0.05));
      expect(bmi.category, 'Normal range');

      final diff = CalculatorEngines.dateDiff(
        DateTime(2025, 1, 1),
        DateTime(2026, 1, 1),
      );
      expect(diff.years, 1);
      expect(diff.totalDays, 365);

      final led = CalculatorEngines.ledResistor(
        supplyVoltage: 9,
        forwardVoltage: 2,
        currentMa: 20,
      );
      expect(led.resistanceOhm, closeTo(350, 0.01));
      expect(led.nearestE12, 390);
    });
  });

  group('UnitCatalog', () {
    test('converts physical, temperature and regional land units', () {
      final km = UnitCatalog.length.units.firstWhere((u) => u.id == 'km');
      final m = UnitCatalog.length.units.firstWhere((u) => u.id == 'm');
      expect(UnitCatalog.length.convert(2.5, km, m), closeTo(2500, 1e-6));

      final c = UnitCatalog.temperature.units.firstWhere((u) => u.id == 'c');
      final f = UnitCatalog.temperature.units.firstWhere((u) => u.id == 'f');
      expect(UnitCatalog.temperature.convert(100, c, f), closeTo(212, 1e-6));
      expect(UnitCatalog.temperature.convert(32, f, c), closeTo(0, 1e-6));

      final mh = UnitCatalog.indianLandByStateSqFt['Maharashtra']!;
      expect(mh['Guntha'], 1089.0);
      expect(mh['Acre']! / mh['Guntha']!, closeTo(40.0, 1e-6));
    });
  });

  group('CSV & PDF Exports', () {
    test('exports RFC 4180 CSV rows', () {
      final csv = CsvExporter.fromSamples(
        sensorTitle: 'Spirit Level',
        unit: '°',
        samples: [
          SensorSample(
            timestamp: DateTime(2026, 12, 31, 12, 0),
            primary: 1.5,
            x: 0.1,
            y: 0.2,
            z: 9.8,
          ),
        ],
      );
      expect(csv, contains('timestamp,primary,x,y,z'));
      expect(csv, contains('1.500000'));
    });

    test('generates valid PDF report bytes', () async {
      final report = DeviceTestReport(
        id: 'rep_test',
        createdAt: DateTime(2026, 12, 31, 12, 0),
        deviceModel: 'Pixel Test',
        osVersion: 'Android 16',
        testerNotes: 'Screen clean, battery healthy.',
        results: [
          DeviceTestResult(
            testId: 'test_display',
            testTitle: 'Display Test',
            status: DeviceTestStatus.pass,
            timestamp: DateTime(2026, 12, 31, 12, 0),
          ),
        ],
      );
      final bytes = await PdfReportGenerator.generate(report);
      expect(bytes.length, greaterThan(500));
      // PDF magic header %PDF
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });

  group('ToolCatalog', () {
    test('exposes 60+ unique tools and supports search + capability checks',
        () async {
      final catalog = ToolCatalog.instance;
      expect(catalog.all.length, greaterThanOrEqualTo(60));
      final uniqueIds = catalog.all.map((t) => t.id).toSet();
      expect(uniqueIds.length, catalog.all.length);

      expect(catalog.search('gst').any((t) => t.id == 'calc_gst'), isTrue);
      expect(catalog.search('bigha').any((t) => t.id == 'conv_indian_land'), isTrue);

      final support = await catalog.checkAllSupport(MockHardwareService());
      expect(support.length, catalog.all.length);
      expect(support.values.every((s) => s.isAvailable), isTrue);
    });
  });
}
