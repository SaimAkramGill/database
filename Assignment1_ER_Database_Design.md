# Assignment 1 — Conceptual Database Design

**Course:** Databases (TU Graz) · **Deliverable:** Conceptual ER design and derived relational schema
**Chosen domain:** Music Streaming Platform

---

## 1. Application Domain & Motivation

### Domain
The database models a **music streaming platform** (in the spirit of Spotify, Apple Music, or Deezer). The platform stores a large catalog of recorded music, the artists and labels that produce it, and the users who listen to it. Users subscribe under different plans, assemble personal playlists, follow artists and other users, and generate a continuous stream of playback events that the platform uses for recommendations, royalty accounting, and analytics.

### Data to be considered
- **Catalog data:** artists (which may be solo performers or bands), the albums they release, the individual tracks on those albums, musical genres, and record labels.
- **User data:** registered accounts, their subscription plans, and their payment history.
- **User-generated structure:** playlists created by users and the tracks placed in them (with position/order), plus social follow relationships.
- **Behavioural data:** playback (listening) events, each tying a user to a track at a point in time on a specific device.
- **Editorial / curation data:** which artists perform on which tracks (including featured/guest roles).

### Why it matters (rationale)
A streaming service lives or dies by three data-driven functions: (1) **discovery**, recommending the right track to the right user, which requires rich behavioural and catalog data; (2) **royalty settlement**, paying labels and artists per stream, which requires an auditable record of every playback tied to exact catalog identities; and (3) **monetisation**, managing subscriptions and payments. A clean conceptual model is the foundation for all three, and errors here (e.g. conflating a "band" with a "person", or losing track ordering in playlists) cause revenue leakage and poor user experience. This makes the domain a realistic, non-trivial modelling exercise rather than a toy example.

---

## 2. Sample Queries (plain English)

1. List all tracks on a given album, in their correct track-number order.
2. Which artists performed on a specific track, and who was merely a *featured* guest versus a main performer?
3. For a given user, show every playlist they created and the number of tracks in each.
4. Find the 10 most-played tracks in the last 30 days across the whole platform.
5. How many distinct users listened to a particular artist this month (for royalty reporting)?
6. Which users follow a given artist, and which users follow *another user*?
7. Show a user's complete payment history and the subscription plan each payment applied to.
8. List all albums released by a given record label in a given year.
9. For a given genre, find the albums classified under it and their release years.
10. On which device types does a specific user most often listen, and at what times of day?

---

## 3. Data Requirements (textual, traceable to the queries)

Requirements are written in parallel with the model. Each notes the query/queries it supports.

- **R1 — Users.** The platform has registered **users**, each uniquely identified by a *user id*, with an email, display name, and signup date. *(Q3, Q6, Q7, Q10)*
- **R2 — Subscription plans.** There is a fixed set of **subscription plans** (e.g. Free, Premium, Family), each identified by a *plan id* with a name, monthly price, and whether it is ad-free. A user is on **at most one** plan at a time; some users (free trials) may temporarily be on none. *(Q7)*
- **R3 — Payments (weak).** A user generates **payments**. A payment is identified only within the context of its user (a per-user sequence/number) together with its date; it is **existence-dependent** on the user. Each payment records an amount and applies to the plan active at the time. *(Q7)*
- **R4 — Artists and specialization.** The catalog contains **artists**, identified by an *artist id*, with a name and country. An artist is either a **solo artist** (a person, with a birth date) or a **band** (with a formation year). This is an **ISA/specialization** (disjoint, total: every artist is exactly one of the two). *(Q2, Q5, Q6)*
- **R5 — Band membership.** A **band** is composed of **solo artists** as members, each membership carrying the instrument/role and the join date. A solo artist may belong to several bands; a band has several members. *(supports Q2 context)*
- **R6 — Labels.** **Record labels** are identified by a *label id* with a name and country. *(Q8)*
- **R7 — Albums.** **Albums** are identified by an *album id*, with a title and release year. Every album is **released by exactly one label** and **produced by exactly one artist** (the primary/album artist). *(Q1, Q8, Q9)*
- **R8 — Tracks (weak).** A **track** belongs to an album and is identified by its *track number within that album* plus the album's id (a weak entity, existence-dependent on the album). A track has a title and a duration. *(Q1, Q4, Q5, Q10)*
- **R9 — Performs.** Many artists may **perform** on a track and an artist performs on many tracks (M:N). The relationship records whether the role is *featured* (guest) or *main*. *(Q2, Q5)*
- **R10 — Genres.** **Genres** are identified by a *genre id* with a name. An album may be **classified** under several genres and a genre covers many albums (M:N). *(Q9)*
- **R11 — Playlists.** **Playlists** are identified by a *playlist id*, with a title, creation date, and a public/private flag. Each playlist is **owned by exactly one user**. *(Q3)*
- **R12 — Playlist contents.** A playlist **contains** many tracks, and a track may appear in many playlists (M:N). The membership records the track's **position** in the playlist and when it was added. *(Q3)*
- **R13 — Following users.** A user may **follow** other users (a recursive M:N relationship on Users), with a start date. *(Q6)*
- **R14 — Following artists.** A user may **follow** artists and an artist is followed by many users (M:N), with a start date. *(Q6)*
- **R15 — Playback events (weak).** Each **playback** is a listening event of one user on one track at a timestamp; it is identified by the (user, timestamp) and is existence-dependent on the user, also referencing the track listened to. It records the device type and the fraction of the track completed. *(Q4, Q5, Q10)*

