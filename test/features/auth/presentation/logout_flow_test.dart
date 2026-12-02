import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/empty_state.dart';
import 'package:buildflow/core/widgets/error_state.dart';
import 'package:buildflow/core/widgets/loading_shimmer.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/screens/login_screen.dart';
import 'package:buildflow/features/auth/presentation/screens/splash_screen.dart';
import 'package:buildflow/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/full_app.dart';

/// What the screen shows in one frame: the share of points the app left
/// unpainted (the Android window would show through) and the mean
/// brightness, sampled on a grid.
Future<({double unpainted, double brightness})> _frame(
  WidgetTester tester,
) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final size = tester.view.physicalSize;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final bytes = (await image.toByteData())!;
    image.dispose();
    final width = size.width.toInt();
    var unpainted = 0;
    var points = 0;
    var brightness = 0.0;
    for (var y = 0; y < size.height; y += 60) {
      for (var x = 0; x < width; x += 60) {
        final o = (y * width + x) * 4;
        final alpha = bytes.getUint8(o + 3);
        points++;
        if (alpha < 250) unpainted++;
        brightness += (0.2126 * bytes.getUint8(o) +
                0.7152 * bytes.getUint8(o + 1) +
                0.0722 * bytes.getUint8(o + 2)) *
            alpha /
            255;
      }
    }
    return (unpainted: unpainted / points, brightness: brightness / points);
  }))!;
}

void main() {
  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    testWidgets('logout from the profile shows the login screen at once '
        '($theme theme)', (tester) async {
      final app = await FullApp.pump(tester, dark: dark);
      await app.login('owner@buildflow.kg');
      app.router.go('/owner/profile');
      await app.settle();
      final inside = await _frame(tester);

      await tester.tap(find.widgetWithText(BfButton, 'Выйти'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.widgetWithText(TextButton, 'Выйти'));

      // Frame by frame while the fake server still "answers" the logout
      // (it waits up to 0.8 s after the local sign-out).
      var loginFrame = -1;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final where = 'frame $i';
        final signedIn = app.container.read(authProvider).user != null;
        final login = find.byType(LoginScreen).evaluate().isNotEmpty;
        if (login && loginFrame < 0) loginFrame = i;

        expect(find.byType(EmptyState), findsNothing, reason: where);
        expect(find.byType(ErrorState), findsNothing, reason: where);
        expect(find.byType(LoadingShimmerList), findsNothing, reason: where);
        expect(find.byType(SplashScreen), findsNothing, reason: where);
        if (!signedIn) {
          // No frame of the app without its user.
          expect(find.byType(ProfileScreen), findsNothing, reason: where);
        }
        if (loginFrame >= 0) {
          expect(login, isTrue, reason: where);
          expect(app.location, '/login', reason: where);
        }

        final frame = await _frame(tester);
        expect(frame.unpainted, 0, reason: '$where: unpainted points');
        if (dark) {
          // Never brighter than the dark screens around it.
          expect(frame.brightness, lessThan(inside.brightness + 30),
              reason: '$where: brightness ${frame.brightness}');
        }
      }
      expect(loginFrame, inInclusiveRange(0, 1));

      await app.dispose();
    });
  }
}
