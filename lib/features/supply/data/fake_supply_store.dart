import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_event.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';

/// The company's supply requests in demo mode: an in-memory stand-in for the
/// server that outlives sign-out, so the whole flow can be played on one
/// phone by signing in as one role after another.
class FakeSupplyStore {
  FakeSupplyStore() {
    requests.addAll(_seed());
  }

  final List<SupplyRequest> requests = [];

  /// Created requests by the client id they were sent with.
  final Map<String, String> byClientId = {};

  int _ids = 100;
  String nextId(String prefix) => '$prefix-${_ids++}';

  int get nextNumber =>
      requests.fold(0, (max, r) => r.number > max ? r.number : max) + 1;

  void put(SupplyRequest request) {
    requests
      ..removeWhere((r) => r.id == request.id)
      ..add(request);
  }

  // ── Demo data ──────────────────────────────────────────────

  static const _foreman = ('user-foreman-1', 'Бакыт Касымов');
  static const _foreman2 = ('user-foreman-2', 'Данияр Жумабеков');
  static const _supplier = ('user-supplier-1', 'Нурбек Сатыбалдиев');
  static const _accountant = ('user-accountant-1', 'Айгуль Осмонова');
  static const _owner = ('user-owner-1', 'Асан Бекович');

  /// One request at every step, so each role has something to do.
  static List<SupplyRequest> _seed() {
    final now = DateTime.now().toUtc();
    DateTime ago(Duration d) => now.subtract(d);
    DateTime day(int days) {
      final d = DateTime.now().add(Duration(days: days));
      return DateTime(d.year, d.month, d.day);
    }

    SupplyEvent event(
      String id,
      SupplyEventType type,
      (String, String) actor,
      Duration when, {
      double? amount,
      String comment = '',
      List<SupplyPhoto> photos = const [],
    }) =>
        SupplyEvent(
          id: id,
          type: type,
          actorId: actor.$1,
          actorName: actor.$2,
          createdAt: ago(when),
          amount: amount,
          comment: comment,
          photos: photos,
        );

    return [
      SupplyRequest(
        id: 'supply-1',
        number: 1,
        projectId: 'project-1',
        projectName: 'ЖК «Ала-Тоо Резиденс»',
        authorId: _foreman.$1,
        authorName: _foreman.$2,
        status: SupplyStatus.received,
        items: const [
          SupplyItem(
            id: 'supply-1-1',
            name: 'Бетон М300',
            quantity: 42,
            unit: 'м³',
            price: 4800,
            receivedQuantity: 42,
          ),
        ],
        events: [
          event('e-1', SupplyEventType.created, _foreman, const Duration(days: 9)),
          event('e-2', SupplyEventType.priced, _supplier, const Duration(days: 8), amount: 201600),
          event('e-3', SupplyEventType.approved, _owner, const Duration(days: 8), amount: 201600),
          event('e-4', SupplyEventType.funded, _accountant, const Duration(days: 7), amount: 201600),
          event(
            'e-5',
            SupplyEventType.purchased,
            _supplier,
            const Duration(days: 6),
            amount: 199000,
            comment: 'Дали скидку за объём',
            photos: const [SupplyPhoto(id: 'sp-1', url: 'fake:receipt-1')],
          ),
          event('e-6', SupplyEventType.received, _foreman, const Duration(days: 5)),
        ],
        createdAt: ago(const Duration(days: 9)),
        updatedAt: ago(const Duration(days: 5)),
        totalAmount: 201600,
        paymentMethod: SupplyPayment.transfer,
        spentAmount: 199000,
      ),
      SupplyRequest(
        id: 'supply-2',
        number: 2,
        projectId: 'project-1',
        projectName: 'ЖК «Ала-Тоо Резиденс»',
        authorId: _foreman.$1,
        authorName: _foreman.$2,
        status: SupplyStatus.purchased,
        items: const [
          SupplyItem(
            id: 'supply-2-1',
            name: 'Арматура 16 мм',
            quantity: 2.5,
            unit: 'т',
            price: 61000,
          ),
          SupplyItem(
            id: 'supply-2-2',
            name: 'Проволока вязальная',
            quantity: 40,
            unit: 'кг',
            price: 120,
          ),
        ],
        events: [
          event('e-7', SupplyEventType.created, _foreman, const Duration(days: 4)),
          event('e-8', SupplyEventType.priced, _supplier, const Duration(days: 3), amount: 157300),
          event('e-9', SupplyEventType.approved, _owner, const Duration(days: 3), amount: 157300),
          event('e-10', SupplyEventType.funded, _accountant, const Duration(days: 2), amount: 157300),
          event('e-11', SupplyEventType.purchased, _supplier, const Duration(hours: 5), amount: 158500),
        ],
        createdAt: ago(const Duration(days: 4)),
        updatedAt: ago(const Duration(hours: 5)),
        neededBy: day(1),
        totalAmount: 157300,
        paymentMethod: SupplyPayment.cash,
        spentAmount: 158500,
      ),
      SupplyRequest(
        id: 'supply-3',
        number: 3,
        projectId: 'project-2',
        projectName: 'Коттеджный посёлок «Горный»',
        authorId: _foreman2.$1,
        authorName: _foreman2.$2,
        status: SupplyStatus.funded,
        items: const [
          SupplyItem(
            id: 'supply-3-1',
            name: 'Кирпич 250×120×65',
            quantity: 6000,
            unit: 'шт',
            price: 14,
          ),
        ],
        events: [
          event('e-12', SupplyEventType.created, _foreman2, const Duration(days: 3)),
          event('e-13', SupplyEventType.priced, _supplier, const Duration(days: 2), amount: 84000),
          event('e-14', SupplyEventType.approved, _owner, const Duration(days: 1), amount: 84000),
          event('e-15', SupplyEventType.funded, _accountant, const Duration(hours: 8), amount: 84000),
        ],
        createdAt: ago(const Duration(days: 3)),
        updatedAt: ago(const Duration(hours: 8)),
        neededBy: day(2),
        totalAmount: 84000,
        paymentMethod: SupplyPayment.cash,
      ),
      SupplyRequest(
        id: 'supply-4',
        number: 4,
        projectId: 'project-2',
        projectName: 'Коттеджный посёлок «Горный»',
        authorId: _foreman.$1,
        authorName: _foreman.$2,
        status: SupplyStatus.approved,
        items: const [
          SupplyItem(
            id: 'supply-4-1',
            name: 'Брус 150×200',
            quantity: 8,
            unit: 'м³',
            price: 23500,
          ),
        ],
        events: [
          event('e-16', SupplyEventType.created, _foreman, const Duration(days: 2)),
          event('e-17', SupplyEventType.priced, _supplier, const Duration(days: 1), amount: 188000),
          event('e-18', SupplyEventType.approved, _owner, const Duration(hours: 4), amount: 188000),
        ],
        createdAt: ago(const Duration(days: 2)),
        updatedAt: ago(const Duration(hours: 4)),
        neededBy: day(3),
        totalAmount: 188000,
      ),
      SupplyRequest(
        id: 'supply-5',
        number: 5,
        projectId: 'project-1',
        projectName: 'ЖК «Ала-Тоо Резиденс»',
        authorId: _foreman.$1,
        authorName: _foreman.$2,
        status: SupplyStatus.priced,
        note: 'Цемент нужен в мешках, не россыпью',
        items: const [
          SupplyItem(
            id: 'supply-5-1',
            name: 'Цемент М400',
            quantity: 120,
            unit: 'мешок',
            price: 430,
          ),
          SupplyItem(
            id: 'supply-5-2',
            name: 'Песок мытый',
            quantity: 15,
            unit: 'м³',
            price: 950,
          ),
        ],
        events: [
          event('e-19', SupplyEventType.created, _foreman, const Duration(days: 1)),
          event('e-20', SupplyEventType.priced, _supplier, const Duration(hours: 3), amount: 65850),
        ],
        createdAt: ago(const Duration(days: 1)),
        updatedAt: ago(const Duration(hours: 3)),
        neededBy: day(4),
        totalAmount: 65850,
      ),
      SupplyRequest(
        id: 'supply-6',
        number: 6,
        projectId: 'project-1',
        projectName: 'ЖК «Ала-Тоо Резиденс»',
        authorId: _foreman.$1,
        authorName: _foreman.$2,
        status: SupplyStatus.requested,
        items: const [
          SupplyItem(
            id: 'supply-6-1',
            name: 'Опалубка фанера 18 мм',
            quantity: 60,
            unit: 'лист',
          ),
          SupplyItem(
            id: 'supply-6-2',
            name: 'Саморезы 3,5×45',
            quantity: 10,
            unit: 'кг',
          ),
        ],
        events: [
          event('e-21', SupplyEventType.created, _foreman, const Duration(hours: 2)),
        ],
        createdAt: ago(const Duration(hours: 2)),
        updatedAt: ago(const Duration(hours: 2)),
        neededBy: day(5),
      ),
    ];
  }
}
