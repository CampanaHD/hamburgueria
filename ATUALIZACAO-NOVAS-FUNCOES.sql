-- Salário Inteligente | Desafios financeiros + correção definitiva do ciclo de vida dos grupos familiares
-- Execute uma vez no Supabase SQL Editor. Não apaga lançamentos pessoais nem desafios existentes.

create table if not exists public.savings_challenges (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  purpose text not null default 'other' check (purpose in ('debt','reserve','purchase','other')),
  target_amount numeric(12,2) not null check (target_amount > 0),
  saved_amount numeric(12,2) not null default 0 check (saved_amount >= 0),
  monthly_target numeric(12,2) not null default 0 check (monthly_target >= 0),
  target_date date,
  note text,
  status text not null default 'active' check (status in ('active','completed','paused')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.savings_challenge_contributions (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null references public.savings_challenges(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  amount numeric(12,2) not null check (amount > 0),
  contribution_date date not null default current_date,
  note text,
  created_at timestamptz not null default now()
);
create table if not exists public.family_income_profiles (
  id uuid primary key default gen_random_uuid(),
  family_owner_id uuid not null references auth.users(id) on delete cascade,
  created_by uuid not null references auth.users(id) on delete cascade,
  display_name text not null,
  monthly_net_income numeric(12,2) not null check (monthly_net_income > 0),
  income_type text not null default 'salary' check (income_type in ('salary','variable','self_employed','benefit','other')),
  payday smallint check (payday between 1 and 31),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.savings_challenges enable row level security;
alter table public.savings_challenge_contributions enable row level security;
alter table public.family_income_profiles enable row level security;
drop policy if exists "challenge owner all" on public.savings_challenges;
create policy "challenge owner all" on public.savings_challenges for all to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
drop policy if exists "challenge contribution owner all" on public.savings_challenge_contributions;
create policy "challenge contribution owner all" on public.savings_challenge_contributions for all to authenticated
using (user_id=auth.uid() and exists(select 1 from public.savings_challenges c where c.id=challenge_id and c.user_id=auth.uid()))
with check (user_id=auth.uid() and exists(select 1 from public.savings_challenges c where c.id=challenge_id and c.user_id=auth.uid()));
grant select,insert,update,delete on public.savings_challenges to authenticated;
grant select,insert,update,delete on public.savings_challenge_contributions to authenticated;

-- Rendas só são visíveis enquanto o grupo proprietário estiver ativo.
drop policy if exists "family income participants read" on public.family_income_profiles;
drop policy if exists "family income participants insert" on public.family_income_profiles;
drop policy if exists "family income participants update" on public.family_income_profiles;
drop policy if exists "family income participants delete" on public.family_income_profiles;
create policy "family income participants read" on public.family_income_profiles for select to authenticated using (
  (family_owner_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.family_code is not null))
  or exists(select 1 from public.family_members fm join public.profiles p on p.id=fm.family_owner_id where fm.family_owner_id=family_income_profiles.family_owner_id and fm.member_id=auth.uid() and fm.status='accepted' and p.family_code is not null)
  or (family_owner_id=auth.uid() and created_by=auth.uid())
);
create policy "family income participants insert" on public.family_income_profiles for insert to authenticated with check (
  created_by=auth.uid() and (family_owner_id=auth.uid() or exists(select 1 from public.family_members fm join public.profiles p on p.id=fm.family_owner_id where fm.family_owner_id=family_income_profiles.family_owner_id and fm.member_id=auth.uid() and fm.status='accepted' and p.family_code is not null))
);
create policy "family income participants update" on public.family_income_profiles for update to authenticated using (family_owner_id=auth.uid() or created_by=auth.uid()) with check (family_owner_id=auth.uid() or created_by=auth.uid());
create policy "family income participants delete" on public.family_income_profiles for delete to authenticated using (family_owner_id=auth.uid() or created_by=auth.uid());
grant select,insert,update,delete on public.family_income_profiles to authenticated;

-- Limpa apenas vínculos antigos/inativos relacionados ao usuário autenticado.
create or replace function public.cleanup_my_family_state()
returns void language plpgsql security definer set search_path=public
as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'É necessário estar autenticado.'; end if;
  delete from public.family_members fm using public.profiles p
   where fm.family_owner_id=p.id and p.family_code is null
     and (fm.family_owner_id=uid or fm.member_id=uid);
  delete from public.family_transactions ft
   where ft.family_owner_id=uid
     and not exists(select 1 from public.profiles p where p.id=uid and p.family_code is not null);
end; $$;
grant execute on function public.cleanup_my_family_state() to authenticated;

-- Cria um grupo realmente novo, removendo sobras de um grupo próprio já encerrado.
create or replace function public.create_family_group()
returns text language plpgsql security definer set search_path=public
as $$
declare uid uuid := auth.uid(); code text; existing_code text;
begin
  if uid is null then raise exception 'É necessário estar autenticado.'; end if;
  perform public.cleanup_my_family_state();
  select family_code into existing_code from public.profiles where id=uid for update;
  if existing_code is not null then return existing_code; end if;
  if exists(select 1 from public.family_members fm join public.profiles p on p.id=fm.family_owner_id where fm.member_id=uid and fm.status='accepted' and p.family_code is not null) then
    raise exception 'Você ainda participa de um grupo ativo. Saia dele antes de criar seu próprio grupo.';
  end if;
  delete from public.family_transactions where family_owner_id=uid;
  delete from public.family_members where family_owner_id=uid;
  loop
    code := upper(substr(replace(gen_random_uuid()::text,'-',''),1,8));
    exit when not exists(select 1 from public.profiles where family_code=code);
  end loop;
  update public.profiles set family_code=code where id=uid;
  return code;
end; $$;
grant execute on function public.create_family_group() to authenticated;

-- Proprietário encerra e limpa o grupo; membro apenas se desvincula.
create or replace function public.leave_family_group(p_owner_id uuid)
returns void language plpgsql security definer set search_path=public
as $$
declare uid uuid := auth.uid(); owner_id uuid := coalesce(p_owner_id,auth.uid()); own_code text;
begin
  if uid is null then raise exception 'É necessário estar autenticado.'; end if;
  if owner_id=uid then
    select family_code into own_code from public.profiles where id=uid for update;
    if own_code is null then raise exception 'Você não possui um grupo ativo para encerrar.'; end if;
    delete from public.family_transactions where family_owner_id=uid;
    delete from public.family_income_profiles where family_owner_id=uid;
    delete from public.family_members where family_owner_id=uid;
    update public.profiles set family_code=null where id=uid;
  else
    delete from public.family_members where family_owner_id=owner_id and member_id=uid;
    if not found then raise exception 'Vínculo com este grupo não encontrado.'; end if;
  end if;
end; $$;
grant execute on function public.leave_family_group(uuid) to authenticated;

-- Um grupo encerrado não pode continuar exibindo nem recebendo lançamentos.
drop policy if exists "family transactions select group" on public.family_transactions;
drop policy if exists "family transactions insert group" on public.family_transactions;
drop policy if exists "family transactions delete own" on public.family_transactions;
create policy "family transactions select group" on public.family_transactions for select to authenticated using (
  (family_owner_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.family_code is not null))
  or exists(select 1 from public.family_members fm join public.profiles p on p.id=fm.family_owner_id where fm.family_owner_id=family_transactions.family_owner_id and fm.member_id=auth.uid() and fm.status='accepted' and p.family_code is not null)
);
create policy "family transactions insert group" on public.family_transactions for insert to authenticated with check (
  created_by=auth.uid() and ((family_owner_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.family_code is not null))
  or exists(select 1 from public.family_members fm join public.profiles p on p.id=fm.family_owner_id where fm.family_owner_id=family_transactions.family_owner_id and fm.member_id=auth.uid() and fm.status='accepted' and p.family_code is not null))
);
create policy "family transactions delete own" on public.family_transactions for delete to authenticated using (
  created_by=auth.uid() and ((family_owner_id=auth.uid() and exists(select 1 from public.profiles p where p.id=auth.uid() and p.family_code is not null))
  or exists(select 1 from public.family_members fm join public.profiles p on p.id=fm.family_owner_id where fm.family_owner_id=family_transactions.family_owner_id and fm.member_id=auth.uid() and fm.status='accepted' and p.family_code is not null))
);
-- Salário Inteligente | Cadastro manual de notas de supermercado
-- Execute uma única vez no Supabase SQL Editor.

create table if not exists public.grocery_purchases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  store_name text not null,
  store_cnpj text,
  purchase_date date not null default current_date,
  invoice_number text,
  total_amount numeric(12,2) not null check (total_amount > 0),
  calculated_total numeric(12,2) not null default 0 check (calculated_total >= 0),
  item_count integer not null default 0 check (item_count >= 0),
  transaction_id uuid references public.transactions(id) on delete set null,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.grocery_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  purchase_id uuid not null references public.grocery_purchases(id) on delete cascade,
  product_name text not null,
  quantity numeric(12,3) not null check (quantity > 0),
  unit text not null default 'un',
  unit_price numeric(12,2) not null check (unit_price >= 0),
  discount_amount numeric(12,2) not null default 0 check (discount_amount >= 0),
  total_price numeric(12,2) not null check (total_price >= 0),
  created_at timestamptz not null default now()
);


