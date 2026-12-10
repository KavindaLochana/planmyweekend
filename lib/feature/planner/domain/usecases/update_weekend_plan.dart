import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/domain/repositories/plan_repository.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/plan_validator.dart';

class UpdateWeekendPlan
    implements UseCase<WeekendPlanEntity, WeekendPlanEntity> {
  final PlanRepository repository;
  UpdateWeekendPlan(this.repository);

  @override
  Future<Either<Failure, WeekendPlanEntity>> call(
    WeekendPlanEntity plan,
  ) async {
    final error = PlanValidator.validate(plan);
    if (error != null) return Left(ValidationFailure(error));
    return repository.updatePlan(plan);
  }
}
