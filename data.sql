/* ==========================================================================
   Assignment 2 - Sample Data (PostgreSQL)
   Domain: Music Streaming Platform
   Author: Muhammad Saim Akram

   INSERT statements for every relation. Rows are inserted in an order that
   respects the foreign-key constraints (referenced rows first). Each table
   gets at least 8 rows.
   ========================================================================== */

-- 1. PLAN -------------------------------------------------------------------
INSERT INTO plan (plan_id, name, monthly_price, ad_free) VALUES
    (1, 'Free',           0.00, FALSE),
    (2, 'Premium',        9.99, TRUE),
    (3, 'Family',        14.99, TRUE),
    (4, 'Student',        4.99, TRUE),
    (5, 'Duo',           12.99, TRUE),
    (6, 'Annual Premium', 99.00, TRUE),
    (7, 'Trial',          0.00, TRUE),
    (8, 'Business',      19.99, TRUE);

-- 2. APP_USER ---------------------------------------------------------------
INSERT INTO app_user (user_id, email, display_name, signup_date, plan_id) VALUES
    (1, 'alice@example.com',   'Alice',   DATE '2023-01-15', 2),
    (2, 'bob@example.com',     'Bob',     DATE '2023-02-20', 1),
    (3, 'carol@example.com',   'Carol',   DATE '2023-03-10', 3),
    (4, 'dave@example.com',    'Dave',    DATE '2023-04-05', 4),
    (5, 'erin@example.com',    'Erin',    DATE '2023-05-12', 2),
    (6, 'frank@example.com',   'Frank',   DATE '2023-06-18', NULL),  -- no plan
    (7, 'grace@example.com',   'Grace',   DATE '2023-07-22', 5),
    (8, 'heidi@example.com',   'Heidi',   DATE '2023-08-30', 6),
    (9, 'ivan@example.com',    'Ivan',    DATE '2023-09-14', 1);

-- 3. PAYMENT (weak, owner = app_user) --------------------------------------
INSERT INTO payment (user_id, payment_no, pay_date, amount, plan_id) VALUES
    (1, 1, DATE '2023-02-01',  9.99, 2),
    (1, 2, DATE '2023-03-01',  9.99, 2),
    (3, 1, DATE '2023-04-01', 14.99, 3),
    (3, 2, DATE '2023-05-01', 14.99, 3),
    (4, 1, DATE '2023-05-01',  4.99, 4),
    (5, 1, DATE '2023-06-01',  9.99, 2),
    (7, 1, DATE '2023-08-01', 12.99, 5),
    (8, 1, DATE '2023-09-01', 99.00, 6),
    (8, 2, DATE '2024-09-01', 99.00, 6);

-- 4. GENRE ------------------------------------------------------------------
INSERT INTO genre (genre_id, name) VALUES
    (1, 'Pop'),
    (2, 'Rock'),
    (3, 'Electronic'),
    (4, 'Hip-Hop'),
    (5, 'Jazz'),
    (6, 'Classical'),
    (7, 'Indie'),
    (8, 'R&B');

-- 5. LABEL ------------------------------------------------------------------
INSERT INTO label (label_id, name, country) VALUES
    (1, 'Parlophone',        'United Kingdom'),
    (2, 'Columbia Records',  'United States'),
    (3, 'Daft Life',         'France'),
    (4, 'XL Recordings',     'United Kingdom'),
    (5, 'Interscope',        'United States'),
    (6, 'Blue Note',         'United States'),
    (7, 'Deutsche Grammophon','Germany'),
    (8, 'Republic Records',  'United States');

-- 6. ARTIST (superclass) ----------------------------------------------------
INSERT INTO artist (artist_id, name, country) VALUES
    (1, 'Coldplay',          'United Kingdom'),
    (2, 'Daft Punk',         'France'),
    (3, 'Adele',             'United Kingdom'),
    (4, 'The Weeknd',        'Canada'),
    (5, 'Miles Davis',       'United States'),
    (6, 'Billie Eilish',     'United States'),
    (7, 'Arctic Monkeys',    'United Kingdom'),
    (8, 'Thomas Bangalter',  'France'),
    (9, 'Guy-Manuel de Homem-Christo', 'France'),
    (10,'Chris Martin',      'United Kingdom');

