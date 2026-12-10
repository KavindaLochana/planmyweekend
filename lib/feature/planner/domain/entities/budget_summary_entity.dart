import 'package:equatable/equatable.dart';
import 'weekend_plan_entity.dart';

/// Gauge colour bands: safe < 75 %, warning 75-100 %, over > 100 %.
enum BudgetLevel { safe, warning, over }

class BudgetSummaryEntity extends Equatable {
  final double totalBudgetLkr;
  final double estimatedActivitiesLkr;
  final double actualActivitiesLkr; // completed items only
  final double extrasLkr; // food + transport + other

  const BudgetSummaryEntity({
    required this.totalBudgetLkr,
    required this.estimatedActivitiesLkr,
    required this.actualActivitiesLkr,
    required this.extrasLkr,
  });

  factory BudgetSummaryEntity.fromPlan(WeekendPlanEntity plan) {
    var est = 0.0;
    var actual = 0.0;
    for (final i in plan.scheduledItems) {
      est += i.estimatedCostLkr;
      if (i.isCompleted) actual += i.actualCostLkr ?? 0;
    }
    return BudgetSummaryEntity(
      totalBudgetLkr: plan.totalBudgetLkr,
      estimatedActivitiesLkr: est,
      actualActivitiesLkr: actual,
      extrasLkr:
          plan.extraFoodCostLkr + plan.transportCostLkr + plan.otherCostLkr,
    );
  }

  /// Aggregate stats across several plans.
  factory BudgetSummaryEntity.combine(List<BudgetSummaryEntity> list) =>
      BudgetSummaryEntity(
        totalBudgetLkr: list.fold(0, (s, e) => s + e.totalBudgetLkr),
        estimatedActivitiesLkr: list.fold(
          0,
          (s, e) => s + e.estimatedActivitiesLkr,
        ),
        actualActivitiesLkr: list.fold(0, (s, e) => s + e.actualActivitiesLkr),
        extrasLkr: list.fold(0, (s, e) => s + e.extrasLkr),
      );

  double get estimatedTotalLkr => estimatedActivitiesLkr + extrasLkr;
  double get actualTotalLkr => actualActivitiesLkr + extrasLkr;
  double get remainingLkr => totalBudgetLkr - estimatedTotalLkr;

  double get estimatedRatio =>
      totalBudgetLkr > 0 ? estimatedTotalLkr / totalBudgetLkr : 0;
  double get actualRatio =>
      totalBudgetLkr > 0 ? actualTotalLkr / totalBudgetLkr : 0;

  BudgetLevel get level {
    final r = estimatedRatio;
    if (r > 1) return BudgetLevel.over;
    if (r >= 0.75) return BudgetLevel.warning;
    return BudgetLevel.safe;
  }

  @override
  List<Object?> get props => [
    totalBudgetLkr,
    estimatedActivitiesLkr,
    actualActivitiesLkr,
    extrasLkr,
  ];
}
