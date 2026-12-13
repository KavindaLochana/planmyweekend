import 'package:equatable/equatable.dart';

/// One activity placed on a weekend plan's timeline.
class ScheduledActivityEntity extends Equatable {
  final String itemId;
  final String activityId;
  final String title;
  final String category;
  final String startTime; // e.g. "10:00 AM"
  final int durationMinutes;
  final double estimatedCostLkr;
  final double? actualCostLkr; // set when completed
  final String notes;
  final bool isCompleted;

  const ScheduledActivityEntity({
    required this.itemId,
    required this.activityId,
    required this.title,
    required this.category,
    required this.startTime,
    required this.durationMinutes,
    required this.estimatedCostLkr,
    this.actualCostLkr,
    this.notes = '',
    this.isCompleted = false,
  });

  ScheduledActivityEntity copyWith({
    String? startTime,
    int? durationMinutes,
    double? estimatedCostLkr,
    double? actualCostLkr,
    String? notes,
    bool? isCompleted,
  }) => ScheduledActivityEntity(
    itemId: itemId,
    activityId: activityId,
    title: title,
    category: category,
    startTime: startTime ?? this.startTime,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    estimatedCostLkr: estimatedCostLkr ?? this.estimatedCostLkr,
    actualCostLkr: actualCostLkr ?? this.actualCostLkr,
    notes: notes ?? this.notes,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  @override
  List<Object?> get props => [
    itemId,
    activityId,
    title,
    category,
    startTime,
    durationMinutes,
    estimatedCostLkr,
    actualCostLkr,
    notes,
    isCompleted,
  ];
}
