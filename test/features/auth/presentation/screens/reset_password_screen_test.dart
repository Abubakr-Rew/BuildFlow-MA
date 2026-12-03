import 'package:buildflow/app/l10n/generated/app_localizations_ru.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/features/auth/data/fake_auth_repository.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/screens/login_screen.dart';
import 'package:buildflow/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/full_app.dart';

void main() {
  final l10n = AppLocalizationsRu();

  Finder field(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(TextField));

  Future<void> enter(WidgetTester tester, String label, String text) async {
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(BfButton, label));
    // The fake repository answers within 0.8 s.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
  }

  /// The app on the login screen, then «Забыли пароль?».
  Future<FullApp> openReset(WidgetTester tester) async {
    final app = await FullApp.pump(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.text(l10n.forgotPassword));
    await tester.pumpAndSettle();
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    return app;
  }

  testWidgets('the emailed code and a new password sign in', (tester) async {
    final app = await openReset(tester);

    await enter(tester, l10n.email, 'worker1@buildflow.kg');
    await tapButton(tester, l10n.sendResetCode);
    expect(
      find.text(l10n.resetCodeSent('worker1@buildflow.kg')),
      findsOneWidget,
    );

    await enter(tester, l10n.resetCode, FakeAuthRepository.resetCode);
    await enter(tester, l10n.newPassword, 'newpass789');
    await tapButton(tester, l10n.savePasswordButton);
    await tester.pump(const Duration(seconds: 1));

    expect(app.container.read(authProvider).user?.email, 'worker1@buildflow.kg');
    expect(app.location, Routes.homeFor(UserRole.worker));
    await app.dispose();
  });

  testWidgets('a wrong code is said so, and the user stays on the screen',
      (tester) async {
    final app = await openReset(tester);
    await enter(tester, l10n.email, 'worker1@buildflow.kg');
    await tapButton(tester, l10n.sendResetCode);

    await enter(tester, l10n.resetCode, '654321');
    await enter(tester, l10n.newPassword, 'newpass789');
    await tapButton(tester, l10n.savePasswordButton);

    expect(find.text(l10n.errorInvalidResetCode), findsOneWidget);
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    expect(app.container.read(authProvider).user, isNull);
    await app.dispose();
  });

  testWidgets('the form checks the email, the code and the password first',
      (tester) async {
    final app = await openReset(tester);

    await enter(tester, l10n.email, 'not-an-email');
    await tapButton(tester, l10n.sendResetCode);
    expect(find.text(l10n.validationEmailInvalid), findsOneWidget);

    await enter(tester, l10n.email, 'worker1@buildflow.kg');
    await tapButton(tester, l10n.sendResetCode);
    await enter(tester, l10n.resetCode, '12');
    await enter(tester, l10n.newPassword, '123');
    await tapButton(tester, l10n.savePasswordButton);
    String? errorOf(String label) =>
        tester.widget<TextField>(field(label)).decoration?.errorText;
    expect(errorOf(l10n.resetCode), l10n.validationResetCodeInvalid);
    expect(errorOf(l10n.newPassword), l10n.validationPasswordShort);
    await app.dispose();
  });

  testWidgets('a new code only after a minute; another email goes back',
      (tester) async {
    final app = await openReset(tester);
    await enter(tester, l10n.email, 'worker1@buildflow.kg');
    await tapButton(tester, l10n.sendResetCode);

    TextButton resend() => tester.widget<TextButton>(
          find.ancestor(
            of: find.textContaining('Отправить'),
            matching: find.byType(TextButton),
          ),
        );
    // 60 or 59 left, depending on the fake's latency.
    expect(find.textContaining('Отправить ещё раз через'), findsOneWidget);
    expect(resend().onPressed, isNull);

    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text(l10n.resendResetCode), findsOneWidget);
    expect(resend().onPressed, isNotNull);

    await tester.tap(find.text(l10n.changeEmail));
    await tester.pump();
    expect(field(l10n.email), findsOneWidget);
    expect(find.text(l10n.resetSubtitle), findsOneWidget);
    await app.dispose();
  });

  testWidgets('a failed sign-in that led here is not shown on this screen',
      (tester) async {
    final app = await FullApp.pump(tester);
    final failed = app.container
        .read(authProvider.notifier)
        .login(email: 'worker1@buildflow.kg', password: 'wrong');
    await app.settle();
    await failed;
    expect(find.text(l10n.errorInvalidCredentials), findsOneWidget);

    await tester.tap(find.text(l10n.forgotPassword));
    await tester.pumpAndSettle();

    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    expect(find.text(l10n.errorInvalidCredentials), findsNothing);
    await app.dispose();
  });
}
