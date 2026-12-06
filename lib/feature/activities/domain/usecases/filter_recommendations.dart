import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';

class FilterParams extends Equatable {
  final List<ActivityEntity> activities;
  final String? query;
  final String? category; // default null or 'All' - show every category
  final double? maxBudgetLkr;
  final int? maxDurationMinutes;

  const FilterParams({
    required this.activities,
    this.query,
    this.category,
    this.maxBudgetLkr,
    this.maxDurationMinutes,
  });

  @override
  List<Object?> get props => [
    activities,
    query,
    category,
    maxBudgetLkr,
    maxDurationMinutes,
  ];
}

/// pure in memeory offline search + smart recommend filtering
class FilterRecommendations
    implements UseCase<List<ActivityEntity>, FilterParams> {
  @override
  Future<Either<Failure, List<ActivityEntity>>> call(
    FilterParams params,
  ) async {
    final query = params.query?.trim().toLowerCase() ?? '';
    final result = params.activities.where((a) {
      if (params.category != null &&
          params.category != 'All' &&
          a.category != params.category) {
        return false;
      }
      if (params.maxBudgetLkr != null &&
          a.estimatedCostLkr > params.maxBudgetLkr!) {
        return false;
      }
      if (params.maxDurationMinutes != null &&
          a.durationMinutes > params.maxDurationMinutes!) {
        return false;
      }
      if (query.isNotEmpty &&
          !(a.title.toLowerCase().contains(query) ||
              a.description.toLowerCase().contains(query) ||
              a.locationName.toLowerCase().contains(query))) {
        return false;
      }
      return false;
    }).toList();
    return Right(result);
  }
}
