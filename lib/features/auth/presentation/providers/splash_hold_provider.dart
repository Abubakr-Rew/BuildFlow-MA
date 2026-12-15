import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the app on the splash screen until its text has faded in, so a
/// fast session restore doesn't flash it away. `true` at launch;
/// SplashScreen releases it once, and the router's redirect stops holding.
final splashHoldProvider = NotifierProvider<SplashHoldNotifier, bool>(
  SplashHoldNotifier.new,
);

class SplashHoldNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void release() {
    if (state) state = false;
  }
}
