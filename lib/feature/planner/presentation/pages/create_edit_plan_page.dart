import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/core/utils/time_utils.dart';
import 'package:planmyweekend/core/widgets/weekend_plan_timeline.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:planmyweekend/feature/planner/domain/entities/scheduled_activity_entity.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';
import 'package:planmyweekend/feature/planner/presentation/widgets/add_activity_to_plan_sheet.dart';
import 'package:uuid/uuid.dart';

class CreateEditPlanPage extends StatefulWidget {
  final WeekendPlanEntity? existing;
  const CreateEditPlanPage({super.key, this.existing});

  @override
  State<CreateEditPlanPage> createState() => _CreateEditPlanPageState();
}

class _CreateEditPlanPageState extends State<CreateEditPlanPage> {
  final _formKey = GlobalKey<FormState>();
  late final String _planId;
  late final TextEditingController _title;
  late final TextEditingController _budget;
  late DateTime _date; // date only, UTC
  late String _status;
  bool _saving = false;
  late bool _closeOnSave;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _planId = e?.id ?? 'plan_${const Uuid().v4()}';
    _title = TextEditingController(text: e?.title ?? '');
    _budget = TextEditingController(
      text: e == null ? '' : e.totalBudgetLkr.toStringAsFixed(0),
    )..addListener(() => setState(() {}));
    _date = e?.planDate ?? _nextWeekend(DateTime.now());
    _status = e?.status ?? PlanStatus.upcoming;
    _closeOnSave = e != null;
  }

  @override
  void dispose() {
    _title.dispose();
    _budget.dispose();
    super.dispose();
  }

  static DateTime _nextWeekend(DateTime from) {
    var d = DateTime.utc(from.year, from.month, from.day);
    while (d.weekday != DateTime.saturday && d.weekday != DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  String get _dayName =>
      _date.weekday == DateTime.saturday ? 'Saturday' : 'Sunday';

  void _moveToDay(String day) {
    final target = day == 'Saturday' ? DateTime.saturday : DateTime.sunday;
    var d = _date;
    do {
      d = d.add(const Duration(days: 1));
    } while (d.weekday != target);
    setState(() => _date = d);
  }

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      selectableDayPredicate: (d) =>
          d.weekday == DateTime.saturday || d.weekday == DateTime.sunday,
    );
    if (p != null) setState(() => _date = DateTime.utc(p.year, p.month, p.day));
  }

  WeekendPlanEntity? _currentPlan(BuildContext context) {
    final s = context.read<PlannerBloc>().state;
    return s is PlansLoaded
        ? s.plans.where((p) => p.id == _planId).firstOrNull
        : null;
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthBloc>().state;
    if (auth is! Authenticated) return;

    final budget = double.parse(_budget.text.trim());
    final existing = _currentPlan(context);
    final plan = existing == null
        ? WeekendPlanEntity(
            id: _planId,
            userId: auth.user.uid,
            title: _title.text.trim(),
            dayType: _dayName,
            planDate: _date,
            status: _status,
            totalBudgetLkr: budget,
            updatedAt: DateTime.now().toUtc(),
          )
        : existing.copyWith(
            title: _title.text.trim(),
            dayType: _dayName,
            planDate: _date,
            status: existing.status == PlanStatus.completed
                ? PlanStatus.completed
                : _status,
            totalBudgetLkr: budget,
          );

    _saving = true;
    context.read<PlannerBloc>().add(
      existing == null ? CreatePlanEvent(plan) : UpdatePlanEvent(plan),
    );
  }

  Future<void> _addActivity(BuildContext context) async {
    final s = context.read<ActivityBloc>().state;
    final all = s is ActivitiesLoaded ? s.allActivities : const [];
    final picked = await showModalBottomSheet<dynamic>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final a in all)
              ListTile(
                title: Text(a.title),
                subtitle: Text(
                  '${a.category} · ${CurrencyFormatter.format(a.estimatedCostLkr)}',
                ),
                onTap: () => Navigator.pop(ctx, a),
              ),
          ],
        ),
      ),
    );
    if (picked != null && context.mounted) {
      AddActivityToPlanSheet.show(context, picked, planId: _planId);
    }
  }

  Future<double?> _askActualCost(
    BuildContext context,
    ScheduledActivityEntity item,
  ) {
    final c = TextEditingController(
      text: item.estimatedCostLkr.toStringAsFixed(0),
    );
    return showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Actual cost (LKR)'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            helperText:
                'Estimated ${CurrencyFormatter.format(item.estimatedCostLkr)}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final v = double.tryParse(c.text.trim());
              if (v != null && v >= 0) Navigator.pop(ctx, v);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _editItem(
    BuildContext context,
    WeekendPlanEntity plan,
    ScheduledActivityEntity item,
  ) async {
    var time = TimeUtils.parse(item.startTime);
    final notes = TextEditingController(text: item.notes);
    final bloc = context.read<PlannerBloc>();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(item.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.schedule),
                label: Text('Start: ${TimeUtils.format(time)}'),
                onPressed: () async {
                  final t = await showTimePicker(
                    context: ctx,
                    initialTime: time,
                  );
                  if (t != null) setLocal(() => time = t);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notes,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                bloc.add(UpdatePlanEvent(plan.removeItem(item.itemId)));
                Navigator.pop(ctx);
              },
              child: const Text(
                'Remove',
                style: TextStyle(color: AppColors.error),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                bloc.add(
                  UpdatePlanEvent(
                    plan.updateItem(
                      item.copyWith(
                        startTime: TimeUtils.format(time),
                        notes: notes.text.trim(),
                      ),
                    ),
                  ),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    notes.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PlannerBloc>();

    return BlocConsumer<PlannerBloc, PlannerState>(
      listener: (context, state) {
        if (!_saving) return;
        if (state is PlannerActionSuccess) {
          _saving = false;
          if (_closeOnSave) {
            Navigator.of(context).pop();
          } else {
            setState(() => _closeOnSave = true); // created; keep editing
          }
        } else if (state is PlannerError) {
          _saving = false;
        }
      },
      buildWhen: (_, c) => c is PlansLoaded,
      builder: (context, state) {
        final plan = state is PlansLoaded
            ? state.plans.where((p) => p.id == _planId).firstOrNull
            : null;
        final budget = double.tryParse(_budget.text.trim()) ?? 0;
        final planned = plan?.budgetSummary.estimatedTotalLkr ?? 0;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.existing == null ? 'New plan' : 'Edit plan'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _title,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Plan title',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Title is required'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'Saturday',
                            label: Text('Saturday'),
                          ),
                          ButtonSegment(value: 'Sunday', label: Text('Sunday')),
                        ],
                        selected: {_dayName},
                        onSelectionChanged: (s) => _moveToDay(s.first),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            DateFormat('EEE, d MMM yyyy').format(_date),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _budget,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Weekend budget (LKR)',
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n <= 0)
                            return 'Enter a budget above 0';
                          return null;
                        },
                      ),
                      if (plan?.status != PlanStatus.completed) ...[
                        const SizedBox(height: 16),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: PlanStatus.draft,
                              label: Text('Draft'),
                            ),
                            ButtonSegment(
                              value: PlanStatus.upcoming,
                              label: Text('Upcoming'),
                            ),
                          ],
                          selected: {
                            _status == PlanStatus.draft
                                ? PlanStatus.draft
                                : PlanStatus.upcoming,
                          },
                          onSelectionChanged: (s) =>
                              setState(() => _status = s.first),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _BudgetBar(budget: budget, planned: planned),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Itinerary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (plan != null)
                      TextButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Add activity'),
                        onPressed: () => _addActivity(context),
                      ),
                  ],
                ),
                if (plan == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Save the plan first, then add activities to its timeline.',
                    ),
                  )
                else if (plan.scheduledItems.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('No activities yet. Tap "Add activity".'),
                  )
                else
                  WeekendPlanTimeline(
                    items: plan.scheduledItems,
                    onReorder: (o, n) =>
                        bloc.add(ReorderScheduledItemsEvent(plan.id, o, n)),
                    onToggleCompleted: (item, done) async {
                      if (!done) {
                        bloc.add(
                          ToggleItemCompletionEvent(
                            plan.id,
                            item.itemId,
                            false,
                            0,
                          ),
                        );
                        return;
                      }
                      final actual = await _askActualCost(context, item);
                      if (actual != null) {
                        bloc.add(
                          ToggleItemCompletionEvent(
                            plan.id,
                            item.itemId,
                            true,
                            actual,
                          ),
                        );
                      }
                    },
                    onTap: (item) => _editItem(context, plan, item),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => _save(context),
                  child: Text(_closeOnSave ? 'Save changes' : 'Save plan'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Live Budget vs Planned vs Remaining bar.
class _BudgetBar extends StatelessWidget {
  final double budget;
  final double planned;
  const _BudgetBar({required this.budget, required this.planned});

  @override
  Widget build(BuildContext context) {
    final ratio = budget > 0 ? planned / budget : 0.0;
    final color = ratio > 1
        ? AppColors.error
        : ratio >= 0.75
        ? AppColors.warning
        : AppColors.success;
    final remaining = budget - planned;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0).toDouble(),
                minHeight: 10,
                color: color,
                backgroundColor: const Color(0xFFE2E8F0),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Budget ${CurrencyFormatter.format(budget)}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Planned ${CurrencyFormatter.format(planned)}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  remaining < 0
                      ? 'Over ${CurrencyFormatter.format(-remaining)}'
                      : 'Left ${CurrencyFormatter.format(remaining)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: remaining < 0 ? AppColors.error : AppColors.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
