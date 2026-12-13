import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/core/utils/duration_formatter.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/activities/presentation/pages/activity_form_page.dart';
import 'package:planmyweekend/feature/activities/presentation/widgets/activity_card.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';

class MyActivitiesPage extends StatelessWidget {
  const MyActivitiesPage({super.key});

  Future<void> _confirmDelete(BuildContext context, ActivityEntity a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete activity?'),
        content: Text('"${a.title}" will be removed.'),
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
      context.read<ActivityBloc>().add(DeleteCustomActivityEvent(a.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc>().state;
    final userId = auth is Authenticated ? auth.user.uid : '';

    return Scaffold(
      appBar: AppBar(title: const Text('My Activities')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New activity'),
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ActivityFormPage())),
      ),
      body: BlocBuilder<ActivityBloc, ActivityState>(
        buildWhen: (_, curr) => curr is ActivitiesLoaded,
        builder: (context, state) {
          if (state is! ActivitiesLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final mine = state.allActivities
              .where((a) => !a.isSystem && a.createdBy == userId)
              .toList();
          if (mine.isEmpty) {
            return const Center(
              child: Text('You have not created any activities yet.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: mine.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final a = mine[i];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: ActivityImage(url: a.imageUrl, height: 64),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${a.category} · ${DurationFormatter.format(a.durationMinutes)} · ${CurrencyFormatter.format(a.estimatedCostLkr)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (!a.isSynced)
                              const Text(
                                'Pending sync',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ActivityFormPage(existing: a),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.error,
                        ),
                        onPressed: () => _confirmDelete(context, a),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
