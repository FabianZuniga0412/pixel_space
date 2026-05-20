grant usage on schema public to service_role;

grant select, insert on public.players to service_role;
grant select, insert on public.scores to service_role;
grant select on public.leaderboard_top_20 to service_role;
