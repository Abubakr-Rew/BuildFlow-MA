// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supply_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SupplyEvent _$SupplyEventFromJson(Map<String, dynamic> json) => _SupplyEvent(
  id: json['id'] as String,
  type: $enumDecode(_$SupplyEventTypeEnumMap, json['type']),
  actorId: json['actorId'] as String,
  actorName: json['actorName'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  comment: json['comment'] as String? ?? '',
  amount: (json['amount'] as num?)?.toDouble(),
  photos:
      (json['photos'] as List<dynamic>?)
          ?.map((e) => SupplyPhoto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$SupplyEventToJson(_SupplyEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$SupplyEventTypeEnumMap[instance.type]!,
      'actorId': instance.actorId,
      'actorName': instance.actorName,
      'createdAt': instance.createdAt.toIso8601String(),
      'comment': instance.comment,
      'amount': instance.amount,
      'photos': instance.photos.map((e) => e.toJson()).toList(),
    };

const _$SupplyEventTypeEnumMap = {
  SupplyEventType.created: 'created',
  SupplyEventType.priced: 'priced',
  SupplyEventType.approved: 'approved',
  SupplyEventType.returned: 'returned',
  SupplyEventType.rejected: 'rejected',
  SupplyEventType.funded: 'funded',
  SupplyEventType.purchased: 'purchased',
  SupplyEventType.received: 'received',
  SupplyEventType.closed: 'closed',
  SupplyEventType.cancelled: 'cancelled',
};

_SupplyPhoto _$SupplyPhotoFromJson(Map<String, dynamic> json) => _SupplyPhoto(
  id: json['id'] as String,
  url: readStorageUrl(json, 'url') as String,
);

Map<String, dynamic> _$SupplyPhotoToJson(_SupplyPhoto instance) =>
    <String, dynamic>{'id': instance.id, 'url': instance.url};
