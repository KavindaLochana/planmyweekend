// activities whether they are came from the offline cache.

import 'package:equatable/equatable.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';

class ActivityListResult extends Equatable {
  final List<ActivityEntity> activities;
  final bool isOffline;

  const ActivityListResult({required this.activities, required this.isOffline});

  @override
  List<Object?> get props => [activities, isOffline];
}
