#!/usr/bin/env python3
"""Recompute the headline numbers of the paper from the processed tables.

Usage:  python scripts/verify_paper_numbers.py            (run from the repository root)
Needs:  pandas, numpy.
Reads:  data/aws-run/reports/validated-v2/{main,failover}/tables and
        data/aws-run/experiments/{k-sensitivity,routing-check}.
Each line prints the recomputed value; an assertion fails if it differs
from the value printed in the manuscript.
"""
from pathlib import Path
import numpy as np, pandas as pd

R = Path(__file__).resolve().parents[1] / "data" / "aws-run"
M = R / "reports" / "validated-v2" / "report-main" / "tables"
F = R / "reports" / "validated-v2" / "report-failover" / "tables"

def check(name, value, expected, tol=0.05):
    ok = abs(value - expected) <= tol
    print(f"{'OK ' if ok else 'BAD'} {name}: {value:.3f} (paper {expected})")
    assert ok, name

def spearman(a, b):
    """Spearman rank correlation (Pearson correlation of average ranks)."""
    return a.rank().corr(b.rank())

def wilson(k, n, z=1.96):
    p = k / n; d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return 100 * (c - h), 100 * (c + h)

# RQ3: delay and its components
q = pd.read_csv(M / "qos_calls.csv")
check("calls", len(q), 30, 0)
check("median call-to-offer delay (ms)", q.delay_ms.median(), 903.9)
check("mean call-to-offer delay (ms)", q.delay_ms.mean(), 913.2)
check("min delay (ms)", q.delay_ms.min(), 835, 1)
check("max delay (ms)", q.delay_ms.max(), 1029, 1)
p = pd.read_csv(M / "processing_steps.csv")
print(p.to_string(index=False))

# RQ1: nearest versus selected
s = pd.read_csv(M / "selection_by_call.csv")
near = (s.selected_is_nearest == "yes").sum()
check("nearest selected (of 30)", near, 17, 0)
lo, hi = wilson(near, len(s)); check("Wilson low (%)", lo, 39.2); check("Wilson high (%)", hi, 72.6)
saved = (s.nearest_eta_s - s.selected_eta_s)
d = saved[saved > 0]
check("calls with a different driver", len(d), 13, 0)
check("median ETA saved in those calls (s)", d.median(), 55, 0.5)
check("mean ETA saved in those calls (s)", d.mean(), 72.8)
check("max ETA saved (s)", d.max(), 208, 0)
check("mean ETA saved over 30 calls (s)", saved.mean(), 31.5)
ratio = s.selected_route_m / s.selected_haversine_m
check("median detour ratio", ratio.median(), 1.40, 0.01)
check("min detour ratio", ratio.min(), 1.01, 0.01); check("max detour ratio", ratio.max(), 3.16, 0.01)
speed = s.selected_route_m / s.selected_eta_s * 3.6
check("median speed (km/h)", speed.median(), 21.1, 0.05)
rho = spearman(s.selected_haversine_m, s.selected_eta_s)
check("Spearman straight-line vs ETA", rho, 0.67, 0.01)
gap = (s.selected_haversine_m - s.nearest_haversine_m)[saved > 0]
check("median extra straight-line distance (m)", gap.median(), 221, 0.5)
check("Spearman gap vs saving", spearman(gap, d), -0.15, 0.01)

# RQ2: shortlist size (recomputed from full_fleet_driver == shortlist_driver;
# the stored 'same_driver' column is wrong in the generating script and must not be used)
k = pd.read_csv(M / "shortlist_detail.csv")
k["same"] = k.full_fleet_driver == k.shortlist_driver
for kk, exp in ((1, 19), (2, 26), (3, 28), (4, 30), (5, 30)):
    g = k[k.k == kk]; check(f"agreement k={kk} (of 30)", g.same.sum(), exp, 0)
for kk, exp in ((1, 30.4), (2, 9.1), (3, 3.7)):
    check(f"mean extra ETA k={kk} (s)", k[k.k == kk].extra_eta_s.mean(), exp, 0.05)

# RQ4: timeout / re-offer
o = pd.read_csv(F / "offer_sequence.csv")
piv = o.pivot(index="call", columns="offer_no", values=["eta_s", "ms_since_request"])
check("trials", len(piv), 30, 0)
check("median re-offer time (s)", piv["ms_since_request"][2].median() / 1000, 20.36, 0.01)
diff = piv["eta_s"][2] - piv["eta_s"][1]
check("median extra ETA of re-offered driver (s)", diff.median(), 67.5, 0.1)

# RQ5: traffic check (one patient, 10 drivers)
t = pd.read_csv(M / "routing_check.csv")
check("median ETA, depart now (s)", t.depart_now.median(), 712, 0.5)
check("median ETA, no departure time (s)", t.no_departure_time.median(), 574.5, 0.5)
rr = (t.no_departure_time / t.depart_now)
check("median ratio, traffic ignored", rr.median(), 0.826, 0.001)
check("min ratio, traffic ignored", rr.min(), 0.69, 0.01); check("max ratio, traffic ignored", rr.max(), 0.89, 0.01)
for c, exp in (("depart_next_02h_local", 0.786), ("depart_next_07h_local", 0.897),
               ("depart_next_12h_local", 0.973), ("depart_next_17h_local", 0.985)):
    check(f"median ratio {c}", (t[c] / t.depart_now).median(), exp, 0.001)
for c in t.columns[1:]:
    assert t.loc[t[c].idxmin(), "driver_id"] == t.loc[t.depart_now.idxmin(), "driver_id"], c
print("OK  fastest driver identical under all options")
assert (t.depart_now_use_traffic == t.depart_now).all() and (t.depart_now_ignore_traffic == t.no_departure_time).all()
print("OK  explicit traffic options reproduce the implicit ones")

print("\nAll recomputed values match the manuscript.")
