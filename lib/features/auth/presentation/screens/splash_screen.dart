import 'dart:async';

import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/app_logo.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/providers/splash_hold_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Splash screen — restores the session; the router's redirect then
/// navigates away once the auth status is known and [splashHoldProvider]
/// is released.
///
/// Its first frame matches the native launch screen exactly: [AppLogo] of
/// [logoSize] in the center of the whole screen on the canvas color, still
/// and fully opaque. The native splash is removed right after that frame,
/// so the switch can't be seen; only the text below fades in.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// The native splash images are this size too (tool/make_splash_images.py).
  static const logoSize = 100.0;

  /// From the logo's bottom edge to the title.
  static const textGap = AppTheme.spacing24;

  static const textDelay = Duration(milliseconds: 150);
  static const textDuration = Duration(milliseconds: 400);
  static const textRise = 8.0;

  /// A restore that takes longer than this shows a progress indicator.
  static const indicatorDelay = Duration(milliseconds: 600);
  static const indicatorFade = Duration(milliseconds: 200);

  /// How long the splash stays at least, from its first frame: the text
  /// fades in by 550 ms and then stays about a second, so a fast restore
  /// doesn't flash the splash away before it can be seen. A slower restore
  /// leaves as soon as it is done.
  static const minDuration = Duration(milliseconds: 1500);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _text = AnimationController(
    vsync: this,
    duration: SplashScreen.textDuration,
  );
  late final Animation<double> _textCurve =
      CurvedAnimation(parent: _text, curve: Curves.easeOutCubic);

  final _timers = <Timer>[];
  var _restoring = true;
  var _showIndicator = false;

  @override
  void initState() {
    super.initState();
    // Nothing moves in the first frame; everything starts after it, when
    // the native splash is gone. restoreSession() updates authProvider,
    // which the router listens to; providers must not change while the
    // widget tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstFrame());
  }

  void _afterFirstFrame() {
    if (!mounted) return;
    FlutterNativeSplash.remove();

    if (MediaQuery.disableAnimationsOf(context)) {
      _text.value = 1; // no fade: the text is there at once
    } else {
      _after(SplashScreen.textDelay, () => unawaited(_text.forward()));
    }
    _after(
      SplashScreen.minDuration,
      () => ref.read(splashHoldProvider.notifier).release(),
    );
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
      // then leaves the splash for login.
      if (mounted && ref.read(authProvider).status == AuthStatus.initial) {
        ref.read(authProvider.notifier).forceUnauthenticated();
      }
    }
    if (mounted) {
      setState(() {
        _restoring = false;
        _showIndicator = false;
      });
    }
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;

    // No SafeArea: the native splash centers the logo on the whole screen.
    return Scaffold(
      backgroundColor: t.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Center(child: AppLogo(size: SplashScreen.logoSize)),
          LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: EdgeInsets.only(
                top: constraints.maxHeight / 2 +
                    SplashScreen.logoSize / 2 +
                    SplashScreen.textGap,
              ),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _textCurve,
                    builder: (context, child) => Opacity(
                      opacity: _textCurve.value,
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          SplashScreen.textRise * (1 - _textCurve.value),
                        ),
                        child: child,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(l10n.appName, style: theme.textTheme.displayLarge),
                        const SizedBox(height: AppTheme.spacing8),
                        Text(
                          l10n.appTagline,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing32),
                  // Kept out of the tree while hidden: a spinner never
                  // stops, even invisible.
                  SizedBox.square(
                    dimension: 24,
                    child: _showIndicator ? const _Indicator() : null,
                  ),
                ],
              ),
            ),
          ),
        ],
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
