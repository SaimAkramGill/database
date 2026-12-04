# Databases: Assignment 1: Conceptual Database Design

Course assignment for **Databases (TU Graz)**. The task is to design a database using an
Entity-Relationship (ER) diagram and derive a relational schema from it.

**Chosen domain:** Music streaming platform (Spotify-style).

## Contents

### Assignment 1 — Conceptual ER design

| File | Description |
|------|-------------|
| `Assignment1_ER_Database_Design.tex` | LaTeX source of the report |
| `Assignment1_ER_Database_Design.pdf` | Compiled report (the submission document) |
| `Assignment1_ER_Database_Design.md` | Markdown version of the report |

### Assignment 2 — Relational schema & PostgreSQL

| File | Description |
|------|-------------|
| `Assignment2_Relational_Schema.tex` | LaTeX source of the report |
| `Assignment2_Relational_Schema.pdf` | Compiled report (typed schema + derivation) |
| `implementation.sql` | `CREATE TABLE` statements for all 18 relations |
| `data.sql` | `INSERT` statements (8+ rows per table) |

Run the SQL with:

```powershell
createdb music_stream
psql -d music_stream -f implementation.sql
psql -d music_stream -f data.sql
```

## What the report covers

1. **Application domain & motivation** — what the database stores and why it matters.
2. **Sample queries** — 10 example questions the database should answer.
3. **Data requirements** — the rules the design must satisfy (R1–R15).
4. **ER diagram** — a full ER diagram (entities, relationships, cardinalities, weak
   entities, and an ISA specialization), plus a note on requirements the diagram
   cannot capture.
5. **Relational schema** — the tables derived from the ER diagram, with primary keys
   marked and foreign keys identified.

**Design size:** 12 entities + 15 relationships = 27 constructs.

## Building the PDF

The report is written in LaTeX. To rebuild the PDF (requires a LaTeX distribution such
as MiKTeX or TeX Live):

```powershell
pdflatex Assignment1_ER_Database_Design.tex
pdflatex Assignment1_ER_Database_Design.tex
```

Run `pdflatex` twice so cross-references resolve correctly.

## Author

Muhammad Saim Akram
