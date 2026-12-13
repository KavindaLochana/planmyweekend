import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:planmyweekend/app_shell.dart';
import 'package:planmyweekend/core/constants/app_theme.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:planmyweekend/feature/auth/presentation/pages/login_page.dart';
import 'package:planmyweekend/feature/planner/presentation/bloc/planner_bloc.dart';
import 'di_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase not initialised: $e');
  }

  await di.init();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => di.sl<AuthBloc>()..add(const AppStartedEvent()),
        ),
        BlocProvider(create: (_) => di.sl<ActivityBloc>()),
        BlocProvider(create: (_) => di.sl<PlannerBloc>()),
      ],
      child: const PlanMyWeekendApp(),
    ),
  );
}

class PlanMyWeekendApp extends StatelessWidget {
  const PlanMyWeekendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlanMyWeekend',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: BlocListener<AuthBloc, AuthState>(
        // Load data after login, clear it after logout.
        listener: (context, state) {
          final activities = context.read<ActivityBloc>();
          if (state is Authenticated) {
            activities.add(LoadActivitiesEvent(state.user.uid));
            context.read<PlannerBloc>().add(LoadPlansEvent(state.user.uid));
          } else if (state is Unauthenticated) {
            activities.add(const ClearActivitiesEvent());
            context.read<PlannerBloc>().add(const ClearPlansEvent());
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) return const AppShell();
            if (state is AuthInitial) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}
