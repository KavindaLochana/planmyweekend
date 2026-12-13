part of 'planner_bloc.dart';

abstract class PlannerEvent extends Equatable {
  const PlannerEvent();

  @override
  List<Object?> get props => [];
}

class LoadPlansEvent extends PlannerEvent {
  final String userId;
  const LoadPlansEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreatePlanEvent extends PlannerEvent {
  final WeekendPlanEntity plan;
  const CreatePlanEvent(this.plan);

  @override
  List<Object?> get props => [plan];
}

class UpdatePlanEvent extends PlannerEvent {
  final WeekendPlanEntity plan;
  const UpdatePlanEvent(this.plan);

  @override
  List<Object?> get props => [plan];
}

class DeletePlanEvent extends PlannerEvent {
  final String planId;
  const DeletePlanEvent(this.planId);

  @override
  List<Object?> get props => [planId];
}

class AddScheduledItemEvent extends PlannerEvent {
  final String planId;
  final ScheduledActivityEntity item;
  const AddScheduledItemEvent(this.planId, this.item);

  @override
  List<Object?> get props => [planId, item];
}

class ReorderScheduledItemsEvent extends PlannerEvent {
  final String planId;
  final int oldIndex;
  final int newIndex;
  const ReorderScheduledItemsEvent(this.planId, this.oldIndex, this.newIndex);

  @override
  List<Object?> get props => [planId, oldIndex, newIndex];
}

class ToggleItemCompletionEvent extends PlannerEvent {
  final String planId;
  final String itemId;
  final bool isCompleted;
  final double actualCostLkr;
  const ToggleItemCompletionEvent(
    this.planId,
    this.itemId,
    this.isCompleted,
    this.actualCostLkr,
  );

  @override
  List<Object?> get props => [planId, itemId, isCompleted, actualCostLkr];
}

class UpdateExtraExpensesEvent extends PlannerEvent {
  final String planId;
  final double food;
  final double transport;
  final double other;
  const UpdateExtraExpensesEvent(
    this.planId, {
    required this.food,
    required this.transport,
    required this.other,
  });

  @override
  List<Object?> get props => [planId, food, transport, other];
}

class SyncOfflinePlansEvent extends PlannerEvent {
  const SyncOfflinePlansEvent();
}

/// Dispatched on logout so the next user never sees old plans.
class ClearPlansEvent extends PlannerEvent {
  const ClearPlansEvent();
}
