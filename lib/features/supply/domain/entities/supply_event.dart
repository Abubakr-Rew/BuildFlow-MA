import 'package:buildflow/core/remote_files/storage_ref.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'supply_event.freezed.dart';
part 'supply_event.g.dart';

/// A step of a supply request: who did what and when.
@freezed
abstract class SupplyEvent with _$SupplyEvent {
  const factory SupplyEvent({
    required String id,
    required SupplyEventType type,
    required String actorId,
    required String actorName,
    required DateTime createdAt,
    @Default('') String comment,

    /// The total that was set, approved, given or spent.
    double? amount,

    /// Receipts of a purchase, photos of a delivery.
    @Default([]) List<SupplyPhoto> photos,
  }) = _SupplyEvent;

  factory SupplyEvent.fromJson(Map<String, dynamic> json) =>
      _$SupplyEventFromJson(json);
}

@freezed
abstract class SupplyPhoto with _$SupplyPhoto {
  const factory SupplyPhoto({
    required String id,

    /// `fake:`, a local path, or `storage:<bucket>/<path>` of the server.
    @JsonKey(readValue: readStorageUrl) required String url,
  }) = _SupplyPhoto;

  factory SupplyPhoto.fromJson(Map<String, dynamic> json) =>
      _$SupplyPhotoFromJson(json);
}
