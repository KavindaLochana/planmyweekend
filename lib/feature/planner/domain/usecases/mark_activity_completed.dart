import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/domain/repositories/plan_repository.dart';

class MarkCompletedParams extends Equatable {
  final WeekendPlanEntity plan;
  final String itemId;
  final bool isCompleted;
  final double actualCostLkr;

  const MarkCompletedParams({
    required this.plan,
    required this.itemId,
    required this.isCompleted,
    required this.actualCostLkr,
  });

  @override
  List<Object?> get props => [plan, itemId, isCompleted, actualCostLkr];
}

class MarkActivityCompleted
    implements UseCase<WeekendPlanEntity, MarkCompletedParams> {
  final PlanRepository repository;
  MarkActivityCompleted(this.repository);

  @override
  Future<Either<Failure, WeekendPlanEntity>> call(MarkCompletedParams p) async {
    if (p.actualCostLkr < 0) {
      return const Left(ValidationFailure('Actual cost cannot be negative'));
    }
    var updated = p.plan.toggleItem(p.itemId, p.isCompleted, p.actualCostLkr);

    final allDone =
        updated.scheduledItems.isNotEmpty &&
        updated.scheduledItems.every((i) => i.isCompleted);
    if (allDone) {
      updated = updated.copyWith(status: PlanStatus.completed);
    } else if (p.plan.status == PlanStatus.completed) {
      updated = updated.copyWith(status: PlanStatus.upcoming);
    }
    return repository.updatePlan(updated);
  }
}
