-- Closed sign-up: companies and their owners are created by an admin.
--
-- Sign-up is off in Auth (config.toml `enable_signup = false`); owners are
-- created with the admin API (tool/create_owner.mjs), members join with an
-- invite code (Edge Function `join`). This makes the database say the same:
-- a new company now comes only from `company_name` in the app metadata,
-- which only the server can set. A `company_name` in the user metadata, which
-- anyone signing up controls, no longer creates a company, so a sign-up that
-- slipped through (sign-up switched on by mistake) is rejected.
--
-- Changes no data: existing companies and profiles stay as they are.

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user auth.users;
  v_name text;
  v_company_name text;
  v_invite_code text;
  v_company uuid;
  v_role public.user_role;
begin
  select * into v_user from auth.users where id = new.id;
  if not found or exists (select 1 from public.profiles where id = new.id) then
    return null;
  end if;

  v_name := nullif(btrim(v_user.raw_user_meta_data ->> 'name'), '');
  v_company_name := nullif(btrim(v_user.raw_app_meta_data ->> 'company_name'), '');
  v_invite_code := v_user.raw_app_meta_data ->> 'invite_code';

  if v_name is null then
    perform private.fail(400, 'name_required');
  end if;

  if v_invite_code is not null then
    select r.out_company_id, r.out_role into v_company, v_role
    from private.redeem_invite(v_invite_code, v_user.id) r;
  elsif v_company_name is not null then
    insert into public.companies (name) values (v_company_name)
    returning id into v_company;
    v_role := 'owner';
  else
    perform private.fail(400, 'company_name_required');
  end if;

  insert into public.profiles (id, company_id, name, email, role)
  values (v_user.id, v_company, v_name, lower(v_user.email), v_role);
  return null;
end;
$$;
