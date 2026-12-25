create table if not exists public.scouting_matches (
  id text primary key,
  title text not null,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.scouting_matches enable row level security;

create policy "Public can read scouting matches"
  on public.scouting_matches for select
  to anon
  using (true);

create policy "Public can create scouting matches"
  on public.scouting_matches for insert
  to anon
  with check (true);

create policy "Public can update scouting matches"
  on public.scouting_matches for update
  to anon
  using (true)
  with check (true);

grant select, insert, update
  on public.scouting_matches
  to anon;

revoke delete on public.scouting_matches from anon;
