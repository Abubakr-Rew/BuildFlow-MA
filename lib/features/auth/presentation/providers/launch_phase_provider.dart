import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the app is in its launch: the router holds it on the splash
/// screen in [splash], and the first screen after the splash fades in
/// while [entering].
enum LaunchPhase {
  /// SplashScreen is showing (or playing its exit): redirect stays on it.
  splash,

  /// The splash has faded out; the screen opened now fades in.
  entering,

  /// Launch over: screens open with their usual transitions.
  done;

  bool get holdsSplash => this == splash;
}

final launchPhaseProvider = NotifierProvider<LaunchPhaseNotifier, LaunchPhase>(
  LaunchPhaseNotifier.new,
);

class LaunchPhaseNotifier extends Notifier<LaunchPhase> {
  /// How long the screen after the splash takes to fade in.
  static const entranceDuration = Duration(milliseconds: 400);

  Timer? _timer;

  @override
  LaunchPhase build() {
    ref.onDispose(() => _timer?.cancel());
    return LaunchPhase.splash;
  }

  /// SplashScreen is done: the router leaves it, and the next screen fades
  /// in. Screens opened later (logout's login screen) don't.
  void release() {
    if (state != LaunchPhase.splash) return;
    state = LaunchPhase.entering;
    // A little longer than the entrance: its page is built right away,
    // but the margin keeps a late rebuild inside the phase.
    _timer = Timer(
      entranceDuration * 2,
      () => state = LaunchPhase.done,
    );
  }
}
