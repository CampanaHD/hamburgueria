-- Configurações extras de horas, metas, jornada e admissão
create table if not exists public.overtime_extra_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  settings jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.overtime_extra_settings enable row level security;
drop policy if exists "Users manage own overtime extra settings" on public.overtime_extra_settings;
create policy "Users manage own overtime extra settings" on public.overtime_extra_settings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Registro de férias tiradas, com abono (dias vendidos)
create table if not exists public.overtime_vacations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  period_index integer not null default 0,
  start_date date not null,
  end_date date not null,
  days_taken numeric(5,2) not null default 0,
  days_sold numeric(5,2) not null default 0,
  note text,
  created_at timestamptz not null default now()
);
alter table public.overtime_vacations add column if not exists days_sold numeric(5,2) not null default 0;
alter table public.overtime_vacations drop constraint if exists overtime_vacations_dates;
alter table public.overtime_vacations add constraint overtime_vacations_dates check (end_date >= start_date);
alter table public.overtime_vacations drop constraint if exists overtime_vacations_days;
alter table public.overtime_vacations add constraint overtime_vacations_days check (days_taken >= 0 and days_sold >= 0 and days_sold <= 10 and days_taken + days_sold <= 30 and (days_taken + days_sold) > 0);
create index if not exists overtime_vacations_user_period_idx on public.overtime_vacations(user_id, period_index);
alter table public.overtime_vacations enable row level security;
drop policy if exists "Users manage own overtime vacations" on public.overtime_vacations;
create policy "Users manage own overtime vacations" on public.overtime_vacations for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
