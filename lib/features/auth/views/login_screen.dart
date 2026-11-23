import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../services/auth_service.dart';
import '../../../shared/root_navigation.dart';

/// Layar login. Modul III: StatefulWidget + controller + setState + Form + validator.
/// Modul IV: pushReplacement ke RootNavigation.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _isLoading      = false;
  bool _isLoginFailed  = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // 1. Validasi form
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // 2. Set state loading, hapus status gagal sebelumnya
    setState(() {
      _isLoading     = true;
      _isLoginFailed = false;
    });

    // 3. Panggil AuthService
    final ok = await AuthService.login(_userCtrl.text, _passCtrl.text);

    // 4. Jangan pakai context kalau widget sudah unmount
    if (!mounted) return;

    if (ok) {
      // 5a. Berhasil → ke RootNavigation (pushReplacement agar back tidak balik ke sini)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootNavigation()),
      );
    } else {
      // 5b. Gagal → border merah + SnackBar
      setState(() => _isLoginFailed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username atau password salah')),
      );
    }

    // 6. Matikan loading (kalau masih mounted — gagal login)
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),

                // Logo aplikasi — Modul II-14
                Image.asset(
                  'assets/images/logo_geezus.png',
                  height: 100,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.bolt,
                    size: 80,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),

                // Judul
                const Text(
                  'GEEZUS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Catat lari, capai target',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 48),

                // Field username — Modul II-17 & III
                AppTextField(
                  label: 'Username',
                  hint: 'Masukkan username',
                  icon: Icons.person,
                  controller: _userCtrl,
                  keyboardType: TextInputType.text,
                  hasError: _isLoginFailed,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Username wajib diisi';
                    if (val.trim().length < 4) return 'Min 4 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Field password — Modul II-17 & III
                AppTextField(
                  label: 'Password',
                  hint: 'Masukkan password',
                  icon: Icons.lock,
                  obscureText: true,
                  controller: _passCtrl,
                  hasError: _isLoginFailed,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Password wajib diisi';
                    if (val.length < 6) return 'Min 6 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 8),

                // Lupa password — Modul II-10
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fitur lupa password segera hadir')),
                      );
                    },
                    child: const Text(
                      'Lupa password?',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Tombol login utama
                AppButton(
                  label: 'Masuk',
                  onPressed: _handleLogin,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 12),

                // Tombol biometrik — Modul II-11 (OutlinedButton)
                AppButton(
                  label: 'Login dengan Biometrik',
                  icon: Icons.fingerprint,
                  outlined: true,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur biometrik segera hadir')),
                    );
                  },
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
