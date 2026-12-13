import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planmyweekend/core/widgets/connectivity_sync_listener.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/activities/presentation/pages/discover_page.dart';
import 'package:planmyweekend/feature/activities/presentation/pages/favourites_page.dart';
import 'package:planmyweekend/feature/activities/presentation/pages/my_activities_page.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';
import 'package:planmyweekend/feature/planner/presentation/pages/budget_overview_page.dart';
import 'package:planmyweekend/feature/planner/presentation/pages/my_plans_page.dart';

import 'core/constants/app_colors.dart';

/// Bottom-navigation host. Also shows snackbars for activity results.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = <Widget>[
    DiscoverPage(),
    MyPlansPage(),
    BudgetOverviewPage(),
    FavouritesPage(),
    MyActivitiesPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlannerBloc, PlannerState>(
      listener: (context, state) {
        final ctx = ScaffoldMessenger.of(context);
        if (state is PlannerActionSuccess) {
          ctx
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is PlannerError) {
          ctx
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
        }
      },
      child: BlocListener<ActivityBloc, ActivityState>(
        listener: (context, state) {
          final messenger = ScaffoldMessenger.of(context);
          if (state is ActivityActionSuccess) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is ActivityError) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
          }
        },
        child: ConnectivitySyncListener(
          onReconnected: (context) {
            context.read<PlannerBloc>().add(const SyncOfflinePlansEvent());
            final auth = context.read<AuthBloc>().state;

            if (auth is Authenticated) {
              // pushes pending activity changes then refreshes.
              context.read<ActivityBloc>().add(
                LoadActivitiesEvent(auth.user.uid),
              );
            }
          },
          child: Scaffold(
            body: IndexedStack(index: _index, children: _pages),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Discover',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Plans',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet),
                  label: 'Budget',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Saved',
                ),
                NavigationDestination(
                  icon: Icon(Icons.list_alt_outlined),
                  selectedIcon: Icon(Icons.list_alt),
                  label: 'Mine',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
