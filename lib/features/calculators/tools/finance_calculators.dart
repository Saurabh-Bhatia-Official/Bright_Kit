import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/decimal_math.dart';
import '../widgets/calculator_scaffold.dart';

List<ToolModule> buildFinanceCalculators() => [
      SimpleToolModule(
        id: 'calc_emi',
        title: 'EMI Calculator',
        subtitle: 'Loan EMI, total interest & payable (exact decimal)',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.account_balance_rounded,
        keywords: ['loan', 'emi', 'mortgage', 'installment', 'bank'],
        builder: (_) => const _EmiView(),
      ),
      SimpleToolModule(
        id: 'calc_simple_interest',
        title: 'Simple Interest',
        subtitle: 'SI = P × R × T / 100 (exact decimal)',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.trending_flat_rounded,
        keywords: ['si', 'interest', 'principal', 'rate'],
        builder: (_) => const _SimpleInterestView(),
      ),
      SimpleToolModule(
        id: 'calc_compound_interest',
        title: 'Compound Interest',
        subtitle: 'Annual, half-yearly, quarterly or monthly compounding',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.trending_up_rounded,
        keywords: ['ci', 'compound', 'fd', 'interest'],
        builder: (_) => const _CompoundInterestView(),
      ),
      SimpleToolModule(
        id: 'calc_sip',
        title: 'SIP Calculator',
        subtitle: 'Systematic Investment Plan future value',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.savings_rounded,
        keywords: ['sip', 'mutual fund', 'investment', 'wealth'],
        builder: (_) => const _SipView(),
      ),
      SimpleToolModule(
        id: 'calc_gst',
        title: 'GST Calculator',
        subtitle: 'Inclusive & exclusive GST with CGST/SGST split',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.receipt_long_rounded,
        keywords: ['gst', 'tax', 'cgst', 'sgst', 'invoice', 'shop'],
        builder: (_) => const _GstView(),
      ),
      SimpleToolModule(
        id: 'calc_discount',
        title: 'Discount Calculator',
        subtitle: 'Single & double stacked discounts',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.local_offer_rounded,
        keywords: ['discount', 'sale', 'offer', 'price', 'shop'],
        builder: (_) => const _DiscountView(),
      ),
      SimpleToolModule(
        id: 'calc_margin',
        title: 'Profit Margin',
        subtitle: 'Profit, margin % and markup % from cost & selling price',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.analytics_outlined,
        keywords: ['profit', 'margin', 'markup', 'business', 'shop'],
        builder: (_) => const _MarginView(),
      ),
      SimpleToolModule(
        id: 'calc_tip',
        title: 'Tip & Bill Split',
        subtitle: 'Split bill evenly with tip % (exact decimal)',
        group: 'Finance',
        category: ToolCategory.calculators,
        icon: Icons.restaurant_rounded,
        keywords: ['tip', 'bill', 'split', 'restaurant'],
        builder: (_) => const _TipSplitView(),
      ),
    ];

class _EmiView extends ConsumerStatefulWidget {
  const _EmiView();

  @override
  ConsumerState<_EmiView> createState() => _EmiViewState();
}

class _EmiViewState extends ConsumerState<_EmiView> {
  final _principal = TextEditingController(text: '500000');
  final _rate = TextEditingController(text: '9.5');
  final _months = TextEditingController(text: '60');

