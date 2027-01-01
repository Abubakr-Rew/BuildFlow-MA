import 'dart:async';

import 'package:buildflow/app/l10n/generated/app_localizations_ru.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/bf_chip.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_detail_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_list_screen.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/full_app.dart';

/// The whole way of a request through the app, one role after another.
void main() {
  final l10n = AppLocalizationsRu();

  Finder button(String label) => find.widgetWithText(BfButton, label);

  testWidgets('from the order to the delivery', (tester) async {
    final app = await FullApp.pump(tester);

    Future<void> press(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await app.settle();
    }

    Future<void> type(int field, String text) async {
      await tester.enterText(find.byType(TextFormField).at(field), text);
      await tester.pump();
    }

    // ── The foreman orders ──
    await app.login('foreman1@buildflow.kg');
    app.router.go(Routes.foremanSupply);
    await app.settle();
    await press(find.byType(FloatingActionButton));

    // Nothing is sent without a material.
    await press(find.widgetWithText(BfChip, 'ЖК «Ала-Тоо Резиденс»'));
    await press(button(l10n.supplySend));
    expect(find.text(l10n.required), findsOneWidget);

    await type(0, 'Цемент М500');
    await type(1, '50');
    await press(find.widgetWithText(BfChip, 'мешок'));
    await press(button(l10n.supplySend));
    expect(find.byType(SupplyListScreen), findsOneWidget);

    SupplyRequest request() => app.container
        .read(fakeSupplyStoreProvider)
        .requests
        .singleWhere((r) => r.number == 7);
    final id = request().id;
    expect(request().items.single.unit, 'мешок');
    expect(find.text(l10n.supplyNumber(7)), findsOneWidget);

    Future<void> continueAs(String email) async {
      await app.logout();
      await app.login(email);
      unawaited(app.router.push(Routes.supply(id)));
      await app.settle();
      expect(find.byType(SupplyDetailScreen), findsOneWidget);
    }

    // ── The supplier sets the prices ──
    await continueAs('supplier@buildflow.kg');
    await press(button(l10n.supplyActionPrice));
    await type(0, '450');
    expect(find.text(l10n.money(22500)), findsNWidgets(2));
    await press(button(l10n.supplySendToApproval));
    expect(request().status, SupplyStatus.priced);
    // Nothing more to do until the money comes.
    expect(find.byType(BfButton), findsNothing);

    // ── The director approves ──
    await continueAs('owner@buildflow.kg');
    await press(button(l10n.supplyApprove));
    await press(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(l10n.supplyApprove),
      ),
    );
    expect(request().status, SupplyStatus.approved);

    // ── The accountant gives the money ──
    await continueAs('accountant@buildflow.kg');
    await press(button(l10n.supplyActionFund));
    await press(find.text(l10n.supplyPaymentCash));
    expect(request().status, SupplyStatus.funded);
    expect(request().paymentMethod, SupplyPayment.cash);

    // ── The supplier buys, a little cheaper ──
    await continueAs('supplier@buildflow.kg');
    await press(button(l10n.supplyActionPurchase));
    await type(0, '22 000');
    expect(find.text(l10n.money(500)), findsOneWidget);
    await press(button(l10n.supplyPurchaseSubmit));
    expect(request().status, SupplyStatus.purchased);
    expect(request().spentAmount, 22000);

    // ── The foreman gets a part, then the rest ──
    await continueAs('foreman1@buildflow.kg');
    await press(button(l10n.supplyActionReceive));
    await type(0, '30');
    await press(button(l10n.supplyReceiveSubmitPart));
    expect(request().status, SupplyStatus.partial);
    await press(button(l10n.supplyActionReceive));
    await press(button(l10n.supplyReceiveSubmit));
    expect(request().status, SupplyStatus.received);
    expect(request().events.map((e) => e.type), [
      SupplyEventType.created,
      SupplyEventType.priced,
      SupplyEventType.approved,
      SupplyEventType.funded,
      SupplyEventType.purchased,
      SupplyEventType.received,
      SupplyEventType.received,
    ]);

    await app.dispose();
  });

  testWidgets('the director returns prices with a reason', (tester) async {
    final app = await FullApp.pump(tester);
    await app.login('owner@buildflow.kg');
    unawaited(app.router.push(Routes.supply('supply-5')));
    await app.settle();

    await tester.tap(button(l10n.supplyActionReturn));
    await app.settle();
    final confirm = find.widgetWithText(TextButton, l10n.confirm);
    expect(tester.widget<TextButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextFormField), 'Дорогой цемент');
    await tester.pump();
    await tester.tap(confirm);
    await app.settle();

    final request = app.container
        .read(fakeSupplyStoreProvider)
        .requests
        .singleWhere((r) => r.id == 'supply-5');
    expect(request.status, SupplyStatus.requested);
    expect(find.text('Дорогой цемент'), findsOneWidget);
    await app.dispose();
  });

  testWidgets('each role sees how many requests wait for it', (tester) async {
    final app = await FullApp.pump(tester);
    for (final (email, count) in [
      ('owner@buildflow.kg', 1),
      ('foreman1@buildflow.kg', 1),
      ('supplier@buildflow.kg', 2),
      ('accountant@buildflow.kg', 1),
      ('worker1@buildflow.kg', 0),
    ]) {
      await app.login(email);
      expect(
        app.container.read(supplyAwaitingProvider),
        hasLength(count),
        reason: email,
      );
      await app.logout();
    }
    await app.dispose();
  });

  testWidgets('a foreman sees requests of the own projects only',
      (tester) async {
    final app = await FullApp.pump(tester);
    await app.login('foreman2@buildflow.kg');
    app.router.go(Routes.foremanSupply);
    await app.settle();
    final shown = app.container.read(supplyProvider).requireValue;
    expect(shown.map((r) => r.projectId).toSet(), {'project-2'});
    await app.dispose();
  });
}
