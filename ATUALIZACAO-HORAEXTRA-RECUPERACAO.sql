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
