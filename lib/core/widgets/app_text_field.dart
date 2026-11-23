import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';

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
    final radius = BorderRadius.circular(AppDecorations.radiusMd);
    final accent = hasError ? AppColors.danger : AppColors.primaryLight;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      cursorColor: AppColors.primaryLight,
      cursorWidth: 1.6,
      style: const TextStyle(
        fontSize: 14.5,
        color: AppColors.textMain,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.surface,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        floatingLabelStyle: TextStyle(
          color: accent,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(color: AppColors.textDim, fontSize: 13.5),
        prefixIcon: icon == null
            ? null
            : Icon(
                icon,
                size: 19,
                color: hasError ? accent : AppColors.textDim,
              ),
        prefixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 0),
        // Styling dinamis: hasError mengubah warna border
        enabledBorder: border(
          hasError ? AppColors.danger : AppColors.borderStrong,
          1,
        ),
        focusedBorder: border(accent, 1.6),
        errorBorder: border(AppColors.danger, 1.2),
        focusedErrorBorder: border(AppColors.danger, 1.6),
        errorStyle: const TextStyle(
          color: AppColors.danger,
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
