import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_event.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'supply_request.freezed.dart';
part 'supply_request.g.dart';

/// A request for materials on its way from the foreman to the delivery.
@freezed
abstract class SupplyRequest with _$SupplyRequest {
  const factory SupplyRequest({
    required String id,

    /// «№12», counted per company.
    required int number,
    required String projectId,
    required String projectName,
    required String authorId,
    required String authorName,
    required SupplyStatus status,
    required List<SupplyItem> items,
    required List<SupplyEvent> events,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default('') String note,

    /// The calendar day the materials are needed by.
    DateTime? neededBy,

    /// The sum of the supplier's prices.
    double? totalAmount,
    SupplyPayment? paymentMethod,

    /// What the purchase cost in the end.
    double? spentAmount,
  }) = _SupplyRequest;

  const SupplyRequest._();

  factory SupplyRequest.fromJson(Map<String, dynamic> json) =>
      _$SupplyRequestFromJson(json);

  /// Spent over (positive) or under the approved total.
  double? get overspend => switch ((spentAmount, totalAmount)) {
        (final spent?, final total?) => ((spent - total) * 100).round() / 100,
        _ => null,
      };

  /// Still not delivered by the end of the day it was needed.
  bool isOverdue(DateTime today) {
    final day = neededBy;
    if (day == null || status.isClosed) return false;
    return DateTime(day.year, day.month, day.day)
        .isBefore(DateTime(today.year, today.month, today.day));
  }
}
