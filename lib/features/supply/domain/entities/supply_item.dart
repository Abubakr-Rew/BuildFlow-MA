import 'package:freezed_annotation/freezed_annotation.dart';

part 'supply_item.freezed.dart';
part 'supply_item.g.dart';

/// A material of a supply request.
@freezed
abstract class SupplyItem with _$SupplyItem {
  const factory SupplyItem({
    required String id,
    required String name,
    required double quantity,
    required String unit,

    /// Soms per [unit], once the supplier has set it.
    double? price,

    /// How much has arrived so far, over all deliveries.
    @Default(0) double receivedQuantity,
  }) = _SupplyItem;

  const SupplyItem._();

  factory SupplyItem.fromJson(Map<String, dynamic> json) =>
      _$SupplyItemFromJson(json);

  /// Rounded to a hundredth like on the server.
  double? get total => switch (price) {
        final price? => supplyAmount(quantity, price),
        null => null,
      };
}

/// What [quantity] costs at [price], rounded to a hundredth of a som.
double supplyAmount(double quantity, double price) =>
    (quantity * price * 100).round() / 100;

/// A material in a request that isn't sent yet.
typedef SupplyDraftItem = ({String name, double quantity, String unit});
