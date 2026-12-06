# Bounded-cost ambulance dispatch over MQTT — data and verification

Data and scripts that accompany the manuscript *"Bounded-Cost Ambulance Dispatch over MQTT: A Haversine
Shortlist with Traffic-Aware Route-Matrix Refinement"* (Journal of Telecommunications and Information
Technology, submitted).

A two-stage filter-and-refine dispatch backend ranks eligible drivers by Haversine distance, keeps a
shortlist of *k* = 5 and sends only this shortlist to the Amazon Location Service Routes API
(route matrix); the call is offered to the driver with the smallest estimated arrival time (ETA).

## Repository layout

| Path | Content |
|---|---|
| `data/aws-run/` | Results of all runs on the AWS test host (merged V1 + V2), sanitized. See its README. |
| `db/schema.sql` | Structure-only PostgreSQL schema (patients, ambulances, calls) used by the dispatch service; no data. |
| `scripts/verify_paper_numbers.py` | Recomputes the headline numbers of the paper from the processed tables and fails if one differs. |
| `src/` | *(to be added by the authors)* backend source code; see "Software" below. |

## Reproduce the numbers of the paper

```bash
pip install pandas numpy
python scripts/verify_paper_numbers.py
```

The script reads `data/aws-run/reports/validated-v2/` and `data/aws-run/experiments/`, and prints each value
next to the value printed in the manuscript (delay and its components, nearest-versus-selected statistics,
detour ratio, shortlist agreement, timeout/re-offer, traffic check).

## Which data are valid

Only the **clean second collection (V2, 5 December 2026)** is used in the paper. The first collection (V1)
is kept for transparency under `superseded-v1` and in `RUN_INDEX.csv`; do not cite it. Concurrent-load and
stress runs are kept but are **not reported**: the host was saturated by orphan background processes after the
delay test, so no valid resource data exist for them. All details are in `data/aws-run/README.md`.

## What is deliberately not published

Driver and patient coordinates (`candidates.csv`, `events.jsonl`, map files, per-call stress tables with
coordinates), raw packet captures with payloads (`capture.tsv`), database connection strings, keys and
`.env` files, the acceptance-survey tables, and the generated Word/Excel reports. `data/aws-run/EXCLUDED_FILES.csv`
lists every omitted source file and the reason.

## Configuration

`.env.example` lists the settings the backend needs, with **dummy values only**. Copy it to `.env` (ignored by
git) and fill in your own values; never commit real credentials. Adjust the variable names if the backend
uses different ones.

## Software

The backend source code is not part of this folder yet. Before publishing it, check that no `.env`, key, or
database connection string is in the working tree **or in the git history**, record the commit hash that
produced the V2 results (the run logs only say `git_commit: unknown`), and add a license.

## License

*Not set yet.* Add a license file (for example MIT for code and CC BY 4.0 for data) before publication.
