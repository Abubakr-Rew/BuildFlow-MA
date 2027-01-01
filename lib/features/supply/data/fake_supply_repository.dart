import 'dart:math';

import 'package:buildflow/core/error/failures.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/photos/compressed_photo.dart';
import 'package:buildflow/features/auth/domain/entities/user.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/supply/data/fake_supply_store.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_event.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/domain/repositories/supply_repository.dart';

/// [SupplyRepository] over the shared [FakeSupplyStore], acting as [user]
/// with the server's rules: role, then status.
class FakeSupplyRepository implements SupplyRepository {
  FakeSupplyRepository({required this.store, required this.user});

  final FakeSupplyStore store;
  final User? user;
  final _random = Random();

  Future<void> _simulateLatency() => Future<void>.delayed(
        Duration(milliseconds: 200 + _random.nextInt(400)),
      );

  static Err<SupplyRequest> _err(FailureCode code, String message) =>
      Err(Failure(code, message: message));

  @override
  Future<Result<List<SupplyRequest>>> getRequests() async {
    await _simulateLatency();
    return Success(
      [...store.requests]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
    );
  }

  @override
  Future<Result<SupplyRequest>> createRequest({
    required String projectId,
    required String projectName,
    required String clientId,
    required List<SupplyDraftItem> items,
    required String note,
    DateTime? neededBy,
  }) async {
    await _simulateLatency();
    final me = user;
    if (me == null || !me.role.isForeman) {
      return _err(FailureCode.forbidden, 'Foremen only');
    }
    if (items.isEmpty ||
        items.any((i) => i.name.trim().isEmpty || i.quantity <= 0)) {
      return _err(FailureCode.validation, 'Invalid items');
    }
    final sent = store.byClientId[clientId];
    if (sent != null) {
      return Success(store.requests.firstWhere((r) => r.id == sent));
    }
    final now = DateTime.now().toUtc();
    final id = store.nextId('supply');
    final request = SupplyRequest(
      id: id,
      number: store.nextNumber,
      projectId: projectId,
      projectName: projectName,
      authorId: me.id,
      authorName: me.name,
      status: SupplyStatus.requested,
      note: note.trim(),
      neededBy: neededBy,
      items: [
        for (final (i, item) in items.indexed)
          SupplyItem(
            id: '$id-${i + 1}',
            name: item.name.trim(),
            quantity: item.quantity,
            unit: item.unit,
          ),
      ],
      events: [_event(me, SupplyEventType.created, comment: note.trim())],
      createdAt: now,
      updatedAt: now,
    );
    store
      ..byClientId[clientId] = id
      ..put(request);
    return Success(request);
  }

  SupplyEvent _event(
    User actor,
    SupplyEventType type, {
    String comment = '',
    double? amount,
    List<CompressedPhoto> photos = const [],
  }) =>
      SupplyEvent(
        id: store.nextId('event'),
        type: type,
        actorId: actor.id,
        actorName: actor.name,
        createdAt: DateTime.now().toUtc(),
        comment: comment.trim(),
        amount: amount,
        // The compressed copies stay where they are and serve as uploaded.
        photos: [
          for (final photo in photos)
            SupplyPhoto(id: store.nextId('photo'), url: photo.path),
        ],
      );

  /// One step: [user] must have one of [roles] and the request one of
  /// [from]; [change] then returns it changed, or `null` for bad data.
  Future<Result<SupplyRequest>> _step(
    String id, {
    required Set<UserRole> roles,
    required Set<SupplyStatus> from,
    required SupplyEventType type,
    required SupplyRequest? Function(SupplyRequest request) change,
    String comment = '',
    bool commentRequired = false,
    double? Function(SupplyRequest request)? amount,
    List<CompressedPhoto> photos = const [],
  }) async {
    await _simulateLatency();
    final me = user;
    if (me == null || !roles.contains(me.role)) {
      return _err(FailureCode.forbidden, 'Wrong role');
    }
    if (commentRequired && comment.trim().isEmpty) {
      return _err(FailureCode.validation, 'A comment is required');
    }
    final request = store.requests.where((r) => r.id == id).firstOrNull;
    if (request == null) {
      return _err(FailureCode.notFound, 'Supply request $id not found');
    }
    if (!from.contains(request.status)) {
      return _err(FailureCode.conflict, 'Status is ${request.status.name}');
    }
    final changed = change(request);
    if (changed == null) return _err(FailureCode.validation, 'Invalid data');
    final event = _event(
      me,
      type,
      comment: comment,
      amount: amount?.call(changed),
      photos: photos,
    );
    final saved = changed.copyWith(
      events: [...request.events, event],
      updatedAt: event.createdAt,
    );
    store.put(saved);
    return Success(saved);
  }

