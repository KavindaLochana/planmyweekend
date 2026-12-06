import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:planmyweekend/core/constants/app_constants.dart';
import 'package:planmyweekend/core/network/network_info.dart';
import 'package:planmyweekend/feature/auth/data/datasources/auth_local_data_source.dart';
import 'package:planmyweekend/feature/auth/data/repositories/auth_repository_impl.dart';
import 'package:planmyweekend/feature/auth/domain/repositories/auth_repository.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/get_current_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/login_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/logout_user.dart';
import 'package:planmyweekend/feature/auth/domain/usecases/register_user.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Hive boxes
  await Hive.openBox<String>(AppConstants.authBox);
  await Hive.openBox<String>(AppConstants.activitiesBox);
  await Hive.openBox<String>(AppConstants.plansBox);
  await Hive.openBox<String>(AppConstants.favouritesBox);

  // core
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => NetworkInfoImpl(sl()));

  // Auth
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
}
