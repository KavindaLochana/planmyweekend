import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/planner/domain/entities/scheduled_activity_entity.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/create_weekend_plan.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/delete_weekend_plan.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/get_user_plans.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/mark_activity_completed.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/sync_offline_plans.dart';
import 'package:planmyweekend/feature/planner/domain/usecases/update_weekend_plan.dart';

part 'planner_event.dart';
part 'planner_state.dart';

class PlannerBloc extends Bloc<PlannerEvent, PlannerState> {
  final GetUserPlans getUserPlans;
  final CreateWeekendPlan createWeekendPlan;
  final UpdateWeekendPlan updateWeekendPlan;
  final DeleteWeekendPlan deleteWeekendPlan;
  final MarkActivityCompleted markActivityCompleted;
  final SyncOfflinePlans syncOfflinePlans;

  String _userId = '';
  List<WeekendPlanEntity> _plans = [];
  bool _isOffline = false;
  bool _hasLoaded = false;

  PlannerBloc({
    required this.getUserPlans,
    required this.createWeekendPlan,
    required this.updateWeekendPlan,
    required this.deleteWeekendPlan,
    required this.markActivityCompleted,
    required this.syncOfflinePlans,
  }) : super(PlannerInitial()) {
    on<LoadPlansEvent>(_onLoad);
    on<CreatePlanEvent>(_onCreate);
    on<UpdatePlanEvent>(_onUpdate);
    on<DeletePlanEvent>(_onDelete);
    on<AddScheduledItemEvent>(_onAddItem);
    on<ReorderScheduledItemsEvent>(_onReorder);
    on<ToggleItemCompletionEvent>(_onToggle);
    on<UpdateExtraExpensesEvent>(_onExtras);
    on<SyncOfflinePlansEvent>(_onSync);
    on<ClearPlansEvent>(_onClear);
  }

  Future<void> _onLoad(LoadPlansEvent e, Emitter<PlannerState> emit) async {
    _userId = e.userId;
    if (!_hasLoaded) emit(const PlannerLoading());
    final error = await _fetch();
    if (error != null) return _fail(error, emit);
    _hasLoaded = true;
    _emitLoaded(emit);
  }

  Future<void> _onCreate(CreatePlanEvent e, Emitter<PlannerState> emit) async {
    _applySaved(await createWeekendPlan(e.plan), 'Plan created', emit);
  }

  Future<void> _onUpdate(UpdatePlanEvent e, Emitter<PlannerState> emit) async {
    _applySaved(await updateWeekendPlan(e.plan), 'Plan updated', emit);
  }

  Future<void> _onDelete(DeletePlanEvent e, Emitter<PlannerState> emit) async {
    final result = await deleteWeekendPlan(e.planId);
    final error = result.fold<String?>((f) => f.message, (_) => null);
    if (error != null) return _fail(error, emit);
    _plans = _plans.where((p) => p.id != e.planId).toList();
    emit(const PlannerActionSuccess('Plan deleted'));
    _emitLoaded(emit);
  }

  Future<void> _onAddItem(
    AddScheduledItemEvent e,
    Emitter<PlannerState> emit,
  ) async {
    final plan = _planById(e.planId);
    if (plan == null) return _fail('Plan not found', emit);
    _applySaved(
      await updateWeekendPlan(plan.addItem(e.item)),
      'Added "${e.item.title}" to ${plan.title}',
      emit,
    );
  }

  /// Items move, but the time slots stay put, so the timeline stays in
  /// chronological order after a drag.
  Future<void> _onReorder(
    ReorderScheduledItemsEvent e,
    Emitter<PlannerState> emit,
  ) async {
    final plan = _planById(e.planId);
    if (plan == null) return _fail('Plan not found', emit);
    final times = plan.scheduledItems.map((i) => i.startTime).toList();
    final moved = plan.reorder(e.oldIndex, e.newIndex);
    final fixed = moved.copyWith(
      scheduledItems: [
        for (var i = 0; i < moved.scheduledItems.length; i++)
          moved.scheduledItems[i].copyWith(startTime: times[i]),
      ],
    );
    _applySaved(await updateWeekendPlan(fixed), null, emit);
  }

  Future<void> _onToggle(
    ToggleItemCompletionEvent e,
    Emitter<PlannerState> emit,
  ) async {
    final plan = _planById(e.planId);
    if (plan == null) return _fail('Plan not found', emit);
    final result = await markActivityCompleted(
      MarkCompletedParams(
        plan: plan,
        itemId: e.itemId,
        isCompleted: e.isCompleted,
        actualCostLkr: e.actualCostLkr,
      ),
    );
    _applySaved(result, null, emit);
  }

  Future<void> _onExtras(
    UpdateExtraExpensesEvent e,
    Emitter<PlannerState> emit,
  ) async {
    final plan = _planById(e.planId);
    if (plan == null) return _fail('Plan not found', emit);
    final updated = plan.withExtras(
      food: e.food,
      transport: e.transport,
      other: e.other,
    );
    _applySaved(await updateWeekendPlan(updated), null, emit);
  }

  Future<void> _onSync(
    SyncOfflinePlansEvent e,
    Emitter<PlannerState> emit,
  ) async {
    if (_userId.isEmpty) return;
    final result = await syncOfflinePlans(UserIdParams(_userId));
    // A network failure is expected while offline - ignore it silently.
    final synced = result.fold<int>((_) => 0, (n) => n);
    if (synced > 0) emit(PlannerActionSuccess('Synced $synced change(s)'));
    final error = await _fetch();
    if (error == null) _emitLoaded(emit);
  }

  void _onClear(ClearPlansEvent e, Emitter<PlannerState> emit) {
    _userId = '';
    _plans = [];
    _isOffline = false;
    _hasLoaded = false;
    emit(const PlannerInitial());
  }

  void _emitLoaded(Emitter<PlannerState> emit) {
    final sorted = List.of(_plans)
      ..sort((a, b) => a.planDate.compareTo(b.planDate));
    emit(
      PlansLoaded(
        plans: sorted,
        pendingSyncCount: sorted.where((p) => !p.isSynced).length,
        isOffline: _isOffline,
      ),
    );
  }

  void _fail(String message, Emitter<PlannerState> emit) {
    emit(PlannerError(message));
    if (_hasLoaded) _emitLoaded(emit);
  }

  Future<String?> _fetch() async {
    final result = await getUserPlans(UserIdParams(_userId));
    return result.fold<String?>((f) => f.message, (r) {
      _plans = List.of(r.plans);
      _isOffline = r.isOffline;
      return null;
    });
  }

  void _applySaved(
    Either<Failure, WeekendPlanEntity> result,
    String? ok,
    Emitter<PlannerState> emit,
  ) {
    WeekendPlanEntity? saved;
    final error = result.fold<String?>((f) => f.message, (p) {
      saved = p;
      return null;
    });
    if (error != null || saved == null)
      return _fail(error ?? 'Save failed', emit);

    _plans = [..._plans.where((p) => p.id != saved!.id), saved!];
    if (ok != null) {
      emit(
        PlannerActionSuccess(
          saved!.isSynced ? ok : 'Saved offline - will sync when online',
        ),
      );
    }
    _emitLoaded(emit);
  }

  WeekendPlanEntity? _planById(String id) =>
      _plans.where((plan) => plan.id == id).firstOrNull;
}
