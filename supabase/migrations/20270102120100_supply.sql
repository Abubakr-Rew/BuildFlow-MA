-- Supply: material requests from the foreman's request to the delivery.
--
--   requested  foreman asks for materials         → supplier
--   priced     supplier sets the prices           → owner
--   approved   owner approves the total           → accountant
--   funded     accountant gives the money         → supplier
--   purchased  supplier bought, goods on the way  → foreman
--   partial    a part of the goods arrived        → foreman
--   received   everything arrived, or closed short
--   rejected / cancelled
--
-- Nobody writes to the tables directly: every step is an RPC that locks the
-- request, checks the role and the status and adds a line to the history.
-- A step that doesn't fit the status any more answers 409 `supply_changed`.
-- The app records payments, it doesn't make them.

-- ── Invites for the new roles ────────────────────────────────

alter table public.invites drop constraint invites_role_check;
alter table public.invites add constraint invites_role_check check (role <> 'owner');

create or replace function public.create_invite(p_role text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_owner();
  c_alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  v_code text;
  v_byte int;
  v_invite public.invites;
begin
  if p_role is null or p_role not in ('foreman', 'worker', 'supplier', 'accountant') then
    perform private.fail(400, 'invalid_role');
  end if;

  loop
    v_code := '';
    while char_length(v_code) < 6 loop
      v_byte := get_byte(extensions.gen_random_bytes(1), 0);
      -- 248 = 8 × 31: dropping the rest keeps every letter equally likely.
      if v_byte < 248 then
        v_code := v_code || substr(c_alphabet, v_byte % 31 + 1, 1);
      end if;
    end loop;

    begin
      insert into public.invites (code, company_id, role, created_by)
      values (v_code, me.company_id, p_role::public.user_role, me.id)
      returning * into v_invite;
      return private.invite_json(v_invite);
    exception when unique_violation then
      -- 31⁶ codes: a collision is rare, try another.
    end;
  end loop;
end;
$$;

create or replace function public.get_members(p_query text default null, p_role text default null)
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
declare
  v_query text := btrim(p_query);
  v_search boolean := p_query is not null or p_role is not null;
begin
  perform private.require_user();
  if p_role is not null
    and p_role not in ('owner', 'foreman', 'worker', 'supplier', 'accountant') then
    perform private.fail(400, 'invalid_role');
  end if;
  if p_query is not null and char_length(v_query) < 2 then
    return '[]'::jsonb;
  end if;

  return coalesce((
    select jsonb_agg(private.member_json(m) order by m.name collate "C", m.id)
    from (
      select * from public.profiles p
      where (p_role is null or p.role = p_role::public.user_role)
        and (v_query is null or private.name_matches(p.name, v_query))
      order by p.name collate "C", p.id
      limit case when v_search then 50 end
    ) m
  ), '[]'::jsonb);
end;
$$;

-- ── Tables ───────────────────────────────────────────────────

create type public.supply_status as enum (
  'requested', 'priced', 'approved', 'funded', 'purchased', 'partial',
  'received', 'rejected', 'cancelled'
);

create type public.supply_payment as enum ('cash', 'transfer');

create type public.supply_event_type as enum (
  'created', 'priced', 'approved', 'returned', 'rejected', 'funded',
  'purchased', 'received', 'closed', 'cancelled'
);

-- Money is in soms with two decimals.
create table public.supply_requests (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies (id),
  project_id uuid not null references public.projects (id) on delete cascade,
  author_id uuid not null references public.profiles (id),
  -- Chosen by the client, so a resent request isn't created twice.
  client_id uuid not null,
  -- «№12», counted per company.
  number int not null,
  note text not null default '' check (char_length(note) <= 1000),
  needed_by date,
  status public.supply_status not null default 'requested',
  -- Σ quantity × price, set by the supplier and approved by the owner.
  total_amount numeric(14, 2) check (total_amount > 0),
  payment_method public.supply_payment,
  -- What the purchase cost in the end.
  spent_amount numeric(14, 2) check (spent_amount >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (company_id, number),
  unique (author_id, client_id)
);

create index supply_requests_project_id_idx on public.supply_requests (project_id);
create index supply_requests_company_updated_idx
  on public.supply_requests (company_id, updated_at desc);

create table public.supply_items (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.supply_requests (id) on delete cascade,
  position smallint not null,
  name text not null check (char_length(btrim(name)) between 1 and 200),
  quantity numeric(12, 3) not null check (quantity > 0),
  unit text not null check (char_length(btrim(unit)) between 1 and 20),
  -- Per unit.
  price numeric(14, 2) check (price >= 0),
  received_quantity numeric(12, 3) not null default 0 check (received_quantity >= 0),
  unique (request_id, position)
);

-- The history: one line per step, never changed.
create table public.supply_events (
  id uuid primary key default gen_random_uuid(),
  seq bigint generated always as identity unique,
  request_id uuid not null references public.supply_requests (id) on delete cascade,
  actor_id uuid not null references public.profiles (id),
  type public.supply_event_type not null,
  comment text not null default '' check (char_length(comment) <= 1000),
  amount numeric(14, 2),
  created_at timestamptz not null default now()
);

create index supply_events_request_id_idx on public.supply_events (request_id, seq);
create index supply_events_actor_id_idx on public.supply_events (actor_id);

alter table public.supply_requests enable row level security;
alter table public.supply_items enable row level security;
alter table public.supply_events enable row level security;

revoke all on public.supply_requests, public.supply_items, public.supply_events
  from anon, authenticated;
grant select on public.supply_requests, public.supply_items, public.supply_events
  to authenticated;

-- ── Visibility ───────────────────────────────────────────────

-- Owners, suppliers and accountants see every request of the company,
-- foremen those of their projects, workers none.
create function private.can_see_supply(p_company_id uuid, p_project_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_company_id = private.company_id() and case private.user_role()
    when 'owner' then true
    when 'supplier' then true
    when 'accountant' then true
    when 'foreman' then private.is_project_member(p_project_id)
    else false
  end
$$;

create function private.can_see_supply_request(p_request_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.supply_requests r
    where r.id = p_request_id and private.can_see_supply(r.company_id, r.project_id)
  )
$$;

revoke execute on function private.can_see_supply(uuid, uuid) from public, anon;
revoke execute on function private.can_see_supply_request(uuid) from public, anon;
grant execute on function private.can_see_supply(uuid, uuid) to authenticated;
grant execute on function private.can_see_supply_request(uuid) to authenticated;

create policy "visible supply requests" on public.supply_requests
  for select to authenticated
  using (private.can_see_supply(company_id, project_id));

create policy "items of visible supply requests" on public.supply_items
  for select to authenticated
  using (private.can_see_supply_request(request_id));

create policy "history of visible supply requests" on public.supply_events
  for select to authenticated
  using (private.can_see_supply_request(request_id));

-- ── Photos ───────────────────────────────────────────────────

-- Receipts and delivery photos hang on the step they were sent with.
alter table public.attachments
  add column supply_event_id uuid references public.supply_events (id) on delete cascade;
alter table public.attachments drop constraint attachments_attached_once;
alter table public.attachments add constraint attachments_attached_once
  check (num_nonnulls(report_id, message_id, supply_event_id) <= 1);

create index attachments_supply_event_id_idx
  on public.attachments (supply_event_id) where supply_event_id is not null;

create or replace function private.can_see_attachment(p_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.attachments a
    where a.id = p_id
      and private.company_id() = a.company_id
      and (
        (a.owner_id = auth.uid() and a.report_id is null and a.message_id is null
          and a.supply_event_id is null)
        or (a.report_id is not null and exists (
          select 1 from public.reports r
          where r.id = a.report_id and private.can_see_project(r.project_id)
        ))
        or (a.message_id is not null and exists (
          select 1 from public.messages m
          where m.id = a.message_id and private.is_chat_member(m.chat_id)
        ))
        or (a.supply_event_id is not null and exists (
          select 1 from public.supply_events e
          where e.id = a.supply_event_id and private.can_see_supply_request(e.request_id)
        ))
      )
  )
$$;

create or replace function private.can_upload_object(p_bucket text, p_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.company_id() is not null and exists (
    select 1 from public.attachments a
    where a.bucket = p_bucket and a.path = p_name
      and a.owner_id = auth.uid()
      and a.report_id is null and a.message_id is null and a.supply_event_id is null
  )
$$;

create or replace function private.claim_attachments(
  p_ids uuid[],
  p_owner_id uuid,
  p_kind public.attachment_kind
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
  v_attachment public.attachments;
begin
  if (select count(distinct id) from unnest(p_ids) as ids (id)) <> cardinality(p_ids)
    or array_position(p_ids, null) is not null then
    perform private.fail(400, 'invalid_attachments');
  end if;

  foreach v_id in array p_ids loop
    select * into v_attachment from public.attachments where id = v_id for update;
    if not found or v_attachment.owner_id <> p_owner_id
      or v_attachment.report_id is not null or v_attachment.message_id is not null
      or v_attachment.supply_event_id is not null then
      perform private.fail(403, 'attachment_forbidden');
    end if;
    if v_attachment.kind <> p_kind then
      perform private.fail(400, 'wrong_attachment_kind');
    end if;
    if not exists (
      select 1 from storage.objects o
      where o.bucket_id = v_attachment.bucket and o.name = v_attachment.path
    ) then
      perform private.fail(400, 'not_uploaded');
    end if;
  end loop;
end;
$$;

-- ── JSON ─────────────────────────────────────────────────────

-- Suppliers and accountants don't see the project itself (its reports and
-- team), only what its requests are for.
create function private.supply_project_name(p_project_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select p.name from public.projects p
  where p.id = p_project_id and p.company_id = private.company_id()
$$;

revoke execute on function private.supply_project_name(uuid) from public, anon;
grant execute on function private.supply_project_name(uuid) to authenticated;

-- `SupplyRequest` of the client.
create function private.supply_json(r public.supply_requests)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    'id', r.id,
    'number', r.number,
    'projectId', r.project_id,
    'projectName', private.supply_project_name(r.project_id),
    'authorId', r.author_id,
    'authorName', private.user_name(r.author_id),
    'note', r.note,
    'neededBy', r.needed_by,
    'status', r.status,
    'totalAmount', r.total_amount,
    'paymentMethod', r.payment_method,
    'spentAmount', r.spent_amount,
    'items', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id,
        'name', i.name,
        'quantity', i.quantity,
        'unit', i.unit,
        'price', i.price,
        'receivedQuantity', i.received_quantity
      ) order by i.position)
      from public.supply_items i
      where i.request_id = r.id
    ), '[]'::jsonb),
    'events', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', e.id,
        'type', e.type,
        'actorId', e.actor_id,
        'actorName', private.user_name(e.actor_id),
        'comment', e.comment,
        'amount', e.amount,
        'createdAt', e.created_at,
        'photos', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', a.id, 'bucket', a.bucket, 'path', a.path
          ) order by a.position)
          from public.attachments a
          where a.supply_event_id = e.id
        ), '[]'::jsonb)
      ) order by e.seq)
      from public.supply_events e
      where e.request_id = r.id
    ), '[]'::jsonb),
    'createdAt', r.created_at,
    'updatedAt', r.updated_at
  )
