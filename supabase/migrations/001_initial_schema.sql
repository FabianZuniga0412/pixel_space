create extension if not exists pgcrypto;

create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  nickname text not null unique,
  created_at timestamptz not null default timezone('utc', now()),
  constraint players_nickname_format check (nickname ~ '^[A-Z]{3,5}$')
);

create table if not exists public.scores (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.players(id) on delete cascade,
  score integer not null,
  created_at timestamptz not null default timezone('utc', now()),
  constraint scores_score_non_negative check (score >= 0)
);

create or replace view public.leaderboard_top_20 as
select
  p.nickname,
  s.score
from public.scores s
join public.players p on p.id = s.player_id
order by s.score desc, s.created_at asc
limit 20;

alter table public.players enable row level security;
alter table public.scores enable row level security;

drop policy if exists "public can read players" on public.players;
create policy "public can read players"
on public.players
for select
to anon, authenticated
using (true);

drop policy if exists "public can read scores" on public.scores;
create policy "public can read scores"
on public.scores
for select
to anon, authenticated
using (true);

drop policy if exists "block direct player writes" on public.players;
create policy "block direct player writes"
on public.players
for all
to anon, authenticated
using (false)
with check (false);

drop policy if exists "block direct score writes" on public.scores;
create policy "block direct score writes"
on public.scores
for all
to anon, authenticated
using (false)
with check (false);

grant usage on schema public to anon, authenticated;
grant select on public.leaderboard_top_20 to anon, authenticated;
