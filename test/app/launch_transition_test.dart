import 'package:buildflow/app/routes.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/providers/launch_phase_provider.dart';
import 'package:buildflow/features/auth/presentation/screens/login_screen.dart';
import 'package:buildflow/features/auth/presentation/screens/splash_screen.dart';
import 'package:buildflow/features/projects/presentation/screens/project_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/full_app.dart';

/// The opacity the route transition gives [screen] (1 when it has none).
double _routeOpacity(WidgetTester tester, Type screen) {
  final fades = find.ancestor(
    of: find.byType(screen),
    matching: find.byType(FadeTransition),
  );
  var opacity = 1.0;
  for (final element in fades.evaluate()) {
    opacity *= (element.widget as FadeTransition).opacity.value;
  }
  return opacity;
}

void main() {
  testWidgets('the splash hands over to the login screen with a fade, and '
      'the next login screen (after logout) appears at once', (tester) async {
    final app = await FullApp.pump(tester, settle: false);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(app.location, Routes.splash);

    // Frame by frame through the launch: both screens on top of each other,
    // the login screen half faded in, at some point.
    var crossFade = false;
    for (var i = 0; i < 200 && !crossFade; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(SplashScreen).evaluate().isNotEmpty &&
          find.byType(LoginScreen).evaluate().isNotEmpty) {
        final opacity = _routeOpacity(tester, LoginScreen);
        crossFade = opacity > 0 && opacity < 1;
      }
    }
    expect(crossFade, isTrue, reason: 'no frame of the login fading in');
    expect(app.location, Routes.login);

    await app.settle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(_routeOpacity(tester, LoginScreen), 1);
    expect(
      app.container.read(launchPhaseProvider),
      LaunchPhase.done,
    );

    // After the launch, login → home fades as usual, and logout's login
    // screen takes over in one frame.
    await app.login('owner@buildflow.kg');
    expect(find.byType(ProjectListScreen), findsOneWidget);
    final done = app.container.read(authProvider.notifier).logout();
    var first = true;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(LoginScreen).evaluate().isNotEmpty) {
        if (first) {
          expect(_routeOpacity(tester, LoginScreen), 1);
          first = false;
        }
      }
    }
    await done;
    expect(first, isFalse, reason: 'logout never showed the login screen');

    await app.dispose();
  });
}
