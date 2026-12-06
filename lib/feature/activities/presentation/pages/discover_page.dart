// placeholder - plan to replace later
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final name = state is Authenticated ? state.user.name : '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            onPressed: () =>
                context.read<AuthBloc>().add(const LogoutRequestedEvent()),
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
          ),
        ],
      ),
      body: Center(child: Text('Welcome $name!')),
    );
  }
}
