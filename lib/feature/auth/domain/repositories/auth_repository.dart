import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/feature/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login(String email, String password);
  Future<Either<Failure, UserEntity>> register(
    String name,
    String email,
    String password,
  );
  Future<Either<Failure, Unit>> logout();
  Future<Either<Failure, UserEntity?>> getCurrentUser();
}
