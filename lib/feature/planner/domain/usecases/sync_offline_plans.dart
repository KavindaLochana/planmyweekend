import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/planner/domain/repositories/plan_repository.dart';

class SyncOfflinePlans implements UseCase<int, UserIdParams> {
  final PlanRepository repository;
  SyncOfflinePlans(this.repository);

  @override
  Future<Either<Failure, int>> call(UserIdParams params) =>
      repository.syncOfflinePlans(params.userId);
}