$$;

revoke execute on function private.supply_json(public.supply_requests) from public, anon;
grant execute on function private.supply_json(public.supply_requests) to authenticated;

-- ── Helpers for writes ───────────────────────────────────────

-- The caller, with one of [p_roles]; 403 otherwise.
create function private.require_role(variadic p_roles public.user_role[])
returns public.profiles
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_user();
begin
  if me.role <> all (p_roles) then
    perform private.fail(403, 'wrong_role');
  end if;
  return me;
end;
$$;

-- The request, locked, if the caller sees it (404) and it still has one of
-- [p_statuses] (409): of two people pressing at once only the first gets it.
create function private.supply_to_change(
  p_id uuid,
  variadic p_statuses public.supply_status[]
)
returns public.supply_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request public.supply_requests;
begin
  select * into v_request from public.supply_requests r
  where r.id = p_id and private.can_see_supply(r.company_id, r.project_id)
  for update;
  if not found then
    perform private.fail(404, 'not_found', 'Supply request not found');
  end if;
  if v_request.status <> all (p_statuses) then
    perform private.fail(409, 'supply_changed', 'Status is ' || v_request.status);
  end if;
  return v_request;
end;
$$;

create function private.supply_comment(p_comment text, p_required boolean default false)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_comment text := btrim(coalesce(p_comment, ''));
begin
  if char_length(v_comment) > 1000 then
    perform private.fail(400, 'invalid_comment');
  end if;
  if p_required and v_comment = '' then
    perform private.fail(400, 'comment_required');
  end if;
  return v_comment;
