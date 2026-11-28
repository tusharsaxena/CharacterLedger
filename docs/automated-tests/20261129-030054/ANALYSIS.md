# Analysis — 20261129-030054

- **Addon:** Ka0s Character Ledger 0.1.0
- **Verdict:** green
- **Commit:** 195598b (chore/2026-11-28-audit-review), clean
- **Previous run:** 20261110-063942

## Headline

The record after the 2026-11-28 audit and review remediation is green on all four suites under the
Forever kit profile (`KA0S_KIT_CLIENT=forever`; the addon's Clients value is `Forever`, so no Retail
run was made): lint 0/0 over 208 files, 1105 of 1106 cases passed with the same single declared skip,
nine offline perf scenarios, and **0 functions above CCN 15, 0 blind files, 0 crashed files**
([`manifest.json`](manifest.json)). That closes SM-10 and review F-003: the fresh review run found 15
warnings (max CCN 25); this record finds none. The previous record was 321 commits behind HEAD, so
every delta below spans the whole Skill Master to Character Ledger history, not this remediation alone.
Three files sit in the 1000–1500 on-notice band, each dispositioned under F-007.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261110-063942 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 208 files | [`lint.txt`](lint.txt) | files 122 → 208; still 0/0 |
| tests | pass | 1105 passed, 1 skipped, 0 failed, 1106 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 398 → 1106 cases; skip count unchanged at 1 |
| perf | pass | 9 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 7 → 9 scenarios |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 0 → 0; max CCN 15 → 15; band files 0 → 3 |

| Metric | Value |
|---|---|
| Total NLOC | 41850 |
| Functions | 5955 |
| Avg NLOC / function | 6.5 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 60.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 3 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The figures are sighted: the manifest carries `blindFiles: 0` and `crashedFiles: 0`, so every
function in the tree was measured.

The one skip is the same kit diagnostics-contract case as both earlier runs. It covers an addon that
opts out of the report turning logging on; this addon keeps the default, so the case does not apply
([`tests.txt`](tests.txt)). It is not counted as a pass.

Complexity passes with the ceiling reached exactly, now by twelve functions rather than one:
`showGlow` (`modules/GroupsSnap.lua`), `renderAlts` and `onHeadEnter` (`modules/Journal.lua`), `paint`
and `C.PaintBorder` (`modules/Chrome.lua`), `addTreeRow` (`modules/BrokerTooltip.lua`), `JF.Label`
(`modules/JournalFilters.lua`), `Compat.MapWorldPos` (`core/Compat.lua`), `BS.Resolve`
(`modules/BarStyle.lua`), `B.UpdateSpeedWatch` (`modules/Blocks.lua`), `A.Snapshot`
(`modules/Alts.lua`) and one anonymous case body in `tests/test_mainwindow.lua`, each at CCN 15
([`complexity.txt`](complexity.txt)). None is a warning. One more branch in any of them fails the
release gate.

## What moved

- **lint:** 0/0 at both runs. The file count rose from 122 to 208 with the six windows, the tree
  families, the Journal's Alts tabs, the trainer-probe and seed tools and their suites. The
  `.luacheckrc` exclusions are unchanged at six paths (`RESULTS.md`, *Lint*).
- **tests:** 398 → 1106 cases, 397 → 1105 passed, 1 → 1 skipped, 0 → 0 failed
  ([`test-cases.md`](test-cases.md)). The remediation's own cases (F-001 stand-up, SM-02 bindings,
  F-002 / SM-06 perf nesting and buckets, the F-003 characterization cases) are inside that growth.
- **perf:** 7 → 9 scenarios. `statisticsFullRead` and `statisticsRefresh` are new (the Statistics
  family). Within this run, `windowRenderOn` and `windowRenderOff` differ by 2 API calls and 0.3 bytes
  per iteration (22.0 vs 20.0 `api/iter`, 8712.7 vs 8712.4 `bytes/iter`), the same gap as the previous
  run ([`perf.txt`](perf.txt)). Timings are not compared across runs.
- **complexity:** NLOC 14708 → 41850 and functions 2141 → 5955, which is growth. The averages measure
  density: avg NLOC/function 5.8 → 6.5, avg CCN 2.4 → 2.5, avg tokens 52.2 → 60.4, a small rise. Max
  CCN 15 → 15 and warnings 0 → 0, after the remediation brought the 15 functions the review measured
  above 15 (F-003) under the line. Band files 0 → 3 (below); over-cap, blind and crashed files 0 → 0.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Journal.lua` | 1458 | **Already tracked as `F-007`** (review 2026-11-28): split the Alts tab out into `modules/JournalAlts.lua` along the Log / Alts seam before the next Journal feature lands (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `modules/Window.lua` | 1008 | **Accepted** — 8 lines into the band, well short of the cap; watched under `F-007` (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1481 | **Accepted** — case count, not tangle (one round's suite); 19 lines short of the cap, watched under `F-007` (`docs/module-map.md` › *File-size watch*) |

All three newly crossed into the band since the previous run. `tests/test_round6.lua` grew 1471 →
1481 during the remediation (the F-003 test-function helpers), so it is now the file closest to the
cap.

## Actions

1. `tests/test_round6.lua` (1481 lines): the next case added to it crosses the 1500 cap; put new
   round-6 cases in another suite file. Tracked under review `F-007`.
2. `modules/Journal.lua` (1458 lines): split the Alts tab into `modules/JournalAlts.lua` before the
   next Journal feature (review `F-007`, `docs/module-map.md` › *File-size watch*).
3. The twelve functions at CCN 15 have no headroom: a change that adds a branch to one must split it
   in the same commit (performance-§11), or the release gate fails. New here; no finding owns it.
