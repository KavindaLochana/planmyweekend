import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';

class DeleteCustomActivity implements UseCase<Unit, String> {
  final ActivityRepository repository;

  DeleteCustomActivity(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String activityId) =>
      repository.deleteActivity(activityId);
}
