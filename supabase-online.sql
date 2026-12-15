-- Backstage Online: Rangliste und Duelle
-- Einmal im Supabase-Dashboard unter "SQL Editor" ausführen (zusätzlich zu supabase-setup.sql).
-- Kann gefahrlos mehrmals ausgeführt werden.

-- 1) Spieler:innen in der Rangliste (freiwillig, mit Spitzname)
create table if not exists public.backstage_players (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  nick       text not null unique check (char_length(nick) between 3 and 20),
  xp         integer not null default 0,
  lvl        integer not null default 1,
  lessons    integer not null default 0,
  bh_weeks   integer not null default 0,
  badges     integer not null default 0,
  wins       integer not null default 0,
  duels      integer not null default 0,
  avatar     jsonb,
  updated_at timestamptz not null default now()
);
alter table public.backstage_players enable row level security;
drop policy if exists "Rangliste lesen"        on public.backstage_players;
drop policy if exists "eigenen Eintrag anlegen" on public.backstage_players;
drop policy if exists "eigenen Eintrag ändern"  on public.backstage_players;
drop policy if exists "eigenen Eintrag löschen" on public.backstage_players;
create policy "Rangliste lesen"         on public.backstage_players for select to authenticated using (true);
create policy "eigenen Eintrag anlegen" on public.backstage_players for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "eigenen Eintrag ändern"  on public.backstage_players for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "eigenen Eintrag löschen" on public.backstage_players for delete to authenticated using ((select auth.uid()) = user_id);
grant select, insert, update, delete on public.backstage_players to authenticated;

-- 2) Duelle: wer gegen wen, welche Fragen
create table if not exists public.backstage_duels (
  id         uuid primary key default gen_random_uuid(),
  a          uuid not null default auth.uid() references auth.users(id) on delete cascade,
  b          uuid not null references auth.users(id) on delete cascade,
  topic      text,
  qs         jsonb not null,
  created_at timestamptz not null default now(),
  check (a <> b)
);
alter table public.backstage_duels enable row level security;
drop policy if exists "eigene Duelle lesen"   on public.backstage_duels;
drop policy if exists "Duell starten"         on public.backstage_duels;
drop policy if exists "eigene Duelle löschen" on public.backstage_duels;
create policy "eigene Duelle lesen"   on public.backstage_duels for select to authenticated using ((select auth.uid()) in (a, b));
create policy "Duell starten"         on public.backstage_duels for insert to authenticated with check ((select auth.uid()) = a);
create policy "eigene Duelle löschen" on public.backstage_duels for delete to authenticated using ((select auth.uid()) in (a, b));
grant select, insert, delete on public.backstage_duels to authenticated;

-- 3) Ergebnisse: jede Person trägt nur ihr eigenes Ergebnis ein, einmal pro Duell
create table if not exists public.backstage_duel_runs (
  duel_id  uuid not null references public.backstage_duels(id) on delete cascade,
  user_id  uuid not null default auth.uid() references auth.users(id) on delete cascade,
  score    integer not null check (score between 0 and 1000),
  answers  jsonb,
  done_at  timestamptz not null default now(),
  primary key (duel_id, user_id)
);
alter table public.backstage_duel_runs enable row level security;
drop policy if exists "Ergebnisse im eigenen Duell lesen" on public.backstage_duel_runs;
drop policy if exists "eigenes Ergebnis eintragen"        on public.backstage_duel_runs;
create policy "Ergebnisse im eigenen Duell lesen" on public.backstage_duel_runs for select to authenticated
  using (exists (select 1 from public.backstage_duels d where d.id = duel_id and (select auth.uid()) in (d.a, d.b)));
create policy "eigenes Ergebnis eintragen" on public.backstage_duel_runs for insert to authenticated
  with check ((select auth.uid()) = user_id and exists (select 1 from public.backstage_duels d where d.id = duel_id and (select auth.uid()) in (d.a, d.b)));
grant select, insert on public.backstage_duel_runs to authenticated;
