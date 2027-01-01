import 'package:buildflow/features/auth/domain/entities/user.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';

/// What a user can do with a supply request.
enum SupplyAction {
  setPrices,
  approve,
  returnToSupplier,
  reject,
  cancel,
  fund,
  purchase,
  receive,
  close,
}

/// The role an open request waits for; `null` for a closed one.
UserRole? supplyAwaits(SupplyStatus status) => switch (status) {
      SupplyStatus.requested || SupplyStatus.funded => UserRole.supplier,
      SupplyStatus.priced => UserRole.owner,
      SupplyStatus.approved => UserRole.accountant,
      SupplyStatus.purchased || SupplyStatus.partial => UserRole.foreman,
      SupplyStatus.received ||
      SupplyStatus.rejected ||
      SupplyStatus.cancelled =>
        null,
    };

/// What [user] can do with [request] now, the main action first. The server
/// has the same rules and the last word (supply RPCs in supabase/).
List<SupplyAction> supplyActions(User user, SupplyRequest request) =>
    switch ((user.role, request.status)) {
      (UserRole.supplier, SupplyStatus.requested) => const [
          SupplyAction.setPrices,
          SupplyAction.reject,
        ],
      (UserRole.supplier, SupplyStatus.funded) => const [SupplyAction.purchase],
      (UserRole.owner, SupplyStatus.requested) => const [SupplyAction.reject],
      (UserRole.owner, SupplyStatus.priced) => const [
          SupplyAction.approve,
          SupplyAction.returnToSupplier,
          SupplyAction.reject,
        ],
      (UserRole.owner, SupplyStatus.partial) => const [SupplyAction.close],
      (UserRole.accountant, SupplyStatus.approved) => const [SupplyAction.fund],
      (UserRole.foreman, SupplyStatus.requested)
          when request.authorId == user.id =>
        const [SupplyAction.cancel],
      (UserRole.foreman, SupplyStatus.purchased) => const [
          SupplyAction.receive,
        ],
      (UserRole.foreman, SupplyStatus.partial) => const [
          SupplyAction.receive,
          SupplyAction.close,
        ],
      _ => const [],
    };
