import 'dart:io';

import 'package:buildflow/core/error/failures.dart';
import 'package:buildflow/core/photos/compressed_photo.dart';
import 'package:buildflow/core/supabase/supabase_uploads.dart';
import 'package:buildflow/features/supply/data/supabase_supply_repository.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_supabase.dart';

/// A request as `private.supply_json` sends it.
Map<String, dynamic> _request({String status = 'purchased'}) => {
      'id': 's1',
      'number': 12,
      'projectId': 'p1',
      'projectName': 'Ала-Тоо',
      'authorId': 'f1',
      'authorName': 'Бакыт Касымов',
      'note': 'Для фундамента',
      'neededBy': '2027-02-01',
      'status': status,
      'totalAmount': 112500,
      'paymentMethod': 'transfer',
      'spentAmount': 110000.5,
      'items': [
        {
          'id': 'i1',
          'name': 'Цемент М400',
          'quantity': 50,
          'unit': 'мешок',
          'price': 450.0,
          'receivedQuantity': 0,
        },
      ],
      'events': [
        {
          'id': 'e1',
          'type': 'purchased',
          'actorId': 'u1',
          'actorName': 'Нурбек',
          'comment': 'Скидка',
          'amount': 110000.5,
          'createdAt': '2027-01-20T08:30:00Z',
          'photos': [
            {'id': 'a1', 'bucket': 'photos', 'path': 'c1/u1/a1.jpg'},
          ],
        },
      ],
      'createdAt': '2027-01-18T08:30:00Z',
      'updatedAt': '2027-01-20T08:30:00Z',
    };

void main() {
  late FakeSupabase supabase;
  late SupabaseSupplyRepository repo;
  late Directory dir;

  setUp(() async {
    supabase = FakeSupabase();
    await supabase.signIn('u1');
    repo = SupabaseSupplyRepository(
      gateway: supabase.gateway,
      uploads: SupabaseUploads(supabase.gateway),
    );
    dir = await Directory.systemTemp.createTemp('supply_repo_test');
  });
  tearDown(() async {
    await supabase.dispose();
    await dir.delete(recursive: true);
  });

  test('reads a request as the server sends it', () async {
    supabase.rpc('get_supply_requests', [_request()]);

    final request = (await repo.getRequests()).value.single;

    expect(request.number, 12);
    expect(request.status, SupplyStatus.purchased);
    expect(request.paymentMethod, SupplyPayment.transfer);
    expect(request.neededBy, DateTime(2027, 2));
    expect(request.items.single.total, 22500);
    expect(request.overspend, -2499.5);
    expect(
      request.events.single.photos.single.url,
      'storage:photos/c1/u1/a1.jpg',
    );
  });

  test('sends the day without a time and the client id', () async {
    supabase.rpc('create_supply_request', _request(status: 'requested'));

    await repo.createRequest(
      projectId: 'p1',
      projectName: 'не отправляется',
      clientId: 'c-1',
      items: [(name: 'Песок', quantity: 1.5, unit: 'м³')],
      note: '',
      neededBy: DateTime(2027, 2),
    );

    expect(supabase.rpcCalls('create_supply_request').single, {
      'p_project_id': 'p1',
      'p_client_id': 'c-1',
      'p_items': [
        {'name': 'Песок', 'quantity': 1.5, 'unit': 'м³'},
      ],
      'p_note': '',
      'p_needed_by': '2027-02-01',
    });
  });

  test('receipts are uploaded first and attached by id', () async {
    supabase
      ..rpc('create_upload', {
        'attachmentId': 'a1',
        'bucket': 'photos',
        'path': 'c1/u1/a1.jpg',
      })
      ..on(
        'POST',
        '/storage/v1/object/photos/c1/u1/a1.jpg',
        (_) => const FakeReply(200, {}),
      )
      ..rpc('purchase_supply_request', _request());
    final file = File('${dir.path}/receipt.jpg')..writeAsBytesSync([1, 2, 3]);

    final result = await repo.purchase(
      's1',
      spent: 110000.5,
      comment: 'Скидка',
      photos: [
        CompressedPhoto(path: file.path, width: 1200, height: 1600, bytes: 3),
      ],
    );

    expect(result.isSuccess, isTrue);
    expect(supabase.rpcCalls('purchase_supply_request').single, {
      'p_id': 's1',
      'p_spent': 110000.5,
      'p_comment': 'Скидка',
      'p_photos': ['a1'],
    });
  });

  test('a step someone else was faster with is a conflict', () async {
    supabase.rpcFails('approve_supply_request', 409, 'supply_changed');
    final result = await repo.approve('s1', total: 100);
    expect(result.failure.code, FailureCode.conflict);
  });

  test('a step of another role is forbidden', () async {
    supabase.rpcFails('fund_supply_request', 403, 'wrong_role');
    final result = await repo.fund('s1', SupplyPayment.cash);
    expect(result.failure.code, FailureCode.forbidden);
  });
}
