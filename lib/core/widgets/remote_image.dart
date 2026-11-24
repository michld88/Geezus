import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';

/// Gambar dari internet dengan tiga keadaan yang jelas:
/// **memuat** (skeleton), **berhasil** (fade-in), **gagal** (ikon + ketuk ulang).
///
/// Kenapa tidak pakai `Image.network` langsung:
/// 1. `loadingBuilder` bawaan sering menampilkan kotak kosong tanpa penjelasan.
/// 2. Server wger.de kadang lambat/putus sesaat — satu kali percobaan otomatis
///    lalu ketuk untuk coba lagi jauh lebih enak daripada ikon rusak permanen.
/// 3. `webHtmlElementStrategy` membuat gambar tetap tampil di build web yang
///    diblokir CORS (server wger.de tidak mengirim header CORS untuk /media/).
class RemoteImage extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Lebar dekode. Isi ±2× lebar tampil supaya hemat memori.
  final int? cacheWidth;

  final IconData fallbackIcon;
  final Color? fallbackColor;

  const RemoteImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.fallbackIcon = Icons.image_outlined,
    this.fallbackColor,
  });

  @override
  State<RemoteImage> createState() => _RemoteImageState();
}

class _RemoteImageState extends State<RemoteImage> {
  int _attempt = 0;
  bool _failed = false;
  bool _autoRetried = false;

  void _retry() {
    if (!mounted) return;
    setState(() {
      _failed = false;
      _attempt++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.url.isEmpty) return _fallback();

    if (_failed) {
      return GestureDetector(
        onTap: _retry,
        child: _fallback(showButton: true),
      );
    }

    return Image.network(
      widget.url,
      // key berubah saat retry supaya Flutter benar-benar mengambil ulang,
      // bukan memakai hasil gagal yang tersimpan di cache.
      key: ValueKey('${widget.url}#$_attempt'),
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      cacheWidth: widget.cacheWidth,
      gaplessPlayback: true,
      // Di web, server wger.de tidak mengirim header CORS untuk /media/, jadi
      // jalur gambar biasa (CanvasKit) bisa gagal acak. `prefer` membuat Flutter
      // memakai elemen <img> HTML yang diunduh langsung browser — bebas CORS.
      // Di Android tidak ada CORS, jadi cukup `fallback`.
      webHtmlElementStrategy: kIsWeb
          ? WebHtmlElementStrategy.prefer
          : WebHtmlElementStrategy.fallback,
      // Tampilkan skeleton selama frame pertama belum siap.
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return AnimatedOpacity(
            opacity: 1,
            duration: const Duration(milliseconds: 220),
            child: child,
          );
        }
        return _skeleton();
      },
      errorBuilder: (context, error, stackTrace) {
        // Satu kali percobaan otomatis, lalu biarkan user menekan untuk retry.
        if (!_autoRetried) {
          _autoRetried = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _retry();
          });
        } else {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_failed) setState(() => _failed = true);
          });
        }
        return _skeleton();
      },
    );
  }

  Widget _skeleton() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceHigh,
            AppColors.surfaceAlt,
            AppColors.surfaceHigh,
          ],
        ),
      ),
    );
  }

  Widget _fallback({bool showButton = false}) {
    final color = widget.fallbackColor ?? AppColors.textDim;
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(AppDecorations.radiusSm),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(widget.fallbackIcon, size: 22, color: color),
          if (showButton) ...[
            const SizedBox(height: 4),
            Text(
              'Coba lagi',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
