import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/core/widgets/offline_sync_banner.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:planmyweekend/feature/planner/domain/entities/weekend_plan_entity.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';
import 'package:planmyweekend/feature/planner/presentation/pages/create_edit_plan_page.dart';

class MyPlansPage extends StatefulWidget {
  const MyPlansPage({super.key});

  @override
  State<MyPlansPage> createState() => _MyPlansPageState();
}

class _MyPlansPageState extends State<MyPlansPage> {
  String _status = PlanStatus.upcoming;

  Future<void> _confirmDelete(BuildContext context, WeekendPlanEntity p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete plan?'),
        content: Text('"${p.title}" and its schedule will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<PlannerBloc>().add(DeletePlanEvent(p.id));
    }
  }

  void _openEditor(BuildContext context, [WeekendPlanEntity? plan]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CreateEditPlanPage(existing: plan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final userId = auth is Authenticated ? auth.user.uid : '';
    final bloc = context.read<PlannerBloc>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Plans'),
        actions: [
          BlocBuilder<PlannerBloc, PlannerState>(
            buildWhen: (_, c) => c is PlansLoaded,
            builder: (context, state) {
              final pending = state is PlansLoaded ? state.pendingSyncCount : 0;
              if (pending == 0) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Sync now',
                icon: const Icon(Icons.sync),
                onPressed: () => bloc.add(const SyncOfflinePlansEvent()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New plan'),
        onPressed: () => _openEditor(context),
      ),
      body: BlocBuilder<PlannerBloc, PlannerState>(
        buildWhen: (prev, curr) =>
            curr is PlansLoaded ||
            curr is PlannerLoading ||
            curr is PlannerInitial ||
            (curr is PlannerError && prev is! PlansLoaded),
        builder: (context, state) {
          if (state is PlannerError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => bloc.add(LoadPlansEvent(userId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is! PlansLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final plans = state.plans.where((p) => p.status == _status).toList();

          return Column(
            children: [
              OfflineSyncBanner(
                isOffline: state.isOffline,
                pendingCount: state.pendingSyncCount,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: PlanStatus.upcoming,
                        label: Text('Upcoming'),
                      ),
                      ButtonSegment(
                        value: PlanStatus.draft,
                        label: Text('Draft'),
                      ),
                      ButtonSegment(
                        value: PlanStatus.completed,
                        label: Text('Completed'),
                      ),
                    ],
                    selected: {_status},
                    onSelectionChanged: (s) =>
                        setState(() => _status = s.first),
                  ),
                ),
              ),
              Expanded(
                child: plans.isEmpty
                    ? Center(child: Text('No $_status plans yet.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                        itemCount: plans.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final p = plans[i];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openEditor(context, p),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            p.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        _SyncBadge(synced: p.isSynced),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${DateFormat('EEE, d MMM').format(p.planDate)} · ${p.scheduledItems.length} activities',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${CurrencyFormatter.format(p.budgetSummary.estimatedTotalLkr)} est. of ${CurrencyFormatter.format(p.totalBudgetLkr)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.accentDark,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Edit',
                                          icon: const Icon(Icons.edit_outlined),
                                          onPressed: () =>
                                              _openEditor(context, p),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete',
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: AppColors.error,
                                          ),
                                          onPressed: () =>
                                              _confirmDelete(context, p),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SyncBadge extends StatelessWidget {
  final bool synced;
  const _SyncBadge({required this.synced});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: synced ? const Color(0xFFCCFBF1) : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        synced ? 'Synced' : 'Pending Offline Sync',
        style: TextStyle(
          fontSize: 11,
          color: synced ? AppColors.primaryDark : const Color(0xFF92400E),
        ),
      ),
    );
  }
}
