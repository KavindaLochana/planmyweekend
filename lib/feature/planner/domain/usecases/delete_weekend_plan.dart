import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/planner/domain/repositories/plan_repository.dart';

class DeleteWeekendPlan implements UseCase<Unit, String> {
  final PlanRepository repository;
  DeleteWeekendPlan(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String planId) =>
      repository.deletePlan(planId);
}
