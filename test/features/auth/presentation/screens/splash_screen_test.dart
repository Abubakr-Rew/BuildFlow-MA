import 'package:buildflow/app/l10n/generated/app_localizations_ru.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/core/storage/storage_providers.dart';
import 'package:buildflow/core/widgets/app_logo.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/providers/launch_phase_provider.dart';
import 'package:buildflow/features/auth/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/full_app.dart' show MemorySecureStorage;
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = AppLocalizationsRu();

  /// The opacity the splash itself gives [of] (the route's own transition
  /// is outside SplashScreen).
  double opacityOf(WidgetTester tester, Finder of) {
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(
            of: of,
            matching: find.descendant(
              of: find.byType(SplashScreen),
              matching: find.byType(Opacity),
            ),
          )
          .first,
    );
    return opacity.opacity;
  }

  double logoOpacity(WidgetTester tester) =>
      opacityOf(tester, find.byType(AppLogo));
  double textOpacity(WidgetTester tester) =>
      opacityOf(tester, find.text(l10n.appName));

  LaunchPhase phase(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SplashScreen)))
          .read(launchPhaseProvider);

  Future<void> pumpSplash(WidgetTester tester, {bool dark = false}) =>
      pumpTestApp(
        tester,
        const SplashScreen(),
        theme: dark ? AppTheme.dark : AppTheme.light,
        overrides: [
          secureStorageProvider.overrideWithValue(MemorySecureStorage()),
        ],
      );

  /// Moves the clock to [ms] after the first frame, a frame at a time, as a
  /// device would (a single long pump would start animations late).
  Future<void> pumpTo(WidgetTester tester, int ms, {required int now}) async {
    for (var t = now; t < ms; t += 10) {
      await tester.pump(Duration(milliseconds: (ms - t).clamp(0, 10)));
    }
  }

  for (final dark in [false, true]) {
    testWidgets(
        'the first frame is the empty canvas like the native splash; the logo '
        'fades in at the center (${dark ? 'dark' : 'light'})', (tester) async {
      await pumpSplash(tester, dark: dark);
      final screen = tester.getRect(find.byType(SplashScreen));

      expect(logoOpacity(tester), 0);
      expect(textOpacity(tester), 0);
      expect(tester.getRect(find.byType(AppLogo)).center, screen.center);
      expect(phase(tester), LaunchPhase.splash);

      await pumpTo(tester, 300, now: 0);
      expect(logoOpacity(tester), inExclusiveRange(0, 1));
      expect(tester.getRect(find.byType(AppLogo)).center, screen.center);

      // The ticker starts a frame after the first one.
      await pumpTo(tester, 620, now: 300);
      expect(logoOpacity(tester), 1);
      final logo = tester.getRect(find.byType(AppLogo));
      expect(logo.size, const Size.square(SplashScreen.logoSize));
      expect(logo.center, screen.center);

      await pumpTo(tester, 900, now: 620);
      expect(textOpacity(tester), 1);
      // The fake restore is done by now, but the splash stays to be seen.
      expect(phase(tester), LaunchPhase.splash);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('the text fades in after the logo has started, overlapping it',
      (tester) async {
    await pumpSplash(tester);
    await pumpTo(tester, 340, now: 0);
    expect(textOpacity(tester), 0);
    expect(logoOpacity(tester), greaterThan(0.5));

    await pumpTo(tester, 550, now: 340);
    expect(textOpacity(tester), inExclusiveRange(0, 1));
    expect(logoOpacity(tester), lessThan(1));

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('after 1.4 s the splash fades out, then lets the router go on',
      (tester) async {
    await pumpSplash(tester);
    await pumpTo(tester, 1390, now: 0);
    expect(phase(tester), LaunchPhase.splash);
    expect(logoOpacity(tester), 1);
    expect(
      ProviderScope.containerOf(tester.element(find.byType(SplashScreen)))
          .read(authProvider)
          .status,
      isNot(AuthStatus.initial),
    );

    await pumpTo(tester, 1580, now: 1390); // halfway through the exit
    expect(logoOpacity(tester), inExclusiveRange(0, 1));
    expect(textOpacity(tester), inExclusiveRange(0, 1));
    expect(phase(tester), LaunchPhase.splash);

    await pumpTo(tester, 1800, now: 1580);
    expect(logoOpacity(tester), 0);
    expect(textOpacity(tester), 0);
    expect(phase(tester), LaunchPhase.entering);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // The next screen's entrance is over; later screens open as usual.
    await tester.pump(LaunchPhaseNotifier.entranceDuration * 2);
    expect(phase(tester), LaunchPhase.done);
    await tester.pumpAndSettle();
  });

  testWidgets('with animations off everything shows at once and leaves at once',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpSplash(tester);
    await tester.pump();
    expect(logoOpacity(tester), 1);
    expect(textOpacity(tester), 1);
    // Still held for the same time: no animation, but it must be seen.
    expect(phase(tester), LaunchPhase.splash);

    await tester.pump(SplashScreen.minDuration);
    expect(phase(tester), LaunchPhase.entering);
    expect(logoOpacity(tester), 1);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });
}
