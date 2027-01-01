import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/photos/compressed_photo.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';

/// Supply requests. Every step returns the request after it. A step the
/// request isn't at any more fails with `FailureCode.conflict`.
abstract class SupplyRepository {
  /// The requests the user sees, the last changed first.
  Future<Result<List<SupplyRequest>>> getRequests();

  /// Foreman. Sending the same [clientId] again doesn't create a second one.
  Future<Result<SupplyRequest>> createRequest({
    required String projectId,
    required String projectName,
    required String clientId,
    required List<SupplyDraftItem> items,
    required String note,
    DateTime? neededBy,
  });

  /// Supplier: soms per unit by item id, for every item.
  Future<Result<SupplyRequest>> setPrices(
    String id,
    Map<String, double> prices, {
    required String comment,
  });

  /// Owner: approves exactly [total], the one they saw.
  Future<Result<SupplyRequest>> approve(String id, {required double total});

  /// Owner: back to the supplier for other prices.
  Future<Result<SupplyRequest>> returnToSupplier(String id, String comment);

  /// Supplier or owner.
  Future<Result<SupplyRequest>> reject(String id, String comment);

  /// The author, before the prices are set.
  Future<Result<SupplyRequest>> cancel(String id);

  /// Accountant: the approved money was given.
  Future<Result<SupplyRequest>> fund(String id, SupplyPayment method);

  /// Supplier: bought for [spent], with photos of the receipts.
  Future<Result<SupplyRequest>> purchase(
    String id, {
    required double spent,
    required String comment,
    required List<CompressedPhoto> photos,
  });

  /// Foreman: how much has arrived so far in all, by item id.
  Future<Result<SupplyRequest>> receive(
    String id, {
    required Map<String, double> quantities,
    required String comment,
    required List<CompressedPhoto> photos,
  });

  /// Foreman or owner: the missing rest won't come.
  Future<Result<SupplyRequest>> close(String id, String comment);
}
