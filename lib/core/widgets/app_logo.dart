import 'package:flutter/material.dart';

/// App mark: the launcher icon's artwork (assets/icon/app_icon.png) with
/// rounded corners. The native splash images are cut from the same file
/// the same way (tool/make_splash_images.py).
class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 72, super.key});

  static const asset = 'assets/icon/app_icon.png';

  final double size;

  @override
  Widget build(BuildContext context) {
    // Decoded whole (1024 px, once) and scaled with mipmaps at paint
    // (FilterQuality.medium, the default): a decode-time resize
    // (cacheWidth) resamples twice and looks soft.
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}
