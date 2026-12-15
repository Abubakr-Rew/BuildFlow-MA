import 'package:buildflow/app/l10n/generated/app_localizations_ru.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/features/auth/presentation/screens/login_screen.dart';
import 'package:buildflow/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:buildflow/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/full_app.dart';

void main() {
  final l10n = AppLocalizationsRu();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the first launch goes splash → onboarding → login, and logout '
      "doesn't bring the onboarding back", (tester) async {
    final app = await FullApp.pump(tester, onboardingDone: false);
    expect(app.location, Routes.onboarding);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text(l10n.onboardingSkip));
    await app.settle();
    expect(app.location, Routes.login);
    expect(find.byType(LoginScreen), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(OnboardingNotifier.storageKey), isTrue);

    await app.login('owner@buildflow.kg');
    expect(app.location, Routes.ownerProjects);

    await app.logout();
    expect(app.location, Routes.login);
    expect(find.byType(OnboardingScreen), findsNothing);

    await app.dispose();
  });
}
