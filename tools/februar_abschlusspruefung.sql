-- ============================================================
--  Einmal-Skript: Abschlusspruefung Freitag 19.02.2027
--  Im Supabase SQL-Editor ausfuehren. Ersetzt den FREITAG dieses Treffens.
--  Das Treffen muss vorher in der App angelegt sein (Admin -> Treffen,
--  Datum 19.02.2027 bzw. Wochenende 19./20.02.2027).
--
--  Ablauf (Reihenfolge wie vorgegeben, je 20 Minuten pro Schueler):
--    17:30 - 17:50  Lisandro Braun
--    17:50 - 18:10  Tobias Heinrich
--    18:10 - 18:30  Jan-Philipp Bergen
--    18:30 - 18:50  Lukas Klaus
--    18:50 - 19:10  Bernd Falk
--    19:10 - 19:30  Peter Giesbrecht
--    19:30 - 19:50  Harold Derksen
--    19:50 - 20:10  Thomas Toews
--    20:10 - 20:30  Paul Ketschik
--    20:30 - 20:50  Simon Petkau
--    20:50 - 21:10  Thomas Hooge
--    21:10 - 21:30  Johannes Pauls
--  Anschliessend die Reifepruefung von Lisandro:
--    21:30 - 22:00  Lisandro Braun (Werkanalyse / Reifepruefung)
--
--  Die Abschlusspruefung-Stunden stehen als Fach "Dirigieren & Stimmbildung"
--  (wie im Januar-Treffen), die Reifepruefung als "Werkanalyse".
--  Die Prueflinge sind ueber ihre legacy_id mit den angelegten Personen
--  verknuepft, damit sie wie ueberall als "Vorname N." dargestellt werden.
--  Der volle Name steht zusaetzlich als Freitext-Fallback.
--  Lehrer und Raum bleiben leer und werden bei Bedarf in der App ergaenzt.
--
--  Die Dauer der Reifepruefung kann ueber c_reife_ende unten angepasst werden.
--  Erneutes Ausfuehren baut den Freitag frisch auf (manuelle Aenderungen am
--  Freitag dieses Treffens gehen dann verloren).
-- ============================================================
do $$
declare
  c_reife_ende time := time '22:00';   -- Ende der Reifepruefung von Lisandro (Start 21:30)

  v_plan uuid;
  v_cnt  int;
  v_alt  int;
  v_neu  int;
  v_reife_zeit text;
  v_reife_sort int;
