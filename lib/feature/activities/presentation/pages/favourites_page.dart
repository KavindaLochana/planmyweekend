import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planmyweekend/core/widgets/offline_sync_banner.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/activities/presentation/pages/activity_details_page.dart';
import 'package:planmyweekend/feature/activities/presentation/widgets/activity_card.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<ActivityBloc, ActivityState>(
        buildWhen: (_, curr) => curr is ActivitiesLoaded,
        builder: (context, state) {
          if (state is! ActivitiesLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final favs = state.allActivities
              .where((a) => state.favouriteIds.contains(a.id))
              .toList();
          return Column(
            children: [
              OfflineSyncBanner(isOffline: state.isOffline),
              Expanded(
                child: favs.isEmpty
                    ? const Center(
                        child: Text(
                          'No favourites yet. Tap a heart to save one.',
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: favs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final a = favs[i];
                          return ActivityCard(
                            activity: a,
                            isFavourite: true,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ActivityDetailsPage(activity: a),
                              ),
                            ),
                            onFavouriteTap: () => context
                                .read<ActivityBloc>()
                                .add(ToggleFavouriteActivityEvent(a.id)),
                            onAddToPlan: () => ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Add to Plan will work once the planner is built.',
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
