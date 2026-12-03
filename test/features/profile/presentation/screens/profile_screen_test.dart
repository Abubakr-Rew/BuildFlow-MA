import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/features/profile/presentation/providers/profile_provider.dart';
import 'package:buildflow/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// The profile inside a MaterialApp that resolves the theme like app.dart:
  /// light and dark themes, the mode from [themeModeProvider], the system's
  /// brightness [system].
  Future<ProviderContainer> pumpProfile(
    WidgetTester tester, {
    required Brightness system,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.platformBrightnessTestValue = system;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ref.watch(themeModeProvider),
            locale: const Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(0.7)),
              child: child!,
            ),
            home: const ProfileScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  bool switchOn(WidgetTester tester) =>
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

  Brightness onScreen(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(ProfileScreen))).brightness;

  Future<void> toggle(WidgetTester tester) async {
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
  }

  group('The dark theme switch, no theme chosen yet', () {
    testWidgets('a dark system: the switch is on; a tap picks light',
        (tester) async {
      final container = await pumpProfile(tester, system: Brightness.dark);
      expect(container.read(themeModeProvider), ThemeMode.system);
      expect(onScreen(tester), Brightness.dark);
      expect(switchOn(tester), isTrue);
      expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

      await toggle(tester);

      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(onScreen(tester), Brightness.light);
      expect(switchOn(tester), isFalse);
      expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
    });

    testWidgets('a light system: the switch is off; a tap picks dark',
        (tester) async {
      final container = await pumpProfile(tester, system: Brightness.light);
      expect(container.read(themeModeProvider), ThemeMode.system);
      expect(onScreen(tester), Brightness.light);
      expect(switchOn(tester), isFalse);

      await toggle(tester);

      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(onScreen(tester), Brightness.dark);
      expect(switchOn(tester), isTrue);
    });
  });

  testWidgets('a chosen theme wins over the system and the switch shows it',
      (tester) async {
    final container = await pumpProfile(tester, system: Brightness.dark);
    await container.read(themeModeProvider.notifier).setMode(ThemeMode.light);
    await tester.pumpAndSettle();

    expect(onScreen(tester), Brightness.light);
    expect(switchOn(tester), isFalse);

    await toggle(tester);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(switchOn(tester), isTrue);
  });
}
