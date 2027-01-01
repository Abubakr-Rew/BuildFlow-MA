import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/photos/compressed_photo.dart';
import 'package:buildflow/core/supabase/json.dart';
import 'package:buildflow/core/supabase/supabase_gateway.dart';
import 'package:buildflow/core/supabase/supabase_uploads.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/domain/repositories/supply_repository.dart';

/// [SupplyRepository] over the supply RPCs. Photos are uploaded first, like
/// those of a report, and a retried step doesn't upload them again.
class SupabaseSupplyRepository implements SupplyRepository {
  SupabaseSupplyRepository({required this.gateway, required this.uploads});

  final SupabaseGateway gateway;
  final SupabaseUploads uploads;

  Future<Result<SupplyRequest>> _step(
    String function,
    Map<String, dynamic> params,
  ) =>
      gateway.rpc(function, one(SupplyRequest.fromJson), params: params);

  @override
  Future<Result<List<SupplyRequest>>> getRequests() =>
      gateway.rpc('get_supply_requests', listOf(SupplyRequest.fromJson));

  /// [projectName] isn't sent: the server knows it.
  @override
  Future<Result<SupplyRequest>> createRequest({
    required String projectId,
    required String projectName,
    required String clientId,
    required List<SupplyDraftItem> items,
    required String note,
    DateTime? neededBy,
  }) =>
      _step('create_supply_request', {
        'p_project_id': projectId,
        'p_client_id': clientId,
        'p_items': [
          for (final item in items)
            {'name': item.name, 'quantity': item.quantity, 'unit': item.unit},
        ],
        'p_note': note,
        'p_needed_by': neededBy == null ? null : _day(neededBy),
      });

  /// `2027-02-01`: a calendar day, without a time or a zone.
  static String _day(DateTime day) => '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  @override
  Future<Result<SupplyRequest>> setPrices(
    String id,
    Map<String, double> prices, {
    required String comment,
  }) =>
      _step('price_supply_request', {
        'p_id': id,
        'p_prices': [
          for (final MapEntry(:key, :value) in prices.entries)
            {'itemId': key, 'price': value},
        ],
        'p_comment': comment,
      });

  @override
  Future<Result<SupplyRequest>> approve(String id, {required double total}) =>
      _step('approve_supply_request', {'p_id': id, 'p_total': total});

  @override
  Future<Result<SupplyRequest>> returnToSupplier(String id, String comment) =>
      _step('return_supply_request', {'p_id': id, 'p_comment': comment});

  @override
  Future<Result<SupplyRequest>> reject(String id, String comment) =>
      _step('reject_supply_request', {'p_id': id, 'p_comment': comment});

  @override
  Future<Result<SupplyRequest>> cancel(String id) =>
      _step('cancel_supply_request', {'p_id': id});

  @override
  Future<Result<SupplyRequest>> fund(String id, SupplyPayment method) =>
      _step('fund_supply_request', {'p_id': id, 'p_method': method.name});

  @override
  Future<Result<SupplyRequest>> purchase(
    String id, {
    required double spent,
    required String comment,
    required List<CompressedPhoto> photos,
  }) async =>
      switch (await _upload(photos)) {
        Err(:final failure) => Err(failure),
        Success(:final data) => await _step('purchase_supply_request', {
            'p_id': id,
            'p_spent': spent,
            'p_comment': comment,
            'p_photos': data,
          }),
      };

  @override
  Future<Result<SupplyRequest>> receive(
    String id, {
    required Map<String, double> quantities,
    required String comment,
    required List<CompressedPhoto> photos,
  }) async =>
      switch (await _upload(photos)) {
        Err(:final failure) => Err(failure),
        Success(:final data) => await _step('receive_supply_request', {
            'p_id': id,
            'p_items': [
              for (final MapEntry(:key, :value) in quantities.entries)
                {'itemId': key, 'quantity': value},
            ],
            'p_comment': comment,
            'p_photos': data,
          }),
      };

  @override
  Future<Result<SupplyRequest>> close(String id, String comment) =>
      _step('close_supply_request', {'p_id': id, 'p_comment': comment});

  /// The attachment ids of [photos], in order, or the first failure.
  Future<Result<List<String>>> _upload(List<CompressedPhoto> photos) async {
    final ids = <String>[];
    for (final photo in photos) {
      final uploaded = await uploads.photo(photo);
      if (uploaded case Err(:final failure)) return Err(failure);
      ids.add(uploaded.value.attachmentId);
    }
    return Success(ids);
  }
}
