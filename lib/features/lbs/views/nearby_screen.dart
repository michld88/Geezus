import 'package:flutter/material.dart';

/// STUB — implementasi penuh dikerjakan Orang 2.
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby')),
      body: const Center(child: Text('segera hadir')),
    );
  }
}
