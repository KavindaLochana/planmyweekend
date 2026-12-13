part of 'activity_bloc.dart';

abstract class ActivityEvent extends Equatable {
  const ActivityEvent();

  @override
  List<Object?> get props => [];
}

class LoadActivitiesEvent extends ActivityEvent {
  final String userId;
  const LoadActivitiesEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// null means no filter
class SearchAndFilterActivitiesEvent extends ActivityEvent {
  final String? query;
  final String? category;
  final double? maxBudgetLkr;
  final int? maxDurationMinutes;

  const SearchAndFilterActivitiesEvent({
    this.query,
    this.category,
    this.maxBudgetLkr,
    this.maxDurationMinutes,
  });

  @override
  List<Object?> get props => [
    query,
    category,
    maxBudgetLkr,
    maxDurationMinutes,
  ];
}

class CreateCustomActivityEvent extends ActivityEvent {
  final ActivityEntity activity;
  const CreateCustomActivityEvent(this.activity);

  @override
  List<Object?> get props => [activity];
}

class UpdateCustomActivityEvent extends ActivityEvent {
  final ActivityEntity activity;
  const UpdateCustomActivityEvent(this.activity);

  @override
  List<Object?> get props => [activity];
}

class DeleteCustomActivityEvent extends ActivityEvent {
  final String activityId;
  const DeleteCustomActivityEvent(this.activityId);

  @override
  List<Object?> get props => [activityId];
}

class ToggleFavouriteActivityEvent extends ActivityEvent {
  final String activityId;
  const ToggleFavouriteActivityEvent(this.activityId);

  @override
  List<Object?> get props => [activityId];
}

class ClearActivitiesEvent extends ActivityEvent {
  const ClearActivitiesEvent();
}