---

## 4. ER Diagram

### 4.1 Mermaid `erDiagram`

```mermaid
erDiagram
    USER ||--o{ PAYMENT : "makes"
    USER }o--|| PLAN : "subscribes_to"
    USER ||--o{ PLAYLIST : "owns"
    USER ||--o{ PLAYBACK : "generates"
    PLAYBACK }o--|| TRACK : "of_track"

    USER }o--o{ USER : "follows_user"
    USER }o--o{ ARTIST : "follows_artist"

    ARTIST ||--o{ ALBUM : "produces"
    LABEL  ||--o{ ALBUM : "releases"
    ALBUM  ||--|{ TRACK : "has_track"

    ARTIST }o--o{ TRACK : "performs_on"
    ALBUM  }o--o{ GENRE : "classified_as"

    PLAYLIST }o--o{ TRACK : "contains"

    ARTIST ||--o| SOLO_ARTIST : "ISA"
    ARTIST ||--o| BAND        : "ISA"
    BAND   }o--o{ SOLO_ARTIST : "member_of"

    USER {
        int user_id PK
        string email
        string display_name
        date signup_date
    }
    PLAN {
        int plan_id PK
        string name
        decimal monthly_price
        bool ad_free
    }
    PAYMENT {
        int payment_no "partial key"
        date pay_date "partial key"
        decimal amount
    }
    ARTIST {
        int artist_id PK
        string name
        string country
    }
    SOLO_ARTIST {
        date birth_date
    }
    BAND {
        int formation_year
    }
    LABEL {
        int label_id PK
        string name
        string country
    }
    ALBUM {
        int album_id PK
        string title
        int release_year
    }
    TRACK {
        int track_no "partial key"
        string title
        int duration_sec
    }
    GENRE {
        int genre_id PK
        string name
    }
    PLAYLIST {
        int playlist_id PK
        string title
        date created_on
        bool is_public
    }
    PLAYBACK {
        datetime played_at "partial key"
        string device_type
        float completion
    }
```

> Mermaid note: Mermaid's crow's-foot `erDiagram` has no dedicated ISA or weak-entity glyph. The two `ARTIST ||--o| SOLO_ARTIST / BAND` lines stand in for the **ISA specialization**, and `PAYMENT`, `TRACK`, `PLAYBACK` are **weak entities** whose partial keys are annotated above. The precise semantics are given in the textual notation below.

### 4.2 Textual ER Notation

Keys are marked: **PK** = primary key, _partial key_ = discriminator of a weak entity. Relationships give cardinality (1:1 / 1:N / M:N) and participation (total / partial).

**Entities**

- **USER**( <u>**user_id**</u>, email, display_name, signup_date )
- **PLAN**( <u>**plan_id**</u>, name, monthly_price, ad_free )
- **PAYMENT** *(weak; owner = USER)*( _payment_no_, _pay_date_, amount ) — identified by USER.user_id + payment_no + pay_date
- **ARTIST**( <u>**artist_id**</u>, name, country ) — superclass of the ISA hierarchy
  - **SOLO_ARTIST**( birth_date ) *(subclass)*
  - **BAND**( formation_year ) *(subclass)*
