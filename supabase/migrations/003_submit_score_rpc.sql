create or replace function public.submit_score(p_nickname text, p_score integer)
returns table(player_id uuid, nickname text, score integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_player_id uuid;
begin
  if p_nickname !~ '^[A-Z]{3,5}$' then
    raise exception 'Nickname must be 3-5 letters';
  end if;

  if p_score < 0 then
    raise exception 'Score must be a non-negative integer';
  end if;

  select id
  into v_player_id
  from public.players
  where players.nickname = p_nickname
  limit 1;

  if v_player_id is null then
    insert into public.players (nickname)
    values (p_nickname)
    returning id into v_player_id;
  end if;

  insert into public.scores (player_id, score)
  values (v_player_id, p_score);

  return query
  select v_player_id, p_nickname, p_score;
end;
$$;

revoke all on function public.submit_score(text, integer) from public;
grant execute on function public.submit_score(text, integer) to anon, authenticated, service_role;
