import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';

import 'scheduled_activity_model.dart';

class WeekendPlanModel extends WeekendPlanEntity {
  const WeekendPlanModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.dayType,
    required super.planDate,
    required super.status,
    required super.totalBudgetLkr,
    super.extraFoodCostLkr,
    super.transportCostLkr,
    super.otherCostLkr,
    super.isSynced,
    required super.updatedAt,
    super.scheduledItems,
  });

  factory WeekendPlanModel.fromEntity(WeekendPlanEntity e) => WeekendPlanModel(
    id: e.id,
    userId: e.userId,
    title: e.title,
    dayType: e.dayType,
    planDate: e.planDate,
    status: e.status,
    totalBudgetLkr: e.totalBudgetLkr,
    extraFoodCostLkr: e.extraFoodCostLkr,
    transportCostLkr: e.transportCostLkr,
    otherCostLkr: e.otherCostLkr,
    isSynced: e.isSynced,
    updatedAt: e.updatedAt,
    scheduledItems: e.scheduledItems,
  );

  factory WeekendPlanModel.fromJson(Map<String, dynamic> j) => WeekendPlanModel(
    id: j['id'] as String,
    userId: j['userId'] as String,
    title: j['title'] as String,
    dayType: j['dayType'] as String,
    planDate: DateTime.parse(j['planDate'] as String),
    status: (j['status'] as String?) ?? 'draft',
    totalBudgetLkr: (j['totalBudgetLkr'] as num).toDouble(),
    extraFoodCostLkr: (j['extraFoodCostLkr'] as num?)?.toDouble() ?? 0,
    transportCostLkr: (j['transportCostLkr'] as num?)?.toDouble() ?? 0,
    otherCostLkr: (j['otherCostLkr'] as num?)?.toDouble() ?? 0,
    isSynced: (j['isSynced'] as bool?) ?? true,
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    scheduledItems: ((j['scheduledItems'] as List<dynamic>?) ?? const [])
        .map(
          (e) => ScheduledActivityModel.fromJson(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'dayType': dayType,
    'planDate': planDate.toUtc().toIso8601String(),
    'status': status,
    'totalBudgetLkr': totalBudgetLkr,
    'extraFoodCostLkr': extraFoodCostLkr,
    'transportCostLkr': transportCostLkr,
    'otherCostLkr': otherCostLkr,
    'isSynced': isSynced,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'scheduledItems': scheduledItems
        .map((i) => ScheduledActivityModel.fromEntity(i).toJson())
        .toList(),
  };
}