  @override
  void dispose() {
    _principal.dispose();
    _rate.dispose();
    _months.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = DecimalMath.parseOrZero(_principal.text);
    final r = DecimalMath.parseOrZero(_rate.text);
    final n = int.tryParse(_months.text.trim()) ?? 0;
    final res = DecimalMath.calculateEmi(
      principal: p,
      annualRatePercent: r,
      tenureMonths: n,
    );
    final emiStr = DecimalMath.formatIndian(res.monthlyEmi);

    return CalculatorScaffold(
      toolId: 'calc_emi',
      toolTitle: 'EMI Calculator',
      latestExpression: '₹$p @ $r% for $n mo',
      latestResult: '₹$emiStr / mo',
      onSaveHistory: () => ref.read(calculationHistoryProvider.notifier).add(
            toolId: 'calc_emi',
            toolTitle: 'EMI Calculator',
            expression: '₹$p @ $r% · $n mo',
            result: '₹$emiStr / mo',
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
            controller: _principal,
            label: 'Loan Amount (Principal)',
            prefix: '₹ ',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                  controller: _rate,
                  label: 'Annual Rate',
                  suffix: '%',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                  controller: _months,
                  label: 'Tenure (Months)',
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Monthly EMI (exact decimal)',
            value: '₹$emiStr',
            rows: [
              ('Principal', '₹${DecimalMath.formatIndian(p)}'),
              ('Total Interest', '₹${DecimalMath.formatIndian(res.totalInterest)}'),
              ('Total Payable', '₹${DecimalMath.formatIndian(res.totalPayment)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SimpleInterestView extends ConsumerStatefulWidget {
  const _SimpleInterestView();

  @override
  ConsumerState<_SimpleInterestView> createState() =>
      _SimpleInterestViewState();
}

class _SimpleInterestViewState extends ConsumerState<_SimpleInterestView> {
  final _p = TextEditingController(text: '100000');
  final _r = TextEditingController(text: '8');
  final _t = TextEditingController(text: '3');

  @override
  void dispose() {
    _p.dispose();
    _r.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = DecimalMath.calculateSimpleInterest(
      principal: DecimalMath.parseOrZero(_p.text),
      annualRatePercent: DecimalMath.parseOrZero(_r.text),
      years: DecimalMath.parseOrZero(_t.text),
    );
    return CalculatorScaffold(
      toolId: 'calc_simple_interest',
      toolTitle: 'Simple Interest',
      latestExpression: 'P=${_p.text}, R=${_r.text}%, T=${_t.text}y',
      latestResult: '₹${DecimalMath.formatIndian(res.total)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _p,
              label: 'Principal',
              prefix: '₹ ',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _r,
                    label: 'Annual Rate',
                    suffix: '%',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                    controller: _t,
                    label: 'Time (Years)',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Total Amount',
            value: '₹${DecimalMath.formatIndian(res.total)}',
            rows: [
              ('Principal', '₹${DecimalMath.formatIndian(res.principal)}'),
              ('Interest Earned', '₹${DecimalMath.formatIndian(res.interest)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompoundInterestView extends StatefulWidget {
  const _CompoundInterestView();

  @override
  State<_CompoundInterestView> createState() => _CompoundInterestViewState();
}

class _CompoundInterestViewState extends State<_CompoundInterestView> {
  final _p = TextEditingController(text: '100000');
  final _r = TextEditingController(text: '8');
  final _t = TextEditingController(text: '5');
  int _n = 4;

  @override
  void dispose() {
    _p.dispose();
    _r.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = DecimalMath.calculateCompoundInterest(
      principal: DecimalMath.parseOrZero(_p.text),
      annualRatePercent: DecimalMath.parseOrZero(_r.text),
      years: int.tryParse(_t.text.trim()) ?? 0,
      compoundingPerYear: _n,
    );
    return CalculatorScaffold(
      toolId: 'calc_compound_interest',
      toolTitle: 'Compound Interest',
      latestExpression: 'P=${_p.text}, R=${_r.text}%, T=${_t.text}y, n=$_n',
      latestResult: '₹${DecimalMath.formatIndian(res.total)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _p,
              label: 'Principal',
              prefix: '₹ ',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _r,
                    label: 'Annual Rate',
                    suffix: '%',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                    controller: _t,
                    label: 'Years',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _n,
            decoration: const InputDecoration(labelText: 'Compounding'),
            items: const [
              DropdownMenuItem(value: 1, child: Text('Yearly (1×)')),
              DropdownMenuItem(value: 2, child: Text('Half-yearly (2×)')),
              DropdownMenuItem(value: 4, child: Text('Quarterly (4×)')),
              DropdownMenuItem(value: 12, child: Text('Monthly (12×)')),
            ],
            onChanged: (v) => setState(() => _n = v ?? 1),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Maturity Amount',
            value: '₹${DecimalMath.formatIndian(res.total)}',
            rows: [
              ('Principal', '₹${DecimalMath.formatIndian(res.principal)}'),
              ('Compound Interest', '₹${DecimalMath.formatIndian(res.interest)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SipView extends StatefulWidget {
  const _SipView();

  @override
  State<_SipView> createState() => _SipViewState();
}

class _SipViewState extends State<_SipView> {
  final _m = TextEditingController(text: '10000');
  final _r = TextEditingController(text: '12');
  final _y = TextEditingController(text: '10');

  @override
  void dispose() {
    _m.dispose();
    _r.dispose();
    _y.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final years = int.tryParse(_y.text.trim()) ?? 0;
    final res = DecimalMath.calculateSip(
      monthlyInvestment: DecimalMath.parseOrZero(_m.text),
      annualReturnPercent: DecimalMath.parseOrZero(_r.text),
      months: years * 12,
    );
    return CalculatorScaffold(
      toolId: 'calc_sip',
      toolTitle: 'SIP Calculator',
      latestExpression: '₹${_m.text}/mo @ ${_r.text}% × ${years}y',
      latestResult: '₹${DecimalMath.formatIndian(res.total)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _m,
              label: 'Monthly Investment',
              prefix: '₹ ',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _r,
                    label: 'Expected Return p.a.',
                    suffix: '%',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                    controller: _y,
                    label: 'Duration (Years)',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Estimated Future Value',
            value: '₹${DecimalMath.formatIndian(res.total)}',
            rows: [
              ('Total Invested', '₹${DecimalMath.formatIndian(res.principal)}'),
              ('Estimated Returns', '₹${DecimalMath.formatIndian(res.interest)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _GstView extends ConsumerStatefulWidget {
  const _GstView();

  @override
  ConsumerState<_GstView> createState() => _GstViewState();
}

class _GstViewState extends ConsumerState<_GstView> {
  final _amount = TextEditingController(text: '1000');
  Decimal _rate = Decimal.fromInt(18);
  bool _inclusive = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = DecimalMath.calculateGst(
      amount: DecimalMath.parseOrZero(_amount.text),
      gstPercent: _rate,
      inclusive: _inclusive,
    );
    return CalculatorScaffold(
      toolId: 'calc_gst',
      toolTitle: 'GST Calculator',
      latestExpression:
          '₹${_amount.text} · $_rate% ${_inclusive ? 'Inclusive' : 'Exclusive'}',
      latestResult: '₹${DecimalMath.formatIndian(res.totalAmount)}',
      onSaveHistory: () => ref.read(calculationHistoryProvider.notifier).add(
            toolId: 'calc_gst',
            toolTitle: 'GST Calculator',
            expression:
                '₹${_amount.text} @ $_rate% (${_inclusive ? 'incl' : 'excl'})',
            result: 'Total ₹${DecimalMath.formatIndian(res.totalAmount)}',
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
            controller: _amount,
            label: _inclusive ? 'Gross Amount (Incl. GST)' : 'Net Amount (Excl. GST)',
            prefix: '₹ ',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Add GST (Exclusive)')),
              ButtonSegment(value: true, label: Text('Remove GST (Inclusive)')),
            ],
            selected: {_inclusive},
            onSelectionChanged: (s) => setState(() => _inclusive = s.first),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in [0, 3, 5, 12, 18, 28])
                ChoiceChip(
                  label: Text('$r%'),
                  selected: _rate == Decimal.fromInt(r),
                  onSelected: (_) => setState(() => _rate = Decimal.fromInt(r)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Total Amount',
            value: '₹${DecimalMath.formatIndian(res.totalAmount)}',
            rows: [
              ('Base Amount', '₹${DecimalMath.formatIndian(res.baseAmount)}'),
              ('GST ($_rate%)', '₹${DecimalMath.formatIndian(res.gstAmount)}'),
              ('CGST', '₹${DecimalMath.formatIndian(res.cgst)}'),
              ('SGST', '₹${DecimalMath.formatIndian(res.sgst)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiscountView extends StatefulWidget {
  const _DiscountView();

  @override
  State<_DiscountView> createState() => _DiscountViewState();
}

class _DiscountViewState extends State<_DiscountView> {
  final _price = TextEditingController(text: '2499');
  final _d1 = TextEditingController(text: '20');
  final _d2 = TextEditingController(text: '0');

  @override
  void dispose() {
    _price.dispose();
    _d1.dispose();
    _d2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = DecimalMath.calculateDiscount(
      originalPrice: DecimalMath.parseOrZero(_price.text),
      discountPercent: DecimalMath.parseOrZero(_d1.text),
      extraDiscountPercent: DecimalMath.parseOrZero(_d2.text),
    );
    return CalculatorScaffold(
      toolId: 'calc_discount',
      toolTitle: 'Discount Calculator',
      latestExpression: '₹${_price.text} − ${_d1.text}% − ${_d2.text}%',
      latestResult: '₹${DecimalMath.formatIndian(res.finalPrice)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _price,
              label: 'Original Price',
              prefix: '₹ ',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _d1,
                    label: 'Discount',
                    suffix: '%',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                    controller: _d2,
                    label: 'Extra Discount',
                    suffix: '%',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Final Price',
            value: '₹${DecimalMath.formatIndian(res.finalPrice)}',
            rows: [('You Save', '₹${DecimalMath.formatIndian(res.saved)}')],
          ),
        ],
      ),
    );
  }
}

class _MarginView extends StatefulWidget {
  const _MarginView();

  @override
  State<_MarginView> createState() => _MarginViewState();
}

class _MarginViewState extends State<_MarginView> {
  final _cost = TextEditingController(text: '750');
  final _sell = TextEditingController(text: '1000');

  @override
  void dispose() {
    _cost.dispose();
    _sell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = DecimalMath.calculateMargin(
      costPrice: DecimalMath.parseOrZero(_cost.text),
      sellingPrice: DecimalMath.parseOrZero(_sell.text),
    );
    return CalculatorScaffold(
      toolId: 'calc_margin',
      toolTitle: 'Profit Margin',
      latestExpression: 'CP ₹${_cost.text} → SP ₹${_sell.text}',
      latestResult: '${res.marginPercent}% margin',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _cost,
              label: 'Cost Price (CP)',
              prefix: '₹ ',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          CalcNumberField(
              controller: _sell,
              label: 'Selling Price (SP)',
              prefix: '₹ ',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Profit',
            value: '₹${DecimalMath.formatIndian(res.profit)}',
            rows: [
              ('Gross Margin', '${res.marginPercent}%'),
              ('Markup', '${res.markupPercent}%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TipSplitView extends StatefulWidget {
  const _TipSplitView();

  @override
  State<_TipSplitView> createState() => _TipSplitViewState();
}

class _TipSplitViewState extends State<_TipSplitView> {
  final _bill = TextEditingController(text: '1850');
  final _tip = TextEditingController(text: '10');
  int _people = 4;

  @override
  void dispose() {
    _bill.dispose();
    _tip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bill = DecimalMath.parseOrZero(_bill.text);
    final tipPct = DecimalMath.parseOrZero(_tip.text);
    final tipAmt =
        DecimalMath.round2(DecimalMath.div(bill * tipPct, DecimalMath.hundred));
    final total = DecimalMath.round2(bill + tipAmt);
    final perPerson =
        DecimalMath.round2(DecimalMath.div(total, Decimal.fromInt(_people)));

    return CalculatorScaffold(
      toolId: 'calc_tip',
      toolTitle: 'Tip & Bill Split',
      latestExpression: '₹$bill + $tipPct% ÷ $_people',
      latestResult: '₹${DecimalMath.formatIndian(perPerson)} each',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _bill,
              label: 'Bill Amount',
              prefix: '₹ ',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          CalcNumberField(
              controller: _tip,
              label: 'Tip Percentage',
              suffix: '%',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Split between:'),
              const Spacer(),
              IconButton(
                onPressed: _people > 1 ? () => setState(() => _people--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$_people', style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                onPressed: () => setState(() => _people++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Per Person',
            value: '₹${DecimalMath.formatIndian(perPerson)}',
            rows: [
              ('Tip Amount', '₹${DecimalMath.formatIndian(tipAmt)}'),
              ('Grand Total', '₹${DecimalMath.formatIndian(total)}'),
            ],
          ),
        ],
      ),
    );
  }
}
