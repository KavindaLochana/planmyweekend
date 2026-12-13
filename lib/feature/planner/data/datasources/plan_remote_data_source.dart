import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/weekend_plan_model.dart';

abstract class PlanRemoteDataSource {
  Future<List<WeekendPlanModel>> fetchPlans(String userId);
  Future<WeekendPlanModel?> fetchPlanById(String id);
  Future<void> upsertPlan(WeekendPlanModel plan);
  Future<void> deletePlan(String id);
}

class PlanRemoteDataSourceImpl implements PlanRemoteDataSource {
  static const _timeout = Duration(seconds: 10);
  final FirebaseFirestore firestore;
  PlanRemoteDataSourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _plans =>
      firestore.collection(AppConstants.plansCollection);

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
  Future<List<WeekendPlanModel>> fetchPlans(String userId) => _run(() async {
    final snap = await _plans.where('userId', isEqualTo: userId).get();
    return snap.docs.map((d) => WeekendPlanModel.fromJson(d.data())).toList();
  });

  @override
  Future<WeekendPlanModel?> fetchPlanById(String id) => _run(() async {
    final data = (await _plans.doc(id).get()).data();
    return data == null ? null : WeekendPlanModel.fromJson(data);
  });

  @override
  Future<void> upsertPlan(WeekendPlanModel plan) =>
      _run(() => _plans.doc(plan.id).set({...plan.toJson(), 'isSynced': true}));

  @override
  Future<void> deletePlan(String id) => _run(() => _plans.doc(id).delete());
}
