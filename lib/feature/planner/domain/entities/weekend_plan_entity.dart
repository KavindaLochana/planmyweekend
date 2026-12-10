import 'package:equatable/equatable.dart';
import 'package:planmyweekend/feature/planner/domain/entities/budget_summary_entity.dart';
import 'scheduled_activity_entity.dart';

class PlanStatus {
  PlanStatus._();
  static const draft = 'draft';
  static const upcoming = 'upcoming';
  static const completed = 'completed';
  static const all = [draft, upcoming, completed];
}

class WeekendPlanEntity extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String dayType; // "Saturday" | "Sunday"
  /// Date only. Always create with DateTime.utc(y, m, d) to avoid
  /// time-zone off-by-one errors when it round-trips through JSON.
  final DateTime planDate;
  final String status; // PlanStatus.*
  final double totalBudgetLkr;
  final double extraFoodCostLkr;
  final double transportCostLkr;
  final double otherCostLkr;
  final bool isSynced;
  final DateTime updatedAt;
  final List<ScheduledActivityEntity> scheduledItems;

  const WeekendPlanEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.dayType,
    required this.planDate,
    required this.status,
    required this.totalBudgetLkr,
    this.extraFoodCostLkr = 0,
    this.transportCostLkr = 0,
    this.otherCostLkr = 0,
    this.isSynced = true,
    required this.updatedAt,
    this.scheduledItems = const [],
  });

  BudgetSummaryEntity get budgetSummary => BudgetSummaryEntity.fromPlan(this);

  WeekendPlanEntity copyWith({
    String? title,
    String? dayType,
    DateTime? planDate,
    String? status,
    double? totalBudgetLkr,
    double? extraFoodCostLkr,
    double? transportCostLkr,
    double? otherCostLkr,
    bool? isSynced,
    DateTime? updatedAt,
    List<ScheduledActivityEntity>? scheduledItems,
  }) => WeekendPlanEntity(
    id: id,
    userId: userId,
    title: title ?? this.title,
    dayType: dayType ?? this.dayType,
    planDate: planDate ?? this.planDate,
    status: status ?? this.status,
    totalBudgetLkr: totalBudgetLkr ?? this.totalBudgetLkr,
    extraFoodCostLkr: extraFoodCostLkr ?? this.extraFoodCostLkr,
    transportCostLkr: transportCostLkr ?? this.transportCostLkr,
    otherCostLkr: otherCostLkr ?? this.otherCostLkr,
    isSynced: isSynced ?? this.isSynced,
    updatedAt: updatedAt ?? this.updatedAt,
    scheduledItems: scheduledItems ?? this.scheduledItems,
  );

  // ---- Pure domain operations (used by use cases / the Bloc) ----

  WeekendPlanEntity addItem(ScheduledActivityEntity item) =>
      copyWith(scheduledItems: [...scheduledItems, item]);

  WeekendPlanEntity removeItem(String itemId) => copyWith(
    scheduledItems: scheduledItems.where((i) => i.itemId != itemId).toList(),
  );

  WeekendPlanEntity updateItem(ScheduledActivityEntity item) => copyWith(
    scheduledItems: [
      for (final i in scheduledItems) i.itemId == item.itemId ? item : i,
    ],
  );

  /// Same index semantics as Flutter's ReorderableListView.onReorder.
  WeekendPlanEntity reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= scheduledItems.length) return this;
    final items = [...scheduledItems];
    var target = newIndex;
    if (target > oldIndex) target -= 1;
    target = target.clamp(0, items.length - 1);
    final moved = items.removeAt(oldIndex);
    items.insert(target, moved);
    return copyWith(scheduledItems: items);
  }

  WeekendPlanEntity toggleItem(
    String itemId,
    bool isCompleted,
    double actualCostLkr,
  ) {
    return copyWith(
      scheduledItems: [
        for (final i in scheduledItems)
          i.itemId == itemId
              ? i.copyWith(
                  isCompleted: isCompleted,
                  actualCostLkr: isCompleted ? actualCostLkr : 0,
                )
              : i,
      ],
    );
  }

  WeekendPlanEntity withExtras({
    required double food,
    required double transport,
    required double other,
  }) => copyWith(
    extraFoodCostLkr: food,
    transportCostLkr: transport,
    otherCostLkr: other,
  );

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    dayType,
    planDate,
    status,
    totalBudgetLkr,
    extraFoodCostLkr,
    transportCostLkr,
    otherCostLkr,
    isSynced,
    updatedAt,
    scheduledItems,
  ];
}
