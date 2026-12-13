import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/widgets/offline_sync_banner.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/activities/presentation/pages/activity_details_page.dart';
import 'package:planmyweekend/feature/activities/presentation/widgets/activity_card.dart';
import 'package:planmyweekend/feature/activities/presentation/widgets/category_chip_bar.dart';
import 'package:planmyweekend/feature/activities/presentation/widgets/smart_filter_bottom_sheet.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:planmyweekend/feature/planner/presentation/widgets/add_activity_to_plan_sheet.dart';
import 'package:planmyweekend/feature/planner/presentation/widgets/weekend_budget_snapshot.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final name = auth is Authenticated ? auth.user.name : '';
    final userId = auth is Authenticated ? auth.user.uid : '';
    final bloc = context.read<ActivityBloc>();

    return SafeArea(
      child: BlocBuilder<ActivityBloc, ActivityState>(
        buildWhen: (prev, curr) =>
            curr is ActivitiesLoaded ||
            curr is ActivityLoading ||
            curr is ActivityInitial ||
            (curr is ActivityError && prev is! ActivitiesLoaded),
        builder: (context, state) {
          if (state is ActivityError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => bloc.add(LoadActivitiesEvent(userId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is! ActivitiesLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          // final s = state;

          SearchAndFilterActivitiesEvent filter({
            required String? query,
            required String? category,
            required double? budget,
            required int? duration,
          }) => SearchAndFilterActivitiesEvent(
            query: query,
            category: category,
            maxBudgetLkr: budget,
            maxDurationMinutes: duration,
          );

          return Column(
            children: [
              OfflineSyncBanner(isOffline: state.isOffline),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Good to see you'),
                          Text(
                            'Hi, $name',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(Icons.refresh),
                      onPressed: () => bloc.add(LoadActivitiesEvent(userId)),
                    ),
                    IconButton(
                      tooltip: 'Log out',
                      icon: const Icon(Icons.logout),
                      onPressed: () => context.read<AuthBloc>().add(
                        const LogoutRequestedEvent(),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: WeekendBudgetSnapshot(),
                // Container(
                //   width: double.infinity,
                //   padding: const EdgeInsets.all(14),
                //   decoration: BoxDecoration(
                //     color: AppColors.primaryDark,
                //     borderRadius: BorderRadius.circular(16),
                //   ),
                //   child: const Text(
                //     'This weekend: plan activities in the Plans tab to see your budget here.',
                //     style: TextStyle(color: Colors.white, fontSize: 13),
                //   ),
                // ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          hintText: 'Search activities',
                          prefixIcon: Icon(Icons.search),
                          isDense: true,
                        ),
                        onChanged: (v) => bloc.add(
                          filter(
                            query: v,
                            category: state.category,
                            budget: state.maxBudgetLkr,
                            duration: state.maxDurationMinutes,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accentDark,
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.tune, size: 18),
                      label: const Text(
                        'Smart',
                        style: TextStyle(fontSize: 13),
                      ),
                      onPressed: () async {
                        final r = await SmartFilterBottomSheet.show(
                          context,
                          SmartFilter(
                            category: state.category,
                            maxBudgetLkr: state.maxBudgetLkr,
                            maxDurationMinutes: state.maxDurationMinutes,
                          ),
                        );
                        if (r == null) return;
                        bloc.add(
                          filter(
                            query: state.query,
                            category: r.category,
                            budget: r.maxBudgetLkr,
                            duration: r.maxDurationMinutes,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              CategoryChipBar(
                selected: state.category ?? 'All',
                onSelected: (c) => bloc.add(
                  filter(
                    query: state.query,
                    category: c == 'All' ? null : c,
                    budget: state.maxBudgetLkr,
                    duration: state.maxDurationMinutes,
                  ),
                ),
              ),
              Expanded(
                child: state.filteredActivities.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('No activities match your filters'),
                            TextButton(
                              onPressed: () {
                                _search.clear();
                                bloc.add(
                                  const SearchAndFilterActivitiesEvent(),
                                );
                              },
                              child: const Text('Clear filters'),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.filteredActivities.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final a = state.filteredActivities[i];
                          return ActivityCard(
                            activity: a,
                            isFavourite: state.favouriteIds.contains(a.id),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ActivityDetailsPage(activity: a),
                              ),
                            ),
                            onFavouriteTap: () =>
                                bloc.add(ToggleFavouriteActivityEvent(a.id)),
                            onAddToPlan: () =>
                                AddActivityToPlanSheet.show(context, a),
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
