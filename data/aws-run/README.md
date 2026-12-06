# AWS test-host results (merged V1 + V2)

Both result folders of the AWS host were merged into one tree. Run identifiers are timestamps and unique, so
nothing was renamed; `RUN_INDEX.csv` tells which run is valid.

## Layout

| Folder | Content |
|---|---|
| `runs/<run-id>/` | Per-run service logs: `call_summary`, `dispatch_rounds`, `offers`, `offer_events`, `processing`, `routing_requests`, `status_events`, `mqtt_messages` (metadata only), `resources`, `run_config`, `run_manifest.json`, `data_dictionary`, `errors`. |
| `experiments/k-sensitivity/` | Shortlist-size sensitivity (2 Dec 2026). |
| `experiments/routing-check/` | Routing-API checks, including the departure-option (traffic) check. |
| `experiments/qos-trial/` | Client-side trials; `20261205-061604` pairs with the validated delay run. |
| `experiments/stress/` | Stress runs, **not used** in the paper. |
| `captures/` | Host CPU samples only (`cpu_load*.csv`); raw packet captures are not published. |
| `reports/validated-v2/` | Processed tables and figures of the validated collection (**source of all paper numbers**). |
| `reports/superseded-v1/` | Tables and figures of the first collection. **Superseded; do not cite.** |
| `RUN_INDEX.csv` | One row per run: source, label, date, collection, `status`, `used_in_paper`, note. |
| `EXCLUDED_FILES.csv` | Every source file that was not copied, and why. |

## Status values in `RUN_INDEX.csv`

* `validated` — cited by the processed tables of the paper: the delay run `20261205-061345` (30 calls, 10
  scenarios), and the two fault-injection runs `…-lab-timeout2` and `…-lab-fault2` (in-memory store).
* `superseded` — first collection (V1); replaced by the clean re-run of 5 December 2026.
* `excluded` — load/stress run: the host was saturated by orphan `-bash` processes from about 06:28 UTC on
  5 December (after the delay test, which finished before), so no valid resource data exist.
* `not used` — development runs (in-memory lab runs and earlier tests, identical in V1 and V2).

## Run labels

The `label` column of `RUN_INDEX.csv` is the free-text label that the operator gave the run (`delay`, `delay2`,
`load`, `load2`, `lab`, `kall`, `timeout2`, `fault2`). The three `kall` runs belong to the first collection (V1): one has no
calls and two have 30 calls each; all are `superseded` and not used in the paper.

## Known issues

* In `shortlist_detail.csv` the column `same_driver` is **wrong** (always false) because of a bug in the
  report generator. Agreement must be recomputed as `full_fleet_driver == shortlist_driver`, as done in
  `scripts/verify_paper_numbers.py`. The generated figure `shortlist_size.png` shows the same bug and is not
  used in the paper.
* The delay test used a remote managed PostgreSQL instance (about 93 ms per query); the fault-injection runs
  used an in-memory store, so their delay values are not comparable.
* Positions were replayed from recorded driver positions: the data describe a controlled replay and not a field trial.
