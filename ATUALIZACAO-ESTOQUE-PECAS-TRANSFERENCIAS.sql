-- Salário Inteligente: estoque de peças e vínculo com manutenção.
-- Execute no SQL Editor do Supabase uma única vez (pode reexecutar).
create table if not exists public.vehicle_parts_inventory (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  vehicle_id uuid not null references public.vehicles(id) on delete cascade,
  part_name text not null, category text not null default 'Outros',
  quantity numeric(10,2) not null default 1 check (quantity > 0),
  purchase_date date not null default current_date,
  amount numeric(12,2) not null check (amount >= 0), provider text, payment_method text, notes text,
  status text not null default 'stock' check (status in ('stock','installed')),
  installed_date date, installed_expense_id uuid references public.vehicle_expenses(id) on delete set null,
  created_at timestamptz not null default now()
);
alter table public.vehicle_parts_inventory enable row level security;
drop policy if exists "vehicle_parts_inventory_own" on public.vehicle_parts_inventory;
create policy "vehicle_parts_inventory_own" on public.vehicle_parts_inventory for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create index if not exists vehicle_parts_inventory_vehicle_idx on public.vehicle_parts_inventory(vehicle_id, status, purchase_date desc);
alter table public.vehicle_expenses add column if not exists inventory_part_id uuid references public.vehicle_parts_inventory(id) on delete set null;
