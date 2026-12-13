import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_list_result.dart';

abstract class ActivityRepository {
  Future<Either<Failure, ActivityListResult>> getActivities(String userId);
  Future<Either<Failure, ActivityEntity>> createActivity(ActivityEntity a);
  Future<Either<Failure, ActivityEntity>> updateActivity(ActivityEntity a);
  Future<Either<Failure, Unit>> deleteActivity(String activityId);
  Future<Either<Failure, Set<String>>> getFavouriteIds(String userId);
  Future<Either<Failure, Set<String>>> toggleFavourite(
    String userId,
    String activityId,
  );

  /// sync offline data to the firestore and retun sync data.
  Future<Either<Failure, int>> syncOfflineChanges(String userId);
}
