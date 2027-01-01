-- Supply: who sees a request, who may do which step, and when.
begin;
select * from no_plan();

select tests.new_owner('owner@a.kg', 'Асан', 'А') as owner \gset
select tests.company_of(:'owner') as company \gset
select tests.new_member(:'company', 'foreman', 'f1@a.kg', 'Бакыт Касымов') as f1 \gset
select tests.new_member(:'company', 'foreman', 'f2@a.kg', 'Данияр') as f2 \gset
select tests.new_member(:'company', 'worker', 'w1@a.kg', 'Эрлан') as w1 \gset
select tests.new_member(:'company', 'supplier', 's1@a.kg', 'Нурбек') as s1 \gset
select tests.new_member(:'company', 'accountant', 'a1@a.kg', 'Айгуль') as a1 \gset
select tests.new_owner('owner@b.kg', 'Чужой', 'Б') as owner_b \gset
select tests.company_of(:'owner_b') as company_b \gset
select tests.new_member(:'company_b', 'supplier', 's1@b.kg', 'Чужой снабженец') as s_b \gset

select tests.login_as(:'owner');
select public.create_project('ЖК «Ала-Тоо»') ->> 'id' as p1 \gset
select public.update_project(:'p1', p_foreman_ids => array[:'f1'::uuid], p_worker_ids => array[:'w1'::uuid]) is not null as ok \gset

-- ── Invites ──────────────────────────────────────────────────

select is(public.create_invite('supplier') ->> 'role', 'supplier', 'an owner invites a supplier');
select is(public.create_invite('accountant') ->> 'role', 'accountant', 'and an accountant');
select is(tests.error_of($$ select public.create_invite('owner') $$), 'PT400 invalid_role', 'but not another owner');
select is(jsonb_array_length(public.get_members(null, 'supplier')), 1, 'members are filtered by the new role');

-- ── Create ───────────────────────────────────────────────────

select gen_random_uuid() as c1 \gset
select tests.login_as(:'f1');
select public.create_supply_request(:'p1', :'c1',
  '[{"name": " Цемент М400 ", "quantity": 50, "unit": "мешок"}, {"name": "Арматура 12 мм", "quantity": 1.5, "unit": "т"}]',
  'Для фундамента', '2027-02-01') as r1 \gset
select :'r1'::jsonb ->> 'id' as id \gset

