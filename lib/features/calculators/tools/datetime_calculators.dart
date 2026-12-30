import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/models/tool_module.dart';
import '../calculator_engines.dart';
import '../widgets/calculator_scaffold.dart';

List<ToolModule> buildDateTimeCalculators() => [
      SimpleToolModule(
        id: 'calc_age',
        title: 'Age Calculator',
        subtitle: 'Exact age in years, months, days & next birthday',
        group: 'Date & Time',
        category: ToolCategory.calculators,
        icon: Icons.cake_outlined,
        keywords: ['age', 'birthday', 'dob', 'date'],
        builder: (_) => const _AgeView(),
      ),
      SimpleToolModule(
        id: 'calc_date_diff',
        title: 'Date Difference',
        subtitle: 'Duration between any two calendar dates',
        group: 'Date & Time',
        category: ToolCategory.calculators,
        icon: Icons.date_range_rounded,
        keywords: ['days between', 'duration', 'calendar', 'difference'],
        builder: (_) => const _DateDiffView(),
      ),
      SimpleToolModule(
        id: 'calc_add_days',
        title: 'Add or Subtract Days',
        subtitle: 'Compute past or future target dates',
        group: 'Date & Time',
        category: ToolCategory.calculators,
        icon: Icons.event_repeat_rounded,
        keywords: ['add days', 'subtract days', 'deadline', 'date'],
        builder: (_) => const _AddDaysView(),
      ),
      SimpleToolModule(
        id: 'calc_work_hours',
        title: 'Work Hours Calculator',
        subtitle: 'Shift duration minus break time',
        group: 'Date & Time',
        category: ToolCategory.calculators,
        icon: Icons.schedule_rounded,
        keywords: ['hours', 'shift', 'timesheet', 'work', 'break'],
        builder: (_) => const _WorkHoursView(),
      ),
    ];

class _AgeView extends StatefulWidget {
  const _AgeView();

  @override
  State<_AgeView> createState() => _AgeViewState();
}

class _AgeViewState extends State<_AgeView> {
  DateTime _dob = DateTime(1998, 6, 15);
  final _fmt = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = CalculatorEngines.dateDiff(_dob, now);
    var nextBday = DateTime(now.year, _dob.month, _dob.day);
    if (nextBday.isBefore(DateTime(now.year, now.month, now.day))) {
      nextBday = DateTime(now.year + 1, _dob.month, _dob.day);
    }
    final daysToBday = nextBday.difference(DateTime(now.year, now.month, now.day)).inDays;

