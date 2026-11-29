import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:planmyweekend/core/network/network_info.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // core
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => NetworkInfoImpl(sl()));
}
