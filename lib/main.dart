import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'models/workout_run.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'shared/root_navigation.dart';
import 'features/auth/views/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Modul VI — inisialisasi Hive
  await Hive.initFlutter();
  Hive.registerAdapter(WorkoutRunAdapter());
  await Hive.openBox<WorkoutRun>(kRunsBox);

  // Modul VII — milik Orang 2, cukup dipanggil
  await NotificationService().init();

  runApp(const GeezusApp());
}

class GeezusApp extends StatelessWidget {
  const GeezusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geezus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AuthGate(),
    );
  }
}

/// Memeriksa session sebelum menentukan layar awal.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isChecking = true;
  bool _isLoggedIn  = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final loggedIn = await AuthService.checkSession();
    if (!mounted) return;
    setState(() {
      _isLoggedIn  = loggedIn;
      _isChecking  = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      // SplashScreen sederhana saat memeriksa session
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'GEEZUS',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(),
            ],
          ),
        ),
      );
    }
    if (_isLoggedIn) {
      return const RootNavigation();
    }
    return const LoginScreen();
  }
}
