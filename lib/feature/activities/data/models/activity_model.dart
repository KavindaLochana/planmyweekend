import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';

class ActivityModel extends ActivityEntity {
  const ActivityModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.imageUrl,
    required super.estimatedCostLkr,
    required super.durationMinutes,
    required super.locationName,
    required super.createdBy,
    required super.createdAt,
    required super.updatedAt,
    super.isSynced,
  });

  factory ActivityModel.fromEntity(ActivityEntity e) => ActivityModel(
    id: e.id,
    title: e.title,
    description: e.description,
    category: e.category,
    imageUrl: e.imageUrl,
    estimatedCostLkr: e.estimatedCostLkr,
    durationMinutes: e.durationMinutes,
    locationName: e.locationName,
    createdBy: e.createdBy,
    createdAt: e.createdAt,
    updatedAt: e.updatedAt,
  );

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    final created = DateTime.parse(json['createdAt'] as String);
    return ActivityModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      category: json['category'] as String,
      imageUrl: (json['imageUrl'] as String?) ?? '',
      estimatedCostLkr: (json['estimatedCostLkr'] as num).toDouble(),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      locationName: (json['locationName'] as String?) ?? '',
      createdBy: json['createdBy'] as String,
      createdAt: created,
      updatedAt: json['updatedAt'] == null
          ? created
          : DateTime.parse(json['updatedAt'] as String),
      isSynced: (json['isSynced'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'imageUrl': imageUrl,
    'estimatedCostLkr': estimatedCostLkr,
    'durationMinutes': durationMinutes,
    'locationName': locationName,
    'createdBy': createdBy,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'isSynced': isSynced,
  };
}
