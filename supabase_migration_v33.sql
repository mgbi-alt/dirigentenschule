-- ============================================================
--  Migration v33 – Termin mit Treffen (Sonderstundenplan) verknuepfen
--  Nach v32 im Supabase SQL-Editor ausfuehren.
--
--  Manche "Treffen" sind keine echten Treffen, sondern existieren nur wegen eines
--  besonderen Stundenplans (z.B. Reifepruefung, Abschlusspruefung). Bisher standen
--  sie dann doppelt im Kalender: einmal als Termin, einmal als "Treffen ...".
--  Ist ein Termin mit einem Treffen verknuepft, zeigen Kalender, Startseite und
--  ICS-Abo nur noch den Termin (mit Link zum Stundenplan des Treffens).
--  Wird das Treffen geloescht, bleibt der Termin bestehen, nur ohne Verknuepfung.
-- ============================================================
alter table termine add column if not exists plan_id uuid references plans(id) on delete set null;
create index if not exists termine_plan_idx on termine(plan_id);
