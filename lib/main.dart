import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:planmyweekend/feature/auth/presentation/pages/login_page.dart';
import 'di_container.dart' as di;

void main() async {
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase not initialised: $e');
  }

  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlanMyWeekend',
      debugShowCheckedModeBanner: false,

      // home: const Scaffold(
      //   body: Center(child: Text('Welcome to PlanMyWeekend!')),
      // ),
      home: LoginPage(),
    );
  }
}
