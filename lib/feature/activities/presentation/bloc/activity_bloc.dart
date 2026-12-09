import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/create_custom_activity.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/delete_custom_activity.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/filter_recommendations.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/get_activities.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/get_favourite_ids.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/toggle_favourite.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/update_custom_activity.dart';

part 'activity_event.dart';
part 'activity_state.dart';

class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final GetActivities getActivities;
  final GetFavouriteIds getFavouriteIds;
  final FilterRecommendations filterRecommendations;
  final CreateCustomActivity createCustomActivity;
  final UpdateCustomActivity updateCustomActivity;
  final DeleteCustomActivity deleteCustomActivity;
  final ToggleFavourite toggleFavourite;

  // Working copy of the data; every emitted state gets fresh copies.
  String _userId = '';
  List<ActivityEntity> _all = [];
  Set<String> _favourites = {};
  bool _isOffline = false;
  String? _query;
  String? _category;
  double? _maxBudget;
  int? _maxDuration;

  ActivityBloc({
    required this.getActivities,
    required this.getFavouriteIds,
    required this.filterRecommendations,
    required this.createCustomActivity,
    required this.updateCustomActivity,
    required this.deleteCustomActivity,
    required this.toggleFavourite,
  }) : super(ActivityInitial()) {
    on<LoadActivitiesEvent>(_onLoad);
    on<SearchAndFilterActivitiesEvent>(_onFilter);
    on<CreateCustomActivityEvent>(_onCreate);
    on<UpdateCustomActivityEvent>(_onUpdate);
    on<DeleteCustomActivityEvent>(_onDelete);
    on<ToggleFavouriteActivityEvent>(_onToggleFavourite);
    on<ClearActivitiesEvent>(_onClear);
  }

  Future<void> _onLoad(
    LoadActivitiesEvent event,
    Emitter<ActivityState> emit,
  ) async {
    _userId = event.userId;
    if (_all.isEmpty) emit(const ActivityLoading());

    final activities = await getActivities(UserIdParams(_userId));
    final favourites = await getFavouriteIds(UserIdParams(_userId));

    final failure = activities.fold<String?>((f) => f.message, (r) {
      _all = List.of(r.activities);
      _isOffline = r.isOffline;
      return null;
    });
    if (failure != null) return _fail(failure, emit);

    favourites.fold((_) {}, (ids) => _favourites = Set.of(ids));
    await _emitLoaded(emit);
  }

  Future<void> _emitLoaded(Emitter<ActivityState> emit) async {
    final result = await filterRecommendations(
      FilterParams(
        activities: _all,
        query: _query,
        category: _category,
        maxBudgetLkr: _maxBudget,
        maxDurationMinutes: _maxDuration,
      ),
    );
    emit(
      ActivitiesLoaded(
        allActivities: List.of(_all),
        filteredActivities: result.getOrElse(() => List.of(_all)),
        favouriteIds: Set.of(_favourites),
        isOffline: _isOffline,
        query: _query,
        category: _category,
        maxBudgetLkr: _maxBudget,
        maxDurationMinutes: _maxDuration,
      ),
    );
  }

  /// Emits a one-off message, then returns to the loaded list.
  Future<void> _fail(String message, Emitter<ActivityState> emit) async {
    emit(ActivityError(message));
    if (_all.isNotEmpty) await _emitLoaded(emit);
  }

  Future<void> _onFilter(
    SearchAndFilterActivitiesEvent event,
    Emitter<ActivityState> emit,
  ) async {
    _query = event.query;
    _category = event.category;
    _maxBudget = event.maxBudgetLkr;
    _maxDuration = event.maxDurationMinutes;
    await _emitLoaded(emit);
  }

  Future<void> _onCreate(
    CreateCustomActivityEvent event,
    Emitter<ActivityState> emit,
  ) async {
    final result = await createCustomActivity(event.activity);
    await _applySaved(result, 'Activity created', emit);
  }

  Future<void> _applySaved(
    Either<dynamic, ActivityEntity> result,
    String ok,
    Emitter<ActivityState> emit,
  ) async {
    final saved = result.fold<ActivityEntity?>((_) => null, (a) => a);
    if (saved == null) {
      final msg = result.fold<String>((f) => f.message as String, (_) => '');
      return _fail(msg, emit);
    }
    _all = [..._all.where((a) => a.id != saved.id), saved];
    emit(
      ActivityActionSuccess(
        saved.isSynced ? ok : 'Saved offline - will sync when online',
      ),
    );
    await _emitLoaded(emit);
  }

  Future<void> _onUpdate(
    UpdateCustomActivityEvent event,
    Emitter<ActivityState> emit,
  ) async {
    final result = await updateCustomActivity(event.activity);
    await _applySaved(result, 'Activity updated', emit);
  }

  Future<void> _onDelete(
    DeleteCustomActivityEvent event,
    Emitter<ActivityState> emit,
  ) async {
    final result = await deleteCustomActivity(event.activityId);
    final msg = result.fold<String?>((f) => f.message, (_) => null);
    if (msg != null) return _fail(msg, emit);

    _all = _all.where((a) => a.id != event.activityId).toList();
    _favourites = Set.of(_favourites)..remove(event.activityId);
    emit(const ActivityActionSuccess('Activity deleted'));
    await _emitLoaded(emit);
  }

  Future<void> _onToggleFavourite(
    ToggleFavouriteActivityEvent event,
    Emitter<ActivityState> emit,
  ) async {
    final result = await toggleFavourite(
      ToggleFavouriteParams(userId: _userId, activityId: event.activityId),
    );
    final msg = result.fold<String?>((f) => f.message, (ids) {
      _favourites = Set.of(ids);
      return null;
    });
    if (msg != null) return _fail(msg, emit);
    await _emitLoaded(emit);
  }

  void _onClear(ClearActivitiesEvent event, Emitter<ActivityState> emit) {
    _userId = '';
    _all = [];
    _favourites = {};
    _isOffline = false;
    _query = _category = null;
    _maxBudget = null;
    _maxDuration = null;
    emit(const ActivityInitial());
  }
}
