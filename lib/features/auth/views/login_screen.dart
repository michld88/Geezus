import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _isLoading = false;
  bool _isLoginFailed = false;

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
      _isLoading = true;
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

  void _showSoon(String label) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Fitur $label segera hadir')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      // Dua lingkaran cahaya di latar supaya layar tidak terasa rata.
      body: Stack(
        children: [
          Positioned(
            top: -140,
            right: -110,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: AppDecorations.glowCircle(
                  AppColors.primary,
                  opacity: 0.22,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -160,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                // Biru, bukan hijau: di latar putih, ungu + hijau terlihat
                // seperti dua tema yang tabrakan.
                decoration: AppDecorations.glowCircle(
                  AppColors.info,
                  opacity: 0.10,
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),

                    // Logo aplikasi — Modul II-14
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.brandGradient,
                          boxShadow: AppDecorations.glowFor(
                            AppColors.primary,
                            opacity: 0.45,
                            blur: 40,
                            dy: 16,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            'assets/images/logo_geezus.png',
                            height: 76,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  Icons.bolt,
                                  size: 72,
                                  color: AppColors.primaryLight,
                                ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Wordmark
                    const Text(
                      'GEEZUS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 7,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Catat lari, capai target',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Field username — Modul II-17 & III
                    AppTextField(
                      label: 'Username',
                      hint: 'Masukkan username',
                      icon: Icons.person_outline,
                      controller: _userCtrl,
                      keyboardType: TextInputType.text,
                      hasError: _isLoginFailed,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Username wajib diisi';
                        }
                        if (val.trim().length < 4) return 'Min 4 karakter';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Field password — Modul II-17 & III
                    AppTextField(
                      label: 'Password',
                      hint: 'Masukkan password',
                      icon: Icons.lock_outline,
                      obscureText: true,
                      controller: _passCtrl,
                      hasError: _isLoginFailed,
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Password wajib diisi';
                        }
                        if (val.length < 6) return 'Min 6 karakter';
                        return null;
                      },
                    ),
                    const SizedBox(height: 4),

                    // Lupa password — Modul II-10
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _showSoon('lupa password'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textMuted,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Lupa password?',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Tombol login utama
                    AppButton(
                      label: 'Masuk',
                      onPressed: _handleLogin,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 22),

                    // Pemisah "atau"
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'ATAU',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: AppColors.textDim.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Tombol biometrik — Modul II-11 (OutlinedButton)
                    SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => _showSoon('biometrik'),
                        icon: const Icon(Icons.fingerprint, size: 20),
                        label: const Text('Login dengan Biometrik'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textMain,
                          backgroundColor: AppColors.surface.withValues(
                            alpha: 0.6,
                          ),
                          side: const BorderSide(color: AppColors.borderStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    Text(
                      'Geezus · Prak Mobile',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.4,
                        color: AppColors.textDim.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
