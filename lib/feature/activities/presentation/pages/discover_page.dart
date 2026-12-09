// placeholder - plan to replace later
import 'package:dartz/dartz.dart' as drz;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:planmyweekend/core/error/failures.dart';
import 'package:planmyweekend/core/usecases/usecase.dart';
import 'package:planmyweekend/core/utils/currency_formatter.dart';
import 'package:planmyweekend/di_container.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_list_result.dart';
import 'package:planmyweekend/feature/activities/domain/usecases/get_activities.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';

// temp screen to check if the lgoic works
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  late Future<drz.Either<Failure, ActivityListResult>> _future;

  String get _userId {
    final s = context.read<AuthBloc>().state;
    return s is Authenticated ? s.user.uid : '';
  }

  @override
  void initState() {
    super.initState();
    _future = sl<GetActivities>()(UserIdParams(_userId));
  }

  void _reload() =>
      setState(() => _future = sl<GetActivities>()(UserIdParams(_userId)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () =>
                context.read<AuthBloc>().add(const LogoutRequestedEvent()),
          ),
        ],
      ),
      body: FutureBuilder<drz.Either<Failure, ActivityListResult>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return snap.data!.fold(
            (f) => Center(child: Text('Error: ${f.message}')),
            (r) => Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  color: r.isOffline ? Colors.amber[200] : Colors.green[100],
                  child: Text(
                    r.isOffline
                        ? 'OFFLINE - cached data (${r.activities.length})'
                        : 'ONLINE - Firestore data (${r.activities.length})',
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final a in r.activities)
                        ListTile(
                          title: Text(a.title),
                          subtitle: Text(
                            '${a.category} · ${a.durationMinutes} min',
                          ),
                          trailing: Text(
                            CurrencyFormatter.format(a.estimatedCostLkr),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
