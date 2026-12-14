-- Nachtrag zu schema.sql (Migration nobody_zettel_plaetze, 14.12.2026):
-- Spielerzahl im Raum, jede Farbe gehört genau einem Handy (Geräte-Kennung).
-- Ersetzt nobody_send, nobody_tip und nobody_player_state durch Fassungen mit p_device.

alter table nobody.rooms add column if not exists players smallint not null default 12 check (players between 2 and 12);

create table if not exists nobody.seats (
  room      text not null references nobody.rooms(code) on delete cascade,
  color     smallint not null check (color between 0 and 11),
  device    text not null check (char_length(device) between 8 and 64),
  last_seen timestamptz not null default now(),
  primary key (room, color)
);
alter table nobody.seats enable row level security;
revoke all on nobody.seats from public, anon, authenticated;

-- Platz belegen: frei, eigenes Gerät, oder seit 15 Min. verwaist → gehört diesem Gerät.
create or replace function nobody.claim(p_room text, p_color int, p_device text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare d text; seen timestamptz;
begin
  if p_device is null or char_length(p_device) not between 8 and 64 then return false; end if;
  select device, last_seen into d, seen from nobody.seats where room = p_room and color = p_color;
  if found and d <> p_device and seen > now() - interval '15 minutes' then return false; end if;
  delete from nobody.seats where room = p_room and device = p_device and color <> p_color;  -- ein Gerät, eine Farbe
  insert into nobody.seats(room, color, device) values (p_room, p_color, p_device)
  on conflict (room, color) do update set device = excluded.device, last_seen = now();
  return true;
end $$;
revoke all on function nobody.claim(text, int, text) from public, anon, authenticated;

create or replace function public.nobody_room_info(p_code text, p_device text)
returns json language plpgsql stable security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  select * into r from nobody.rooms where code = upper(p_code);
  if not found then return json_build_object('exists', false); end if;
  return json_build_object('exists', true, 'players', r.players,
    'taken', coalesce((select json_agg(color order by color) from nobody.seats
                        where room = r.code and device <> coalesce(p_device, '')
                          and last_seen > now() - interval '15 minutes'), '[]'::json));
end $$;

create or replace function public.nobody_join(p_code text, p_color int, p_device text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  select * into r from nobody.rooms where code = upper(p_code);
  if not found then raise exception 'Raum nicht gefunden'; end if;
  if p_color is null or p_color < 0 or p_color >= r.players then raise exception 'Farbe nicht im Spiel'; end if;
  if not nobody.claim(r.code, p_color, p_device) then raise exception 'Farbe vergeben'; end if;
  return true;
end $$;

drop function if exists public.nobody_player_state(text, integer);
create or replace function public.nobody_player_state(p_code text, p_color integer, p_device text)
returns json language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms; mine boolean;
begin
  select * into r from nobody.rooms where code = upper(p_code);
  if not found then return json_build_object('exists', false); end if;
  mine := nobody.claim(r.code, p_color, p_device);
  return json_build_object('exists', true, 'round', r.round, 'locked', r.locked, 'question', r.question,
    'chef', r.chef, 'tips_open', r.tips_open, 'scores', r.scores, 'players', r.players, 'seat_lost', not mine,
    'done', exists (select 1 from nobody.notes where room = r.code and round = r.round and color = p_color),
    'my_tip', (select letter from nobody.tips where room = r.code and round = r.round and color = p_color),
    'options', case when r.tips_open then
       (select json_agg(json_build_object('l', o->>'l', 't', o->>'t',
                        'mine', coalesce((o->'own') @> to_jsonb(p_color), false)) order by o->>'l')
          from jsonb_array_elements(r.tip_options) o)
     end);
end $$;

drop function if exists public.nobody_send(text, text, integer);
create or replace function public.nobody_send(p_code text, p_text text, p_color integer, p_device text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms; v_text text := left(btrim(coalesce(p_text, '')), 600);
begin
  if v_text = '' then raise exception 'Leer'; end if;
  if p_color is null or p_color < 0 or p_color > 11 then raise exception 'Farbe fehlt'; end if;
  select * into r from nobody.rooms where code = upper(p_code);
  if not found then raise exception 'Raum nicht gefunden'; end if;
  if not nobody.claim(r.code, p_color, p_device) then raise exception 'Farbe vergeben'; end if;
  if r.locked then raise exception 'Runde läuft'; end if;
  if r.chef = p_color then raise exception 'Du bist Chef'; end if;
  insert into nobody.notes(room, round, body, color) values (r.code, r.round, v_text, p_color)
  on conflict (room, round, color) do update set body = excluded.body, created_at = now();
  return true;
end $$;

drop function if exists public.nobody_tip(text, integer, text);
create or replace function public.nobody_tip(p_code text, p_color integer, p_letter text, p_device text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms; opt jsonb;
begin
  select * into r from nobody.rooms where code = upper(p_code);
  if not found then raise exception 'Raum nicht gefunden'; end if;
  if not r.tips_open then raise exception 'Tippen geschlossen'; end if;
  if p_color is null or p_color < 0 or p_color > 11 then raise exception 'Farbe fehlt'; end if;
  if not nobody.claim(r.code, p_color, p_device) then raise exception 'Farbe vergeben'; end if;
  if r.chef = p_color then raise exception 'Du bist Chef'; end if;
  select o into opt from jsonb_array_elements(r.tip_options) o where o->>'l' = p_letter;
  if opt is null then raise exception 'Antwort unbekannt'; end if;
  if (opt->'own') @> to_jsonb(p_color) then raise exception 'Eigene Antwort'; end if;
  insert into nobody.tips(room, round, color, letter) values (r.code, r.round, p_color, p_letter)
  on conflict (room, round, color) do update set letter = excluded.letter;
  return true;
end $$;

create or replace function public.nobody_set_players(p_code text, p_key text, p_players integer)
returns boolean language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  if p_players < 2 or p_players > 12 then raise exception 'Spielerzahl ungültig'; end if;
  update nobody.rooms set players = p_players where code = r.code;
  return true;
end $$;

create or replace function public.nobody_release_seat(p_code text, p_key text, p_color integer)
returns boolean language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  delete from nobody.seats where room = r.code and color = p_color;
  return true;
end $$;

create or replace function public.nobody_status(p_code text, p_key text)
returns json language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  return json_build_object('round', r.round, 'locked', r.locked, 'chef', r.chef,
    'tips_open', r.tips_open, 'scores', r.scores, 'scored_round', r.scored_round, 'players', r.players,
    'ready', coalesce((select json_agg(color order by color) from nobody.notes
                        where room = r.code and round = r.round), '[]'::json),
    'tipped', coalesce((select json_agg(color order by color) from nobody.tips
                        where room = r.code and round = r.round), '[]'::json),
    'seats', coalesce((select json_agg(color order by color) from nobody.seats
                        where room = r.code and last_seen > now() - interval '15 minutes'), '[]'::json));
end $$;

do $$
declare f text;
begin
  foreach f in array array[
    'nobody_room_info(text, text)', 'nobody_join(text, int, text)', 'nobody_player_state(text, int, text)',
    'nobody_send(text, text, int, text)', 'nobody_tip(text, int, text, text)',
    'nobody_set_players(text, text, int)', 'nobody_release_seat(text, text, int)'
  ] loop
    execute format('revoke all on function public.%s from public', f);
    execute format('grant execute on function public.%s to anon, authenticated', f);
  end loop;
end $$;
