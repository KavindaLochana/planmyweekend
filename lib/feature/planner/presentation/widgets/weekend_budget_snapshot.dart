import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';

class WeekendBudgetSnapshot extends StatelessWidget {
  const WeekendBudgetSnapshot({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlannerBloc, PlannerState>(
      buildWhen: (_, c) => c is PlansLoaded,
      builder: (context, state) {
        final now = DateTime.now();
        final today = DateTime.utc(now.year, now.month, now.day);
        WeekendPlanEntity? plan;
        if (state is PlansLoaded) {
          final upcoming = state.plans
              .where(
                (p) =>
                    p.status == PlanStatus.upcoming &&
                    !p.planDate.isBefore(today),
              )
              .toList();
          if (upcoming.isNotEmpty) plan = upcoming.first; // sorted by date
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryDark,
            borderRadius: BorderRadius.circular(16),
          ),
          child: plan == null
              ? const Text(
                  'No upcoming plan yet. Create one in the Plans tab.',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                )
              : _content(plan),
        );
      },
    );
  }

  Widget _content(WeekendPlanEntity plan) {
    final s = plan.budgetSummary;
    final over = s.remainingLkr < 0;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plan.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                '${CurrencyFormatter.format(s.estimatedTotalLkr)} of ${CurrencyFormatter.format(s.totalBudgetLkr)} planned',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            over
                ? 'Over ${CurrencyFormatter.format(-s.remainingLkr)}'
                : '${CurrencyFormatter.format(s.remainingLkr)} left',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: over ? AppColors.error : AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}
