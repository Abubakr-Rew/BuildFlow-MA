import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/features/auth/domain/entities/user.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/supply/data/fake_supply_store.dart';
import 'package:buildflow/features/supply/presentation/screens/new_supply_request_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_detail_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_list_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_price_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_purchase_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_receive_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

User _user(UserRole role, String id) => User(
      id: id,
      email: '$id@buildflow.kg',
      name: 'Бакыт Касымов',
      role: role,
      companyId: 'company-1',
    );

/// The supply screens fit a small phone (360 × 740) with the real fonts,
/// also with the text enlarged in the system settings.
///
/// With SCREENSHOTS=<folder> in the environment the pictures are saved.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifest =
        json.decode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final family in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(family['family'] as String);
      for (final font in family['fonts'] as List) {
        loader.addFont(
          rootBundle.load((font as Map<String, dynamic>)['asset'] as String),
        );
      }
      await loader.load();
    }
  });

  final owner = _user(UserRole.owner, 'user-owner-1');
  final foreman = _user(UserRole.foreman, 'user-foreman-1');
  final supplier = _user(UserRole.supplier, 'user-supplier-1');
  final accountant = _user(UserRole.accountant, 'user-accountant-1');
  final requests = {for (final r in FakeSupplyStore().requests) r.number: r};

  final screens = <String, (Widget, User)>{
    'owner_list': (const SupplyListScreen(), owner),
    'foreman_list': (const SupplyListScreen(), foreman),
    'supplier_list': (const SupplyListScreen(), supplier),
    'owner_approve': (const SupplyDetailScreen(requestId: 'supply-5'), owner),
    'accountant_fund': (
      const SupplyDetailScreen(requestId: 'supply-4'),
      accountant,
    ),
    'finished': (const SupplyDetailScreen(requestId: 'supply-1'), owner),
    'new_request': (const NewSupplyRequestScreen(), foreman),
    'prices': (SupplyPriceScreen(request: requests[5]!), supplier),
    'purchase': (SupplyPurchaseScreen(request: requests[3]!), supplier),
    'receive': (SupplyReceiveScreen(request: requests[2]!), foreman),
  };

  for (final scale in [1.0, 1.3]) {
    for (final MapEntry(key: name, value: (screen, user)) in screens.entries) {
      testWidgets('$name fits at text scale $scale', (tester) async {
        tester.view
          ..physicalSize = const Size(360, 740)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [currentUserProvider.overrideWithValue(user)],
            child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                locale: const Locale('ru'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: screen,
              ),
            ),
          ),
        );
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(seconds: 1));
        }
        expect(tester.takeException(), isNull);

        final folder = Platform.environment['SCREENSHOTS'];
        if (folder != null && scale == 1) {
          await tester.runAsync(() async {
            final boundary =
                key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File('$folder/$name.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(png!.buffer.asUint8List());
          });
        }
      });
    }
  }
}
