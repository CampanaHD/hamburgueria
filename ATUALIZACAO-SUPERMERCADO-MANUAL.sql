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
