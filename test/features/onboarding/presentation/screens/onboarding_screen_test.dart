import 'package:buildflow/app/l10n/generated/app_localizations_ru.dart';
import 'package:buildflow/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:buildflow/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/test_app.dart';

void main() {
  final l10n = AppLocalizationsRu();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<bool?> savedFlag() async => (await SharedPreferences.getInstance())
      .getBool(OnboardingNotifier.storageKey);

  bool flagIn(WidgetTester tester) => ProviderScope.containerOf(
        tester.element(find.byType(OnboardingScreen)),
      ).read(onboardingDoneProvider);

  Future<void> tapAndSettle(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('«Далее» pages through to «Начать», without «Пропустить» '
      'on the last page', (tester) async {
    await pumpTestApp(tester, const OnboardingScreen());
    expect(find.text(l10n.onboardingProjectsTitle), findsOneWidget);
    expect(find.text(l10n.onboardingSkip).hitTestable(), findsOneWidget);
    expect(find.text(l10n.onboardingStart), findsNothing);

    await tapAndSettle(tester, l10n.next);
    expect(find.text(l10n.onboardingReportsTitle), findsOneWidget);
    expect(find.text(l10n.onboardingSkip).hitTestable(), findsOneWidget);

    await tapAndSettle(tester, l10n.next);
    expect(find.text(l10n.onboardingChatTitle), findsOneWidget);
    expect(find.text(l10n.next), findsNothing);
    expect(find.text(l10n.onboardingStart), findsOneWidget);
    expect(find.text(l10n.onboardingSkip).hitTestable(), findsNothing);

    // Paging alone doesn't mark the onboarding as seen.
    expect(flagIn(tester), isFalse);
    expect(await savedFlag(), isNull);
  });

  testWidgets('a swipe turns the page', (tester) async {
    await pumpTestApp(tester, const OnboardingScreen());
    await tester.fling(find.byType(PageView), const Offset(-600, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingReportsTitle), findsOneWidget);
  });

  testWidgets('«Пропустить» saves onboarding_done', (tester) async {
    await pumpTestApp(tester, const OnboardingScreen());
    await tapAndSettle(tester, l10n.onboardingSkip);
    expect(flagIn(tester), isTrue);
    expect(await savedFlag(), isTrue);
  });

  testWidgets('«Начать» saves onboarding_done', (tester) async {
    await pumpTestApp(tester, const OnboardingScreen());
    await tapAndSettle(tester, l10n.next);
    await tapAndSettle(tester, l10n.next);
    await tapAndSettle(tester, l10n.onboardingStart);
    expect(flagIn(tester), isTrue);
    expect(await savedFlag(), isTrue);
  });
}
