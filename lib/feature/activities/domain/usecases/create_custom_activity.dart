import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/activity_validator.dart';

class CreateCustomActivity implements UseCase<ActivityEntity, ActivityEntity> {
  final ActivityRepository repository;

  CreateCustomActivity(this.repository);

  @override
  Future<Either<Failure, ActivityEntity>> call(ActivityEntity activity) async {
    final error = ActivityValidator.validate(activity);
    if (error != null) {
      return Left(ValidationFailure(error));
    }
    return repository.createActivity(activity);
  }
}
