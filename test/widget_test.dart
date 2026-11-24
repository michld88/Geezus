import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geezus/core/theme/app_theme.dart';
import 'package:geezus/core/widgets/app_text_field.dart';
import 'package:geezus/models/workout_run.dart';

void main() {
  // Test 1: Tema ter-render tanpa throw
  testWidgets('AppTheme.light ter-render tanpa throw', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(),
      ),
    );
    // Kalau sampai di sini berarti tidak ada exception
    expect(find.byType(Scaffold), findsOneWidget);
  });

  // Test 2: AppTextField render dengan label
  testWidgets('AppTextField menampilkan label Username', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: AppTextField(label: 'Username'),
          ),
        ),
      ),
    );
    expect(find.text('Username'), findsOneWidget);
  });

  // Test 3: Format pace WorkoutRun 330 detik/km → "5'30\"/km"
  test('WorkoutRun paceText format 330 detik/km', () {
    final run = WorkoutRun(
      id: '1',
      date: DateTime(2024, 1, 1),
      distanceKm: 1.0,
      durationSec: 330, // 330 detik / 1 km = 5'30"
      steps: 500,
      workoutType: 'Easy Run',
    );
    expect(run.paceText, contains("5'30\""));
  });
}
