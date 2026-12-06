import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';

class GetFavouriteIds implements UseCase<Set<String>, UserIdParams> {
  final ActivityRepository repository;

  GetFavouriteIds(this.repository);

  @override
  Future<Either<Failure, Set<String>>> call(UserIdParams params) =>
      repository.getFavouriteIds(params.userId);
}
