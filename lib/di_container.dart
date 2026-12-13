import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:planmyweekend/core/constants/app_constants.dart';
import 'package:planmyweekend/core/network/network_info.dart';
import 'package:planmyweekend/feature/activities/data/datasources/activity_local_data_source.dart';
import 'package:planmyweekend/feature/activities/data/datasources/activity_remote_data_source.dart';
import 'package:planmyweekend/feature/activities/data/repositories/activity_repository_impl.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/create_custom_activity.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/delete_custom_activity.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/filter_recommendations.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/get_activities.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/get_favourite_ids.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/sync_offline_activities.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/toggle_favourite.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/update_custom_activity.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/auth/data/datasources/auth_local_data_source.dart';
import 'package:planmyweekend/feature/auth/data/repositories/auth_repository_impl.dart';
import 'package:planmyweekend/feature/auth/domain/repositories/auth_repository.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/get_current_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/login_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/logout_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/register_user.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:planmyweekend/feature/planner/data/datasources/plan_local_data_source.dart';
import 'package:planmyweekend/feature/planner/data/datasources/plan_remote_data_source.dart';
import 'package:planmyweekend/feature/planner/data/repositories/plan_repository_impl.dart';
import 'package:planmyweekend/feature/planner/domain/repositories/plan_repository.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/create_weekend_plan.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/delete_weekend_plan.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/get_user_plans.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/mark_activity_completed.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/sync_offline_plans.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/update_weekend_plan.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ---- Hive boxes
  await Hive.openBox<String>(AppConstants.authBox);
  await Hive.openBox<String>(AppConstants.activitiesBox);
  await Hive.openBox<String>(AppConstants.plansBox);
  await Hive.openBox<String>(AppConstants.favouritesBox);

  // ---- Core ----
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  // ---- Auth ----
  sl.registerFactory(
    () => AuthBloc(
      loginUser: sl(),
      registerUser: sl(),
      logoutUser: sl(),
      getCurrentUser: sl(),
    ),
  );
  sl.registerLazySingleton(() => LoginUser(sl()));
  sl.registerLazySingleton(() => RegisterUser(sl()));
  sl.registerLazySingleton(() => LogoutUser(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(Hive.box<String>(AppConstants.authBox)),
  );

  // ---- Activities ----
  sl.registerFactory(
    () => ActivityBloc(
      getActivities: sl(),
      getFavouriteIds: sl(),
      filterRecommendations: sl(),
      createCustomActivity: sl(),
      updateCustomActivity: sl(),
      deleteCustomActivity: sl(),
      toggleFavourite: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetActivities(sl()));
  sl.registerLazySingleton(() => FilterRecommendations());
  sl.registerLazySingleton(() => CreateCustomActivity(sl()));
  sl.registerLazySingleton(() => UpdateCustomActivity(sl()));
  sl.registerLazySingleton(() => DeleteCustomActivity(sl()));
  sl.registerLazySingleton(() => ToggleFavourite(sl()));
  sl.registerLazySingleton(() => GetFavouriteIds(sl()));
  sl.registerLazySingleton(() => SyncOfflineActivities(sl()));
  sl.registerLazySingleton<ActivityRepository>(
    () => ActivityRepositoryImpl(remote: sl(), local: sl(), network: sl()),
  );
  sl.registerLazySingleton<ActivityRemoteDataSource>(
    () => ActivityRemoteDataSourceImpl(FirebaseFirestore.instance),
  );
  sl.registerLazySingleton<ActivityLocalDataSource>(
    () => ActivityLocalDataSourceImpl(
      activitiesBox: Hive.box<String>(AppConstants.activitiesBox),
      favouritesBox: Hive.box<String>(AppConstants.favouritesBox),
    ),
  );

  // ---- Planner ----
  sl.registerFactory(
    () => PlannerBloc(
      getUserPlans: sl(),
      createWeekendPlan: sl(),
      updateWeekendPlan: sl(),
      deleteWeekendPlan: sl(),
      markActivityCompleted: sl(),
      syncOfflinePlans: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetUserPlans(sl()));
  sl.registerLazySingleton(() => CreateWeekendPlan(sl()));
  sl.registerLazySingleton(() => UpdateWeekendPlan(sl()));
  sl.registerLazySingleton(() => DeleteWeekendPlan(sl()));
  sl.registerLazySingleton(() => MarkActivityCompleted(sl()));
  sl.registerLazySingleton(() => SyncOfflinePlans(sl()));
  sl.registerLazySingleton<PlanRepository>(
    () => PlanRepositoryImpl(remote: sl(), local: sl(), network: sl()),
  );
  sl.registerLazySingleton<PlanRemoteDataSource>(
    () => PlanRemoteDataSourceImpl(FirebaseFirestore.instance),
  );
  sl.registerLazySingleton<PlanLocalDataSource>(
    () => PlanLocalDataSourceImpl(Hive.box<String>(AppConstants.plansBox)),
  );
}

// Future<void> init() async {
//   // Hive boxes
//   await Hive.openBox<String>(AppConstants.authBox);
//   await Hive.openBox<String>(AppConstants.activitiesBox);
//   await Hive.openBox<String>(AppConstants.plansBox);
//   await Hive.openBox<String>(AppConstants.favouritesBox);

//   // core
//   sl.registerLazySingleton(() => Connectivity());
//   sl.registerLazySingleton(() => NetworkInfoImpl(sl()));

//   // Auth
//   sl.registerFactory(
//     () => AuthBloc(
//       loginUser: sl(),
//       registerUser: sl(),
//       logoutUser: sl(),
//       getCurrentUser: sl(),
//     ),
//   );

//   sl.registerLazySingleton(() => LoginUser(sl()));
//   sl.registerLazySingleton(() => RegisterUser(sl()));
//   sl.registerLazySingleton(() => LogoutUser(sl()));
//   sl.registerLazySingleton(() => GetCurrentUser(sl()));
//   sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
//   sl.registerLazySingleton<AuthLocalDataSource>(
//     () => AuthLocalDataSourceImpl(Hive.box<String>(AppConstants.authBox)),
//   );

//   // activities
//   sl.registerLazySingleton(() => GetActivities(sl()));
//   sl.registerLazySingleton(() => FilterRecommendations());
//   sl.registerLazySingleton(() => CreateCustomActivity(sl()));
//   sl.registerLazySingleton(() => UpdateCustomActivity(sl()));
//   sl.registerLazySingleton(() => DeleteCustomActivity(sl()));
//   sl.registerLazySingleton(() => ToggleFavourite(sl()));
//   sl.registerLazySingleton(() => GetFavouriteIds(sl()));
//   sl.registerLazySingleton(() => SyncOfflineActivities(sl()));
//   sl.registerLazySingleton<ActivityRepository>(
//     () => ActivityRepositoryImpl(remote: sl(), local: sl(), network: sl()),
//   );
//   sl.registerLazySingleton<ActivityRemoteDataSource>(
//     () => ActivityRemoteDataSourceImpl(FirebaseFirestore.instance),
//   );
//   sl.registerLazySingleton<ActivityLocalDataSource>(
//     () => ActivityLocalDataSourceImpl(
//       activitiesBox: Hive.box<String>(AppConstants.activitiesBox),
//       favouritesBox: Hive.box<String>(AppConstants.favouritesBox),
//     ),
//   );
// }
