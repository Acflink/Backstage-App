-- Backstage: Tabelle für Lernfortschritt und Berichtsheft
-- Einmal im Supabase-Dashboard unter "SQL Editor" ausführen.

create table if not exists public.backstage_docs (
  user_id    uuid        not null default auth.uid() references auth.users(id) on delete cascade,
  path       text        not null,
  data       jsonb       not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, path)
);

alter table public.backstage_docs enable row level security;

-- Jede Person sieht und ändert nur ihre eigenen Daten.
drop policy if exists "eigene Daten lesen"   on public.backstage_docs;
drop policy if exists "eigene Daten anlegen" on public.backstage_docs;
drop policy if exists "eigene Daten ändern"  on public.backstage_docs;
drop policy if exists "eigene Daten löschen" on public.backstage_docs;

create policy "eigene Daten lesen"   on public.backstage_docs for select to authenticated using ((select auth.uid()) = user_id);
create policy "eigene Daten anlegen" on public.backstage_docs for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "eigene Daten ändern"  on public.backstage_docs for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "eigene Daten löschen" on public.backstage_docs for delete to authenticated using ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.backstage_docs to authenticated;
