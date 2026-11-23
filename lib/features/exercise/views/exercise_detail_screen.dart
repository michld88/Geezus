import 'package:flutter/material.dart';

/// STUB — implementasi penuh dikerjakan Orang 2.
class ExerciseDetailScreen extends StatefulWidget {
  final int exerciseId;
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Latihan')),
      body: const Center(child: Text('segera hadir')),
    );
  }
}
