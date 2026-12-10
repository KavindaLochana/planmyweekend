import 'package:dartz/dartz.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/feature/planner/domain/entities/plan_list_result.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';

abstract class PlanRepository {
  Future<Either<Failure, PlanListResult>> getPlans(String userId);
  Future<Either<Failure, WeekendPlanEntity>> createPlan(WeekendPlanEntity plan);
  Future<Either<Failure, WeekendPlanEntity>> updatePlan(WeekendPlanEntity plan);
  Future<Either<Failure, Unit>> deletePlan(String planId);
  Future<Either<Failure, int>> syncOfflinePlans(String userId);
}
