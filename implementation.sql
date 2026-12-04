/* ==========================================================================
   Assignment 2 - Database Implementation (PostgreSQL)
   Domain: Music Streaming Platform
   Author: Muhammad Saim Akram

   This script creates all tables derived from the ER diagram of Assignment 1.
   Tables are created in an order that respects foreign-key dependencies
   (referenced tables first).

   NOTE: The entity "USER" from the ER diagram is implemented as table
   "app_user", because USER is a reserved word in PostgreSQL.
   ========================================================================== */

-- Drop in reverse dependency order so the script can be re-run cleanly.
DROP TABLE IF EXISTS follows_artist   CASCADE;
DROP TABLE IF EXISTS follows_user     CASCADE;
DROP TABLE IF EXISTS playback         CASCADE;
DROP TABLE IF EXISTS playlist_track   CASCADE;
DROP TABLE IF EXISTS playlist         CASCADE;
DROP TABLE IF EXISTS album_genre      CASCADE;
DROP TABLE IF EXISTS performs_on      CASCADE;
DROP TABLE IF EXISTS track            CASCADE;
DROP TABLE IF EXISTS album            CASCADE;
DROP TABLE IF EXISTS band_member      CASCADE;
DROP TABLE IF EXISTS band             CASCADE;
DROP TABLE IF EXISTS solo_artist      CASCADE;
DROP TABLE IF EXISTS artist           CASCADE;
DROP TABLE IF EXISTS label            CASCADE;
DROP TABLE IF EXISTS genre            CASCADE;
DROP TABLE IF EXISTS payment          CASCADE;
DROP TABLE IF EXISTS app_user         CASCADE;
DROP TABLE IF EXISTS plan             CASCADE;


/* --------------------------------------------------------------------------
   PLAN  (strong entity, R2)
   A fixed catalog of subscription plans.
   -------------------------------------------------------------------------- */
CREATE TABLE plan (
    plan_id        INT          PRIMARY KEY,
    name           VARCHAR(30)  NOT NULL UNIQUE,     -- plan names must be distinct
    monthly_price  NUMERIC(6,2) NOT NULL DEFAULT 0.00
                     CHECK (monthly_price >= 0),     -- price cannot be negative
    ad_free        BOOLEAN      NOT NULL DEFAULT FALSE
);


/* --------------------------------------------------------------------------
   APP_USER  (strong entity "USER", R1)
   plan_id is the FK of the 1:N "subscribes_to" relationship. It is nullable
   because R2 allows a user to be on no plan.  ON DELETE SET NULL: if a plan is
   removed, the user keeps existing but with no plan.
   -------------------------------------------------------------------------- */
