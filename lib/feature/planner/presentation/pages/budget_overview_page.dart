import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/core/widgets/circular_budget_gauge.dart';
import 'package:planmyweekend/core/widgets/offline_sync_banner.dart';
import 'package:planmyweekend/feature/planner/domain/entities/budget_summary_entity.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';
import 'package:planmyweekend/feature/planner/presentation/widgets/expense_breakdown_card.dart';

class BudgetOverviewPage extends StatefulWidget {
  const BudgetOverviewPage({super.key});

  @override
  State<BudgetOverviewPage> createState() => _BudgetOverviewPageState();
}

class _BudgetOverviewPageState extends State<BudgetOverviewPage> {
  static const _all = '__all__';

  String? _selected;
  double _food = 0;
  double _transport = 0;
  double _other = 0;
  String _syncKey = '';

  void _saveExtras(String planId, double f, double t, double o) {
    context.read<PlannerBloc>().add(
      UpdateExtraExpensesEvent(planId, food: f, transport: t, other: o),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget Overview')),
      body: BlocBuilder<PlannerBloc, PlannerState>(
        buildWhen: (_, c) =>
            c is PlansLoaded || c is PlannerLoading || c is PlannerInitial,
        builder: (context, state) {
          if (state is! PlansLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final plans = state.plans;
          if (plans.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Create a weekend plan to see your budget here.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // Default: the next upcoming plan, else the first one.
          final validSelection =
              _selected != null &&
              (_selected == _all || plans.any((p) => p.id == _selected));
          final selectedId = validSelection
              ? _selected!
              : plans
                    .firstWhere(
                      (p) => p.status == PlanStatus.upcoming,
                      orElse: () => plans.first,
                    )
                    .id;
          final plan = selectedId == _all
              ? null
              : plans.firstWhere((p) => p.id == selectedId);

          final summary = plan != null
              ? plan.budgetSummary
              : BudgetSummaryEntity.combine(
                  plans.map((p) => p.budgetSummary).toList(),
                );

          // Refresh slider values when the stored plan changes.
          if (plan != null) {
            final key = '${plan.id}|${plan.updatedAt.toIso8601String()}';
            if (key != _syncKey) {
              _syncKey = key;
              _food = plan.extraFoodCostLkr;
              _transport = plan.transportCostLkr;
              _other = plan.otherCostLkr;
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              OfflineSyncBanner(
                isOffline: state.isOffline,
                pendingCount: state.pendingSyncCount,
              ),
              _planDropdown(plans, selectedId),
              const SizedBox(height: 16),
              Card(
                color: AppColors.primaryDark.withValues(alpha: 0.08),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: AppColors.primaryDark.withValues(alpha: 0.2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      CircularBudgetGauge(
                        totalBudget: summary.totalBudgetLkr,
                        estimated: summary.estimatedTotalLkr,
                        actual: summary.actualTotalLkr,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Outer ring: estimated  ·  Inner ring: actual spent',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryDark.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      'Budget',
                      summary.totalBudgetLkr,
                      AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Stat(
                      'Estimated',
                      summary.estimatedTotalLkr,
                      AppColors.accentDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Stat(
                      'Actual',
                      summary.actualTotalLkr,
                      AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (plan != null) ...[
                ExpenseBreakdownCard(
                  food: _food,
                  transport: _transport,
                  other: _other,
                  onChanged: (f, t, o) => setState(() {
                    _food = f;
                    _transport = t;
                    _other = o;
                  }),
                  onChangeEnd: (f, t, o) => _saveExtras(plan.id, f, t, o),
                ),
                const SizedBox(height: 12),
                _ItemBreakdown(plan: plan),
              ] else
                _PlanBreakdown(plans: plans),
            ],
          );
        },
      ),
    );
  }

  Widget _planDropdown(List<WeekendPlanEntity> plans, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFCBD5E1)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        items: [
          const DropdownMenuItem(
            value: _all,
            child: Text('All plans (aggregate)'),
          ),
          for (final p in plans)
            DropdownMenuItem(
              value: p.id,
              child: Text(
                '${p.title} · ${DateFormat('d MMM').format(p.planDate)}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (v) => setState(() {
          _selected = v;
          _syncKey = ''; // force slider refresh
        }),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final double value;
  final Color? color;
  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.primaryDark.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.primaryDark.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                CurrencyFormatter.format(value),
                style: TextStyle(fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// estimated vs actual for single plan.
class _ItemBreakdown extends StatelessWidget {
  final WeekendPlanEntity plan;
  const _ItemBreakdown({required this.plan});

  @override
  Widget build(BuildContext context) {
    final s = plan.budgetSummary;
    return Card(
      color: AppColors.primaryDark.withValues(alpha: 0.2),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primaryDark.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estimated vs Actual',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (plan.scheduledItems.isEmpty)
              const Text('No activities scheduled yet.'),
            for (final i in plan.scheduledItems)
              _row(
                i.title,
                i.estimatedCostLkr,
                i.isCompleted ? (i.actualCostLkr ?? 0) : null,
              ),
            const Divider(height: 24),
            _row('Extra costs', s.extrasLkr, s.extrasLkr),
            const SizedBox(height: 4),
            _row('Total', s.estimatedTotalLkr, s.actualTotalLkr, bold: true),
          ],
        ),
      ),
    );
  }
}

class _PlanBreakdown extends StatelessWidget {
  final List<WeekendPlanEntity> plans;
  const _PlanBreakdown({required this.plans});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primaryDark.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Plans: estimated vs actual',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (final p in plans)
              _row(
                p.title,
                p.budgetSummary.estimatedTotalLkr,
                p.budgetSummary.actualTotalLkr,
              ),
          ],
        ),
      ),
    );
  }
}

Widget _row(
  String title,
  double estimated,
  double? actual, {
  bool bold = false,
}) {
  final style = TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w500);
  String variance = '';
  Color? vColor;
  if (actual != null) {
    final diff = actual - estimated;
    if (diff > 0) {
      variance = '+${CurrencyFormatter.format(diff)}';
      vColor = AppColors.error;
    } else if (diff < 0) {
      variance = '-${CurrencyFormatter.format(-diff)}';
      vColor = AppColors.success;
    } else {
      variance = 'On budget';
    }
  }
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            title,
            style: style,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Est. ${CurrencyFormatter.format(estimated)}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                actual == null
                    ? 'Not done yet'
                    : 'Actual ${CurrencyFormatter.format(actual)}',
                style: const TextStyle(fontSize: 12),
              ),
              if (variance.isNotEmpty)
                Text(
                  variance,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: vColor,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
