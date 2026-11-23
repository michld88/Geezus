import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/prefs_service.dart';
import '../features/run/views/run_screen.dart';
import '../features/exercise/views/exercise_screen.dart';
import '../features/lbs/views/nearby_screen.dart';
import '../features/profile/views/profile_screen.dart';

/// Navigasi 4 tab bawah. Modul IV: BottomNavigationBar + setState.
/// Pakai IndexedStack supaya state tab tidak hilang saat pindah tab.
class RootNavigation extends StatefulWidget {
  const RootNavigation({super.key});

  @override
  State<RootNavigation> createState() => _RootNavigationState();
}

class _RootNavigationState extends State<RootNavigation> {
  int _selectedIndex = 0;
  User _user = const User(username: '', name: 'Pengguna', email: '');

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final username = await PrefsService.getUsername() ?? '';
    if (!mounted) return;
    setState(() {
      _user = User(
        username: username,
        name: username.isEmpty ? 'Pengguna' : username,
        email: '',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Susun screens di sini supaya ProfileScreen dapat user terbaru
    final screens = [
      const RunScreen(),
      const ExerciseScreen(),
      const NearbyScreen(),
      ProfileScreen(user: _user),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_run),
            label: 'Run',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Latihan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.place),
            label: 'Nearby',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
