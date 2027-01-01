// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supply_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SupplyItem _$SupplyItemFromJson(Map<String, dynamic> json) => _SupplyItem(
  id: json['id'] as String,
  name: json['name'] as String,
  quantity: (json['quantity'] as num).toDouble(),
  unit: json['unit'] as String,
  price: (json['price'] as num?)?.toDouble(),
  receivedQuantity: (json['receivedQuantity'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$SupplyItemToJson(_SupplyItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'quantity': instance.quantity,
      'unit': instance.unit,
      'price': instance.price,
      'receivedQuantity': instance.receivedQuantity,
    };
