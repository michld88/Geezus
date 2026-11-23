import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../models/workout_run.dart';

/// Form tambah DAN ubah catatan lari.
/// Modul III: validator + controller. Modul VI: Hive add/putAt.
class AddRunScreen extends StatefulWidget {
  final WorkoutRun? existingRun; // null = mode tambah
  final int? index;              // null = mode tambah

  const AddRunScreen({super.key, this.existingRun, this.index});

  @override
  State<AddRunScreen> createState() => _AddRunScreenState();
}

class _AddRunScreenState extends State<AddRunScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _distCtrl    = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _stepsCtrl   = TextEditingController();

  String? _selectedType;

  static const _workoutTypes = [
    'Easy Run',
    'Interval',
    'Tempo Run',
    'Long Run',
    'Recovery',
    'Hill Run',
  ];

  @override
  void initState() {
    super.initState();
    // Mode ubah: isi controller dari data yang ada
    if (widget.existingRun != null) {
      final run = widget.existingRun!;
      _distCtrl.text     = run.distanceKm.toString();
      _durationCtrl.text = (run.durationSec ~/ 60).toString();
      _stepsCtrl.text    = run.steps.toString();
      _selectedType      = run.workoutType;
    }
  }

  @override
  void dispose() {
    _distCtrl.dispose();
    _durationCtrl.dispose();
    _stepsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // 1. Validasi
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jenis latihan terlebih dahulu')),
      );
      return;
    }

    final dist     = double.parse(_distCtrl.text);
    final durMin   = int.parse(_durationCtrl.text);
    final steps    = int.parse(_stepsCtrl.text);
    final durSec   = durMin * 60;

    final box = Hive.box<WorkoutRun>(kRunsBox);

    if (widget.existingRun == null) {
      // 2a. Mode tambah — C(reate)
      final run = WorkoutRun(
        id:           DateTime.now().millisecondsSinceEpoch.toString(),
        date:         DateTime.now(),
        distanceKm:   dist,
        durationSec:  durSec,
        steps:        steps,
        workoutType:  _selectedType!,
      );
      await box.add(run);
    } else {
      // 2b. Mode ubah — U(pdate)
      final run = WorkoutRun(
        id:           widget.existingRun!.id,
        date:         widget.existingRun!.date,
        distanceKm:   dist,
        durationSec:  durSec,
        steps:        steps,
        workoutType:  _selectedType!,
      );
      await box.putAt(widget.index!, run);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil disimpan')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingRun != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Lari' : 'Tambah Lari'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Jarak — Modul II-17 & III
              AppTextField(
                label: 'Jarak (km)',
                hint: 'Contoh: 5.5',
                icon: Icons.straighten,
                controller: _distCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Wajib diisi';
                  final v = double.tryParse(val);
                  if (v == null || v <= 0) return 'Harus lebih dari 0';
                  if (v > 100) return 'Maks 100 km';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Durasi
              AppTextField(
                label: 'Durasi (menit)',
                hint: 'Contoh: 30',
                icon: Icons.timer,
                controller: _durationCtrl,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Wajib diisi';
                  final v = int.tryParse(val);
                  if (v == null || v <= 0) return 'Harus lebih dari 0';
                  if (v > 600) return 'Maks 600 menit';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Langkah
              AppTextField(
                label: 'Langkah',
                hint: 'Contoh: 5000',
                icon: Icons.directions_walk,
                controller: _stepsCtrl,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Wajib diisi';
                  final v = int.tryParse(val);
                  if (v == null || v < 0) return 'Tidak boleh negatif';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Jenis latihan — DropdownButtonFormField
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Jenis Latihan',
                  prefixIcon: Icon(Icons.fitness_center, color: AppColors.textMuted),
                ),
                dropdownColor: AppColors.surface,
                style: const TextStyle(color: AppColors.textMain),
                items: _workoutTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedType = val),
                validator: (val) => val == null ? 'Wajib dipilih' : null,
              ),
              const SizedBox(height: 32),

              AppButton(label: 'Simpan', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