- **LABEL**( <u>**label_id**</u>, name, country )
- **ALBUM**( <u>**album_id**</u>, title, release_year )
- **TRACK** *(weak; owner = ALBUM)*( _track_no_, title, duration_sec ) — identified by ALBUM.album_id + track_no
- **GENRE**( <u>**genre_id**</u>, name )
- **PLAYLIST**( <u>**playlist_id**</u>, title, created_on, is_public )
- **PLAYBACK** *(weak; owner = USER)*( _played_at_, device_type, completion ) — identified by USER.user_id + played_at

**Relationships**

| # | Relationship | Between | Cardinality | Participation |
|---|--------------|---------|-------------|---------------|
| 1 | **subscribes_to** | USER — PLAN | N:1 | USER partial (a user may have no plan), PLAN partial |
| 2 | **makes** *(identifying)* | USER — PAYMENT | 1:N | PAYMENT total (weak), USER partial |
| 3 | **owns** | USER — PLAYLIST | 1:N | PLAYLIST total, USER partial |
| 4 | **generates** *(identifying)* | USER — PLAYBACK | 1:N | PLAYBACK total (weak), USER partial |
| 5 | **of_track** | PLAYBACK — TRACK | N:1 | PLAYBACK total, TRACK partial |
| 6 | **follows_user** | USER — USER (recursive) | M:N | both partial; attribute: since_date |
| 7 | **follows_artist** | USER — ARTIST | M:N | both partial; attribute: since_date |
| 8 | **produces** | ARTIST — ALBUM | 1:N | ALBUM total, ARTIST partial |
| 9 | **releases** | LABEL — ALBUM | 1:N | ALBUM total, LABEL partial |
| 10 | **has_track** *(identifying)* | ALBUM — TRACK | 1:N | TRACK total (weak), ALBUM total |
| 11 | **performs_on** | ARTIST — TRACK | M:N | both partial; attribute: is_featured |
| 12 | **classified_as** | ALBUM — GENRE | M:N | both partial |
| 13 | **contains** | PLAYLIST — TRACK | M:N | both partial; attributes: position, added_on |
| 14 | **member_of** | BAND — SOLO_ARTIST | M:N | both partial; attributes: instrument, join_date |
| 15 | **ISA** (specialization) | ARTIST → {SOLO_ARTIST, BAND} | — | **disjoint, total** |

### 4.3 Requirements NOT captured by the ER diagram

- **Playlist ordering integrity (R12).** The ER model stores `position` as a plain attribute of *contains*, but it cannot express that positions must be **unique and gap-free within a playlist** (a sequencing constraint). This is a business rule enforced in the schema/application, not in the diagram.
- **"At most one active plan at a time" temporal semantics (R2).** The N:1 *subscribes_to* captures the *current* plan but cannot express the **history** of plan changes over time, nor that a payment (R3) should reference the plan that was *active on the payment date*. Temporal correctness is beyond basic ER.
- **Royalty aggregation logic (Q5, Q4).** "Distinct users per artist per month" and "most-played in 30 days" are **derived/aggregate** facts; ER models the raw PLAYBACK events but not the computed rollups.
- **Disjoint-but-total specialization fine print (R4).** The crow's-foot Mermaid rendering cannot show that the ISA is simultaneously *disjoint* and *total*; this is stated textually only.
- **Self-follow / cyclic-follow prohibition (R13).** The recursive *follows_user* cannot forbid a user following themselves, nor restrict follow cycles — again an application-level constraint.

---

## 5. Relational Schema (derived)

Primary keys are **bold + underlined**; foreign keys are noted beneath each relation. ISA is mapped with the **table-per-subclass** strategy (subclass tables share the superclass key).

1. **USER**( <u>**user_id**</u>, email, display_name, signup_date, _plan_id_ )
   - FK: `plan_id` → PLAN(plan_id), nullable (R2: a user may have no plan). *(from entity USER + 1:N subscribes_to)*

2. **PLAN**( <u>**plan_id**</u>, name, monthly_price, ad_free )

3. **PAYMENT**( <u>**user_id**</u>, <u>**payment_no**</u>, <u>**pay_date**</u>, amount, plan_id )
   - FK: `user_id` → USER(user_id) *(owner key, weak entity)*; FK: `plan_id` → PLAN(plan_id).

4. **ARTIST**( <u>**artist_id**</u>, name, country )

5. **SOLO_ARTIST**( <u>**artist_id**</u>, birth_date )
   - FK: `artist_id` → ARTIST(artist_id) *(table-per-subclass)*.

6. **BAND**( <u>**artist_id**</u>, formation_year )
   - FK: `artist_id` → ARTIST(artist_id) *(table-per-subclass)*.

