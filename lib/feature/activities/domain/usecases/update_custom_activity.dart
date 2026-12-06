import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/activity_validator.dart';

class UpdateCustomActivity implements UseCase<ActivityEntity, ActivityEntity> {
  final ActivityRepository repository;

  UpdateCustomActivity(this.repository);

  @override
  Future<Either<Failure, ActivityEntity>> call(ActivityEntity activity) async {
    if (activity.isSystem) {
      return const Left(
        ValidationFailure('System activities cannot be edited'),
      );
    }

    final error = ActivityValidator.validate(activity);
    if (error != null) return Left(ValidationFailure(error));
    return repository.updateActivity(activity);
  }
}