end;
$$;

-- Moves the request to [p_status], writes the history line and attaches the
-- photos to it. Returns the request as the client sees it.
create function private.supply_step(
  p_request_id uuid,
  p_actor_id uuid,
  p_status public.supply_status,
  p_type public.supply_event_type,
  p_comment text default '',
  p_amount numeric default null,
  p_photos uuid[] default '{}'
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event uuid;
  v_request public.supply_requests;
  v_photos uuid[] := coalesce(p_photos, '{}');
begin
  if cardinality(v_photos) > 5 then
    perform private.fail(400, 'too_many_photos');
  end if;
  perform private.claim_attachments(v_photos, p_actor_id, 'photo');

  update public.supply_requests set status = p_status, updated_at = now()
  where id = p_request_id
  returning * into v_request;

  insert into public.supply_events (request_id, actor_id, type, comment, amount)
  values (p_request_id, p_actor_id, p_type, p_comment, p_amount)
  returning id into v_event;

  update public.attachments a
  set supply_event_id = v_event, position = photos.i
  from unnest(v_photos) with ordinality as photos (id, i)
  where a.id = photos.id;

  return private.supply_json(v_request);
end;
$$;

revoke execute on function private.require_role(public.user_role[]) from public, anon, authenticated;
revoke execute on function private.supply_to_change(uuid, public.supply_status[])
  from public, anon, authenticated;
revoke execute on function private.supply_comment(text, boolean) from public, anon, authenticated;
revoke execute on function private.supply_step(
  uuid, uuid, public.supply_status, public.supply_event_type, text, numeric, uuid[]
) from public, anon, authenticated;

-- ── RPC: reads ───────────────────────────────────────────────

-- Every open request the caller sees and the latest 200 closed ones, the
-- last changed first.
create function public.get_supply_requests()
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
begin
  perform private.require_user();
  return coalesce((
    select jsonb_agg(private.supply_json(r) order by r.updated_at desc, r.number desc)
    from public.supply_requests r
    where r.status not in ('received', 'rejected', 'cancelled')
      or r.id in (
        select c.id from public.supply_requests c
        where c.status in ('received', 'rejected', 'cancelled')
        order by c.updated_at desc, c.number desc
        limit 200
      )
  ), '[]'::jsonb);
end;
$$;

-- One request. Invisible counts as missing: 404.
create function public.get_supply_request(p_id uuid)
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
declare
  v_request public.supply_requests;
begin
  perform private.require_user();
  select * into v_request from public.supply_requests where id = p_id;
  if not found then
    perform private.fail(404, 'not_found', 'Supply request not found');
  end if;
  return private.supply_json(v_request);
end;
$$;

-- ── RPC: steps ───────────────────────────────────────────────

-- A foreman of the project asks for materials. [p_items]:
-- `[{name, quantity, unit}]`, 1–50. The same [p_client_id] again returns the
-- request already created.
create function public.create_supply_request(
  p_project_id uuid,
  p_client_id uuid,
  p_items jsonb,
  p_note text default '',
  p_needed_by date default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('foreman');
  v_note text := private.supply_comment(p_note);
  v_request public.supply_requests;
begin
  if p_client_id is null then
    perform private.fail(400, 'invalid_client_id');
  end if;
  if not exists (
    select 1 from public.projects p
    join public.project_members m on m.project_id = p.id and m.user_id = me.id
    where p.id = p_project_id and p.company_id = me.company_id
  ) then
    perform private.fail(404, 'not_found', 'Project not found');
  end if;
  if p_items is null or jsonb_typeof(p_items) <> 'array' then
    perform private.fail(400, 'invalid_items');
  end if;
  if jsonb_array_length(p_items) not between 1 and 50 then
    perform private.fail(400, 'invalid_items');
  end if;

  -- One number at a time per company; also orders two sends of one request.
  perform pg_advisory_xact_lock(hashtext('supply:' || me.company_id));

  select * into v_request from public.supply_requests
  where author_id = me.id and client_id = p_client_id;
  if found then
    return private.supply_json(v_request);
  end if;

  insert into public.supply_requests (
    company_id, project_id, author_id, client_id, number, note, needed_by
  ) values (
    me.company_id, p_project_id, me.id, p_client_id,
    (select coalesce(max(r.number), 0) + 1 from public.supply_requests r
     where r.company_id = me.company_id),
    v_note, p_needed_by
  ) returning * into v_request;

  begin
    insert into public.supply_items (request_id, position, name, quantity, unit)
    select v_request.id, i, btrim(e ->> 'name'), (e ->> 'quantity')::numeric, btrim(e ->> 'unit')
    from jsonb_array_elements(p_items) with ordinality as items (e, i);
  exception when data_exception or integrity_constraint_violation then
    perform private.fail(400, 'invalid_items');
  end;
  -- NaN passes `> 0`, and a tiny quantity rounds to zero before the check.
  if exists (
    select 1 from public.supply_items s
    where s.request_id = v_request.id and s.quantity = 'NaN'::numeric
  ) then
    perform private.fail(400, 'invalid_items');
  end if;

  return private.supply_step(v_request.id, me.id, 'requested', 'created', v_note);
end;
$$;

-- The supplier sets the price of every item. [p_prices]: `[{itemId, price}]`.
create function public.price_supply_request(
  p_id uuid,
  p_prices jsonb,
  p_comment text default ''
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('supplier');
  v_comment text := private.supply_comment(p_comment);
  v_request public.supply_requests := private.supply_to_change(p_id, 'requested');
  v_total numeric;
begin
  if p_prices is null or jsonb_typeof(p_prices) <> 'array' then
    perform private.fail(400, 'invalid_prices');
  end if;

  begin
    update public.supply_items set price = null where request_id = v_request.id;
    update public.supply_items s
    set price = (e.value ->> 'price')::numeric
    from jsonb_array_elements(p_prices) e
    where s.request_id = v_request.id and s.id = (e.value ->> 'itemId')::uuid;
  exception when data_exception or integrity_constraint_violation then
    perform private.fail(400, 'invalid_prices');
  end;
  if exists (
    select 1 from public.supply_items s
    where s.request_id = v_request.id and (s.price is null or s.price = 'NaN'::numeric)
  ) then
    perform private.fail(400, 'invalid_prices');
  end if;

  select sum(round(s.quantity * s.price, 2)) into v_total
  from public.supply_items s where s.request_id = v_request.id;
  if v_total <= 0 or v_total >= 1000000000000 then
    perform private.fail(400, 'invalid_prices');
  end if;

  update public.supply_requests set total_amount = v_total where id = v_request.id;
  return private.supply_step(v_request.id, me.id, 'priced', 'priced', v_comment, v_total);
end;
$$;

-- The owner approves the total they saw: [p_total] that differs from the
-- current one (returned and priced again meanwhile) answers 409.
create function public.approve_supply_request(p_id uuid, p_total numeric)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('owner');
  v_request public.supply_requests := private.supply_to_change(p_id, 'priced');
begin
  if p_total is distinct from v_request.total_amount then
    perform private.fail(409, 'supply_changed', 'The total is different now');
  end if;
  return private.supply_step(
    v_request.id, me.id, 'approved', 'approved', '', v_request.total_amount);
end;
$$;

-- The owner sends the prices back to the supplier, with a reason.
create function public.return_supply_request(p_id uuid, p_comment text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('owner');
  v_comment text := private.supply_comment(p_comment, true);
  v_request public.supply_requests := private.supply_to_change(p_id, 'priced');
begin
  return private.supply_step(v_request.id, me.id, 'requested', 'returned', v_comment);
end;
$$;

-- Refused for good, with a reason: by the supplier before pricing, by the
-- owner until they approve.
create function public.reject_supply_request(p_id uuid, p_comment text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('supplier', 'owner');
  v_comment text := private.supply_comment(p_comment, true);
  v_request public.supply_requests := private.supply_to_change(p_id, 'requested', 'priced');
begin
  if me.role = 'supplier' and v_request.status <> 'requested' then
    perform private.fail(409, 'supply_changed');
  end if;
  return private.supply_step(v_request.id, me.id, 'rejected', 'rejected', v_comment);
end;
$$;

-- The author takes the request back while nobody has worked on it.
create function public.cancel_supply_request(p_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('foreman');
  v_request public.supply_requests := private.supply_to_change(p_id, 'requested');
begin
  if v_request.author_id <> me.id then
    perform private.fail(403, 'author_only');
  end if;
  return private.supply_step(v_request.id, me.id, 'cancelled', 'cancelled');
end;
$$;

-- The accountant gave the approved money to the supplier.
create function public.fund_supply_request(
  p_id uuid,
  p_method text,
  p_comment text default ''
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('accountant');
  v_comment text := private.supply_comment(p_comment);
  v_request public.supply_requests := private.supply_to_change(p_id, 'approved');
begin
  if p_method is null or p_method not in ('cash', 'transfer') then
    perform private.fail(400, 'invalid_method');
  end if;
  update public.supply_requests set payment_method = p_method::public.supply_payment
  where id = v_request.id;
  return private.supply_step(
    v_request.id, me.id, 'funded', 'funded', v_comment, v_request.total_amount);
end;
$$;

-- The supplier bought everything: what it cost and photos of the receipts.
create function public.purchase_supply_request(
  p_id uuid,
  p_spent numeric,
  p_comment text default '',
  p_photos uuid[] default '{}'
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('supplier');
  v_comment text := private.supply_comment(p_comment);
  v_request public.supply_requests := private.supply_to_change(p_id, 'funded');
  v_spent numeric := round(p_spent, 2);
begin
  -- NaN is greater than every number.
  if v_spent is null or v_spent < 0 or v_spent >= 1000000000000 then
    perform private.fail(400, 'invalid_amount');
  end if;
  update public.supply_requests set spent_amount = v_spent where id = v_request.id;
  return private.supply_step(
    v_request.id, me.id, 'purchased', 'purchased', v_comment, v_spent, p_photos);
end;
$$;

-- A foreman of the project confirms the delivery. [p_items]:
-- `[{itemId, quantity}]` with how much has arrived so far in all, not in this
-- delivery: sending the same numbers twice changes nothing. Less than
-- ordered leaves the request open.
create function public.receive_supply_request(
  p_id uuid,
  p_items jsonb,
  p_comment text default '',
  p_photos uuid[] default '{}'
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('foreman');
  v_comment text := private.supply_comment(p_comment);
  v_request public.supply_requests :=
    private.supply_to_change(p_id, 'purchased', 'partial');
  v_expected int;
  v_valid int;
  v_complete boolean;
begin
  if p_items is null or jsonb_typeof(p_items) <> 'array' then
    perform private.fail(400, 'invalid_items');
  end if;
  select count(*) into v_expected from public.supply_items where request_id = v_request.id;

  begin
    -- Every item once, never less than it already was.
    select count(distinct s.id) into v_valid
    from jsonb_array_elements(p_items) e
    join public.supply_items s
      on s.request_id = v_request.id and s.id = (e.value ->> 'itemId')::uuid
    where (e.value ->> 'quantity')::numeric between s.received_quantity and 999999999;
    if v_valid <> v_expected or jsonb_array_length(p_items) <> v_expected then
      perform private.fail(400, 'invalid_items');
    end if;

    update public.supply_items s
    set received_quantity = (e.value ->> 'quantity')::numeric
    from jsonb_array_elements(p_items) e
    where s.request_id = v_request.id and s.id = (e.value ->> 'itemId')::uuid;
  exception when data_exception or integrity_constraint_violation then
    perform private.fail(400, 'invalid_items');
  end;

  if not exists (
    select 1 from public.supply_items where request_id = v_request.id and received_quantity > 0
  ) then
    perform private.fail(400, 'nothing_received');
  end if;
  select bool_and(received_quantity >= quantity) into v_complete
  from public.supply_items where request_id = v_request.id;

  return private.supply_step(
    v_request.id, me.id,
    case when v_complete then 'received' else 'partial' end::public.supply_status,
    'received', v_comment, null, p_photos);
end;
$$;

-- The rest won't come: a short delivery is closed as it is, with a reason.
create function public.close_supply_request(p_id uuid, p_comment text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  me public.profiles := private.require_role('foreman', 'owner');
  v_comment text := private.supply_comment(p_comment, true);
  v_request public.supply_requests := private.supply_to_change(p_id, 'partial');
begin
  return private.supply_step(v_request.id, me.id, 'received', 'closed', v_comment);
end;
$$;

-- ── Realtime ─────────────────────────────────────────────────

-- `supply.updated` to everyone who sees the request, the actor included
-- (their other devices). Only the id: the client loads what it may see.
create function private.on_supply_event_notify()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request public.supply_requests;
  v_user uuid;
begin
  select * into v_request from public.supply_requests where id = new.request_id;
  for v_user in
    select p.id from public.profiles p
    where p.company_id = v_request.company_id and p.removed_at is null
      and (
        p.role in ('owner', 'supplier', 'accountant')
        or (p.role = 'foreman' and exists (
          select 1 from public.project_members m
          where m.project_id = v_request.project_id and m.user_id = p.id
        ))
      )
  loop
    perform private.notify(v_user, 'supply.updated',
      jsonb_build_object('requestId', v_request.id));
  end loop;
  return null;
end;
$$;

revoke execute on function private.on_supply_event_notify() from public, anon, authenticated;

create trigger on_supply_event_notify
  after insert on public.supply_events
  for each row execute function private.on_supply_event_notify();

-- ── Grants ───────────────────────────────────────────────────

revoke execute on function public.get_supply_requests() from public, anon;
revoke execute on function public.get_supply_request(uuid) from public, anon;
revoke execute on function public.create_supply_request(uuid, uuid, jsonb, text, date) from public, anon;
revoke execute on function public.price_supply_request(uuid, jsonb, text) from public, anon;
revoke execute on function public.approve_supply_request(uuid, numeric) from public, anon;
revoke execute on function public.return_supply_request(uuid, text) from public, anon;
revoke execute on function public.reject_supply_request(uuid, text) from public, anon;
revoke execute on function public.cancel_supply_request(uuid) from public, anon;
revoke execute on function public.fund_supply_request(uuid, text, text) from public, anon;
revoke execute on function public.purchase_supply_request(uuid, numeric, text, uuid[]) from public, anon;
revoke execute on function public.receive_supply_request(uuid, jsonb, text, uuid[]) from public, anon;
revoke execute on function public.close_supply_request(uuid, text) from public, anon;
grant execute on function public.get_supply_requests() to authenticated;
grant execute on function public.get_supply_request(uuid) to authenticated;
grant execute on function public.create_supply_request(uuid, uuid, jsonb, text, date) to authenticated;
grant execute on function public.price_supply_request(uuid, jsonb, text) to authenticated;
grant execute on function public.approve_supply_request(uuid, numeric) to authenticated;
grant execute on function public.return_supply_request(uuid, text) to authenticated;
grant execute on function public.reject_supply_request(uuid, text) to authenticated;
grant execute on function public.cancel_supply_request(uuid) to authenticated;
grant execute on function public.fund_supply_request(uuid, text, text) to authenticated;
grant execute on function public.purchase_supply_request(uuid, numeric, text, uuid[]) to authenticated;
grant execute on function public.receive_supply_request(uuid, jsonb, text, uuid[]) to authenticated;
grant execute on function public.close_supply_request(uuid, text) to authenticated;
