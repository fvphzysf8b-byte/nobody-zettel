-- Nobody-Zettel: eigenes Schema, getrennt von allem anderen im Projekt.
-- Die Tabellen sind über die API NICHT erreichbar (Schema nicht freigegeben,
-- keine Rechte für anon/authenticated). Zugriff nur über die nobody_*-Funktionen.
-- Gesamtstand; eingespielt als Migrationen nobody_zettel_init, _farben, _runden_status, _frage, _chef.

create schema if not exists nobody;
revoke all on schema nobody from public, anon, authenticated;

create table if not exists nobody.rooms (
  code        text primary key,
  host_hash   text not null,
  round       int  not null default 1,
  locked      boolean not null default false,   -- true, sobald gemischt wurde
  question    text check (char_length(question) <= 400),   -- Frage der Runde (derzeit ungenutzt)
  chef        smallint check (chef between 0 and 11),     -- Farbe, die diese Runde Chef ist
  created_at  timestamptz not null default now()
);

create table if not exists nobody.notes (
  id          bigint generated always as identity primary key,
  room        text not null references nobody.rooms(code) on delete cascade,
  round       int  not null,
  body        text not null check (char_length(body) between 1 and 600),
  color       smallint check (color between 0 and 11),   -- Farbe des Geräts (QR-Code)
  created_at  timestamptz not null default now()
);
create index if not exists notes_room_round on nobody.notes(room, round);
create unique index if not exists notes_one_per_color on nobody.notes(room, round, color);

alter table nobody.rooms enable row level security;
alter table nobody.notes enable row level security;
revoke all on all tables in schema nobody from public, anon, authenticated;

-- interne Hilfsfunktion: prüft den Leiter-Schlüssel
create or replace function nobody.check_host(p_code text, p_key text)
returns nobody.rooms
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  select * into r from nobody.rooms
   where code = upper(p_code)
     and host_hash = encode(sha256(convert_to(coalesce(p_key, ''), 'UTF8')), 'hex');
  if not found then raise exception 'Kein Zugriff' using errcode = '42501'; end if;
  return r;
end $$;
revoke all on function nobody.check_host(text, text) from public, anon, authenticated;

-- Leiter: neuen Raum anlegen (räumt nebenbei Räume älter als 24 h ab)
create or replace function public.nobody_create_room()
returns json
language plpgsql security definer set search_path = '' as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  v_code text; v_key text; i int; tries int := 0;
begin
  delete from nobody.rooms where created_at < now() - interval '24 hours';
  loop
    v_code := '';
    for i in 1..4 loop
      v_code := v_code || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    end loop;
    exit when not exists (select 1 from nobody.rooms where code = v_code);
    tries := tries + 1;
    if tries > 50 then raise exception 'Kein freier Code'; end if;
  end loop;
  v_key := replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
  insert into nobody.rooms(code, host_hash)
  values (v_code, encode(sha256(convert_to(v_key, 'UTF8')), 'hex'));
  return json_build_object('code', v_code, 'key', v_key);
end $$;

-- Spieler: gibt es den Raum?
create or replace function public.nobody_room_exists(p_code text)
returns boolean
language sql security definer set search_path = '' stable as $$
  select exists (select 1 from nobody.rooms where code = upper(p_code));
$$;

-- Spieler: Antwort abgeben oder ersetzen (eine pro Farbe und Runde, nur solange nicht gemischt)
create or replace function public.nobody_send(p_code text, p_text text, p_color int default null)
returns boolean
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms; v_text text := left(btrim(coalesce(p_text, '')), 600);
begin
  if v_text = '' then raise exception 'Leer'; end if;
  if p_color is null or p_color < 0 or p_color > 11 then raise exception 'Farbe fehlt'; end if;
  select * into r from nobody.rooms where code = upper(p_code);
  if not found then raise exception 'Raum nicht gefunden'; end if;
  if r.locked then raise exception 'Runde läuft'; end if;
  if r.chef = p_color then raise exception 'Du bist Chef'; end if;
  insert into nobody.notes(room, round, body, color) values (r.code, r.round, v_text, p_color)
  on conflict (room, round, color) do update set body = excluded.body, created_at = now();
  return true;
end $$;