-- 7. SOLO_ARTIST (ISA subclass) --------------------------------------------
INSERT INTO solo_artist (artist_id, birth_date) VALUES
    (3,  DATE '1988-05-05'),   -- Adele
    (4,  DATE '1990-02-16'),   -- The Weeknd
    (5,  DATE '1926-05-26'),   -- Miles Davis
    (6,  DATE '2001-12-18'),   -- Billie Eilish
    (8,  DATE '1975-01-03'),   -- Thomas Bangalter
    (9,  DATE '1974-02-08'),   -- Guy-Manuel
    (10, DATE '1977-03-02');   -- Chris Martin

-- 8. BAND (ISA subclass) ----------------------------------------------------
INSERT INTO band (artist_id, formation_year) VALUES
    (1, 1996),   -- Coldplay
    (2, 1993),   -- Daft Punk
    (7, 2002);   -- Arctic Monkeys

-- 9. BAND_MEMBER (M:N) ------------------------------------------------------
INSERT INTO band_member (band_id, member_id, instrument, join_date) VALUES
    (1, 10, 'Vocals',      DATE '1996-01-01'),  -- Chris Martin in Coldplay
    (2,  8, 'Synthesizer', DATE '1993-01-01'),  -- Bangalter in Daft Punk
    (2,  9, 'Synthesizer', DATE '1993-01-01'),  -- Guy-Manuel in Daft Punk
    (1,  3, 'Guest Vocals',DATE '2010-01-01'),  -- Adele guest with Coldplay (demo)
    (7,  4, 'Guest Vocals',DATE '2015-01-01'),  -- demo membership
    (1,  6, 'Guest Vocals',DATE '2018-01-01'),
    (2, 10, 'Guest Keys',  DATE '2005-01-01'),
    (7,  5, 'Trumpet',     DATE '2004-01-01');

-- 10. ALBUM -----------------------------------------------------------------
INSERT INTO album (album_id, title, release_year, artist_id, label_id) VALUES
    (1, 'A Rush of Blood to the Head', 2002, 1, 1),  -- Coldplay / Parlophone
    (2, 'Random Access Memories',      2013, 2, 3),  -- Daft Punk / Daft Life
    (3, '25',                          2015, 3, 2),  -- Adele / Columbia
    (4, 'After Hours',                 2020, 4, 5),  -- The Weeknd / Interscope
    (5, 'Kind of Blue',                1959, 5, 6),  -- Miles Davis / Blue Note
    (6, 'When We All Fall Asleep',     2019, 6, 5),  -- Billie Eilish / Interscope
    (7, 'AM',                          2013, 7, 4),  -- Arctic Monkeys / XL
    (8, 'Discovery',                   2001, 2, 3);  -- Daft Punk / Daft Life

-- 11. TRACK (weak, owner = album) ------------------------------------------
INSERT INTO track (album_id, track_no, title, duration_sec) VALUES
    (1, 1, 'Politik',                  318),
    (1, 2, 'The Scientist',            309),
    (1, 3, 'Clocks',                   307),
    (2, 1, 'Give Life Back to Music',  275),
    (2, 2, 'Get Lucky',                369),
    (2, 3, 'Instant Crush',            337),
    (3, 1, 'Hello',                    295),
    (3, 2, 'When We Were Young',       291),
    (4, 1, 'Blinding Lights',          200),
    (5, 1, 'So What',                  562),
    (6, 1, 'Bad Guy',                  194),
    (7, 1, 'Do I Wanna Know?',         272),
    (8, 1, 'One More Time',            320);

-- 12. PERFORMS_ON (M:N) -----------------------------------------------------
INSERT INTO performs_on (artist_id, album_id, track_no, is_featured) VALUES
    (1, 1, 1, FALSE),   -- Coldplay main
    (1, 1, 2, FALSE),
    (1, 1, 3, FALSE),
    (2, 2, 1, FALSE),   -- Daft Punk main
    (2, 2, 2, FALSE),
    (2, 2, 3, FALSE),
    (3, 3, 1, FALSE),   -- Adele main
    (4, 4, 1, FALSE),   -- The Weeknd main
    (5, 5, 1, FALSE),   -- Miles Davis main
    (6, 6, 1, FALSE),   -- Billie Eilish main
    (7, 7, 1, FALSE),   -- Arctic Monkeys main
    (2, 8, 1, FALSE);

