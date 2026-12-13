import 'package:flutter/material.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/constants/app_constants.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';

/// smart recommend sheet result. Null fields = "no limit".
class SmartFilter {
  final String? category;
  final double? maxBudgetLkr;
  final int? maxDurationMinutes;
  const SmartFilter({
    this.category,
    this.maxBudgetLkr,
    this.maxDurationMinutes,
  });
}

class SmartFilterBottomSheet extends StatefulWidget {
  final SmartFilter initial;
  const SmartFilterBottomSheet({super.key, required this.initial});

  static Future<SmartFilter?> show(BuildContext context, SmartFilter initial) =>
      showModalBottomSheet<SmartFilter>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => SmartFilterBottomSheet(initial: initial),
      );

  @override
  State<SmartFilterBottomSheet> createState() => _SmartFilterBottomSheetState();
}

class _SmartFilterBottomSheetState extends State<SmartFilterBottomSheet> {
  static const _maxBudget = 10000.0;
  static const _maxHours = 8.0;

  String? _category;
  late double _budget;
  late double _hours;

  @override
  void initState() {
    super.initState();
    _category = widget.initial.category;
    _budget = widget.initial.maxBudgetLkr ?? _maxBudget;
    _hours = (widget.initial.maxDurationMinutes ?? (_maxHours * 60)) / 60;
  }

  @override
  Widget build(BuildContext context) {
    final budgetLabel = _budget >= _maxBudget
        ? 'No limit'
        : CurrencyFormatter.format(_budget);
    final hoursLabel = _hours >= _maxHours ? 'No limit' : '${_hours.round()} h';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Smart Recommend',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          const Text('Category'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final c in ['All', ...AppConstants.categories])
                ChoiceChip(
                  label: Text(c),
                  selected: (_category ?? 'All') == c,
                  onSelected: (_) =>
                      setState(() => _category = c == 'All' ? null : c),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Max budget: $budgetLabel'),
          Slider(
            value: _budget,
            min: 0,
            max: _maxBudget,
            divisions: 100,
            label: budgetLabel,
            onChanged: (v) => setState(() => _budget = v),
          ),
          Text('Max duration: $hoursLabel'),
          Slider(
            value: _hours,
            min: 1,
            max: _maxHours,
            divisions: 7,
            label: hoursLabel,
            onChanged: (v) => setState(() => _hours = v),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, const SmartFilter()),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                  ),
                  onPressed: () => Navigator.pop(
                    context,
                    SmartFilter(
                      category: _category,
                      maxBudgetLkr: _budget >= _maxBudget ? null : _budget,
                      maxDurationMinutes: _hours >= _maxHours
                          ? null
                          : (_hours * 60).round(),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
