import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';

/// Tombol utama reusable.
///
/// Varian:
/// * default → gradien merek + bayangan ungu lembut (tombol aksi utama)
/// * [outlined] → latar aksen 8% + garis aksen tipis (aksi sekunder)
/// * [color] diisi → gradien diturunkan dari warna itu (mis. merah untuk hapus)
///
/// [isLoading] = true → spinner + disabled (cegah double-tap).
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed; // null = disabled
  final IconData? icon;
  final bool isLoading; // true → spinner, tombol nonaktif
  final Color? color; // default AppColors.primary
  final bool outlined; // true → OutlinedButton

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.color,
    this.outlined = false,
  });

  static const double _height = 54;
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    final enabled = !isLoading && onPressed != null;

    final Widget child;
    if (isLoading) {
      child = const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    } else if (icon != null) {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 9), Text(label)],
      );
    } else {
      child = Text(label);
    }

    if (outlined) {
      return Opacity(
        opacity: enabled ? 1 : 0.55,
        child: SizedBox(
          width: double.infinity,
          height: _height,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              backgroundColor: accent.withValues(alpha: 0.08),
              side: BorderSide(color: accent.withValues(alpha: 0.45)),
              shape: const RoundedRectangleBorder(borderRadius: _radius),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            child: child,
          ),
        ),
      );
    }

    // Gradien: merek untuk tombol biasa, turunan warna kalau [color] diisi.
    final Gradient gradient = color == null
        ? AppColors.brandGradient
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [accent, Color.lerp(accent, Colors.black, 0.22)!],
          );

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
        width: double.infinity,
        height: _height,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: _radius,
          boxShadow: enabled ? AppDecorations.glowFor(accent) : null,
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.zero,
            minimumSize: const Size.fromHeight(_height),
            shape: const RoundedRectangleBorder(borderRadius: _radius),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
