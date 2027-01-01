import 'package:buildflow/core/error/failures.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/features/auth/domain/entities/user.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/supply/data/fake_supply_repository.dart';
import 'package:buildflow/features/supply/data/fake_supply_store.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:flutter_test/flutter_test.dart';

/// The demo server follows the rules of the real one
/// (supabase/tests/database/080_supply.sql).
void main() {
  late FakeSupplyStore store;
  setUp(() => store = FakeSupplyStore());

  FakeSupplyRepository as(UserRole role) => FakeSupplyRepository(
        store: store,
        user: User(
          id: role == UserRole.foreman ? 'user-foreman-1' : role.name,
          email: '${role.name}@test.kg',
          name: role.name,
          role: role,
          companyId: 'company-1',
        ),
      );

  FailureCode? code(Result<SupplyRequest> result) => switch (result) {
        Err(:final failure) => failure.code,
        Success() => null,
      };

  test('the same client id creates one request', () async {
    final repo = as(UserRole.foreman);
    Future<Result<SupplyRequest>> send() => repo.createRequest(
          projectId: 'project-1',
          projectName: 'Ала-Тоо',
          clientId: 'same',
          items: [(name: 'Песок', quantity: 3, unit: 'м³')],
          note: '',
        );
    final first = (await send()).value;
    final second = (await send()).value;
    expect(second.id, first.id);
    expect(first.number, 7);
  });

  test('a step out of turn is a conflict, of another role forbidden', () async {
    // supply-6 waits for prices.
    expect(
      code(await as(UserRole.accountant).fund('supply-6', SupplyPayment.cash)),
      FailureCode.conflict,
    );
    expect(
      code(await as(UserRole.foreman).fund('supply-4', SupplyPayment.cash)),
      FailureCode.forbidden,
    );
  });

  test('a changed total is not approved', () async {
    final owner = as(UserRole.owner);
    expect(code(await owner.approve('supply-5', total: 1)), FailureCode.conflict);
    final approved = (await owner.approve('supply-5', total: 65850)).value;
    expect(approved.status, SupplyStatus.approved);
    expect(approved.events.last.amount, 65850);
  });

  test('a short delivery stays open and may be closed with a reason', () async {
    final foreman = as(UserRole.foreman);
    Future<Result<SupplyRequest>> receive(double rebar, double wire) =>
        foreman.receive(
          'supply-2',
          quantities: {'supply-2-1': rebar, 'supply-2-2': wire},
          comment: '',
          photos: const [],
        );
    expect(code(await receive(0, 0)), FailureCode.validation);
    expect((await receive(2, 40)).value.status, SupplyStatus.partial);
    expect(code(await receive(1, 40)), FailureCode.validation);
    expect(code(await foreman.close('supply-2', ' ')), FailureCode.validation);
    final closed = (await foreman.close('supply-2', 'Остаток не нужен')).value;
    expect(closed.status, SupplyStatus.received);
    expect(closed.events.last.type, SupplyEventType.closed);
  });
}
