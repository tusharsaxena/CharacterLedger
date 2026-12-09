# Analysis — 20261210-030804

- **Addon:** Ka0s Character Ledger 0.1.0
- **Verdict:** green
- **Commit:** 098ce4a (feat/2026-12-10-side-findings), dirty
- **Previous run:** 20261210-030252

## Headline

This is the side-findings record. All four suites are green under the Forever kit profile
(`KA0S_KIT_CLIENT=forever`; the addon's Clients value is `Forever`, so the one bundle is the Forever run
and no Retail run was made). Lint is 0/0 over 219 files, 1270 of 1271 cases passed with the same single
declared skip, and there are 17 offline perf scenarios. Complexity shows **0 functions above CCN 15,
max CCN 14, 0 blind files and 0 crashed files** ([`manifest.json`](manifest.json)). The 13 functions
that sat at exactly CCN 15 in `20261209-201439` are split below it, so the release gate (all four
suites at pass, zero functions above CCN 15) holds in this bundle. The tree reads **dirty** only
because the red bundle `20261210-030252` and the `RESULTS.md` row it wrote were still uncommitted when
this run started. No source file differed from `098ce4a`.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-030252 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 219 files | [`lint.txt`](lint.txt) | unchanged, 0/0 over 219 |
| tests | pass | 1270 passed, 1 skipped, 0 failed, 1271 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | fail (process died, 0 read) → pass; against the last green run, `20261209-201439`: 1259 → 1271 cases, skip count unchanged at 1 |
| perf | pass | 17 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 17 → 17 scenarios; `api/iter` unchanged in every scenario |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged (same commit); against `20261209-201439`: max CCN 15 → 14 |

| Metric | Value |
|---|---|
| Total NLOC | 46793 |
| Functions | 6615 |
| Avg NLOC / function | 6.6 |
| Avg CCN | 2.5 |
| Max CCN | 14 |
| Avg tokens / function | 61.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every suite is a clean pass. The one skip is the kit's diagnostics-contract opt-out case, which does not
apply because this addon keeps the default ([`tests.txt`](tests.txt)).

## What moved

The row above this one, `20261210-030252`, measured the same commit, but its headless suite died before
it printed a count (see that bundle's `ANALYSIS.md`). So the deltas below are against the last green
run, `20261209-201439`, which measured `916ea99`.

- **lint:** 218 → 219 files (the new `tests/test_sf_ccn.lua`), still 0/0.
- **tests:** 1259 → 1271 cases (1258 → 1270 passed, 1 skip throughout). The 12 new cases are
  characterization cases written before the split. `tests/test_sf_ccn.lua` adds 11:
  `JF.Label`, `C.PaintBorder`, a Chrome mark's hot, rest and badge paint, the Journal column header
  tooltip, the empty Alts tab, `B.UpdateSpeedWatch`, `Compat.MapWorldPos`'s guards, `A:Snapshot`'s
  fallbacks, `NS.ToggleTestMode`'s refusals, `Trainers.LearnDetail`, and the Statistics tooltip's tree
  rows in each Rows-show mode. `tests/test_round5_snap.lua` adds 1, on the snap glow's anchors.
- **perf:** the same 17 scenarios. `api/iter` is identical in every one, and `ms/iter` moved within
  run-to-run noise (for example, `statisticsRefresh` went from 3.15150 to 2.81680 and `barsMainPaired`
  from 2.36156 to 2.38926, [`perf.json`](perf.json)). The split moved no work onto a hot path.
- **complexity:** functions at exactly CCN 15 went 13 → 0, and max CCN went 15 → 14. Functions at CCN 14
  held at 15 ([`complexity.txt`](complexity.txt)), so no split landed a function at 14. NLOC went 46275 →
  46793 and functions 6522 → 6615 (the helpers and the new suite). Avg CCN holds at 2.5 and avg NLOC at
  6.6, and avg tokens is 61.5 → 61.4. The totals grew while the averages held, so the addon did not get
  denser. The split was mostly guard and defaulting density (`and`/`or` chains) moved into named
  locals, plus one table (`JF.Label`). None of the 13 was tangled control flow.
- **band files:** 5 → 5. `modules/Journal.lua` grew 1449 → 1464 lines with the extracted helpers. It is still inside the band, tracked under `F-007`.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Journal.lua` | 1464 | Already tracked as `F-007` (carried) |
| 1000–1500 (on notice) | `modules/Window.lua` | 1008 | Accepted, watched under `F-007` (carried) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1489 | Accepted, watched under `F-007` (carried) |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | Accepted, watched under `F-007` (carried) |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | Accepted, watched under `F-007` (carried) |

Every band disposition was carried forward unchanged by the runner. None is new, so none is owed a
ruling.

## Actions

1. `modules/Journal.lua` is 1464 lines, 36 short of the cap. The split along the Log and Alts seam is
   already tracked as `F-007`. The two new header-tooltip helpers and `renderAltRows` belong to the
   Alts half and move with it.
