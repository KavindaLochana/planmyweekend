// Sample data when the app run for the first time

import 'package:planmyweekend/core/constants/app_constants.dart';
import 'package:planmyweekend/feature/activities/data/models/activity_model.dart';

class ActivitySeed {
  ActivitySeed._();

  static final _date = DateTime.utc(2026, 11, 29, 10);

  static ActivityModel _a(
    String n,
    String title,
    String desc,
    String cat,
    double cost,
    int mins,
    String loc,
  ) => ActivityModel(
    id: 'act_$n',
    title: title,
    description: desc,
    category: cat,
    imageUrl: 'https://picsum.photos/seed/pmw$n/800/500',
    estimatedCostLkr: cost,
    durationMinutes: mins,
    locationName: loc,
    createdBy: AppConstants.systemCreator,
    createdAt: _date,
    updatedAt: _date,
  );

  static List<ActivityModel> get activities => [
    _a(
      '001',
      'Sunset Walk at Galle Face Green',
      'Enjoy an evening walk by the ocean, watch the sunset, and grab local street snacks.',
      'Outdoor',
      500,
      120,
      'Galle Face, Colombo',
    ),
    _a(
      '002',
      'Artisan Coffee Tasting',
      'Sample single-origin coffees and pastries at a cosy specialty café.',
      'Food & Cafes',
      1500,
      60,
      'Colombo 07',
    ),
    _a(
      '003',
      'Open-Air Movie Night',
      'Bring a mat and snacks for an outdoor film screening under the stars.',
      'Entertainment',
      1200,
      180,
      'Colombo 02',
    ),
    _a(
      '004',
      'Fort & Pettah Photography Walk',
      'Capture colonial architecture, colourful markets and street life.',
      'Photography',
      300,
      150,
      'Fort, Colombo',
    ),
    _a(
      '005',
      'Sunrise Yoga by the Sea',
      'A calm beachside yoga session to start the weekend relaxed.',
      'Relaxation',
      1000,
      90,
      'Mount Lavinia',
    ),
    _a(
      '006',
      'Board Game Café Meetup',
      'Play modern board games with friends over drinks and snacks.',
      'Social',
      900,
      180,
      'Colombo 05',
    ),
    _a(
      '007',
      'Bowling & Arcade Session',
      'Two games of bowling followed by arcade fun.',
      'Indoor',
      2200,
      120,
      'Colombo 03',
    ),
    _a(
      '008',
      'Picnic at Viharamahadevi Park',
      'Pack a lunch and enjoy shaded lawns and the lake views.',
      'Outdoor',
      800,
      180,
      'Colombo 07',
    ),
    _a(
      '009',
      'Street Food Crawl in Pettah',
      'Try short eats, kottu and sweet treats from local vendors.',
      'Food & Cafés',
      1100,
      120,
      'Pettah, Colombo',
    ),
    _a(
      '010',
      'Spa & Ayurvedic Massage',
      'Unwind with a traditional Ayurvedic massage.',
      'Relaxation',
      3500,
      90,
      'Colombo 03',
    ),
  ];
}
