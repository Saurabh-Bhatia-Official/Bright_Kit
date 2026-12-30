import 'package:decimal/decimal.dart';
import 'package:rational/rational.dart';

/// Exact decimal arithmetic helpers for all monetary / finance calculators.
///
/// Per PRD requirement: money values use decimal arithmetic, not floating point.
class DecimalMath {
  DecimalMath._();

  static final Decimal zero = Decimal.zero;
  static final Decimal one = Decimal.one;
  static final Decimal hundred = Decimal.fromInt(100);
  static final Decimal twelve = Decimal.fromInt(12);

  static Decimal? tryParse(String input) {
    final cleaned = input.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;
    return Decimal.tryParse(cleaned);
  }

  static Decimal parseOrZero(String input) => tryParse(input) ?? Decimal.zero;

  static Decimal div(Decimal a, Decimal b, {int scale = 10}) {
    if (b == Decimal.zero) return Decimal.zero;
    final Rational r = a / b;
    return r.toDecimal(scaleOnInfinitePrecision: scale);
  }

  static Decimal round2(Decimal v) => v.round(scale: 2);

  /// Integer exponentiation using exact [Decimal] multiplication.
  static Decimal powInt(Decimal base, int exp) {
    if (exp <= 0) return Decimal.one;
    var result = Decimal.one;
    var b = base;
    var e = exp;
    while (e > 0) {
      if (e.isOdd) result *= b;
      b *= b;
      e >>= 1;
    }
    return result;
  }

  /// EMI calculation using exact [Decimal] math.
  /// `EMI = P * r * (1+r)^n / ((1+r)^n - 1)` where `r = annualRate / 1200`.
  static EmiResult calculateEmi({
    required Decimal principal,
    required Decimal annualRatePercent,
    required int tenureMonths,
  }) {
    if (principal <= zero || tenureMonths <= 0) {
      return EmiResult(
        monthlyEmi: zero,
        totalInterest: zero,
        totalPayment: zero,
      );
    }
    if (annualRatePercent <= zero) {
      final emi = round2(div(principal, Decimal.fromInt(tenureMonths)));
      return EmiResult(
        monthlyEmi: emi,
        totalInterest: zero,
        totalPayment: round2(principal),
      );
    }
    final r = div(annualRatePercent, Decimal.fromInt(1200), scale: 16);
    final onePlusR = one + r;
    final factor = powInt(onePlusR, tenureMonths);
    final numerator = principal * r * factor;
    final denominator = factor - one;
    final emi = round2(div(numerator, denominator, scale: 6));
    final totalPayment = round2(emi * Decimal.fromInt(tenureMonths));
    final totalInterest = round2(totalPayment - principal);
    return EmiResult(
      monthlyEmi: emi,
      totalInterest: totalInterest < zero ? zero : totalInterest,
      totalPayment: totalPayment,
    );
  }

  /// Simple Interest: `SI = P * R * T / 100`.
  static InterestResult calculateSimpleInterest({
    required Decimal principal,
    required Decimal annualRatePercent,
    required Decimal years,
  }) {
    final interest =
        round2(div(principal * annualRatePercent * years, hundred));
    final total = round2(principal + interest);
    return InterestResult(
      principal: round2(principal),
      interest: interest,
      total: total,
    );
  }

  /// Compound Interest: `A = P * (1 + R/(100*n))^(n*t)`.
  static InterestResult calculateCompoundInterest({
    required Decimal principal,
    required Decimal annualRatePercent,
    required int years,
    int compoundingPerYear = 1,
  }) {
    if (principal <= zero || years <= 0 || compoundingPerYear <= 0) {
      return InterestResult(
        principal: round2(principal),
        interest: zero,
        total: round2(principal),
      );
    }
    final denom = hundred * Decimal.fromInt(compoundingPerYear);
    final ratePerPeriod = div(annualRatePercent, denom, scale: 14);
    final factor = powInt(one + ratePerPeriod, years * compoundingPerYear);
    final total = round2(principal * factor);
    final interest = round2(total - principal);
    return InterestResult(
      principal: round2(principal),
      interest: interest,
      total: total,
    );
  }