7. **BAND_MEMBER**( <u>**band_id**</u>, <u>**member_id**</u>, instrument, join_date )
   - FK: `band_id` → BAND(artist_id); FK: `member_id` → SOLO_ARTIST(artist_id). *(M:N member_of, R5)*

8. **LABEL**( <u>**label_id**</u>, name, country )

9. **ALBUM**( <u>**album_id**</u>, title, release_year, artist_id, label_id )
   - FK: `artist_id` → ARTIST(artist_id) *(1:N produces)*; FK: `label_id` → LABEL(label_id) *(1:N releases)*.

10. **TRACK**( <u>**album_id**</u>, <u>**track_no**</u>, title, duration_sec )
    - FK: `album_id` → ALBUM(album_id) *(weak entity, identifying has_track)*.

11. **PERFORMS_ON**( <u>**artist_id**</u>, <u>**album_id**</u>, <u>**track_no**</u>, is_featured )
    - FK: `artist_id` → ARTIST(artist_id); FK: (`album_id`,`track_no`) → TRACK(album_id, track_no). *(M:N performs_on, R9)*

12. **GENRE**( <u>**genre_id**</u>, name )

13. **ALBUM_GENRE**( <u>**album_id**</u>, <u>**genre_id**</u> )
    - FK: `album_id` → ALBUM(album_id); FK: `genre_id` → GENRE(genre_id). *(M:N classified_as, R10)*

14. **PLAYLIST**( <u>**playlist_id**</u>, title, created_on, is_public, owner_id )
    - FK: `owner_id` → USER(user_id) *(1:N owns)*.

15. **PLAYLIST_TRACK**( <u>**playlist_id**</u>, <u>**album_id**</u>, <u>**track_no**</u>, position, added_on )
    - FK: `playlist_id` → PLAYLIST(playlist_id); FK: (`album_id`,`track_no`) → TRACK(album_id, track_no). *(M:N contains, R12)*

16. **PLAYBACK**( <u>**user_id**</u>, <u>**played_at**</u>, album_id, track_no, device_type, completion )
    - FK: `user_id` → USER(user_id) *(weak, identifying generates)*; FK: (`album_id`,`track_no`) → TRACK(album_id, track_no) *(of_track)*.

17. **FOLLOWS_USER**( <u>**follower_id**</u>, <u>**followee_id**</u>, since_date )
    - FK: `follower_id` → USER(user_id); FK: `followee_id` → USER(user_id). *(recursive M:N follows_user, R13)*

18. **FOLLOWS_ARTIST**( <u>**user_id**</u>, <u>**artist_id**</u>, since_date )
    - FK: `user_id` → USER(user_id); FK: `artist_id` → ARTIST(artist_id). *(M:N follows_artist, R14)*

> Mapping notes: 1:N relationships (*subscribes_to, produces, releases, owns, has_track, generates, of_track*) are folded in as foreign keys on the "many" side. Every M:N relationship (*member_of, performs_on, classified_as, contains, follows_user, follows_artist*) becomes its own relation keyed on the combined participating keys. Weak entities (*PAYMENT, TRACK, PLAYBACK*) include their owner's key in the composite primary key.

---

## 6. Design Summary

**Entities (11):** USER, PLAN, PAYMENT, ARTIST, SOLO_ARTIST, BAND, LABEL, ALBUM, TRACK, GENRE, PLAYLIST, PLAYBACK — *(counting the ISA superclass + 2 subclasses, that is 12 entity nodes; counting ARTIST as one specialized entity gives 11).*

Let us count conservatively as **distinct entity types = 12** (USER, PLAN, PAYMENT, ARTIST, SOLO_ARTIST, BAND, LABEL, ALBUM, TRACK, GENRE, PLAYLIST, PLAYBACK).

**Relationships (15):** subscribes_to, makes, owns, generates, of_track, follows_user, follows_artist, produces, releases, has_track, performs_on, classified_as, contains, member_of, ISA.

**Combined total = 12 entities + 15 relationships = 27 constructs.**

This comfortably exceeds the target of *at least 13, ideally ~15 combined entities + relationships*, and includes the required non-trivial features: **weak entities** (PAYMENT, TRACK, PLAYBACK with identifying relationships), an **ISA/specialization hierarchy** (ARTIST → SOLO_ARTIST / BAND, disjoint & total), a **recursive relationship** (follows_user), and multiple **M:N relationships with descriptive attributes**.
