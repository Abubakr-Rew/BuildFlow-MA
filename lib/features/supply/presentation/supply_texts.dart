import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/core/utils/date_formatter.dart';
import 'package:buildflow/core/utils/number_text.dart';
import 'package:buildflow/core/widgets/status_badge.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:flutter/material.dart';

/// Wording of supply requests.
extension SupplyTexts on AppLocalizations {
  String supplyStatus(SupplyStatus status) => switch (status) {
        SupplyStatus.requested => supplyStatusRequested,
        SupplyStatus.priced => supplyStatusPriced,
        SupplyStatus.approved => supplyStatusApproved,
        SupplyStatus.funded => supplyStatusFunded,
        SupplyStatus.purchased => supplyStatusPurchased,
        SupplyStatus.partial => supplyStatusPartial,
        SupplyStatus.received => supplyStatusReceived,
        SupplyStatus.rejected => supplyStatusRejected,
        SupplyStatus.cancelled => supplyStatusCancelled,
      };

  String supplyEvent(SupplyEventType type) => switch (type) {
        SupplyEventType.created => supplyEventCreated,
        SupplyEventType.priced => supplyEventPriced,
        SupplyEventType.approved => supplyEventApproved,
        SupplyEventType.returned => supplyEventReturned,
        SupplyEventType.rejected => supplyEventRejected,
        SupplyEventType.funded => supplyEventFunded,
        SupplyEventType.purchased => supplyEventPurchased,
        SupplyEventType.received => supplyEventReceived,
        SupplyEventType.closed => supplyEventClosed,
        SupplyEventType.cancelled => supplyEventCancelled,
      };

  String supplyPayment(SupplyPayment payment) => switch (payment) {
        SupplyPayment.cash => supplyPaymentCash,
        SupplyPayment.transfer => supplyPaymentTransfer,
      };

  /// «112 500 сом».
  String money(double amount) => moneyAmount(NumberText.amount(amount));

  /// «50 мешок», «1,5 т».
  String supplyQuantity(double quantity, String unit) =>
      '${NumberText.quantity(quantity)} $unit';

  /// «Цемент М400, Песок мытый».
  String supplyItemsSummary(List<SupplyItem> items) =>
      items.map((i) => i.name).join(', ');

  /// «Нужно: завтра» reads the day as a calendar day.
  String supplyNeededOn(SupplyRequest request) => supplyNeededBy(
        DateFormatter.relative(
          request.neededBy!,
          today: today,
          yesterday: yesterday,
        ),
      );
}

/// Badge color: gray at the start, green once the money is given, red for
/// the unhappy endings.
StatusTone supplyStatusTone(SupplyStatus status) => switch (status) {
      SupplyStatus.requested ||
      SupplyStatus.cancelled =>
        StatusTone.neutral,
      SupplyStatus.priced ||
      SupplyStatus.approved ||
      SupplyStatus.partial =>
        StatusTone.paused,
      SupplyStatus.funded || SupplyStatus.purchased => StatusTone.active,
      SupplyStatus.received => StatusTone.finished,
      SupplyStatus.rejected => StatusTone.danger,
    };

/// The icon of a history line.
IconData supplyEventIcon(SupplyEventType type) => switch (type) {
      SupplyEventType.created => Icons.playlist_add_rounded,
      SupplyEventType.priced => Icons.sell_rounded,
      SupplyEventType.approved => Icons.verified_rounded,
      SupplyEventType.returned => Icons.undo_rounded,
      SupplyEventType.rejected => Icons.block_rounded,
      SupplyEventType.funded => Icons.payments_rounded,
      SupplyEventType.purchased => Icons.shopping_cart_rounded,
      SupplyEventType.received => Icons.inventory_2_rounded,
      SupplyEventType.closed => Icons.task_alt_rounded,
      SupplyEventType.cancelled => Icons.close_rounded,
    };
