import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:planmyweekend/core/error/exceptions.dart';
import 'package:planmyweekend/feature/planner/data/models/weekend_plan_model.dart';

abstract class PlanLocalDataSource {
  List<WeekendPlanModel> getCachedPlans(String userId);
  List<WeekendPlanModel> getUnsynced(String userId);
  Future<void> cachePlans(String userId, List<WeekendPlanModel> plans);
  Future<void> savePlan(WeekendPlanModel plan);
  Future<void> removePlan(String id);

  Set<String> getPendingDeletes();
  Future<void> addPendingDelete(String id);
  Future<void> clearPendingDelete(String id);
}

class PlanLocalDataSourceImpl implements PlanLocalDataSource {
  static const _pendingDeletesKey = '_pending_deletes';
  final Box<String> box;
  PlanLocalDataSourceImpl(this.box);

  Iterable<dynamic> get _planKeys =>
      box.keys.where((k) => !(k as String).startsWith('_'));

  @override
  List<WeekendPlanModel> getCachedPlans(String userId) {
    try {
      return _planKeys
          .map(
            (k) => WeekendPlanModel.fromJson(
              jsonDecode(box.get(k)!) as Map<String, dynamic>,
            ),
          )
          .where((p) => p.userId == userId)
          .toList();
    } catch (_) {
      throw const CacheException('Could not read local plans');
    }
  }

  @override
  List<WeekendPlanModel> getUnsynced(String userId) =>
      getCachedPlans(userId).where((p) => !p.isSynced).toList();

  @override
  Future<void> cachePlans(String userId, List<WeekendPlanModel> plans) async {
    try {
      final mine = getCachedPlans(userId).map((p) => p.id).toList();
      await box.deleteAll(mine);
      await box.putAll({for (final p in plans) p.id: jsonEncode(p.toJson())});
    } catch (_) {
      throw const CacheException('Could not save plans');
    }
  }

  @override
  Future<void> savePlan(WeekendPlanModel plan) async {
    try {
      await box.put(plan.id, jsonEncode(plan.toJson()));
    } catch (_) {
      throw const CacheException('Could not save plan');
    }
  }

  @override
  Future<void> removePlan(String id) async {
    try {
      await box.delete(id);
    } catch (_) {
      throw const CacheException('Could not delete plan');
    }
  }

  @override
  Set<String> getPendingDeletes() {
    try {
      final raw = box.get(_pendingDeletesKey);
      return raw == null
          ? <String>{}
          : (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
    } catch (_) {
      throw const CacheException('Could not read pending deletes');
    }
  }

  Future<void> _savePending(Set<String> ids) =>
      box.put(_pendingDeletesKey, jsonEncode(ids.toList()));

  @override
  Future<void> addPendingDelete(String id) =>
      _savePending({...getPendingDeletes(), id});

  @override
  Future<void> clearPendingDelete(String id) =>
      _savePending(getPendingDeletes()..remove(id));
}
