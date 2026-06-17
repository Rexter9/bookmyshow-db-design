-- =====================================================================
-- BookMyShow-style theatre/show listing schema
-- Target: MySQL 8.0 (validated here against MariaDB 10.11 for syntax)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS bookmyshow_demo;
USE bookmyshow_demo;

DROP TABLE IF EXISTS show_listing;
DROP TABLE IF EXISTS screen;
DROP TABLE IF EXISTS theatre;
DROP TABLE IF EXISTS movie;
DROP TABLE IF EXISTS movie_format;
DROP TABLE IF EXISTS language;
DROP TABLE IF EXISTS certificate;

-- ---------------------------------------------------------------------
-- Lookup table: certificate (U, UA, A, S)
-- ---------------------------------------------------------------------
CREATE TABLE certificate (
    certificate_id   TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    certificate_code VARCHAR(5)  NOT NULL,
    description       VARCHAR(100) NOT NULL,
    CONSTRAINT uq_certificate_code UNIQUE (certificate_code)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Lookup table: language
-- ---------------------------------------------------------------------
CREATE TABLE language (
    language_id    SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    language_name  VARCHAR(30) NOT NULL,
    CONSTRAINT uq_language_name UNIQUE (language_name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Lookup table: movie_format (2D, 3D, IMAX 2D, IMAX 3D, 4DX, etc.)
-- ---------------------------------------------------------------------
CREATE TABLE movie_format (
    format_id    SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    format_name  VARCHAR(20) NOT NULL,
    CONSTRAINT uq_format_name UNIQUE (format_name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Movie
-- ---------------------------------------------------------------------
CREATE TABLE movie (
    movie_id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title             VARCHAR(150)  NOT NULL,
    duration_minutes  SMALLINT UNSIGNED NOT NULL,
    certificate_id    TINYINT UNSIGNED NOT NULL,
    release_date      DATE NOT NULL,
    CONSTRAINT fk_movie_certificate
        FOREIGN KEY (certificate_id) REFERENCES certificate(certificate_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Theatre
-- ---------------------------------------------------------------------
CREATE TABLE theatre (
    theatre_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    theatre_name  VARCHAR(100) NOT NULL,
    city          VARCHAR(50)  NOT NULL,
    address       VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Screen: belongs to exactly one theatre. Holds screen-level tech
-- (e.g. "4K ATMOS", "Dolby 7.1", "Playhouse 4K") so it is stored once
-- per screen instead of being repeated on every show row.
-- ---------------------------------------------------------------------
CREATE TABLE screen (
    screen_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    theatre_id     INT UNSIGNED NOT NULL,
    screen_number  VARCHAR(10)  NOT NULL,
    screen_tech    VARCHAR(50)  NOT NULL,
    seating_capacity SMALLINT UNSIGNED NOT NULL,
    CONSTRAINT fk_screen_theatre
        FOREIGN KEY (theatre_id) REFERENCES theatre(theatre_id),
    CONSTRAINT uq_screen_per_theatre UNIQUE (theatre_id, screen_number)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Show: the fact table. One row = one movie playing on one screen,
-- on one date, at one start time, in one language + format.
-- ---------------------------------------------------------------------
CREATE TABLE show_listing (
    show_id       BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    movie_id      INT UNSIGNED NOT NULL,
    screen_id     INT UNSIGNED NOT NULL,
    language_id   SMALLINT UNSIGNED NOT NULL,
    format_id     SMALLINT UNSIGNED NOT NULL,
    show_date     DATE NOT NULL,
    start_time    TIME NOT NULL,
    base_price    DECIMAL(8,2) NOT NULL,
    CONSTRAINT fk_show_movie
        FOREIGN KEY (movie_id) REFERENCES movie(movie_id),
    CONSTRAINT fk_show_screen
        FOREIGN KEY (screen_id) REFERENCES screen(screen_id),
    CONSTRAINT fk_show_language
        FOREIGN KEY (language_id) REFERENCES language(language_id),
    CONSTRAINT fk_show_format
        FOREIGN KEY (format_id) REFERENCES movie_format(format_id),
    CONSTRAINT uq_screen_datetime UNIQUE (screen_id, show_date, start_time)
) ENGINE=InnoDB;

-- =====================================================================
-- Sample data
-- =====================================================================

INSERT INTO certificate (certificate_code, description) VALUES
('U',  'Unrestricted public exhibition'),
('UA', 'Unrestricted with parental guidance for children under 12'),
('A',  'Restricted to adults'),
('S',  'Restricted to specialised audiences');

INSERT INTO language (language_name) VALUES
('Hindi'), ('Telugu'), ('English'), ('Tamil');

INSERT INTO movie_format (format_name) VALUES
('2D'), ('3D'), ('IMAX 2D'), ('IMAX 3D');

INSERT INTO movie (title, duration_minutes, certificate_id, release_date) VALUES
('Dasara', 156, 2, '2025-03-30'),
('Kisi Ka Bhai Kisi Ki Jaan', 146, 2, '2025-04-21'),
('Tu Jhoothi Main Makkaar', 154, 2, '2025-03-08'),
('Avatar: The Way of Water', 192, 2, '2024-12-16');

INSERT INTO theatre (theatre_name, city, address) VALUES
('PVR: Nexus (Forum Mall)', 'Bengaluru', 'Forum Mall, Koramangala, Bengaluru');

INSERT INTO screen (theatre_id, screen_number, screen_tech, seating_capacity) VALUES
(1, '1', '4K Dolby 7.1', 180),
(1, '2', '4K ATMOS', 220),
(1, '3', 'Dolby 7.1', 150),
(1, '4', 'Playhouse 4K', 90);

INSERT INTO show_listing (movie_id, screen_id, language_id, format_id, show_date, start_time, base_price) VALUES
(1, 1, 2, 1, '2026-04-25', '12:15:00', 220.00),
(2, 2, 1, 1, '2026-04-25', '13:00:00', 280.00),
(2, 2, 1, 1, '2026-04-25', '16:10:00', 280.00),
(2, 3, 1, 1, '2026-04-25', '18:20:00', 250.00),
(2, 2, 1, 1, '2026-04-25', '19:20:00', 280.00),
(2, 2, 1, 1, '2026-04-25', '22:30:00', 280.00),
(3, 3, 1, 1, '2026-04-25', '13:15:00', 250.00),
(4, 4, 3, 2, '2026-04-25', '13:20:00', 350.00);

-- =====================================================================
-- P2: List all shows on a given date at a given theatre with timings
-- =====================================================================

SELECT
    m.title          AS movie_title,
    l.language_name  AS language,
    f.format_name    AS format,
    c.certificate_code AS certificate,
    sc.screen_number AS screen_number,
    sc.screen_tech   AS screen_tech,
    sl.show_date     AS show_date,
    sl.start_time    AS show_time,
    sl.base_price    AS base_price
FROM show_listing sl
JOIN movie       m  ON m.movie_id = sl.movie_id
JOIN screen      sc ON sc.screen_id = sl.screen_id
JOIN theatre     t  ON t.theatre_id = sc.theatre_id
JOIN language    l  ON l.language_id = sl.language_id
JOIN movie_format f ON f.format_id = sl.format_id
JOIN certificate  c ON c.certificate_id = m.certificate_id
WHERE t.theatre_id = 1
  AND sl.show_date = '2026-04-25'
ORDER BY m.title, sl.start_time;
