import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/exceptions.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/feature/auth/data/datasources/auth_local_data_source.dart';
import 'package:planmyweekend/feature/auth/domain/entities/user_entity.dart';
import 'package:planmyweekend/feature/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;
  AuthRepositoryImpl(this.localDataSource);

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  Future<Either<Failure, UserEntity?>> getCurrentUser() =>
      _guard<UserEntity?>(() => localDataSource.getCurrentUser());

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) =>
      _guard(() => localDataSource.login(email, password));

  @override
  Future<Either<Failure, Unit>> logout() => _guard(() async {
    await localDataSource.logout();
    return unit;
  });

  @override
  Future<Either<Failure, UserEntity>> register(
    String name,
    String email,
    String password,
  ) => _guard(() => localDataSource.register(name, email, password));
}