-- 13. ALBUM_GENRE (M:N) -----------------------------------------------------
INSERT INTO album_genre (album_id, genre_id) VALUES
    (1, 2),  -- Rock
    (1, 7),  -- Indie
    (2, 3),  -- Electronic
    (2, 1),  -- Pop
    (3, 1),  -- Pop
    (4, 8),  -- R&B
    (5, 5),  -- Jazz
    (6, 1),  -- Pop
    (7, 2),  -- Rock
    (8, 3);  -- Electronic

-- 14. PLAYLIST --------------------------------------------------------------
INSERT INTO playlist (playlist_id, title, created_on, is_public, owner_id) VALUES
    (1, 'Chill Vibes',    DATE '2023-03-01', TRUE,  1),
    (2, 'Workout Mix',    DATE '2023-03-05', TRUE,  2),
    (3, 'Late Night',     DATE '2023-04-10', FALSE, 3),
    (4, 'Road Trip',      DATE '2023-05-15', TRUE,  4),
    (5, 'Focus',          DATE '2023-06-20', FALSE, 5),
    (6, 'Throwbacks',     DATE '2023-07-25', TRUE,  7),
    (7, 'Jazz Classics',  DATE '2023-08-01', TRUE,  8),
    (8, 'Daily Favorites',DATE '2023-09-05', FALSE, 1);

-- 15. PLAYLIST_TRACK (M:N, ordered) -----------------------------------------
INSERT INTO playlist_track (playlist_id, album_id, track_no, position, added_on) VALUES
    (1, 1, 2, 1, DATE '2023-03-01'),
    (1, 2, 3, 2, DATE '2023-03-02'),
    (1, 3, 1, 3, DATE '2023-03-03'),
    (2, 2, 2, 1, DATE '2023-03-05'),
    (2, 4, 1, 2, DATE '2023-03-06'),
    (3, 6, 1, 1, DATE '2023-04-10'),
    (4, 7, 1, 1, DATE '2023-05-15'),
    (5, 5, 1, 1, DATE '2023-06-20'),
    (7, 5, 1, 1, DATE '2023-08-01'),
    (8, 1, 3, 1, DATE '2023-09-05');

-- 16. PLAYBACK (weak, owner = app_user) ------------------------------------
INSERT INTO playback (user_id, played_at, album_id, track_no, device_type, completion) VALUES
    (1, TIMESTAMP '2024-11-01 08:15:00', 1, 3, 'mobile',  1.000),
    (1, TIMESTAMP '2024-11-01 08:20:00', 2, 2, 'mobile',  0.850),
    (2, TIMESTAMP '2024-11-02 18:00:00', 4, 1, 'desktop', 1.000),
    (3, TIMESTAMP '2024-11-03 22:30:00', 6, 1, 'tablet',  0.500),
    (4, TIMESTAMP '2024-11-04 12:10:00', 7, 1, 'mobile',  1.000),
    (5, TIMESTAMP '2024-11-05 09:45:00', 5, 1, 'speaker', 0.750),
    (7, TIMESTAMP '2024-11-06 20:05:00', 3, 1, 'mobile',  1.000),
    (8, TIMESTAMP '2024-11-07 07:30:00', 5, 1, 'desktop', 1.000),
    (1, TIMESTAMP '2024-11-08 19:00:00', 4, 1, 'mobile',  0.900);

-- 17. FOLLOWS_USER (recursive M:N) ------------------------------------------
INSERT INTO follows_user (follower_id, followee_id, since_date) VALUES
    (1, 2, DATE '2023-03-01'),
    (1, 3, DATE '2023-03-02'),
    (2, 1, DATE '2023-03-05'),
    (3, 1, DATE '2023-04-10'),
    (4, 1, DATE '2023-05-15'),
    (5, 2, DATE '2023-06-20'),
    (7, 8, DATE '2023-08-01'),
    (8, 7, DATE '2023-08-02'),
    (9, 1, DATE '2023-09-14');

-- 18. FOLLOWS_ARTIST (M:N) --------------------------------------------------
INSERT INTO follows_artist (user_id, artist_id, since_date) VALUES
    (1, 1, DATE '2023-03-01'),
    (1, 2, DATE '2023-03-02'),
    (2, 4, DATE '2023-03-05'),
    (3, 3, DATE '2023-04-10'),
    (4, 7, DATE '2023-05-15'),
    (5, 6, DATE '2023-06-20'),
    (7, 5, DATE '2023-08-01'),
    (8, 5, DATE '2023-08-02'),
    (9, 1, DATE '2023-09-14');
