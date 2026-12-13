import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';

class PlanValidator {
  PlanValidator._();

  static String? validate(WeekendPlanEntity p) {
    if (p.title.trim().isEmpty) return 'Plan title is required';
    if (p.dayType != 'Saturday' && p.dayType != 'Sunday') {
      return 'Choose Saturday or Sunday';
    }
    if (p.totalBudgetLkr <= 0) return 'Budget must be greater than 0';
    if (p.extraFoodCostLkr < 0 ||
        p.transportCostLkr < 0 ||
        p.otherCostLkr < 0) {
      return 'Extra costs cannot be negative';
    }
    if (!PlanStatus.all.contains(p.status)) return 'Invalid plan status';
    for (final i in p.scheduledItems) {
      if (i.durationMinutes <= 0)
        return '"${i.title}" needs a duration above 0';
      if (i.estimatedCostLkr < 0) return '"${i.title}" has a negative cost';
      if ((i.actualCostLkr ?? 0) < 0)
        return '"${i.title}" has a negative actual cost';
    }
    return null;
  }
}
