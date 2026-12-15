import 'package:flutter/material.dart';

/// App mark: the launcher icon's artwork (assets/icon/app_icon.png) with
/// rounded corners.
class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 72, super.key});

  static const asset = 'assets/icon/app_icon.png';

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        // Decoded at the size on screen, not the 1024 px source.
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      ),
    );
  }
}
