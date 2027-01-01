// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: json['id'] as String,
  email: json['email'] as String,
  name: json['name'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  companyId: json['companyId'] as String,
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'name': instance.name,
  'role': _$UserRoleEnumMap[instance.role]!,
  'companyId': instance.companyId,
};

const _$UserRoleEnumMap = {
  UserRole.owner: 'owner',
  UserRole.foreman: 'foreman',
  UserRole.worker: 'worker',
  UserRole.supplier: 'supplier',
  UserRole.accountant: 'accountant',
};
