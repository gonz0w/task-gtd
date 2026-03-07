import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TaskGtdApp());
}

class TaskGtdApp extends StatelessWidget {
  const TaskGtdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskGTD',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A90D9)),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('TaskGTD - Loading...'),
        ),
      ),
    );
  }
}
