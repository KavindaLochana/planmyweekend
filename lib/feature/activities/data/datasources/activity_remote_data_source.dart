import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:planmyweekend/core/constants/app_constants.dart';
import 'package:planmyweekend/core/error/exceptions.dart';
import 'package:planmyweekend/feature/activities/data/models/activity_model.dart';

import 'activity_seed.dart';

abstract class ActivityRemoteDataSource {
  Future<List<ActivityModel>> fetchActivities(String userId);
  Future<ActivityModel?> fetchActivityById(String id);
  Future<void> upsertActivity(ActivityModel activity);
  Future<void> deleteActivity(String id);
  Future<void> seedIfEmpty();
  Future<Set<String>> fetchFavouriteIds(String userId);
  Future<void> saveFavouriteIds(String userId, Set<String> ids);
}

class ActivityRemoteDataSourceImpl implements ActivityRemoteDataSource {
  static const _timeout = Duration(seconds: 10);
  final FirebaseFirestore firestore;
  ActivityRemoteDataSourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _activities =>
      firestore.collection(AppConstants.activitiesCollection);
  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      firestore.collection(AppConstants.usersCollection).doc(uid);

  /// Runs a Firestore call and maps SDK errors to our exceptions.
  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(_timeout);
    } on TimeoutException {
      throw const NetworkException('Request timed out');
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Firestore error');
    }
  }

  @override
  Future<List<ActivityModel>> fetchActivities(String userId) => _run(() async {
    final snap = await _activities
        .where('createdBy', whereIn: [AppConstants.systemCreator, userId])
        .get();
    return snap.docs.map((d) => ActivityModel.fromJson(d.data())).toList();
  });

  @override
  Future<ActivityModel?> fetchActivityById(String id) => _run(() async {
    final doc = await _activities.doc(id).get();
    final data = doc.data();
    return data == null ? null : ActivityModel.fromJson(data);
  });

  @override
  Future<void> upsertActivity(ActivityModel a) =>
      _run(() => _activities.doc(a.id).set({...a.toJson(), 'isSynced': true}));

  @override
  Future<void> deleteActivity(String id) =>
      _run(() => _activities.doc(id).delete());

  @override
  Future<void> seedIfEmpty() => _run(() async {
    final existing = await _activities
        .where('createdBy', isEqualTo: AppConstants.systemCreator)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return;
    final batch = firestore.batch();
    for (final a in ActivitySeed.activities) {
      batch.set(_activities.doc(a.id), a.toJson());
    }
    await batch.commit();
  });

  @override
  Future<Set<String>> fetchFavouriteIds(String userId) => _run(() async {
    final doc = await _user(userId).get();
    final list = doc.data()?['favouriteActivityIds'] as List<dynamic>?;
    return (list ?? const []).map((e) => e as String).toSet();
  });

  @override
  Future<void> saveFavouriteIds(String userId, Set<String> ids) => _run(
    () => _user(userId).set({
      'uid': userId,
      'favouriteActivityIds': ids.toList(),
    }, SetOptions(merge: true)),
  );
}
