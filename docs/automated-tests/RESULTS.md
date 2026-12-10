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
| [`20261210-233702`](20261210-233702/) | `1accde8` | clean | 0.1.0 → 2.0.0 | 0/0 | 219 | 1275/1/1276 | pass | 47000 | 6649 | 6.6 | 2.5 | 14 | 0 | **green** |
| [`20261210-030804`](20261210-030804/) | `098ce4a` | **dirty** | 0.1.0 | 0/0 | 219 | 1270/1/1271 | pass | 46793 | 6615 | 6.6 | 2.5 | 14 | 0 | **green** |
| [`20261210-030252`](20261210-030252/) | `098ce4a` | clean | 0.1.0 | 0/0 | 219 | 0/0/0 | pass | 46793 | 6615 | 6.6 | 2.5 | 14 | 0 | **red** |
| [`20261209-201439`](20261209-201439/) | `916ea99` | clean | 0.1.0 | 0/0 | 218 | 1258/1/1259 | pass | 46275 | 6522 | 6.6 | 2.5 | 15 | 0 | **green** |
| [`20261129-030054`](20261129-030054/) | `195598b` | clean | 0.1.0 | 0/0 | 208 | 1105/1/1106 | pass | 41850 | 5955 | 6.5 | 2.5 | 15 | 0 | **green** |
| [`20261110-063942`](20261110-063942/) | `21b1936` | clean | 0.1.0 | 0/0 | 122 | 397/1/398 | pass | 14708 | 2141 | 5.8 | 2.4 | 15 | 0 | **green** |
| [`20261110-025504`](20261110-025504/) | `9a66b14` | clean | 0.1.0 → 0.1.0 | 0/0 | 43 | 119/1/120 | pass | 2363 | 449 | 4.0 | 1.9 | 10 | 0 | **green** |

## Test suite

**1276 cases** — 1275 passed, 0 failed, 1 skipped. The generated inventory
[`20261210-233702/test-cases.md`](20261210-233702/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1271 → 1276** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 219 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**17 scenarios** from `tests/perf.lua`; the measurements are in
[`20261210-233702/perf.json`](20261210-233702/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `windowRenderOff` | 1000 | 0.16479 | 18.0 | 8616.4 |
| `windowRenderOn` | 1000 | 0.19088 | 20.0 | 8616.4 |
| `settingsRead` | 10000 | 0.00124 | 0.0 | 0.0 |
| `bonusRefresh` | 1000 | 0.11745 | 7.0 | 1492.4 |
| `statScan` | 1000 | 0.03199 | 3.0 | 744.0 |
| `skillScan` | 1000 | 0.45597 | 32.0 | 15074.4 |
| `detachedRender` | 1000 | 0.09290 | 6.0 | 3848.2 |
| `repRead` | 1000 | 0.46695 | 31.0 | 14949.3 |
| `repRefresh` | 1000 | 0.51518 | 30.0 | 14521.3 |
| `currencyRead` | 1000 | 0.46432 | 31.0 | 14891.3 |
| `currencyRefresh` | 1000 | 0.42513 | 30.0 | 14453.1 |
| `statisticsFullRead` | 50 | 6.38806 | 2085.0 | 266255.6 |
| `statisticsRefresh` | 50 | 5.54640 | 1069.0 | 171901.1 |
| `validateSchema` | 200 | 1.26217 | 0.0 | 32825.4 |
| `barsPageRender` | 50 | 4.71082 | 16.0 | 1457799.6 |
| `barsMainPaired` | 50 | 3.82102 | 16.0 | 1459781.5 |
| `barsDetachedTabRender` | 50 | 3.99582 | 14.0 | 1540430.8 |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261210-233702`](20261210-233702/) — **this run's measurement, not its diff.** Max CCN **14** across 6649
functions, **0** of them warned on; 5 file(s) in the 1000–1500 band and 0 over the 1500 cap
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
| 1000–1500 (on notice) | `modules/Journal.lua` | 1464 | **Already tracked as `F-007`** (review 2026-11-28): split the Alts tab out into `modules/JournalAlts.lua` along the Log / Alts seam before the next Journal feature lands (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `modules/Window.lua` | 1017 | **Accepted** — 17 lines into the band (up from 8 by the PF-CL-01 render-bucket timing), well short of the cap; watched under `F-007` (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1489 | **Accepted** — case count, not tangle (one round's suite); 11 lines short of the cap — split the R6-11 cases into `tests/test_round6_arrow.lua` before the next case lands, watched under `F-007` (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | **Accepted** — case count, not tangle (one settings-surface suite, grown by GitHub issue #1); 271 lines short of the cap, watched under `F-007` (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | **Accepted** — case count, not tangle (one settings-surface suite, grown by GitHub issue #1); 361 lines short of the cap, watched under `F-007` (`docs/module-map.md` › *File-size watch*) |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

