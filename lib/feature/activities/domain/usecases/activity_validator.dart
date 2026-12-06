import 'package:planmyweekend/core/constants/app_constants.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';

class ActivityValidator {
  ActivityValidator._();

  static String? validate(ActivityEntity entity) {
    if (entity.title.trim().isEmpty) return 'Title is required';
    if (entity.estimatedCostLkr < 0) return 'Cost must be 0 or more';
    if (entity.durationMinutes <= 0) return 'Duration must be greater than 0';

    if (!AppConstants.categories.contains(entity.category)) {
      return 'Select a valid category';
    }
    return null;
  }
}
