import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/exceptions.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/network/network_info.dart';
import 'package:planmyweekend/feature/activities/data/datasources/activity_local_data_source.dart';
import 'package:planmyweekend/feature/activities/data/datasources/activity_remote_data_source.dart';
import 'package:planmyweekend/feature/activities/data/models/activity_model.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_list_result.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';

/// Offline-first repository.
/// Read : network-first, fall back to the Hive cache.
/// Write: Firestore + Hive when online; Hive only (isSynced=false) offline.
/// Sync : last-write-wins using `updatedAt`.

class ActivityRepositoryImpl implements ActivityRepository {
  final ActivityRemoteDataSource remote;
  final ActivityLocalDataSource local;
  final NetworkInfo network;

  ActivityRepositoryImpl({
    required this.remote,
    required this.local,
    required this.network,
  });

  Failure _failure(Object e) {
    if (e is CacheException) return CacheFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is ServerException) return ServerFailure(e.message);
    return const ServerFailure('Unexpected error');
  }

  List<ActivityEntity> _visible(List<ActivityModel> list, String userId) {
    final deleted = local.getPendingDeletes();
    return list
        .where(
          (a) =>
              (a.isSystem || a.createdBy == userId) && !deleted.contains(a.id),
        )
        .toList();
  }

  // read

  @override
  Future<Either<Failure, ActivityListResult>> getActivities(
    String userId,
  ) async {
    try {
      if (await network.isConnected) {
        try {
          await _pushPending(userId);
          await remote.seedIfEmpty();
          final fresh = await remote.fetchActivities(userId);
          final stillUnsynced = local.getUnsynced();
          await local.cacheActivities(fresh);
          for (final u in stillUnsynced) {
            await local.saveActivity(u);
          }
          return Right(
            ActivityListResult(
              activities: _visible(local.getCachedActivities(), userId),
              isOffline: false,
            ),
          );
        } on ServerException {
          // fall through to cache
        } on NetworkException {
          // fall through to cache
        }
      }
      return Right(
        ActivityListResult(
          activities: _visible(local.getCachedActivities(), userId),
          isOffline: true,
        ),
      );
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  // create / update
  Future<Either<Failure, ActivityEntity>> _save(ActivityEntity a) async {
    final stamped = a.copyWith(updatedAt: DateTime.now().toUtc());

    try {
      if (await network.isConnected) {
        try {
          final synced = ActivityModel.fromEntity(
            stamped.copyWith(isSynced: true),
          );
          await remote.upsertActivity(synced);
          await local.saveActivity(synced);
          return Right(synced);
        } on ServerException {
          // save offline instead
        } on NetworkException {
          // save offline instead
        }
      }
      final offline = ActivityModel.fromEntity(
        stamped.copyWith(isSynced: false),
      );
      await local.saveActivity(offline);
      return Right(offline);
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, ActivityEntity>> createActivity(ActivityEntity a) =>
      _save(a);

  @override
  Future<Either<Failure, ActivityEntity>> updateActivity(ActivityEntity a) =>
      _save(a);

  // delete
  @override
  Future<Either<Failure, Unit>> deleteActivity(String id) async {
    try {
      if (await network.isConnected) {
        try {
          await remote.deleteActivity(id);
          await local.removeActivity(id);
          return const Right(unit);
        } on ServerException {
          // queue the delete
        } on NetworkException {
          // queue the delete
        }
      }
      await local.removeActivity(id);
      await local.addPendingDelete(id);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  // favourites
  @override
  Future<Either<Failure, Set<String>>> getFavouriteIds(String userId) async {
    try {
      if (await network.isConnected && local.isFavouritesSynced(userId)) {
        try {
          final ids = await remote.fetchFavouriteIds(userId);
          await local.saveFavouriteIds(userId, ids, synced: true);
          return Right(ids);
        } on ServerException {
          // use cache
        } on NetworkException {
          // use cache
        }
      }
      return Right(local.getFavouriteIds(userId));
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, Set<String>>> toggleFavourite(
    String userId,
    String activityId,
  ) async {
    try {
      final ids = {...local.getFavouriteIds(userId)};
      ids.contains(activityId) ? ids.remove(activityId) : ids.add(activityId);
      if (await network.isConnected) {
        try {
          await remote.saveFavouriteIds(userId, ids);
          await local.saveFavouriteIds(userId, ids, synced: true);
          return Right(ids);
        } on ServerException {
          // keep locally
        } on NetworkException {
          // keep locally
        }
      }
      await local.saveFavouriteIds(userId, ids, synced: false);
      return Right(ids);
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  // sync
  @override
  Future<Either<Failure, int>> syncOfflineChanges(String userId) async {
    if (!await network.isConnected) return const Left(NetworkFailure());
    try {
      return Right(await _pushPending(userId));
    } on ServerException catch (e) {
      return Left(_failure(e));
    } on NetworkException catch (e) {
      return Left(_failure(e));
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  /// if Firestore has a NEWER `updatedAt` than the local
  /// copy, the remote version wins; otherwise the local change is pushed.
  Future<int> _pushPending(String userId) async {
    var count = 0;

    for (final id in local.getPendingDeletes()) {
      await remote.deleteActivity(id);
      await local.clearPendingDelete(id);
      count++;
    }

    for (final item in local.getUnsynced()) {
      final remoteItem = await remote.fetchActivityById(item.id);
      if (remoteItem != null && remoteItem.updatedAt.isAfter(item.updatedAt)) {
        await local.saveActivity(remoteItem);
      } else {
        final synced = ActivityModel.fromEntity(item.copyWith(isSynced: true));
        await remote.upsertActivity(synced);
        await local.saveActivity(synced);
      }
      count++;
    }

    if (!local.isFavouritesSynced(userId)) {
      final ids = local.getFavouriteIds(userId);
      await remote.saveFavouriteIds(userId, ids);
      await local.saveFavouriteIds(userId, ids, synced: true);
      count++;
    }
    return count;
  }
}
