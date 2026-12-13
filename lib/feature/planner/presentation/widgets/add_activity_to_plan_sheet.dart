import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/time_utils.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/planner/domain/entities/scheduled_activity_entity.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';
import 'package:planmyweekend/feature/planner/presentation/pages/create_edit_plan_page.dart';
import 'package:uuid/uuid.dart';

class AddActivityToPlanSheet extends StatefulWidget {
  final ActivityEntity activity;
  final String? planId;
  const AddActivityToPlanSheet({
    super.key,
    required this.activity,
    this.planId,
  });

  static Future<void> show(
    BuildContext context,
    ActivityEntity activity, {
    String? planId,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => AddActivityToPlanSheet(activity: activity, planId: planId),
  );

  @override
  State<AddActivityToPlanSheet> createState() => _AddActivityToPlanSheetState();
}

class _AddActivityToPlanSheetState extends State<AddActivityToPlanSheet> {
  String? _planId;
  TimeOfDay? _pickedTime;
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    _planId = widget.planId;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  // next free slot is end of the last time
  TimeOfDay _suggest(WeekendPlanEntity plan) {
    if (plan.scheduledItems.isEmpty)
      return const TimeOfDay(hour: 10, minute: 0);
    final end = plan.scheduledItems
        .map((i) => TimeUtils.toMinutes(i.startTime) + i.durationMinutes)
        .reduce((a, b) => a > b ? a : b);
    return TimeUtils.fromMinutes(end.clamp(0, 23 * 60).toInt());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: BlocBuilder<PlannerBloc, PlannerState>(
        buildWhen: (_, c) => c is PlansLoaded,
        builder: (context, state) {
          final plans = state is PlansLoaded
              ? state.plans
                    .where((p) => p.status != PlanStatus.completed)
                    .toList()
              : <WeekendPlanEntity>[];

          if (plans.isEmpty) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Create a weekend plan first, then add activities.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CreateEditPlanPage(),
                      ),
                    );
                  },
                  child: const Text('Create a plan'),
                ),
              ],
            );
          }

          final selected = plans.firstWhere(
            (p) => p.id == (_planId ?? plans.first.id),
            orElse: () => plans.first,
          );
          final time = _pickedTime ?? _suggest(selected);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add "${widget.activity.title}"',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (widget.planId == null) ...[
                const SizedBox(height: 12),
                const Text('Weekend plan'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in plans)
                      ChoiceChip(
                        label: Text(
                          '${p.title} · ${DateFormat('d MMM').format(p.planDate)}',
                        ),
                        selected: p.id == selected.id,
                        onSelected: (_) => setState(() {
                          _planId = p.id;
                          _pickedTime = null;
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.schedule),
                label: Text('Start time: ${TimeUtils.format(time)}'),
                onPressed: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (t != null) setState(() => _pickedTime = t);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () {
                    final a = widget.activity;
                    context.read<PlannerBloc>().add(
                      AddScheduledItemEvent(
                        selected.id,
                        ScheduledActivityEntity(
                          itemId: const Uuid().v4(),
                          activityId: a.id,
                          title: a.title,
                          category: a.category,
                          startTime: TimeUtils.format(time),
                          durationMinutes: a.durationMinutes,
                          estimatedCostLkr: a.estimatedCostLkr,
                          notes: _notes.text.trim(),
                        ),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Add to plan'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
