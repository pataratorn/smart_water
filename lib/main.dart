import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/homepage.dart';
import 'pages/history.dart';
import 'pages/dataone.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://iufvmtyviivbbxnzewar.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml1ZnZtdHl2aWl2YmJ4bnpld2FyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgxNzU0MTgsImV4cCI6MjA5Mzc1MTQxOH0.qo1qT83vVZ8GMtFQezEtZSLN9yXmGYQAGfFsacGSkqg',
  );

  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      initialRoute: '/home',

      routes: {
        '/home': (context) => const HomePage(),
        '/data': (context) => const DataOnePage(),
        '/history': (context) => const HistoryPage(),
      },
    );
  }
}
