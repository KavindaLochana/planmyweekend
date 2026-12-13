import 'package:equatable/equatable.dart';
import 'weekend_plan_entity.dart';

class PlanListResult extends Equatable {
  final List<WeekendPlanEntity> plans;
  final bool isOffline;
  final int pendingSyncCount;

  const PlanListResult({
    required this.plans,
    required this.isOffline,
    required this.pendingSyncCount,
  });

  @override
  List<Object?> get props => [plans, isOffline, pendingSyncCount];
}
