import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/repositories/activity_repository.dart';

class ToggleFavouriteParams extends Equatable {
  final String userId;
  final String activityId;

  const ToggleFavouriteParams({required this.userId, required this.activityId});

  @override
  List<Object?> get props => [userId, activityId];
}

class ToggleFavourite implements UseCase<Set<String>, ToggleFavouriteParams> {
  final ActivityRepository repository;

  ToggleFavourite(this.repository);

  @override
  Future<Either<Failure, Set<String>>> call(ToggleFavouriteParams p) =>
      repository.toggleFavourite(p.userId, p.activityId);
}