CREATE TABLE app_user (
    user_id       INT          PRIMARY KEY,
    email         VARCHAR(120) NOT NULL UNIQUE,      -- an email identifies one account
    display_name  VARCHAR(60)  NOT NULL,
    signup_date   DATE         NOT NULL DEFAULT CURRENT_DATE,
    plan_id       INT,
    CONSTRAINT fk_user_plan FOREIGN KEY (plan_id)
        REFERENCES plan (plan_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
);


/* --------------------------------------------------------------------------
   PAYMENT  (weak entity, owner = APP_USER, R3)
   Identified by (user_id, payment_no).  ON DELETE CASCADE: payments cannot
   exist without their user, so deleting the user deletes their payments.
   plan_id records which plan the payment was for.
   -------------------------------------------------------------------------- */
CREATE TABLE payment (
    user_id     INT          NOT NULL,
    payment_no  INT          NOT NULL,              -- per-user running number
    pay_date    DATE         NOT NULL DEFAULT CURRENT_DATE,
    amount      NUMERIC(8,2) NOT NULL CHECK (amount >= 0),
    plan_id     INT,
    PRIMARY KEY (user_id, payment_no),
    CONSTRAINT fk_payment_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_payment_plan FOREIGN KEY (plan_id)
        REFERENCES plan (plan_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
);


/* --------------------------------------------------------------------------
   GENRE  (strong entity, R10)
   -------------------------------------------------------------------------- */
CREATE TABLE genre (
    genre_id  INT         PRIMARY KEY,
    name      VARCHAR(40) NOT NULL UNIQUE
);


/* --------------------------------------------------------------------------
   LABEL  (strong entity, R6)
   -------------------------------------------------------------------------- */
CREATE TABLE label (
    label_id  INT         PRIMARY KEY,
    name      VARCHAR(80) NOT NULL UNIQUE,
    country   VARCHAR(50)
);


/* --------------------------------------------------------------------------
   ARTIST  (strong entity, superclass of the ISA, R4)
   The ISA is mapped table-per-subclass: solo_artist and band share this key.
   -------------------------------------------------------------------------- */
CREATE TABLE artist (
    artist_id  INT         PRIMARY KEY,
    name       VARCHAR(80) NOT NULL,
    country    VARCHAR(50)
);


/* --------------------------------------------------------------------------
   SOLO_ARTIST  (ISA subclass, R4)
   Shares artist_id with ARTIST.  ON DELETE CASCADE keeps the two in sync.
   -------------------------------------------------------------------------- */
CREATE TABLE solo_artist (
    artist_id   INT  PRIMARY KEY,
    birth_date  DATE,
    CONSTRAINT fk_solo_artist FOREIGN KEY (artist_id)
        REFERENCES artist (artist_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   BAND  (ISA subclass, R4)
   -------------------------------------------------------------------------- */
CREATE TABLE band (
    artist_id       INT PRIMARY KEY,
    formation_year  INT CHECK (formation_year BETWEEN 1900 AND 2100),
    CONSTRAINT fk_band_artist FOREIGN KEY (artist_id)
        REFERENCES artist (artist_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   BAND_MEMBER  (M:N member_of, R5)
   Links a band to its solo-artist members.
   -------------------------------------------------------------------------- */
CREATE TABLE band_member (
    band_id     INT         NOT NULL,
    member_id   INT         NOT NULL,
    instrument  VARCHAR(40),
    join_date   DATE,
    PRIMARY KEY (band_id, member_id),
    CONSTRAINT fk_bm_band FOREIGN KEY (band_id)
        REFERENCES band (artist_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_bm_member FOREIGN KEY (member_id)
        REFERENCES solo_artist (artist_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   ALBUM  (strong entity, R7)
   Every album is made by exactly one artist and released by exactly one label
   (1:N "produces" and "releases"), so both FKs are NOT NULL.
   ON DELETE RESTRICT protects catalog integrity: an artist/label with albums
   cannot be deleted by accident.
   -------------------------------------------------------------------------- */
CREATE TABLE album (
    album_id      INT          PRIMARY KEY,
    title         VARCHAR(120) NOT NULL,
    release_year  INT          CHECK (release_year BETWEEN 1900 AND 2100),
    artist_id     INT          NOT NULL,
    label_id      INT          NOT NULL,
    CONSTRAINT fk_album_artist FOREIGN KEY (artist_id)
        REFERENCES artist (artist_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_album_label FOREIGN KEY (label_id)
        REFERENCES label (label_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


/* --------------------------------------------------------------------------
   TRACK  (weak entity, owner = ALBUM, R8)
   Identified by (album_id, track_no).  ON DELETE CASCADE: a track cannot exist
   without its album.
   -------------------------------------------------------------------------- */
CREATE TABLE track (
    album_id      INT          NOT NULL,
    track_no      INT          NOT NULL CHECK (track_no > 0),
    title         VARCHAR(120) NOT NULL,
    duration_sec  INT          CHECK (duration_sec > 0),
    PRIMARY KEY (album_id, track_no),
    CONSTRAINT fk_track_album FOREIGN KEY (album_id)
        REFERENCES album (album_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   PERFORMS_ON  (M:N performs_on, R9)
   is_featured = TRUE means a guest performer, FALSE means a main performer.
   -------------------------------------------------------------------------- */
CREATE TABLE performs_on (
    artist_id    INT     NOT NULL,
    album_id     INT     NOT NULL,
    track_no     INT     NOT NULL,
    is_featured  BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (artist_id, album_id, track_no),
    CONSTRAINT fk_perf_artist FOREIGN KEY (artist_id)
        REFERENCES artist (artist_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_perf_track FOREIGN KEY (album_id, track_no)
        REFERENCES track (album_id, track_no)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   ALBUM_GENRE  (M:N classified_as, R10)
   -------------------------------------------------------------------------- */
CREATE TABLE album_genre (
    album_id  INT NOT NULL,
    genre_id  INT NOT NULL,
    PRIMARY KEY (album_id, genre_id),
    CONSTRAINT fk_ag_album FOREIGN KEY (album_id)
        REFERENCES album (album_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_ag_genre FOREIGN KEY (genre_id)
        REFERENCES genre (genre_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   PLAYLIST  (strong entity, R11)
   Each playlist belongs to exactly one user (1:N "owns"), so owner_id is
   NOT NULL.  ON DELETE CASCADE: deleting a user removes their playlists.
   -------------------------------------------------------------------------- */
CREATE TABLE playlist (
    playlist_id  INT          PRIMARY KEY,
    title        VARCHAR(100) NOT NULL,
    created_on   DATE         NOT NULL DEFAULT CURRENT_DATE,
    is_public    BOOLEAN      NOT NULL DEFAULT TRUE,
    owner_id     INT          NOT NULL,
    CONSTRAINT fk_playlist_owner FOREIGN KEY (owner_id)
        REFERENCES app_user (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   PLAYLIST_TRACK  (M:N contains, R12)
   position = order of the track inside the playlist.  UNIQUE (playlist_id,
   position) enforces that no two tracks share a position in one playlist.
   -------------------------------------------------------------------------- */
CREATE TABLE playlist_track (
    playlist_id  INT  NOT NULL,
    album_id     INT  NOT NULL,
    track_no     INT  NOT NULL,
    position     INT  NOT NULL CHECK (position > 0),
    added_on     DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (playlist_id, album_id, track_no),
    CONSTRAINT uq_playlist_position UNIQUE (playlist_id, position),
    CONSTRAINT fk_pt_playlist FOREIGN KEY (playlist_id)
        REFERENCES playlist (playlist_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_pt_track FOREIGN KEY (album_id, track_no)
        REFERENCES track (album_id, track_no)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   PLAYBACK  (weak entity, owner = APP_USER, R15)
   Identified by (user_id, played_at).  Also references the track played.
   completion = fraction of the track played, between 0 and 1.
   -------------------------------------------------------------------------- */
CREATE TABLE playback (
    user_id      INT          NOT NULL,
    played_at    TIMESTAMP    NOT NULL,
    album_id     INT          NOT NULL,
    track_no     INT          NOT NULL,
    device_type  VARCHAR(20)  NOT NULL DEFAULT 'mobile',
    completion   NUMERIC(4,3) NOT NULL DEFAULT 1.000
                   CHECK (completion >= 0 AND completion <= 1),
    PRIMARY KEY (user_id, played_at),
    CONSTRAINT fk_playback_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_playback_track FOREIGN KEY (album_id, track_no)
        REFERENCES track (album_id, track_no)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   FOLLOWS_USER  (recursive M:N follows_user, R13)
   A user follows another user.  The CHECK forbids a user following themselves.
   -------------------------------------------------------------------------- */
CREATE TABLE follows_user (
    follower_id  INT  NOT NULL,
    followee_id  INT  NOT NULL,
    since_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (follower_id, followee_id),
    CONSTRAINT chk_no_self_follow CHECK (follower_id <> followee_id),
    CONSTRAINT fk_fu_follower FOREIGN KEY (follower_id)
        REFERENCES app_user (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_fu_followee FOREIGN KEY (followee_id)
        REFERENCES app_user (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);


/* --------------------------------------------------------------------------
   FOLLOWS_ARTIST  (M:N follows_artist, R14)
   -------------------------------------------------------------------------- */
CREATE TABLE follows_artist (
    user_id     INT  NOT NULL,
    artist_id   INT  NOT NULL,
    since_date  DATE NOT NULL DEFAULT CURRENT_DATE,
    PRIMARY KEY (user_id, artist_id),
    CONSTRAINT fk_fa_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_fa_artist FOREIGN KEY (artist_id)
        REFERENCES artist (artist_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
