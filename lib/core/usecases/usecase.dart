import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/error/failures.dart';

abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}

class UserIdParams extends Equatable {
  final String userId;

  const UserIdParams(this.userId);

  @override
  List<Object?> get props => [userId];
}
