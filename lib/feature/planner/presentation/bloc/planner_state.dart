part of 'planner_bloc.dart';

abstract class PlannerState extends Equatable {
  const PlannerState();

  @override
  List<Object?> get props => [];
}

class PlannerInitial extends PlannerState {
  const PlannerInitial();
}

class PlannerLoading extends PlannerState {
  const PlannerLoading();
}

class PlansLoaded extends PlannerState {
  final List<WeekendPlanEntity> plans;
  final int pendingSyncCount;
  final bool isOffline;

  const PlansLoaded({
    required this.plans,
    required this.pendingSyncCount,
    required this.isOffline,
  });

  @override
  List<Object?> get props => [plans, pendingSyncCount, isOffline];
}

class PlannerActionSuccess extends PlannerState {
  final String message;
  const PlannerActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class PlannerError extends PlannerState {
  final String message;
  const PlannerError(this.message);

  @override
  List<Object?> get props => [message];
}
