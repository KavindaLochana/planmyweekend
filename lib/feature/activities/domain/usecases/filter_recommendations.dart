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

/// Pure in-memory search + Smart Recommend filtering (works offline).
class FilterRecommendations
    implements UseCase<List<ActivityEntity>, FilterParams> {
  @override
  Future<Either<Failure, List<ActivityEntity>>> call(FilterParams param) async {
    final q = param.query?.trim().toLowerCase() ?? '';
    final result = param.activities.where((a) {
      if (param.category != null &&
          param.category != 'All' &&
          a.category != param.category) {
        return false;
      }
      if (param.maxBudgetLkr != null &&
          a.estimatedCostLkr > param.maxBudgetLkr!) {
        return false;
      }
      if (param.maxDurationMinutes != null &&
          a.durationMinutes > param.maxDurationMinutes!) {
        return false;
      }
      if (q.isNotEmpty &&
          !(a.title.toLowerCase().contains(q) ||
              a.description.toLowerCase().contains(q) ||
              a.locationName.toLowerCase().contains(q))) {
        return false;
      }
      return true;
    }).toList();
    return Right(result);
  }
}