-- Compatibilidade com a versão anterior do módulo de supermercado, caso as tabelas já existam.
alter table public.grocery_purchases add column if not exists store_cnpj text;
alter table public.grocery_purchases add column if not exists calculated_total numeric(12,2) not null default 0;
alter table public.grocery_purchases add column if not exists item_count integer not null default 0;
alter table public.grocery_purchases add column if not exists notes text;
alter table public.grocery_items add column if not exists discount_amount numeric(12,2) not null default 0;

create index if not exists grocery_purchases_user_date_idx on public.grocery_purchases(user_id, purchase_date desc);
create index if not exists grocery_items_user_product_idx on public.grocery_items(user_id, lower(product_name));
create index if not exists grocery_items_purchase_idx on public.grocery_items(purchase_id);

alter table public.grocery_purchases enable row level security;
alter table public.grocery_items enable row level security;

drop policy if exists "grocery purchases owner all" on public.grocery_purchases;
drop policy if exists "grocery purchases own all" on public.grocery_purchases;
create policy "grocery purchases own all" on public.grocery_purchases
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "grocery items owner all" on public.grocery_items;
drop policy if exists "grocery items own all" on public.grocery_items;
create policy "grocery items own all" on public.grocery_items
for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update, delete on public.grocery_purchases to authenticated;
grant select, insert, update, delete on public.grocery_items to authenticated;

