import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';

class SyncOfflineActivities implements UseCase<int, UserIdParams> {
  final ActivityRepository repository;

  SyncOfflineActivities(this.repository);

  @override
  Future<Either<Failure, int>> call(UserIdParams params) =>
      repository.syncOfflineChanges(params.userId);
}
