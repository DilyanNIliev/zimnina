-- Нашата зимнина – схема за Supabase (пусни я цялата в SQL Editor).
-- Безопасно е да се пусне повторно.

-- 1) Кой е от семейството: списък с вътрешни адреси на акаунтите (потребител@zimnina.app). Никой през API не може да го чете или променя
--    (RLS е включен и няма нито една политика) – редактира се само от SQL Editor.
create table if not exists public.allowed_emails (
  email text primary key check (email = lower(email))
);
alter table public.allowed_emails enable row level security;
revoke all on public.allowed_emails from anon, authenticated;

-- 2) Проверка „влезлият потребител е ли от семейството".
--    Гледа реалния, потвърден имейл на акаунта (не данни, които клиентът може да подмени).
create or replace function public.is_family()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.users u
    join public.allowed_emails a on a.email = lower(u.email)
    where u.id = auth.uid()
      and u.email_confirmed_at is not null
  );
$$;
revoke all on function public.is_family() from public, anon;
grant execute on function public.is_family() to authenticated;

-- 3) Места за складиране
create table if not exists public.places (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 60),
  created_at timestamptz not null default now()
);

-- 4) Партиди зимнина
create table if not exists public.batches (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 80),
  qty numeric(10,2) not null check (qty > 0),
  unit text not null check (char_length(unit) between 1 and 20),
  exp date not null,
  place uuid,                                   -- id на място; null = „Без място"
  note text not null default '' check (char_length(note) <= 200),
  added date not null default current_date,
  created_at timestamptz not null default now()
);
create index if not exists batches_exp_idx on public.batches (exp);

-- 5) Row Level Security: достъп само за семейството, и то само за влезли потребители
alter table public.places  enable row level security;
alter table public.batches enable row level security;

revoke all on public.places, public.batches from anon;
grant select, insert, update, delete on public.places, public.batches to authenticated;

drop policy if exists "семейство: всичко" on public.places;
create policy "семейство: всичко" on public.places
  for all to authenticated
  using (public.is_family()) with check (public.is_family());

drop policy if exists "семейство: всичко" on public.batches;
create policy "семейство: всичко" on public.batches
  for all to authenticated
  using (public.is_family()) with check (public.is_family());

-- 6) Живо обновяване между телефоните (Realtime)
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='batches') then
    alter publication supabase_realtime add table public.batches;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='places') then
    alter publication supabase_realtime add table public.places;
  end if;
end $$;
