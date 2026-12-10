import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/exceptions.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/network/network_info.dart';
import 'package:planmyweekend/feature/planner/data/datasources/plan_local_data_source.dart';
import 'package:planmyweekend/feature/planner/data/datasources/plan_remote_data_source.dart';
import 'package:planmyweekend/feature/planner/data/models/weekend_plan_model.dart';
import 'package:planmyweekend/feature/planner/domain/entities/plan_list_result.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/domain/repositories/plan_repository.dart';

class PlanRepositoryImpl implements PlanRepository {
  final PlanRemoteDataSource remote;
  final PlanLocalDataSource local;
  final NetworkInfo network;

  PlanRepositoryImpl({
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

  PlanListResult _result(String userId, {required bool offline}) {
    final deleted = local.getPendingDeletes();
    final plans =
        local
            .getCachedPlans(userId)
            .where((p) => !deleted.contains(p.id))
            .toList()
          ..sort((a, b) => a.planDate.compareTo(b.planDate));
    final pending = plans.where((p) => !p.isSynced).length + deleted.length;
    return PlanListResult(
      plans: plans,
      isOffline: offline,
      pendingSyncCount: pending,
    );
  }

  // ---------------- READ ----------------
  @override
  Future<Either<Failure, PlanListResult>> getPlans(String userId) async {
    try {
      if (await network.isConnected) {
        try {
          await _pushPending(userId);
          final fresh = await remote.fetchPlans(userId);
          final stillUnsynced = local.getUnsynced(userId);
          await local.cachePlans(userId, fresh);
          for (final u in stillUnsynced) {
            await local.savePlan(u);
          }
          return Right(_result(userId, offline: false));
        } on ServerException {
          // use cache
        } on NetworkException {
          // use cache
        }
      }
      return Right(_result(userId, offline: true));
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  Future<Either<Failure, WeekendPlanEntity>> _save(
    WeekendPlanEntity plan,
  ) async {
    final stamped = plan.copyWith(updatedAt: DateTime.now().toUtc());
    try {
      if (await network.isConnected) {
        try {
          final synced = WeekendPlanModel.fromEntity(
            stamped.copyWith(isSynced: true),
          );
          await remote.upsertPlan(synced);
          await local.savePlan(synced);
          return Right(synced);
        } on ServerException {
          // save offline
        } on NetworkException {
          // save offline
        }
      }
      final offline = WeekendPlanModel.fromEntity(
        stamped.copyWith(isSynced: false),
      );
      await local.savePlan(offline);
      return Right(offline);
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, WeekendPlanEntity>> createPlan(
    WeekendPlanEntity plan,
  ) => _save(plan);

  @override
  Future<Either<Failure, WeekendPlanEntity>> updatePlan(
    WeekendPlanEntity plan,
  ) => _save(plan);

  @override
  Future<Either<Failure, Unit>> deletePlan(String planId) async {
    try {
      if (await network.isConnected) {
        try {
          await remote.deletePlan(planId);
          await local.removePlan(planId);
          return const Right(unit);
        } on ServerException {
          // queue delete
        } on NetworkException {
          // queue delete
        }
      }
      await local.removePlan(planId);
      await local.addPendingDelete(planId);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(_failure(e));
    }
  }

  @override
  Future<Either<Failure, int>> syncOfflinePlans(String userId) async {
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

  Future<int> _pushPending(String userId) async {
    var count = 0;

    for (final id in local.getPendingDeletes()) {
      await remote.deletePlan(id);
      await local.clearPendingDelete(id);
      count++;
    }

    for (final item in local.getUnsynced(userId)) {
      final remoteItem = await remote.fetchPlanById(item.id);
      if (remoteItem != null && remoteItem.updatedAt.isAfter(item.updatedAt)) {
        await local.savePlan(remoteItem);
      } else {
        final synced = WeekendPlanModel.fromEntity(
          item.copyWith(isSynced: true),
        );
        await remote.upsertPlan(synced);
        await local.savePlan(synced);
      }
      count++;
    }
    return count;
  }
}
