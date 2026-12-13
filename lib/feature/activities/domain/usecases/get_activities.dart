import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_list_result.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';

class GetActivities implements UseCase<ActivityListResult, UserIdParams> {
  final ActivityRepository repository;

  GetActivities(this.repository);

  @override
  Future<Either<Failure, ActivityListResult>> call(UserIdParams params) {
    return repository.getActivities(params.userId);
  }
}