-- Spieler: Stand der eigenen Farbe + Frage (ohne Antworttexte)
create or replace function public.nobody_player_state(p_code text, p_color int)
returns json
language plpgsql security definer set search_path = '' stable as $$
declare r nobody.rooms;
begin
  select * into r from nobody.rooms where code = upper(p_code);
  if not found then return json_build_object('exists', false); end if;
  return json_build_object('exists', true, 'round', r.round, 'locked', r.locked, 'question', r.question,
    'chef', r.chef,
    'done', exists (select 1 from nobody.notes where room = r.code and round = r.round and color = p_color));
end $$;

-- Leiter: wer ist fertig (nur Farben, keine Texte)
create or replace function public.nobody_status(p_code text, p_key text)
returns json
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  return json_build_object('round', r.round, 'locked', r.locked, 'chef', r.chef,
    'ready', coalesce((select json_agg(color order by color) from nobody.notes
                        where room = r.code and round = r.round), '[]'::json));
end $$;

-- Leiter: mischen und Runde sperren, jeweils {t: Text, c: Farbe}
create or replace function public.nobody_shuffle(p_code text, p_key text)
returns json
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  update nobody.rooms set locked = true where code = r.code;
  return coalesce((select json_agg(json_build_object('t', body, 'c', color) order by random())
                     from nobody.notes where room = r.code and round = r.round), '[]'::json);
end $$;

-- Leiter: Frage der Runde setzen (wird auf den Handys angezeigt)
create or replace function public.nobody_set_question(p_code text, p_key text, p_question text)
returns boolean
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  update nobody.rooms set question = nullif(left(btrim(coalesce(p_question, '')), 400), '') where code = r.code;
  return true;
end $$;

-- Leiter: Chef dieser Runde festlegen (eine schon abgegebene Antwort des Chefs fliegt raus)
create or replace function public.nobody_set_chef(p_code text, p_key text, p_chef int)
returns boolean
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  if p_chef is not null and (p_chef < 0 or p_chef > 11) then raise exception 'Farbe ungültig'; end if;
  update nobody.rooms set chef = p_chef where code = r.code;
  if not r.locked then
    delete from nobody.notes where room = r.code and round = r.round and color = p_chef;
  end if;
  return true;
end $$;

-- Leiter: neue Runde mit neuem Chef (wird von der Seite benutzt)
create or replace function public.nobody_new_round(p_code text, p_key text, p_chef int)
returns int
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  if p_chef is not null and (p_chef < 0 or p_chef > 11) then raise exception 'Farbe ungültig'; end if;
  delete from nobody.notes where room = r.code;
  update nobody.rooms set round = round + 1, locked = false, question = null, chef = p_chef
   where code = r.code returning round into r.round;
  return r.round;
end $$;

-- Leiter: neue Runde – Antworten löschen, Frage leeren, Sperre aufheben (ältere Variante ohne Chef)
create or replace function public.nobody_reset(p_code text, p_key text)
returns int
language plpgsql security definer set search_path = '' as $$
declare r nobody.rooms;
begin
  r := nobody.check_host(p_code, p_key);
  delete from nobody.notes where room = r.code;
  update nobody.rooms set round = round + 1, locked = false, question = null
   where code = r.code returning round into r.round;
  return r.round;
end $$;

-- Rechte: nur die nobody_*-Funktionen sind öffentlich aufrufbar
revoke all on function public.nobody_create_room()                 from public;
revoke all on function public.nobody_room_exists(text)             from public;
revoke all on function public.nobody_send(text, text, int)         from public;
revoke all on function public.nobody_player_state(text, int)       from public;
revoke all on function public.nobody_status(text, text)            from public;
revoke all on function public.nobody_set_question(text, text, text) from public;
revoke all on function public.nobody_shuffle(text, text)           from public;
revoke all on function public.nobody_reset(text, text)             from public;
revoke all on function public.nobody_set_chef(text, text, int)     from public;
revoke all on function public.nobody_new_round(text, text, int)    from public;
grant execute on function public.nobody_create_room()              to anon, authenticated;
grant execute on function public.nobody_room_exists(text)          to anon, authenticated;
grant execute on function public.nobody_send(text, text, int)      to anon, authenticated;
grant execute on function public.nobody_player_state(text, int)    to anon, authenticated;
grant execute on function public.nobody_status(text, text)         to anon, authenticated;
grant execute on function public.nobody_set_question(text, text, text) to anon, authenticated;
grant execute on function public.nobody_shuffle(text, text)        to anon, authenticated;
grant execute on function public.nobody_reset(text, text)          to anon, authenticated;
grant execute on function public.nobody_set_chef(text, text, int)  to anon, authenticated;
grant execute on function public.nobody_new_round(text, text, int) to anon, authenticated;
