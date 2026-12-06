class AppConstants {
  AppConstants._();

  // Hive boxes
  static const authBox = 'auth_box';
  static const activitiesBox = 'activities_box';
  static const plansBox = 'plans_box';
  static const favouritesBox = 'favourites_box';

  // Firestore collections
  static const activitiesCollection = 'activities';
  static const plansCollection = 'weekend_plans';
  static const usersCollection = 'users';

  static const systemCreator = 'system';

  static const categories = <String>[
    'Outdoor',
    'Food & Cafes',
    'Entertainment',
    'Photography',
    'Relaxation',
    'Social',
    'Indoor',
  ];
}