  /// SIP future value: `FV = P * [((1+i)^n - 1)/i] * (1+i)`.
  static InterestResult calculateSip({
    required Decimal monthlyInvestment,
    required Decimal annualReturnPercent,
    required int months,
  }) {
    if (monthlyInvestment <= zero || months <= 0) {
      return InterestResult(principal: zero, interest: zero, total: zero);
    }
    final invested = round2(monthlyInvestment * Decimal.fromInt(months));
    if (annualReturnPercent <= zero) {
      return InterestResult(principal: invested, interest: zero, total: invested);
    }
    final i = div(annualReturnPercent, Decimal.fromInt(1200), scale: 14);
    final onePlusI = one + i;
    final factor = powInt(onePlusI, months);
    final series = div(factor - one, i, scale: 14);
    final total = round2(monthlyInvestment * series * onePlusI);
    return InterestResult(
      principal: invested,
      interest: round2(total - invested),
      total: total,
    );
  }

  /// GST calculation (exclusive or inclusive).
  static GstResult calculateGst({
    required Decimal amount,
    required Decimal gstPercent,
    required bool inclusive,
  }) {
    if (inclusive) {
      final divisor = one + div(gstPercent, hundred, scale: 10);
      final base = round2(div(amount, divisor, scale: 6));
      final gst = round2(amount - base);
      return GstResult(
        baseAmount: base,
        gstAmount: gst,
        cgst: round2(div(gst, Decimal.fromInt(2))),
        sgst: round2(div(gst, Decimal.fromInt(2))),
        totalAmount: round2(amount),
      );
    } else {
      final gst = round2(div(amount * gstPercent, hundred));
      final total = round2(amount + gst);
      return GstResult(
        baseAmount: round2(amount),
        gstAmount: gst,
        cgst: round2(div(gst, Decimal.fromInt(2))),
        sgst: round2(div(gst, Decimal.fromInt(2))),
        totalAmount: total,
      );
    }
  }

  /// Discount calculation.
  static ({Decimal saved, Decimal finalPrice}) calculateDiscount({
    required Decimal originalPrice,
    required Decimal discountPercent,
    Decimal? extraDiscountPercent,
  }) {
    final firstSaved = div(originalPrice * discountPercent, hundred);
    var current = originalPrice - firstSaved;
    if (extraDiscountPercent != null && extraDiscountPercent > zero) {
      current = current - div(current * extraDiscountPercent, hundred);
    }
    final finalPrice = round2(current);
    return (saved: round2(originalPrice - finalPrice), finalPrice: finalPrice);
  }

  /// Profit margin & markup calculation.
  static ({Decimal profit, Decimal marginPercent, Decimal markupPercent})
      calculateMargin({
    required Decimal costPrice,
    required Decimal sellingPrice,
  }) {
    final profit = round2(sellingPrice - costPrice);
    final margin = sellingPrice == zero
        ? zero
        : round2(div(profit * hundred, sellingPrice));
    final markup =
        costPrice == zero ? zero : round2(div(profit * hundred, costPrice));
    return (profit: profit, marginPercent: margin, markupPercent: markup);
  }

  /// Formats a [Decimal] with Indian numbering system (lakh / crore grouping):
  /// e.g. `12345678.5` -> `1,23,45,678.50`.
  static String formatIndian(Decimal value, {int decimals = 2}) {
    final isNeg = value < zero;
    final absStr = value.abs().toStringAsFixed(decimals);
    final parts = absStr.split('.');
    final intPart = parts[0];
    final fracPart = parts.length > 1 ? '.${parts[1]}' : '';
    final formattedInt = _groupIndian(intPart);
    return '${isNeg ? '-' : ''}$formattedInt$fracPart';
  }

  /// Formats a [Decimal] with standard international grouping (`12,345,678.50`).
  static String formatStandard(Decimal value, {int decimals = 2}) {
    final isNeg = value < zero;
    final absStr = value.abs().toStringAsFixed(decimals);
    final parts = absStr.split('.');
    final intPart = parts[0];
    final fracPart = parts.length > 1 ? '.${parts[1]}' : '';
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
      buf.write(intPart[i]);
    }
    return '${isNeg ? '-' : ''}$buf$fracPart';
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buf = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) buf.write(',');
      buf.write(rest[i]);
    }
    return '$buf,$lastThree';
  }
}

class EmiResult {
  const EmiResult({
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayment,
  });

  final Decimal monthlyEmi;
  final Decimal totalInterest;
  final Decimal totalPayment;
}

class InterestResult {
  const InterestResult({
    required this.principal,
    required this.interest,
    required this.total,
  });

  final Decimal principal;
  final Decimal interest;
  final Decimal total;
}

class GstResult {
  const GstResult({
    required this.baseAmount,
    required this.gstAmount,
    required this.cgst,
    required this.sgst,
    required this.totalAmount,
  });

  final Decimal baseAmount;
  final Decimal gstAmount;
  final Decimal cgst;
  final Decimal sgst;
  final Decimal totalAmount;
}
