import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/planner/domain/entities/plan_list_result.dart';
import 'package:planmyweekend/feature/planner/domain/repositories/plan_repository.dart';

class GetUserPlans implements UseCase<PlanListResult, UserIdParams> {
  final PlanRepository repository;
  GetUserPlans(this.repository);

  @override
  Future<Either<Failure, PlanListResult>> call(UserIdParams params) =>
      repository.getPlans(params.userId);
}
