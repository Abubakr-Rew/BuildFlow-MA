import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/app_logo.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/providers/launch_phase_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Splash screen — restores the session while the logo and the name fade
/// in, then fades itself out and releases [launchPhaseProvider]: the
/// router's redirect leaves it, and the next screen fades in.
///
/// The native launch screen is the canvas color only, and so is this
/// screen's first frame (the logo starts transparent): the native splash is
/// removed right after it, so the switch can't be seen, and nothing pops in
/// at the tap.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const logoSize = 100.0;

  /// From the logo's bottom edge to the title.
  static const textGap = AppTheme.spacing24;

  /// The logo fades in and grows from [logoStartScale] over [logoIn]; the
  /// text starts at [textStart] and rises by [textRise] over [textIn].
  static const logoIn = Duration(milliseconds: 600);
  static const logoStartScale = 0.88;
  static const textStart = Duration(milliseconds: 350);
  static const textIn = Duration(milliseconds: 500);
  static const textRise = 12.0;

  /// The splash fades out, the logo growing to [exitScale].
  static const exitDuration = Duration(milliseconds: 350);
  static const exitScale = 1.06;

  /// A restore that takes longer than this shows a progress indicator.
  static const indicatorDelay = Duration(milliseconds: 600);
  static const indicatorFade = Duration(milliseconds: 200);

  /// How long the splash stays at least before its exit, from its first
  /// frame: everything has faded in by 850 ms and then stays a moment, so a
  /// fast restore doesn't take the splash away before it can be seen. A
  /// slower restore starts the exit as soon as it is done.
  static const minDuration = Duration(milliseconds: 1400);

  static Duration get _introDuration => textStart + textIn;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: SplashScreen._introDuration,
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: SplashScreen.exitDuration,
  );

  late final Animation<double> _logo = _interval(
    Duration.zero,
    SplashScreen.logoIn,
  );
  late final Animation<double> _text = _interval(
    SplashScreen.textStart,
    SplashScreen.textStart + SplashScreen.textIn,
  );
  late final Animation<double> _leaving =
      CurvedAnimation(parent: _exit, curve: Curves.easeInCubic);

  Animation<double> _interval(Duration from, Duration to) {
    final total = SplashScreen._introDuration.inMicroseconds;
    return CurvedAnimation(
      parent: _intro,
      curve: Interval(
        from.inMicroseconds / total,
        to.inMicroseconds / total,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  final _timers = <Timer>[];
  var _restoring = true;
  var _minPassed = false;
  var _leavingStarted = false;
  var _showIndicator = false;

  @override
  void initState() {
    super.initState();
    // Nothing shows in the first frame; everything starts after it, when
    // the native splash is gone. restoreSession() updates authProvider,
    // which the router listens to; providers must not change while the
    // widget tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstFrame());
  }

  bool get _animate => !MediaQuery.disableAnimationsOf(context);

  void _afterFirstFrame() {
    if (!mounted) return;
    FlutterNativeSplash.remove();

    if (_animate) {
      unawaited(_intro.forward());
    } else {
      _intro.value = 1;
    }
    _after(SplashScreen.minDuration, () {
      _minPassed = true;
      unawaited(_maybeLeave());
    });
    _after(SplashScreen.indicatorDelay, () {
      if (_restoring) setState(() => _showIndicator = true);
    });

    unawaited(_restoreSession());
  }

  void _after(Duration delay, VoidCallback action) {
    _timers.add(
      Timer(delay, () {
        if (mounted) action();
      }),
    );
  }

  Future<void> _restoreSession() async {
    try {
      await ref
          .read(authProvider.notifier)
          .restoreSession()
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // If restoreSession itself throws or times out, force unauthenticated.
      // Resetting the state clears isLoading, and the router's redirect
      // then leaves the splash once it is released.
      if (mounted && ref.read(authProvider).status == AuthStatus.initial) {
        ref.read(authProvider.notifier).forceUnauthenticated();
      }
    }
    if (!mounted) return;
    setState(() => _restoring = false);
    unawaited(_maybeLeave());
  }

  /// Once the session is known and the splash has been seen: fade out,
  /// then let the router go on.
  Future<void> _maybeLeave() async {
    if (_restoring || !_minPassed || _leavingStarted) return;
    _leavingStarted = true;
    if (_animate) await _exit.forward();
    if (mounted) ref.read(launchPhaseProvider.notifier).release();
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;

    // No SafeArea: the logo is in the center of the whole screen.
    return Scaffold(
      backgroundColor: t.canvas,
      body: AnimatedBuilder(
        animation: Listenable.merge([_intro, _exit]),
        builder: (context, _) {
          final out = _leaving.value;
          final logoScale =
              lerpDouble(SplashScreen.logoStartScale, 1, _logo.value)! *
                  lerpDouble(1, SplashScreen.exitScale, out)!;
          return Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Opacity(
                  opacity: _logo.value * (1 - out),
                  child: Transform.scale(
                    scale: logoScale,
                    child: const AppLogo(size: SplashScreen.logoSize),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) => Padding(
                  padding: EdgeInsets.only(
                    top: constraints.maxHeight / 2 +
                        SplashScreen.logoSize / 2 +
                        SplashScreen.textGap,
                  ),
                  child: Opacity(
                    opacity: _text.value * (1 - out),
                    child: Transform.translate(
                      offset: Offset(
                        0,
                        SplashScreen.textRise * (1 - _text.value),
                      ),
                      child: Column(
                        children: [
                          Text(
                            l10n.appName,
                            style: theme.textTheme.displayLarge,
                          ),
                          const SizedBox(height: AppTheme.spacing8),
                          Text(
                            l10n.appTagline,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacing32),
                          // Kept out of the tree while hidden: a spinner
                          // never stops, even invisible.
                          SizedBox.square(
                            dimension: 24,
                            child: _showIndicator && _restoring
                                ? const _Indicator()
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: SplashScreen.indicatorFade,
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: context.bfTheme.accent,
      ),
    );
  }
}
