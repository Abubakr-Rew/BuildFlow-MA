import 'package:buildflow/features/auth/domain/entities/user.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/domain/supply_rules.dart';
import 'package:flutter_test/flutter_test.dart';

User _user(UserRole role, [String id = 'me']) => User(
      id: id,
      email: '$id@test.kg',
      name: id,
      role: role,
      companyId: 'c1',
    );

SupplyRequest _request(
  SupplyStatus status, {
  DateTime? neededBy,
  double? total,
  double? spent,
}) =>
    SupplyRequest(
      id: 's1',
      number: 1,
      projectId: 'p1',
      projectName: 'Ала-Тоо',
      authorId: 'me',
      authorName: 'Бакыт',
      status: status,
      items: const [],
      events: const [],
      createdAt: DateTime.utc(2027),
      updatedAt: DateTime.utc(2027),
      neededBy: neededBy,
      totalAmount: total,
      spentAmount: spent,
    );

void main() {
  test('every open request waits for a role that can act on it', () {
    for (final status in SupplyStatus.values) {
      final role = supplyAwaits(status);
      expect(role == null, status.isClosed, reason: status.name);
      if (role == null) continue;
      expect(
        supplyActions(_user(role), _request(status)),
        isNotEmpty,
        reason: status.name,
      );
    }
  });

  test('a closed request and a worker have nothing to do', () {
    for (final role in UserRole.values) {
      for (final status in SupplyStatus.values.where((s) => s.isClosed)) {
        expect(supplyActions(_user(role), _request(status)), isEmpty);
      }
    }
    for (final status in SupplyStatus.values) {
      expect(supplyActions(_user(UserRole.worker), _request(status)), isEmpty);
    }
  });

  test('only the accountant gives money, only the owner approves', () {
    for (final role in UserRole.values) {
      for (final status in SupplyStatus.values) {
        final actions = supplyActions(_user(role), _request(status));
        if (actions.contains(SupplyAction.fund)) {
          expect((role, status), (UserRole.accountant, SupplyStatus.approved));
        }
        if (actions.contains(SupplyAction.approve)) {
          expect((role, status), (UserRole.owner, SupplyStatus.priced));
        }
      }
    }
  });

  test('a foreman cancels only the own request', () {
    final request = _request(SupplyStatus.requested);
    expect(
      supplyActions(_user(UserRole.foreman), request),
      [SupplyAction.cancel],
    );
    expect(supplyActions(_user(UserRole.foreman, 'other'), request), isEmpty);
  });

  test('a request is overdue from the day after', () {
    final request = _request(
      SupplyStatus.purchased,
      neededBy: DateTime(2027, 2),
    );
    expect(request.isOverdue(DateTime(2027, 2, 1, 23, 59)), isFalse);
    expect(request.isOverdue(DateTime(2027, 2, 2)), isTrue);
    expect(
      request
          .copyWith(status: SupplyStatus.received)
          .isOverdue(DateTime(2027, 2, 2)),
      isFalse,
    );
  });

  test('the overspend is exact to a hundredth', () {
    final request = _request(SupplyStatus.purchased, total: 100.1, spent: 100.4);
    expect(request.overspend, 0.3);
    expect(_request(SupplyStatus.funded, total: 100).overspend, isNull);
  });
}
