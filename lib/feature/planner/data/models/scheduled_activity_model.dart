import 'package:planmyweekend/feature/planner/domain/entities/scheduled_activity_entity.dart';

class ScheduledActivityModel extends ScheduledActivityEntity {
  const ScheduledActivityModel({
    required super.itemId,
    required super.activityId,
    required super.title,
    required super.category,
    required super.startTime,
    required super.durationMinutes,
    required super.estimatedCostLkr,
    super.actualCostLkr,
    super.notes,
    super.isCompleted,
  });

  factory ScheduledActivityModel.fromEntity(ScheduledActivityEntity e) =>
      ScheduledActivityModel(
        itemId: e.itemId,
        activityId: e.activityId,
        title: e.title,
        category: e.category,
        startTime: e.startTime,
        durationMinutes: e.durationMinutes,
        estimatedCostLkr: e.estimatedCostLkr,
        actualCostLkr: e.actualCostLkr,
        notes: e.notes,
        isCompleted: e.isCompleted,
      );

  factory ScheduledActivityModel.fromJson(Map<String, dynamic> j) =>
      ScheduledActivityModel(
        itemId: j['itemId'] as String,
        activityId: j['activityId'] as String,
        title: j['title'] as String,
        category: (j['category'] as String?) ?? '',
        startTime: j['startTime'] as String,
        durationMinutes: (j['durationMinutes'] as num).toInt(),
        estimatedCostLkr: (j['estimatedCostLkr'] as num).toDouble(),
        actualCostLkr: (j['actualCostLkr'] as num?)?.toDouble(),
        notes: (j['notes'] as String?) ?? '',
        isCompleted: (j['isCompleted'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'activityId': activityId,
    'title': title,
    'category': category,
    'startTime': startTime,
    'durationMinutes': durationMinutes,
    'estimatedCostLkr': estimatedCostLkr,
    'actualCostLkr': actualCostLkr,
    'notes': notes,
    'isCompleted': isCompleted,
  };
}