  @override
  Future<Result<SupplyRequest>> setPrices(
    String id,
    Map<String, double> prices, {
    required String comment,
  }) =>
      _step(
        id,
        roles: {UserRole.supplier},
        from: {SupplyStatus.requested},
        type: SupplyEventType.priced,
        comment: comment,
        amount: (r) => r.totalAmount,
        change: (r) {
          if (r.items.any((i) => (prices[i.id] ?? -1) < 0)) return null;
          final items = [
            for (final i in r.items) i.copyWith(price: prices[i.id]),
          ];
          final total = items.fold<double>(0, (sum, i) => sum + i.total!);
          if (total <= 0) return null;
          return r.copyWith(
            items: items,
            totalAmount: (total * 100).round() / 100,
            status: SupplyStatus.priced,
          );
        },
      );

  @override
  Future<Result<SupplyRequest>> approve(
    String id, {
    required double total,
  }) async {
    final current = store.requests.where((r) => r.id == id).firstOrNull;
    if (current?.status == SupplyStatus.priced &&
        current?.totalAmount != total) {
      await _simulateLatency();
      return _err(FailureCode.conflict, 'The total is different now');
    }
    return _step(
      id,
      roles: {UserRole.owner},
      from: {SupplyStatus.priced},
      type: SupplyEventType.approved,
      amount: (r) => r.totalAmount,
      change: (r) => r.copyWith(status: SupplyStatus.approved),
    );
  }

  @override
  Future<Result<SupplyRequest>> returnToSupplier(String id, String comment) =>
      _step(
        id,
        roles: {UserRole.owner},
        from: {SupplyStatus.priced},
        type: SupplyEventType.returned,
        comment: comment,
        commentRequired: true,
        change: (r) => r.copyWith(status: SupplyStatus.requested),
      );

  @override
  Future<Result<SupplyRequest>> reject(String id, String comment) => _step(
        id,
        roles: {UserRole.supplier, UserRole.owner},
        from: {
          SupplyStatus.requested,
          if (user?.role.isOwner ?? false) SupplyStatus.priced,
        },
        type: SupplyEventType.rejected,
        comment: comment,
        commentRequired: true,
        change: (r) => r.copyWith(status: SupplyStatus.rejected),
      );

  @override
  Future<Result<SupplyRequest>> cancel(String id) => _step(
        id,
        roles: {UserRole.foreman},
        from: {SupplyStatus.requested},
        type: SupplyEventType.cancelled,
        change: (r) => r.copyWith(status: SupplyStatus.cancelled),
      );

  @override
  Future<Result<SupplyRequest>> fund(String id, SupplyPayment method) => _step(
        id,
        roles: {UserRole.accountant},
        from: {SupplyStatus.approved},
        type: SupplyEventType.funded,
        amount: (r) => r.totalAmount,
        change: (r) =>
            r.copyWith(status: SupplyStatus.funded, paymentMethod: method),
      );

  @override
  Future<Result<SupplyRequest>> purchase(
    String id, {
    required double spent,
    required String comment,
    required List<CompressedPhoto> photos,
  }) =>
      _step(
        id,
        roles: {UserRole.supplier},
        from: {SupplyStatus.funded},
        type: SupplyEventType.purchased,
        comment: comment,
        photos: photos,
        amount: (r) => r.spentAmount,
        change: (r) => spent < 0
            ? null
            : r.copyWith(status: SupplyStatus.purchased, spentAmount: spent),
      );

  @override
  Future<Result<SupplyRequest>> receive(
    String id, {
    required Map<String, double> quantities,
    required String comment,
    required List<CompressedPhoto> photos,
  }) =>
      _step(
        id,
        roles: {UserRole.foreman},
        from: {SupplyStatus.purchased, SupplyStatus.partial},
        type: SupplyEventType.received,
        comment: comment,
        photos: photos,
        change: (r) {
          if (r.items.any(
            (i) => (quantities[i.id] ?? -1) < i.receivedQuantity,
          )) {
            return null;
          }
          final items = [
            for (final i in r.items)
              i.copyWith(receivedQuantity: quantities[i.id]!),
          ];
          if (items.every((i) => i.receivedQuantity == 0)) return null;
          final complete = items.every((i) => i.receivedQuantity >= i.quantity);
          return r.copyWith(
            items: items,
            status: complete ? SupplyStatus.received : SupplyStatus.partial,
          );
        },
      );

  @override
  Future<Result<SupplyRequest>> close(String id, String comment) => _step(
        id,
        roles: {UserRole.foreman, UserRole.owner},
        from: {SupplyStatus.partial},
        type: SupplyEventType.closed,
        comment: comment,
        commentRequired: true,
        change: (r) => r.copyWith(status: SupplyStatus.received),
      );
}
