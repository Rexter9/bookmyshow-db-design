# Movie Ticketing Platform — Database Design Assignment

**Repository:** [github.com/Rexter9/bookmyshow-db-design](https://github.com/Rexter9/bookmyshow-db-design)

Database design, normalization, and SQL solution for a BookMyShow-style movie ticketing platform. Given a theatre and a selected date, the platform lists every movie running, along with language, format, screen technology, and showtimes — this repo models that scenario as a normalized relational schema and provides the SQL to create it, populate it, and query it.

## Contents

| File | Description |
|---|---|
| `Movie_Ticketing_DB_Assignment.docx` | Full write-up: entities, attributes, table structures, normalization (1NF–BCNF) justification, P1 and P2 SQL, sample rows, and validated query output. |
| `movie_ticketing_schema.sql` | Standalone, directly executable SQL script: schema creation (P1), sample data, and the P2 query. |

## Scenario

A user picks a theatre, browses a 7-day date strip, and selects a date. The platform then shows every movie playing at that theatre on that date, grouped by title, with each show's language, format (2D/3D), and individual timings — each timing tagged with the screen's audio/visual technology (e.g. 4K ATMOS, Dolby 7.1, Playhouse 4K).

## Entities

- **Theatre** — a physical multiplex location
- **Screen** — an individual auditorium within a theatre, holding its seating capacity and tech (4K ATMOS, Dolby 7.1, etc.)
- **Movie** — a film, independent of any theatre or showtime
- **Show** — the fact table; one row per movie + screen + date + start time + language + format
- **Certificate, Language, Movie Format** — small lookup tables for values that repeat across many movies/shows (UA, Hindi, 2D, etc.)

Full attribute lists and types are in the Word document (Section 2).

## Normalization

The schema is designed to satisfy 1NF, 2NF, 3NF, and BCNF:

- **1NF** — every column holds a single atomic value; no comma-packed fields like `"Hindi,2D"`.
- **2NF** — every table uses a single-column surrogate primary key, so no partial-key dependency is possible.
- **3NF** — attributes depend only on their own table's key (e.g. `screen_tech` depends on `screen_id`, not on `show_id`), avoiding transitive dependencies.
- **BCNF** — every determinant in every table is a candidate key.

Full reasoning is in the Word document (Section 3).

## How to run

The SQL is written for MySQL 8.0 and has been validated end-to-end against a live MySQL-compatible (MariaDB 10.11) server.

1. Clone the repo:
   ```
   git clone https://github.com/Rexter9/bookmyshow-db-design.git
   ```
2. Open `movie_ticketing_schema.sql` in MySQL Workbench (or any MySQL client).
3. Run the entire script (in Workbench: `Ctrl+Shift+Enter`). This will:
   - Create the `bookmyshow_demo` database and all 7 tables (P1)
   - Insert sample data matching the reference scenario
   - Run the P2 query and return the show listing for theatre_id = 1 on 2026-04-25
4. To re-run just the P2 query later, select the final `SELECT` statement and execute it alone (`Ctrl+Enter` in Workbench).

### P2 — shows on a given date at a given theatre

```sql
SELECT
    m.title             AS movie_title,
    l.language_name     AS language,
    f.format_name        AS format,
    c.certificate_code   AS certificate,
    sc.screen_number      AS screen_number,
    sc.screen_tech        AS screen_tech,
    sl.show_date          AS show_date,
    sl.start_time         AS show_time,
    sl.base_price         AS base_price
FROM show_listing sl
JOIN movie        m  ON m.movie_id = sl.movie_id
JOIN screen       sc ON sc.screen_id = sl.screen_id
JOIN theatre      t  ON t.theatre_id = sc.theatre_id
JOIN language     l  ON l.language_id = sl.language_id
JOIN movie_format f  ON f.format_id = sl.format_id
JOIN certificate  c  ON c.certificate_id = m.certificate_id
WHERE t.theatre_id = 1                 -- :theatre_id parameter
  AND sl.show_date = '2026-04-25'       -- :show_date parameter
ORDER BY m.title, sl.start_time;
```

Swap the literal `theatre_id` and `show_date` values for bound parameters in application code.

## Validation performed

- All `CREATE TABLE` and `INSERT` statements executed successfully against a live MySQL-compatible server, with zero errors.
- Inserting a duplicate `(screen_id, show_date, start_time)` correctly fails with a unique-key violation, confirming a screen cannot be double-booked.
- Inserting a show with a non-existent `movie_id` correctly fails with a foreign-key violation, confirming referential integrity.
- Inserting a duplicate `certificate_code` correctly fails with a unique-key violation, confirming lookup tables reject duplicates.
- The P2 query's output matches the show titles, languages, formats, and timings from the reference BookMyShow screenshot.
