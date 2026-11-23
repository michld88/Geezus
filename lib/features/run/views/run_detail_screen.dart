import 'package:flutter/material.dart';
import '../../../models/workout_run.dart';

/// STUB — implementasi penuh dikerjakan Orang 2.
class RunDetailScreen extends StatefulWidget {
  final WorkoutRun run;
  const RunDetailScreen({super.key, required this.run});

  @override
  State<RunDetailScreen> createState() => _RunDetailScreenState();
}

class _RunDetailScreenState extends State<RunDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Lari')),
      body: const Center(child: Text('segera hadir')),
    );
  }
}