select is(:'r1'::jsonb ->> 'status', 'requested', 'a new request waits for the supplier');
select is((:'r1'::jsonb ->> 'number')::int, 1, 'the first request of the company is №1');
select is(:'r1'::jsonb ->> 'projectName', 'ЖК «Ала-Тоо»', 'it names the project');
select is(:'r1'::jsonb ->> 'authorName', 'Бакыт Касымов', 'and the author');
select is(:'r1'::jsonb ->> 'neededBy', '2027-02-01', 'and the date');
select is(:'r1'::jsonb #>> '{items,0,name}', 'Цемент М400', 'names are trimmed, the order is kept');
select is((:'r1'::jsonb #>> '{items,1,quantity}')::numeric, 1.5, 'a quantity may be fractional');
select is(:'r1'::jsonb #>> '{events,0,type}', 'created', 'the history starts with the creation');

select is(
  public.create_supply_request(:'p1', :'c1', '[{"name": "Цемент", "quantity": 1, "unit": "т"}]') ->> 'id',
  :'id', 'the same client id again returns the same request');
select is(
  (public.create_supply_request(:'p1', gen_random_uuid(), '[{"name": "Песок", "quantity": 3, "unit": "м³"}]') ->> 'number')::int,
  2, 'the next one is №2');

select is(tests.error_of(format($$ select public.create_supply_request(%L, gen_random_uuid(), %L) $$, :'p1', bad)),
  'PT400 invalid_items', 'rejects ' || bad)
from (values ('[]'), ('{}'), ('[{"name": "", "quantity": 1, "unit": "т"}]'),
  ('[{"name": "Цемент", "quantity": 0, "unit": "т"}]'), ('[{"name": "Цемент", "quantity": -1, "unit": "т"}]'),
  ('[{"name": "Цемент", "quantity": "NaN", "unit": "т"}]'), ('[{"name": "Цемент", "quantity": "много", "unit": "т"}]'),
  ('[{"name": "Цемент", "quantity": 1}]'), ('[1]')) as t (bad);

select tests.login_as(:'f2');
select is(tests.error_of(format($$ select public.create_supply_request(%L, gen_random_uuid(), '[{"name": "Ц", "quantity": 1, "unit": "т"}]') $$, :'p1')),
  'PT404 not_found', 'a foreman of another project can''t order for this one');

-- ── Visibility ───────────────────────────────────────────────

select tests.login_as(:'f1');
select is(jsonb_array_length(public.get_supply_requests()), 2, 'the foreman sees the requests of the project');
select tests.login_as(:'f2');
select is(public.get_supply_requests(), '[]'::jsonb, 'a foreman of other projects sees none');
select is(tests.error_of(format($$ select public.get_supply_request(%L) $$, :'id')), 'PT404 not_found', 'nor one by id');
select tests.login_as(:'w1');
select is(public.get_supply_requests(), '[]'::jsonb, 'a worker sees none, even on the project');
select tests.login_as(:'s_b');
select is(public.get_supply_requests(), '[]'::jsonb, 'another company sees none');
select is(tests.error_of(format($$ select public.get_supply_request(%L) $$, :'id')), 'PT404 not_found', 'nor one by id');
select is(tests.error_of(format($$ select public.reject_supply_request(%L, 'нет') $$, :'id')), 'PT404 not_found', 'nor can it touch one');
select is((select count(*)::int from public.supply_items), 0, 'the items table is closed to it');
select is((select count(*)::int from public.supply_events), 0, 'and the history');
select tests.login_as(:'owner');
select is(jsonb_array_length(public.get_supply_requests()), 2, 'the owner sees every request');
select tests.login_as(:'a1');
select is(jsonb_array_length(public.get_supply_requests()), 2, 'the accountant too');
select is(public.get_projects(), '[]'::jsonb, 'but not the projects');
select is(public.get_reports(), '[]'::jsonb, 'nor the reports');
select tests.login_as(:'s1');
select is(public.get_supply_request(:'id') ->> 'projectName', 'ЖК «Ала-Тоо»', 'the supplier sees what the request is for');
select is(public.get_projects(), '[]'::jsonb, 'but not the projects');

-- ── Roles ────────────────────────────────────────────────────

create temp table steps (call text, role text) on commit drop;
grant all on steps to authenticated;
insert into steps values
  (format('select public.create_supply_request(%L, gen_random_uuid(), ''[{"name":"x","quantity":1,"unit":"т"}]'')', :'p1'), 'foreman'),
  (format('select public.price_supply_request(%L, ''[]'')', :'id'), 'supplier'),
  (format('select public.approve_supply_request(%L, 1)', :'id'), 'owner'),
  (format('select public.return_supply_request(%L, ''x'')', :'id'), 'owner'),
  (format('select public.reject_supply_request(%L, ''x'')', :'id'), 'supplier owner'),
  (format('select public.cancel_supply_request(%L)', :'id'), 'foreman'),
  (format('select public.fund_supply_request(%L, ''cash'')', :'id'), 'accountant'),
  (format('select public.purchase_supply_request(%L, 1)', :'id'), 'supplier'),
  (format('select public.receive_supply_request(%L, ''[]'')', :'id'), 'foreman'),
  (format('select public.close_supply_request(%L, ''x'')', :'id'), 'foreman owner');

select tests.login_as(:'owner');
select is_empty($$ select call from steps where role not like '%owner%' and tests.error_of(call) <> 'PT403 wrong_role' $$, 'an owner does no step of another role');
select tests.login_as(:'f1');
select is_empty($$ select call from steps where role not like '%foreman%' and tests.error_of(call) <> 'PT403 wrong_role' $$, 'nor does a foreman');
select tests.login_as(:'w1');
select is_empty($$ select call from steps where tests.error_of(call) <> 'PT403 wrong_role' $$, 'a worker does no step at all');
select tests.login_as(:'s1');
select is_empty($$ select call from steps where role not like '%supplier%' and tests.error_of(call) <> 'PT403 wrong_role' $$, 'nor does a supplier do others''');
select tests.login_as(:'a1');
select is_empty($$ select call from steps where role not like '%accountant%' and tests.error_of(call) <> 'PT403 wrong_role' $$, 'nor an accountant');

-- ── Steps out of turn ────────────────────────────────────────

select is(tests.error_of(format($$ select public.fund_supply_request(%L, 'cash') $$, :'id')), 'PT409 supply_changed',
  'no money before the approval');
select tests.login_as(:'s1');
select is(tests.error_of(format($$ select public.purchase_supply_request(%L, 100) $$, :'id')), 'PT409 supply_changed',
  'no purchase before the money');
select tests.login_as(:'owner');
select is(tests.error_of(format($$ select public.approve_supply_request(%L, 100) $$, :'id')), 'PT409 supply_changed',
  'no approval before the prices');
select tests.login_as(:'f1');
select is(tests.error_of(format($$ select public.receive_supply_request(%L, '[]') $$, :'id')), 'PT409 supply_changed',
  'no delivery before the purchase');

-- ── Prices ───────────────────────────────────────────────────

select :'r1'::jsonb #>> '{items,0,id}' as i1, :'r1'::jsonb #>> '{items,1,id}' as i2 \gset
select tests.login_as(:'s1');
select is(tests.error_of(format($$ select public.price_supply_request(%L, '[{"itemId": "%s", "price": 450}]') $$, :'id', :'i1')),
  'PT400 invalid_prices', 'every item needs a price');
select is(tests.error_of(format($$ select public.price_supply_request(%L, '[{"itemId": "%s", "price": -1}, {"itemId": "%s", "price": 5}]') $$, :'id', :'i1', :'i2')),
  'PT400 invalid_prices', 'and not a negative one');
select public.price_supply_request(:'id',
  format('[{"itemId": "%s", "price": 450}, {"itemId": "%s", "price": 62000.50}]', :'i1', :'i2')::jsonb) as priced \gset
select is((:'priced'::jsonb ->> 'totalAmount')::numeric, 115500.75, 'the server counts the total');
select is(:'priced'::jsonb ->> 'status', 'priced', 'it waits for the owner');
select is(tests.error_of(format($$ select public.reject_supply_request(%L, 'x') $$, :'id')), 'PT409 supply_changed',
  'the supplier can''t reject after pricing');

select tests.login_as(:'owner');
select is(tests.error_of(format($$ select public.return_supply_request(%L, ' ') $$, :'id')), 'PT400 comment_required',
  'a return needs a reason');
select public.return_supply_request(:'id', 'Дорогая арматура') as returned \gset
select is(:'returned'::jsonb ->> 'status', 'requested', 'returned prices go back to the supplier');
select is(:'returned'::jsonb #>> '{events,2,comment}', 'Дорогая арматура', 'with the reason in the history');

select tests.login_as(:'s1');
select public.price_supply_request(:'id',
  format('[{"itemId": "%s", "price": 450}, {"itemId": "%s", "price": 60000}]', :'i1', :'i2')::jsonb) is not null as ok \gset
select tests.login_as(:'owner');
select is(tests.error_of(format($$ select public.approve_supply_request(%L, 115500.75) $$, :'id')), 'PT409 supply_changed',
  'an owner can''t approve a total that has changed meanwhile');
select is(public.approve_supply_request(:'id', 112500) ->> 'status', 'approved', 'the current total is approved');
select is(tests.error_of(format($$ select public.approve_supply_request(%L, 112500) $$, :'id')), 'PT409 supply_changed',
  'once');
select is(tests.error_of(format($$ select public.reject_supply_request(%L, 'x') $$, :'id')), 'PT409 supply_changed',
  'and no rejection after it');

-- ── Money and purchase ───────────────────────────────────────

select tests.login_as(:'a1');
select is(tests.error_of(format($$ select public.fund_supply_request(%L, 'crypto') $$, :'id')), 'PT400 invalid_method', 'cash or a transfer');
select public.fund_supply_request(:'id', 'transfer') as funded \gset
select is(:'funded'::jsonb ->> 'paymentMethod', 'transfer', 'the way of payment is kept');
select is((:'funded'::jsonb #>> '{events,-1,amount}')::numeric, 112500::numeric, 'the history has the approved amount');

select tests.photo(:'s1') as receipt \gset
select tests.photo(:'f1') as foreign_photo \gset
select tests.login_as(:'s1');
select is(tests.error_of(format($$ select public.purchase_supply_request(%L, 'NaN') $$, :'id')), 'PT400 invalid_amount', 'NaN is not an amount');
select is(tests.error_of(format($$ select public.purchase_supply_request(%L, 100, '', array[%L::uuid]) $$, :'id', :'foreign_photo')),
  'PT403 attachment_forbidden', 'someone else''s photo can''t be attached');
select public.purchase_supply_request(:'id', 110000, 'Скидка', array[:'receipt'::uuid]) as bought \gset
select is(:'bought'::jsonb ->> 'status', 'purchased', 'the goods are on the way');
select is((:'bought'::jsonb ->> 'spentAmount')::numeric, 110000::numeric, 'with the real cost');
select is(:'bought'::jsonb #>> '{events,-1,photos,0,id}', :'receipt', 'and the receipt');

select tests.login_as(:'a1');
select is((select count(*)::int from public.attachments where id = :'receipt'), 1, 'the accountant sees the receipt');
select tests.login_as(:'f2');
select is((select count(*)::int from public.attachments where id = :'receipt'), 0, 'a foreman of another project doesn''t');

-- ── Delivery ─────────────────────────────────────────────────

select tests.login_as(:'f1');
select is(tests.error_of(format($$ select public.receive_supply_request(%L, '[{"itemId": "%s", "quantity": 50}]') $$, :'id', :'i1')),
  'PT400 invalid_items', 'every item is counted');
select is(tests.error_of(format($$ select public.receive_supply_request(%L, '[{"itemId": "%s", "quantity": 0}, {"itemId": "%s", "quantity": 0}]') $$, :'id', :'i1', :'i2')),
  'PT400 nothing_received', 'a delivery of nothing isn''t one');
select is(
  public.receive_supply_request(:'id', format('[{"itemId": "%s", "quantity": 30}, {"itemId": "%s", "quantity": 1.5}]', :'i1', :'i2')::jsonb) ->> 'status',
  'partial', 'a short delivery leaves the request open');
select is(tests.error_of(format($$ select public.receive_supply_request(%L, '[{"itemId": "%s", "quantity": 20}, {"itemId": "%s", "quantity": 1.5}]') $$, :'id', :'i1', :'i2')),
  'PT400 invalid_items', 'what has arrived can''t shrink');
select is(tests.error_of(format($$ select public.close_supply_request(%L, '') $$, :'id')), 'PT400 comment_required', 'closing short needs a reason');
select is(
  public.receive_supply_request(:'id', format('[{"itemId": "%s", "quantity": 50}, {"itemId": "%s", "quantity": 1.5}]', :'i1', :'i2')::jsonb) ->> 'status',
  'received', 'the rest completes it');
select is(tests.error_of(format($$ select public.close_supply_request(%L, 'x') $$, :'id')), 'PT409 supply_changed', 'a finished request stays finished');

-- ── The other endings ────────────────────────────────────────

select public.create_supply_request(:'p1', gen_random_uuid(), '[{"name": "Доска", "quantity": 1, "unit": "м³"}]') ->> 'id' as r3 \gset
select is(public.cancel_supply_request(:'r3') ->> 'status', 'cancelled', 'the author cancels a fresh request');
select public.create_supply_request(:'p1', gen_random_uuid(), '[{"name": "Доска", "quantity": 1, "unit": "м³"}]') ->> 'id' as r4 \gset
select tests.login_as(:'s1');
select is(public.reject_supply_request(:'r4', 'Есть на складе') ->> 'status', 'rejected', 'the supplier rejects it with a reason');

-- ── Realtime ─────────────────────────────────────────────────

reset role;
select ok((select count(*) > 0 from tests.events(:'owner', 'supply.updated') e where e ->> 'requestId' = :'id'), 'the owner hears of every step');
select ok((select count(*) > 0 from tests.events(:'a1', 'supply.updated')), 'the accountant too');
select ok((select count(*) > 0 from tests.events(:'f1', 'supply.updated')), 'and the foreman of the project');
select is((select count(*)::int from tests.events(:'f2', 'supply.updated')), 0, 'but not the other foreman');
select is((select count(*)::int from tests.events(:'w1', 'supply.updated')), 0, 'nor a worker');
select is((select count(*)::int from tests.events(:'s_b', 'supply.updated')), 0, 'nor another company');

-- ── A removed member ─────────────────────────────────────────

update public.profiles set removed_at = now() where id = :'s1';
select tests.login_as(:'s1');
select is(tests.error_of($$ select public.get_supply_requests() $$), 'PT403 account_removed', 'a removed supplier is out');
reset role;

select * from finish();
rollback;
