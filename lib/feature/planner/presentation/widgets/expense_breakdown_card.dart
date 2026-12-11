import 'package:flutter/material.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';

class ExpenseBreakdownCard extends StatelessWidget {
  static const double max = 10000;

  final double food;
  final double transport;
  final double other;
  final void Function(double food, double transport, double other) onChanged;
  final void Function(double food, double transport, double other) onChangeEnd;

  const ExpenseBreakdownCard({
    super.key,
    required this.food,
    required this.transport,
    required this.other,
    required this.onChanged,
    required this.onChangeEnd,
  });

  Widget _row(
    String label,
    double value,
    ValueChanged<double> change,
    ValueChanged<double> end,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              CurrencyFormatter.format(value),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.accentDark,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(0, max).toDouble(),
          min: 0,
          max: max,
          divisions: 100,
          label: CurrencyFormatter.format(value),
          onChanged: change,
          onChangeEnd: end,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Extra costs', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            _row(
              'Food',
              food,
              (v) => onChanged(v, transport, other),
              (v) => onChangeEnd(v, transport, other),
            ),
            _row(
              'Transport',
              transport,
              (v) => onChanged(food, v, other),
              (v) => onChangeEnd(food, v, other),
            ),
            _row(
              'Additional',
              other,
              (v) => onChanged(food, transport, v),
              (v) => onChangeEnd(food, transport, v),
            ),
          ],
        ),
      ),
    );
  }
}