-- Impede que uma conta fique vinculada simultaneamente a grupos familiares diferentes.
create or replace function public.join_family_by_code(p_code text)
returns void language plpgsql security definer set search_path=public
as $$
declare uid uuid := auth.uid(); owner_id uuid;
begin
  if uid is null then raise exception 'É necessário estar autenticado.'; end if;
  perform public.cleanup_my_family_state();
  select id into owner_id from public.profiles where family_code=upper(trim(p_code));
  if owner_id is null then raise exception 'Código de grupo não encontrado ou grupo encerrado.'; end if;
  if owner_id=uid then raise exception 'Este é seu próprio grupo.'; end if;
  if exists(select 1 from public.profiles where id=uid and family_code is not null) then
    raise exception 'Você já é responsável por um grupo. Encerre seu grupo antes de entrar em outro.';
  end if;
  if exists(select 1 from public.family_members fm join public.profiles p on p.id=fm.family_owner_id where fm.member_id=uid and fm.status='accepted' and p.family_code is not null and fm.family_owner_id<>owner_id) then
    raise exception 'Você já participa de outro grupo. Saia dele antes de entrar neste.';
  end if;
  insert into public.family_members(family_owner_id,member_id,status) values(owner_id,uid,'accepted')
  on conflict(family_owner_id,member_id) do update set status='accepted';
end; $$;
grant execute on function public.join_family_by_code(text) to authenticated;
-- ===== Recuperação dos recursos avançados de Hora Extra: metas/configurações e férias =====
create table if not exists public.overtime_extra_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  settings jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.overtime_vacations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  period_index integer not null default 0,
  start_date date not null,
  end_date date not null,
  days_taken integer not null default 0 check (days_taken between 0 and 30),
  days_sold integer not null default 0 check (days_sold between 0 and 10),
  note text,
  created_at timestamptz not null default now(),
  check (start_date <= end_date),
  check (days_taken + days_sold between 1 and 30)
);

alter table public.overtime_extra_settings enable row level security;
alter table public.overtime_vacations enable row level security;
drop policy if exists overtime_extra_settings_own on public.overtime_extra_settings;
create policy overtime_extra_settings_own on public.overtime_extra_settings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists overtime_vacations_own on public.overtime_vacations;
create policy overtime_vacations_own on public.overtime_vacations for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create index if not exists overtime_vacations_user_start_idx on public.overtime_vacations(user_id, start_date);
-- period_index é zero-based e corresponde ao primeiro período aquisitivo contado desde a admissão.
