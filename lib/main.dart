import 'package:flutter/material.dart';
import 'package:planmyweekend/feature/auth/presentation/pages/login_page.dart';

void main() {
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