begin
  -- Treffen am Wochenende 19./20.02.2027 eindeutig finden
  select count(*) into v_cnt from plans
   where coalesce(is_base,false) = false and datum in (date '2027-02-19', date '2027-02-20');
  if v_cnt <> 1 then
    raise exception 'Treffen am 19./20.02.2027 nicht eindeutig gefunden (% Treffer). Bitte zuerst in der App anlegen. Nichts geaendert.', v_cnt;
  end if;
  select id into v_plan from plans
   where coalesce(is_base,false) = false and datum in (date '2027-02-19', date '2027-02-20');

  -- Sicherstellen, dass der Freitag im Treffen sichtbar ist (nur sa -> fr_sa aufwerten)
  update plans set tage = case when tage = 'sa' then 'fr_sa' else tage end where id = v_plan;

  -- alten Freitag dieses Treffens entfernen
  select count(*) into v_alt from timetable where plan_id = v_plan and tag = 'freitag';
  delete from timetable where plan_id = v_plan and tag = 'freitag';

  -- Zeitraster fuer den Editor bekannt machen
  insert into time_slots(label, sort) values
    ('17:30 - 17:50', 1050),
    ('17:50 - 18:10', 1070),
    ('18:10 - 18:30', 1090),
    ('18:30 - 18:50', 1110),
    ('18:50 - 19:10', 1130),
    ('19:10 - 19:30', 1150),
    ('19:30 - 19:50', 1170),
    ('19:50 - 20:10', 1190),
    ('20:10 - 20:30', 1210),
    ('20:30 - 20:50', 1230),
    ('20:50 - 21:10', 1250),
    ('21:10 - 21:30', 1270)
  on conflict (label) do nothing;

  -- Abschlusspruefung: je 20 Minuten pro Schueler, Reihenfolge wie vorgegeben.
  -- schueler_ids verknuepft ueber legacy_id mit der Person (Anzeige "Vorname N."),
  -- schueler bleibt als Freitext-Fallback stehen.
  insert into timetable (plan_id, tag, zeit, zeit_sort, fach, schueler, schueler_ids, sort, pruefung, pruefung_notiz) values
    (v_plan, 'freitag', '17:30 - 17:50', 1050, 'Dirigieren & Stimmbildung', 'Lisandro Braun',     array[(select id from people where legacy_id = 253)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '17:50 - 18:10', 1070, 'Dirigieren & Stimmbildung', 'Tobias Heinrich',    array[(select id from people where legacy_id = 242)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '18:10 - 18:30', 1090, 'Dirigieren & Stimmbildung', 'Jan-Philipp Bergen', array[(select id from people where legacy_id = 245)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '18:30 - 18:50', 1110, 'Dirigieren & Stimmbildung', 'Lukas Klaus',        array[(select id from people where legacy_id = 262)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '18:50 - 19:10', 1130, 'Dirigieren & Stimmbildung', 'Bernd Falk',         array[(select id from people where legacy_id = 258)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '19:10 - 19:30', 1150, 'Dirigieren & Stimmbildung', 'Peter Giesbrecht',   array[(select id from people where legacy_id = 259)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '19:30 - 19:50', 1170, 'Dirigieren & Stimmbildung', 'Harold Derksen',     array[(select id from people where legacy_id = 263)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '19:50 - 20:10', 1190, 'Dirigieren & Stimmbildung', 'Thomas Töws',        array[(select id from people where legacy_id = 260)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '20:10 - 20:30', 1210, 'Dirigieren & Stimmbildung', 'Paul Ketschik',      array[(select id from people where legacy_id = 230)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '20:30 - 20:50', 1230, 'Dirigieren & Stimmbildung', 'Simon Petkau',       array[(select id from people where legacy_id = 261)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '20:50 - 21:10', 1250, 'Dirigieren & Stimmbildung', 'Thomas Hooge',       array[(select id from people where legacy_id = 257)], 1, true, 'Abschlussprüfung'),
    (v_plan, 'freitag', '21:10 - 21:30', 1270, 'Dirigieren & Stimmbildung', 'Johannes Pauls',     array[(select id from people where legacy_id = 240)], 1, true, 'Abschlussprüfung');

  -- Anschliessend Reifepruefung von Lisandro (Start 21:30, Ende ueber c_reife_ende)
  v_reife_zeit := '21:30 - ' || to_char(c_reife_ende, 'FMHH24:MI');
  v_reife_sort := 1290;   -- 21:30 in Minuten
  insert into time_slots(label, sort) values (v_reife_zeit, v_reife_sort) on conflict (label) do nothing;
  insert into timetable (plan_id, tag, zeit, zeit_sort, fach, schueler, schueler_ids, sort, pruefung, pruefung_notiz) values
    (v_plan, 'freitag', v_reife_zeit, v_reife_sort, 'Werkanalyse', 'Lisandro Braun', array[(select id from people where legacy_id = 253)], 1, true, 'Reifeprüfung');

  select count(*) into v_neu from timetable where plan_id = v_plan and tag = 'freitag';
  raise notice 'Abschlusspruefung 19.02.2027 aufgebaut: % alte Freitag-Zeilen entfernt, % neue angelegt.', v_alt, v_neu;
end $$;

-- Kontrolle (verknuepfte Person + Freitext-Fallback; verknuepft? zeigt an, ob die legacy_id getroffen hat)
select t.zeit, t.fach,
       coalesce(t.schueler, '-') as schueler_text,
       (select string_agg(coalesce(pe.vorname,'') || ' ' || left(pe.nachname,1) || '.', ', ')
          from people pe where pe.id = any(t.schueler_ids)) as verknuepft_als,
       (t.schueler_ids is not null and array_length(t.schueler_ids,1) is not null
        and (select count(*) from people pe where pe.id = any(t.schueler_ids)) = coalesce(array_length(t.schueler_ids,1),0)) as verknuepft,
       t.pruefung_notiz
  from timetable t
  join plans p on p.id = t.plan_id
 where coalesce(p.is_base,false) = false
   and p.datum in (date '2027-02-19', date '2027-02-20')
   and t.tag = 'freitag'
 order by t.zeit_sort;
