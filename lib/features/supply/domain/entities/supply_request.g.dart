// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supply_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SupplyRequest _$SupplyRequestFromJson(Map<String, dynamic> json) =>
    _SupplyRequest(
      id: json['id'] as String,
      number: (json['number'] as num).toInt(),
      projectId: json['projectId'] as String,
      projectName: json['projectName'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      status: $enumDecode(_$SupplyStatusEnumMap, json['status']),
      items: (json['items'] as List<dynamic>)
          .map((e) => SupplyItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      events: (json['events'] as List<dynamic>)
          .map((e) => SupplyEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      note: json['note'] as String? ?? '',
      neededBy: json['neededBy'] == null
          ? null
          : DateTime.parse(json['neededBy'] as String),
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      paymentMethod: $enumDecodeNullable(
        _$SupplyPaymentEnumMap,
        json['paymentMethod'],
      ),
      spentAmount: (json['spentAmount'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$SupplyRequestToJson(_SupplyRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'projectId': instance.projectId,
      'projectName': instance.projectName,
      'authorId': instance.authorId,
      'authorName': instance.authorName,
      'status': _$SupplyStatusEnumMap[instance.status]!,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'events': instance.events.map((e) => e.toJson()).toList(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'note': instance.note,
      'neededBy': instance.neededBy?.toIso8601String(),
      'totalAmount': instance.totalAmount,
      'paymentMethod': _$SupplyPaymentEnumMap[instance.paymentMethod],
      'spentAmount': instance.spentAmount,
    };

const _$SupplyStatusEnumMap = {
  SupplyStatus.requested: 'requested',
  SupplyStatus.priced: 'priced',
  SupplyStatus.approved: 'approved',
  SupplyStatus.funded: 'funded',
  SupplyStatus.purchased: 'purchased',
  SupplyStatus.partial: 'partial',
  SupplyStatus.received: 'received',
  SupplyStatus.rejected: 'rejected',
  SupplyStatus.cancelled: 'cancelled',
};

const _$SupplyPaymentEnumMap = {
  SupplyPayment.cash: 'cash',
  SupplyPayment.transfer: 'transfer',
};
