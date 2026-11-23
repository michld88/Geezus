import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Input teks reusable. Dipakai di login dan form tambah lari.
/// [hasError] = true → border berubah merah (styling dinamis Modul III).
class AppTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscureText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool hasError;
  final void Function(String)? onChanged;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.icon,
    this.obscureText = false,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.hasError = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Border merah kalau hasError, pakai primary kalau normal
    final errorBorder = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
    );
    final normalBorder = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide.none,
    );

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      style: const TextStyle(color: AppColors.textMain),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: AppColors.textMuted) : null,
        // Styling dinamis: hasError mengubah warna border
        enabledBorder: hasError ? errorBorder : normalBorder,
        focusedBorder: hasError
            ? errorBorder
            : OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
      ),
    );
  }
}
