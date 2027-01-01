import 'package:buildflow/core/config.dart';
import 'package:buildflow/core/error/failures.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/photos/compressed_photo.dart';
import 'package:buildflow/core/remote_files/remote_files_providers.dart';
import 'package:buildflow/core/supabase/supabase_providers.dart';
import 'package:buildflow/core/supabase/supabase_uploads.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/projects/domain/entities/project.dart';
import 'package:buildflow/features/projects/presentation/providers/project_provider.dart';
import 'package:buildflow/features/supply/data/fake_supply_repository.dart';
import 'package:buildflow/features/supply/data/fake_supply_store.dart';
import 'package:buildflow/features/supply/data/supabase_supply_repository.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/domain/repositories/supply_repository.dart';
import 'package:buildflow/features/supply/domain/supply_rules.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_ping_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── DI ───────────────────────────────────────────────────────

/// The demo «server» of supply requests, shared by all demo users.
final fakeSupplyStoreProvider =
    Provider<FakeSupplyStore>((ref) => FakeSupplyStore());

final supplyRepositoryProvider = Provider<SupplyRepository>(
  (ref) => switch (kBackend) {
    Backend.fake => FakeSupplyRepository(
        store: ref.watch(fakeSupplyStoreProvider),
        user: ref.watch(currentUserProvider),
      ),
    Backend.supabase => SupabaseSupplyRepository(
        gateway: ref.watch(supabaseGatewayProvider),
        uploads: SupabaseUploads(
          ref.watch(supabaseGatewayProvider),
          onUploaded: ref.watch(remoteFilesProvider).adopt,
        ),
      ),
  },
);

// ── Requests ─────────────────────────────────────────────────

/// Supply requests the user sees: a foreman those of the own projects, a
/// worker none, everyone else the whole company's.
final supplyProvider =
    AsyncNotifierProvider<SupplyNotifier, List<SupplyRequest>>(
  SupplyNotifier.new,
);

/// A single visible request, or `null` if it doesn't exist / isn't visible.
final supplyByIdProvider = Provider.family<AsyncValue<SupplyRequest?>, String>(
  (ref, id) => ref
      .watch(supplyProvider)
      .whenData((list) => list.where((r) => r.id == id).firstOrNull),
);

/// Requests waiting for the user's step: the badge of the «Снабжение» tab.
final supplyAwaitingProvider = Provider<List<SupplyRequest>>((ref) {
  final role = ref.watch(currentUserProvider)?.role;
  final requests = ref.watch(supplyProvider).valueOrNull ?? const [];
  return [
    for (final r in requests)
      if (role != null && supplyAwaits(r.status) == role) r,
  ];
});

class SupplyNotifier extends AsyncNotifier<List<SupplyRequest>> {
  @override
  Future<List<SupplyRequest>> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null || user.role.isWorker) return const [];
    ref.listen(supplyPingProvider, (_, __) => ref.invalidateSelf());
    final repo = ref.watch(supplyRepositoryProvider);

    final ownProjectIds = user.role.isForeman
        ? (await ref.watch(projectsProvider.future)).map((p) => p.id).toSet()
        : null;

    final result = await repo.getRequests();
    return result.when(
      success: (list) => [
        for (final r in list)
          if (ownProjectIds == null || ownProjectIds.contains(r.projectId)) r,
      ],
      failure: (f) => throw f,
    );
  }

  /// Runs a step and shows its outcome at once. If someone was faster, the
  /// list is loaded again, so the user sees what has happened.
  Future<Result<SupplyRequest>> _step(
    Future<Result<SupplyRequest>> Function(SupplyRepository repo) run,
  ) async {
    final result = await run(ref.read(supplyRepositoryProvider));
    switch (result) {
      case Success(:final data):
        final list = state.valueOrNull;
        if (list == null) {
          ref.invalidateSelf();
        } else {
          state = AsyncData([
            data,
            for (final r in list)
              if (r.id != data.id) r,
          ]);
        }
      case Err(:final failure):
        if (failure.code == FailureCode.conflict ||
            failure.code == FailureCode.notFound) {
          ref.invalidateSelf();
        }
    }
    return result;
  }

  Future<Result<SupplyRequest>> create({
    required Project project,
    required String clientId,
    required List<SupplyDraftItem> items,
    required String note,
    DateTime? neededBy,
  }) =>
      _step(
        (repo) => repo.createRequest(
          projectId: project.id,
          projectName: project.name,
          clientId: clientId,
          items: items,
          note: note,
          neededBy: neededBy,
        ),
      );

  Future<Result<SupplyRequest>> setPrices(
    String id,
    Map<String, double> prices, {
    String comment = '',
  }) =>
      _step((repo) => repo.setPrices(id, prices, comment: comment));

  Future<Result<SupplyRequest>> approve(String id, {required double total}) =>
      _step((repo) => repo.approve(id, total: total));

  Future<Result<SupplyRequest>> returnToSupplier(String id, String comment) =>
      _step((repo) => repo.returnToSupplier(id, comment));

  Future<Result<SupplyRequest>> reject(String id, String comment) =>
      _step((repo) => repo.reject(id, comment));

  Future<Result<SupplyRequest>> cancel(String id) =>
      _step((repo) => repo.cancel(id));

  Future<Result<SupplyRequest>> fund(String id, SupplyPayment method) =>
      _step((repo) => repo.fund(id, method));

  Future<Result<SupplyRequest>> purchase(
    String id, {
    required double spent,
    required List<CompressedPhoto> photos,
    String comment = '',
  }) =>
      _step(
        (repo) => repo.purchase(
          id,
          spent: spent,
          comment: comment,
          photos: photos,
        ),
      );

  Future<Result<SupplyRequest>> receive(
    String id, {
    required Map<String, double> quantities,
    required List<CompressedPhoto> photos,
    String comment = '',
  }) =>
      _step(
        (repo) => repo.receive(
          id,
          quantities: quantities,
          comment: comment,
          photos: photos,
        ),
      );

  Future<Result<SupplyRequest>> close(String id, String comment) =>
      _step((repo) => repo.close(id, comment));
}
