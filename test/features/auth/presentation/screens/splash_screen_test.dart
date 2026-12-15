import 'package:buildflow/app/l10n/generated/app_localizations_ru.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/core/storage/storage_providers.dart';
import 'package:buildflow/core/widgets/app_logo.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/providers/splash_hold_provider.dart';
import 'package:buildflow/features/auth/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/full_app.dart' show MemorySecureStorage;
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = AppLocalizationsRu();

  double opacityOf(WidgetTester tester, String text) {
    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    );
    return opacity.opacity;
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SplashScreen)));

  for (final dark in [false, true]) {
    testWidgets(
        'the first frame matches the native splash: a still 100×100 logo '
        'in the center, no text yet (${dark ? 'dark' : 'light'})',
        (tester) async {
      await pumpTestApp(
        tester,
        const SplashScreen(),
        theme: dark ? AppTheme.dark : AppTheme.light,
        overrides: [
          secureStorageProvider.overrideWithValue(MemorySecureStorage()),
        ],
      );

      final screen = tester.getRect(find.byType(SplashScreen));
      final logo = tester.getRect(find.byType(AppLogo));
      expect(logo.size, const Size.square(SplashScreen.logoSize));
      expect(logo.center, screen.center);
      // No fade or scale around the logo inside the splash.
      expect(
        find.ancestor(
          of: find.byType(AppLogo),
          matching: find.descendant(
            of: find.byType(SplashScreen),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is FadeTransition ||
                  w is ScaleTransition ||
                  w is Opacity ||
                  w is Transform,
            ),
          ),
        ),
        findsNothing,
      );

      expect(opacityOf(tester, l10n.appName), 0);
      expect(opacityOf(tester, l10n.appTagline), 0);
      expect(containerOf(tester).read(splashHoldProvider), isTrue);

      // The timers (text, hold, indicator, the fake restore's < 0.8 s) need
      // the clock to move; then the indicator is gone and everything settles.
      await tester.pump(SplashScreen.minDuration);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, l10n.appName), 1);
      expect(opacityOf(tester, l10n.appTagline), 1);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      // The logo didn't move.
      expect(tester.getRect(find.byType(AppLogo)), logo);

      final container = containerOf(tester);
      expect(container.read(splashHoldProvider), isFalse);
      expect(container.read(authProvider).status, isNot(AuthStatus.initial));
    });
  }

  testWidgets('the text fades in after 150 ms by 550 ms, and the splash '
      'stays until 1.5 s', (tester) async {
    await pumpTestApp(
      tester,
      const SplashScreen(),
      overrides: [
        secureStorageProvider.overrideWithValue(MemorySecureStorage()),
      ],
    );
    // Times from the first frame.
    await tester.pump(const Duration(milliseconds: 140));
    expect(opacityOf(tester, l10n.appName), 0);

    await tester.pump(const Duration(milliseconds: 10)); // 150: fade starts
    await tester.pump(const Duration(milliseconds: 200)); // 350
    final halfway = opacityOf(tester, l10n.appName);
    expect(halfway, greaterThan(0));
    expect(halfway, lessThan(1));
    expect(containerOf(tester).read(splashHoldProvider), isTrue);

    await tester.pump(const Duration(milliseconds: 200)); // 550
    expect(opacityOf(tester, l10n.appName), 1);
    // The fake restore is done by now, but the splash stays to be seen.
    expect(containerOf(tester).read(splashHoldProvider), isTrue);

    await tester.pump(const Duration(milliseconds: 940)); // 1490
    expect(containerOf(tester).read(splashHoldProvider), isTrue);
    await tester.pump(const Duration(milliseconds: 10)); // 1500
    expect(containerOf(tester).read(splashHoldProvider), isFalse);

    await tester.pumpAndSettle();
  });

  testWidgets('with animations off the text shows at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpTestApp(
      tester,
      const SplashScreen(),
      overrides: [
        secureStorageProvider.overrideWithValue(MemorySecureStorage()),
      ],
    );
    await tester.pump();
    expect(opacityOf(tester, l10n.appName), 1);
    // Still held for the same time: no animation, but it must be seen.
    expect(containerOf(tester).read(splashHoldProvider), isTrue);
    await tester.pump(SplashScreen.minDuration);
    expect(containerOf(tester).read(splashHoldProvider), isFalse);
    await tester.pumpAndSettle();
  });
}
