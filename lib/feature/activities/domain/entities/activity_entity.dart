import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/constants/app_constants.dart';

class ActivityEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String imageUrl;
  final double estimatedCostLkr;
  final int durationMinutes;
  final String locationName;
  final String createdBy; // "system" or a user uid
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const ActivityEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.estimatedCostLkr,
    required this.durationMinutes,
    required this.locationName,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.isSynced,
  });

  bool get isSystem => createdBy == AppConstants.systemCreator;

  ActivityEntity copyWith({
    String? title,
    String? description,
    String? category,
    String? imageUrl,
    double? estimatedCostLkr,
    int? durationMinutes,
    String? locationName,
    DateTime? updatedAt,
    bool? isSynced,
  }) => ActivityEntity(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    imageUrl: imageUrl ?? this.imageUrl,
    estimatedCostLkr: estimatedCostLkr ?? this.estimatedCostLkr,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    locationName: locationName ?? this.locationName,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isSynced: isSynced ?? this.isSynced,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    imageUrl,
    estimatedCostLkr,
    durationMinutes,
    locationName,
    createdBy,
    createdAt,
    updatedAt,
    isSynced,
  ];
}