    return CalculatorScaffold(
      toolId: 'calc_age',
      toolTitle: 'Age Calculator',
      latestExpression: 'DOB ${_fmt.format(_dob)}',
      latestResult: '${diff.years}y ${diff.months}m ${diff.days}d',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
            leading: const Icon(Icons.cake_outlined),
            title: const Text('Date of Birth'),
            subtitle: Text(_fmt.format(_dob)),
            trailing: const Icon(Icons.edit_calendar_rounded),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _dob,
                firstDate: DateTime(1900),
                lastDate: now,
              );
              if (picked != null) setState(() => _dob = picked);
            },
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Exact Age',
            value: '${diff.years} yrs, ${diff.months} mo, ${diff.days} days',
            rows: [
              ('Total Days Lived', NumberFormat.decimalPattern().format(diff.totalDays)),
              ('Total Weeks', NumberFormat.decimalPattern().format(diff.totalDays ~/ 7)),
              ('Next Birthday In', '$daysToBday days'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateDiffView extends StatefulWidget {
  const _DateDiffView();

  @override
  State<_DateDiffView> createState() => _DateDiffViewState();
}

class _DateDiffViewState extends State<_DateDiffView> {
  DateTime _from = DateTime.now();
  DateTime _to = DateTime.now().add(const Duration(days: 90));
  final _fmt = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final diff = CalculatorEngines.dateDiff(_from, _to);
    return CalculatorScaffold(
      toolId: 'calc_date_diff',
      toolTitle: 'Date Difference',
      latestExpression: '${_fmt.format(_from)} → ${_fmt.format(_to)}',
      latestResult: '${diff.totalDays} days',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _dateTile('Start Date', _from, (d) => setState(() => _from = d)),
          const SizedBox(height: 10),
          _dateTile('End Date', _to, (d) => setState(() => _to = d)),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Difference',
            value: '${diff.totalDays} days',
            rows: [
              ('Calendar Breakdown', '${diff.years}y ${diff.months}m ${diff.days}d'),
              ('Weeks', '${(diff.totalDays / 7).toStringAsFixed(1)} wks'),
              ('Hours', NumberFormat.decimalPattern().format(diff.totalDays * 24)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateTile(String label, DateTime date, ValueChanged<DateTime> onPick) =>
      ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
        leading: const Icon(Icons.calendar_today_rounded),
        title: Text(label),
        subtitle: Text(_fmt.format(date)),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date,
            firstDate: DateTime(1900),
            lastDate: DateTime(2150),
          );
          if (picked != null) onPick(picked);
        },
      );
}

class _AddDaysView extends StatefulWidget {
  const _AddDaysView();

  @override
  State<_AddDaysView> createState() => _AddDaysViewState();
}

class _AddDaysViewState extends State<_AddDaysView> {
  DateTime _start = DateTime.now();
  final _days = TextEditingController(text: '45');
  bool _add = true;
  final _fmt = DateFormat('EEE, dd MMM yyyy');

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = int.tryParse(_days.text.trim()) ?? 0;
    final target = _add
        ? _start.add(Duration(days: n))
        : _start.subtract(Duration(days: n));
    return CalculatorScaffold(
      toolId: 'calc_add_days',
      toolTitle: 'Add or Subtract Days',
      latestExpression: '${_fmt.format(_start)} ${_add ? '+' : '-'} $n d',
      latestResult: _fmt.format(target),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: Theme.of(context).colorScheme.surfaceContainerLow,
            leading: const Icon(Icons.event_rounded),
            title: const Text('Base Date'),
            subtitle: Text(_fmt.format(_start)),
            onTap: () async {
              final p = await showDatePicker(
                context: context,
                initialDate: _start,
                firstDate: DateTime(1900),
                lastDate: DateTime(2150),
              );
              if (p != null) setState(() => _start = p);
            },
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Add')),
              ButtonSegment(value: false, label: Text('Subtract')),
            ],
            selected: {_add},
            onSelectionChanged: (s) => setState(() => _add = s.first),
          ),
          const SizedBox(height: 12),
          CalcNumberField(
            controller: _days,
            label: 'Number of Days',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Target Date',
            value: _fmt.format(target),
          ),
        ],
      ),
    );
  }
}

class _WorkHoursView extends StatefulWidget {
  const _WorkHoursView();

  @override
  State<_WorkHoursView> createState() => _WorkHoursViewState();
}

class _WorkHoursViewState extends State<_WorkHoursView> {
  TimeOfDay _in = const TimeOfDay(hour: 9, minute: 30);
  TimeOfDay _out = const TimeOfDay(hour: 18, minute: 15);
  final _breakMin = TextEditingController(text: '45');

  @override
  void dispose() {
    _breakMin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startM = _in.hour * 60 + _in.minute;
    var endM = _out.hour * 60 + _out.minute;
    if (endM < startM) endM += 24 * 60;
    final brk = int.tryParse(_breakMin.text.trim()) ?? 0;
    final netM = (endM - startM - brk).clamp(0, 24 * 60);
    final hrs = netM ~/ 60;
    final mins = netM % 60;
    final decHrs = netM / 60.0;

    return CalculatorScaffold(
      toolId: 'calc_work_hours',
      toolTitle: 'Work Hours Calculator',
      latestExpression: '${_in.format(context)} – ${_out.format(context)}',
      latestResult: '${hrs}h ${mins}m',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _in);
                    if (t != null) setState(() => _in = t);
                  },
                  icon: const Icon(Icons.login_rounded),
                  label: Text('In: ${_in.format(context)}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context, initialTime: _out);
                    if (t != null) setState(() => _out = t);
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text('Out: ${_out.format(context)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CalcNumberField(
            controller: _breakMin,
            label: 'Unpaid Break',
            suffix: 'min',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Net Working Time',
            value: '${hrs}h ${mins}m',
            subtitle: '${decHrs.toStringAsFixed(2)} decimal hours',
          ),
        ],
      ),
    );
  }
}
