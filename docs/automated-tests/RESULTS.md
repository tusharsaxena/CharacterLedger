# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261231-062622`](20261231-062622/) | `959480a` | clean | 2.2.0 | — | — | — | — | 54578 | 7736 | 6.7 | 2.5 | 15 | 0 | **green** |
| [`20261226-112106`](20261226-112106/) | `c63b7cf` | clean | 2.1.0 → 2.2.0 | 0/0 | 239 | 1437/1/1438 | pass (budgets 62/62) | 53405 | 7555 | 6.7 | 2.5 | 15 | 0 | **green** |
| [`20261217-223251`](20261217-223251/) | `5e8785a` | clean | 2.0.0 → 2.1.0 | 0/0 | 232 | 1395/1/1396 | pass | 51586 | 7294 | 6.6 | 2.5 | 15 | 0 | **green** |
| [`20261210-233702`](20261210-233702/) | `1accde8` | clean | 0.1.0 → 2.0.0 | 0/0 | 219 | 1275/1/1276 | pass | 47000 | 6649 | 6.6 | 2.5 | 14 | 0 | **green** |
| [`20261210-030804`](20261210-030804/) | `098ce4a` | **dirty** | 0.1.0 | 0/0 | 219 | 1270/1/1271 | pass | 46793 | 6615 | 6.6 | 2.5 | 14 | 0 | **green** |
| [`20261210-030252`](20261210-030252/) | `098ce4a` | clean | 0.1.0 | 0/0 | 219 | 0/0/0 | pass | 46793 | 6615 | 6.6 | 2.5 | 14 | 0 | **red** |
| [`20261209-201439`](20261209-201439/) | `916ea99` | clean | 0.1.0 | 0/0 | 218 | 1258/1/1259 | pass | 46275 | 6522 | 6.6 | 2.5 | 15 | 0 | **green** |
| [`20261129-030054`](20261129-030054/) | `195598b` | clean | 0.1.0 | 0/0 | 208 | 1105/1/1106 | pass | 41850 | 5955 | 6.5 | 2.5 | 15 | 0 | **green** |
| [`20261110-063942`](20261110-063942/) | `21b1936` | clean | 0.1.0 | 0/0 | 122 | 397/1/398 | pass | 14708 | 2141 | 5.8 | 2.4 | 15 | 0 | **green** |
| [`20261110-025504`](20261110-025504/) | `9a66b14` | clean | 0.1.0 → 0.1.0 | 0/0 | 43 | 119/1/120 | pass | 2363 | 449 | 4.0 | 1.9 | 10 | 0 | **green** |

## Test suite

Not selected on this run, so this section reports nothing; read the newest row that carries a
figure.

## Lint

Not selected on this run.

## Perf

Not selected on this run.

## Complexity watch list

Current as of [`20261231-062622`](20261231-062622/) — **this run's measurement, not its diff.** Max CCN **15** across 7736
functions, **0** of them warned on; 7 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1052 | **Already tracked as `F-007`** (`docs/module-map.md` › *File-size watch*): 1005 → 1006 since 2.1.0 (TS3-1's sample string); a locale table, not logic, so no split owed |
| 1000–1500 (on notice) | `modules/Blocks.lua` | 1021 | **Newly crossed** at this run (under 1000 at 2.1.0): the PL-R perf work (F1, F3, F4: rows bound in view, a fold re-lays only its window, values-only repaints); 479 lines short of the cap; **Already tracked as `F-007`** (`docs/module-map.md` › *File-size watch*, which lists it at 1021) |
| 1000–1500 (on notice) | `modules/Journal.lua` | 1472 | **Already tracked as `F-007`** (review 2026-11-28): 1493, unchanged since 2.1.0 and 7 lines short of the cap; split the Alts tab out into `modules/JournalAlts.lua` along the Log / Alts seam before the next Journal feature lands (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `modules/Window.lua` | 1222 | **Already tracked as `F-007`** (third release run; converted from Accepted, anti-pattern #53): 1166 → 1222 since 2.1.0 (rows on VirtualBand, bounded titles, F1 binding), 278 short of the cap (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1491 | **Already tracked as `F-007`** (third release run; converted from Accepted, anti-pattern #53): case count, not tangle; 1490 → 1491, 9 lines short of the cap; split the R6-11 cases into `tests/test_round6_arrow.lua` before the next case lands (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | **Already tracked as `F-007`** (third release run, unchanged since 2.0.0; converted from Accepted, anti-pattern #53): case count, not tangle; split its `(d) Per-surface render` sections when it passes 1400 (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | **Already tracked as `F-007`** (third release run, unchanged since 2.0.0; converted from Accepted, anti-pattern #53): case count, not tangle; 361 lines short of the cap (`docs/module-map.md` › *File-size watch*) |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

