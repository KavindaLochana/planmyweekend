part of 'activity_bloc.dart';

abstract class ActivityState extends Equatable {
  const ActivityState();

  @override
  List<Object?> get props => [];
}

class ActivityInitial extends ActivityState {
  const ActivityInitial();
}

class ActivityLoading extends ActivityState {
  const ActivityLoading();
}

class ActivitiesLoaded extends ActivityState {
  final List<ActivityEntity> allActivities;
  final List<ActivityEntity> filteredActivities;
  final Set<String> favouriteIds;
  final bool isOffline;

  final String? query;
  final String? category;
  final double? maxBudgetLkr;
  final int? maxDurationMinutes;

  const ActivitiesLoaded({
    required this.allActivities,
    required this.filteredActivities,
    required this.favouriteIds,
    required this.isOffline,
    this.query,
    this.category,
    this.maxBudgetLkr,
    this.maxDurationMinutes,
  });

  @override
  List<Object?> get props => [
    allActivities,
    filteredActivities,
    favouriteIds,
    isOffline,
    query,
    category,
    maxBudgetLkr,
    maxDurationMinutes,
  ];
}

class ActivityActionSuccess extends ActivityState {
  final String message;
  const ActivityActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class ActivityError extends ActivityState {
  final String message;
  const ActivityError(this.message);

  @override
  List<Object?> get props => [message];
}
