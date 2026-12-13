import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:planmyweekend/core/error/exceptions.dart';
import 'package:planmyweekend/feature/activities/data/models/activity_model.dart';

abstract class ActivityLocalDataSource {
  List<ActivityModel> getCachedActivities();
  List<ActivityModel> getUnsynced();
  Future<void> cacheActivities(List<ActivityModel> activities);
  Future<void> saveActivity(ActivityModel activity);
  Future<void> removeActivity(String id);

  Set<String> getPendingDeletes();
  Future<void> addPendingDelete(String id);
  Future<void> clearPendingDelete(String id);

  Set<String> getFavouriteIds(String userId);
  bool isFavouritesSynced(String userId);
  Future<void> saveFavouriteIds(
    String userId,
    Set<String> ids, {
    required bool synced,
  });
}

class ActivityLocalDataSourceImpl implements ActivityLocalDataSource {
  static const _pendingDeletesKey = '_pending_deletes';

  final Box<String> activitiesBox;
  final Box<String> favouritesBox;
  ActivityLocalDataSourceImpl({
    required this.activitiesBox,
    required this.favouritesBox,
  });

  T _try<T>(T Function() action) {
    try {
      return action();
    } catch (_) {
      throw const CacheException('Could not read local data');
    }
  }

  Iterable<dynamic> get _activityKeys =>
      activitiesBox.keys.where((k) => !(k as String).startsWith('_'));

  @override
  List<ActivityModel> getCachedActivities() => _try(
    () => _activityKeys
        .map(
          (k) => ActivityModel.fromJson(
            jsonDecode(activitiesBox.get(k)!) as Map<String, dynamic>,
          ),
        )
        .toList(),
  );

  @override
  List<ActivityModel> getUnsynced() =>
      getCachedActivities().where((a) => !a.isSynced).toList();

  @override
  Future<void> cacheActivities(List<ActivityModel> activities) async {
    try {
      await activitiesBox.deleteAll(_activityKeys.toList());
      await activitiesBox.putAll({
        for (final a in activities) a.id: jsonEncode(a.toJson()),
      });
    } catch (_) {
      throw const CacheException('Could not save activities');
    }
  }

  @override
  Future<void> saveActivity(ActivityModel a) async {
    try {
      await activitiesBox.put(a.id, jsonEncode(a.toJson()));
    } catch (_) {
      throw const CacheException('Could not save activity');
    }
  }

  @override
  Future<void> removeActivity(String id) async {
    try {
      await activitiesBox.delete(id);
    } catch (_) {
      throw const CacheException('Could not delete activity');
    }
  }

  @override
  Set<String> getPendingDeletes() => _try(() {
    final raw = activitiesBox.get(_pendingDeletesKey);
    return raw == null
        ? <String>{}
        : (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
  });

  Future<void> _savePendingDeletes(Set<String> ids) =>
      activitiesBox.put(_pendingDeletesKey, jsonEncode(ids.toList()));

  @override
  Future<void> addPendingDelete(String id) =>
      _savePendingDeletes({...getPendingDeletes(), id});

  @override
  Future<void> clearPendingDelete(String id) =>
      _savePendingDeletes(getPendingDeletes()..remove(id));

  @override
  Set<String> getFavouriteIds(String userId) => _try(() {
    final raw = favouritesBox.get('ids_$userId');
    return raw == null
        ? <String>{}
        : (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
  });

  @override
  bool isFavouritesSynced(String userId) =>
      favouritesBox.get('synced_$userId') != 'false';

  @override
  Future<void> saveFavouriteIds(
    String userId,
    Set<String> ids, {
    required bool synced,
  }) async {
    try {
      await favouritesBox.put('ids_$userId', jsonEncode(ids.toList()));
      await favouritesBox.put('synced_$userId', synced.toString());
    } catch (_) {
      throw const CacheException('Could not save favourites');
    }
  }
}
