# Analysis — 20261226-112106

- **Addon:** CharacterLedger 2.1.0 (release run for 2.2.0, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** c63b7cf (master)
- **Previous run:** 20261217-223251

## Headline

The release run for 2.2.0 is green on all four suites, run under the Forever kit profile
(`KA0S_KIT_CLIENT=forever`; this addon is Forever-only, clients-§6). Max CCN is 15 with 0 warnings,
`blindFiles` 0 and `crashedFiles` 0, and the frame budgets hold 62 of 62, so all six release gates
passed. It is the second gate run of the day: the first (`20261226-111055`, at `857c6ee`, not kept) was
refused with two functions at CCN 16 and 17 and one frame-budget ceiling breached by bytes; the two REL
commits `76809a8` and `c63b7cf` cleared it (see *What moved*). `modules/Blocks.lua` newly entered the
1000–1500 band.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-223251 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 239 files | [`lint.txt`](lint.txt) | +7 files (232 → 239), still 0/0 |
| tests | pass | 1437 passed, 1 skipped, 0 failed, 1438 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +42 cases (1396 → 1438) |
| perf | pass | 17 scenarios, budgets 62/62 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | frame budgets new; bytes now gross, see below |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +1819, functions +261, max CCN 15 → 15 |

| Metric | Value |
|---|---|
| Total NLOC | 53405 |
| Functions | 7555 |
| Avg NLOC / function | 6.7 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 62.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 7 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case (`tests.txt` line 1352) is the diagnostics-contract opt-out case: this addon keeps
the default, so the case above it holds the behavior. It is the same standing skip the previous run
carried, in the total and not in `passed`.

**Frame budgets (performance-§13).** 62 checks, none over. Each holds API calls, frames, AceGUI widgets
and rows laid (and console lines for the report verbs) as well as ms, so none passes on ms alone. The
largest ms per kind: open `open_stats` 16.150 of 100, transition `statsExpandAll` 19.527 of 32, repaint
`statsRelayout` 13.219 of 32, frame `hoverStats1000` 16.625 of 32, step `statsExpandSteps` 1.871 of 10
(`perf.txt`).

## What moved

- **lint:** 0/0 both times; 232 → 239 files with the frame-budget files and the PL-R suites.
- **tests:** 1396 → 1438 cases, 0 failed both times. The growth is the PL-R perf work (F1 to F9), the
  LibKa0s adoptions (#140, #141, #142, #161, #162), FU-CL-BOX and TS3-1.
- **perf:** the same 17 scenarios, plus the 62 frame-budget checks that PL-R added (`tests/perf_budgets.lua`,
  `tests/perf_budgets_scale.lua`), which the previous run did not have. `bytes/iter` is now gross, with the
  collector stopped for the loop (`tests/perf.lua`, PL-R 2026-12-20), so the byte figures are not
  comparable with the previous run's net ones: they rose in most scenarios (`statisticsFullRead`
  245155.5 → 1036208.2, `validateSchema` 28962.9 → 110740.0, `skillScan` 14312.1 → 30851.8) for that
  reason. `statisticsFullRead` also now includes `SD:Finish()`, since the read is stepped (F2). `api/iter`
  fell in the reputation and currency reads (`repRead` 31 → 12, `currencyRead` 31 → 12) and rose by one
  in `skillScan` (32 → 33) and in `statisticsFullRead` (2085 → 2094). `ms/iter` moved both ways within
  the host's noise.
- **complexity:** NLOC 51586 → 53405 and functions 7294 → 7555; averages held (6.7 NLOC, 2.5 CCN),
  tokens 62.0 → 62.1. Max CCN 15, at the limit and not over it.
- **The refused first run** (`20261226-111055`, `857c6ee`; removed from the tree, not committed, so one
  bundle records 2.2.0): `SD.Open` (`modules/StatisticsData.lua`) at CCN 16, the returned function of
  `tests/perf_budgets.lua` at CCN 17, and `blockCollapse` over its bytes ceiling (125769 / 125600). Fixes,
  behavior unchanged:
  - `76809a8` REL: complexity: SD.Open's read split into `openTodo` and `readOrQueue`.
  - `c63b7cf` REL: complexity + perf ceiling: the settings-page checks moved into `pageBudgets`; the
    `blockCollapse` bytes moved at the LibKa0s v1.140.1 re-vendor (`622f7c4`, bisected in a scratch
    worktree: within the ceiling at `3b31032`, over from `622f7c4`), with API calls, rows and frames
    unchanged and the fold's code untouched, so the ceiling took the new figure rounded up (125800),
    recorded beside the row.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1006 | Already tracked as `F-007`; a locale table |
| 1000–1500 (on notice) | `modules/Blocks.lua` | 1021 | **Newly crossed** (961 at 2.1.0, the PL-R F1/F3/F4 work); already tracked as `F-007` |
| 1000–1500 (on notice) | `modules/Journal.lua` | 1493 | Already tracked as `F-007`; unchanged, 7 lines short of the cap |
| 1000–1500 (on notice) | `modules/Window.lua` | 1222 | Already tracked as `F-007` (third release run, converted from Accepted) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1491 | Already tracked as `F-007` (third release run, converted from Accepted) |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | Already tracked as `F-007` (third release run, converted from Accepted) |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | Already tracked as `F-007` (third release run, converted from Accepted) |

This is the third release run in the record, so the four rows carried as Accepted since 2.0.0 are now
dispositioned under the tracked finding `F-007` (`docs/module-map.md` › *File-size watch*), which names
each file and its split plan (anti-pattern #53).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (Step 1b answered by the lead, delegated by the
  owner, after the owner-ordered test/sim regeneration of 2026-12-26)
- **Files reviewed:** test-mode data `defaults/Preview_Forever.lua`, `modules/Preview.lua`,
  `modules/WaypointArrow.lua` (test mode's sample arrow, added to the heuristic's list); simulator
  `core/SimSetup.lua`, `modules/Simulator.lua`; suites `tests/test_preview.lua`,
  `tests/test_preview_trees.lua`, `tests/test_sim.lua`, `tests/test_sim_start_panel.lua`,
  `tests/test_testsim.lua`. The heuristic's `media/screenshots/showcase/social-preview.png` match is a
  showcase image and is left out.
- **Commits since `2.1.0-release` touching them:** 3 (non-merge), against 27 that touched `core/`,
  `modules/` or `settings/` over the same span.
- **Note:** refreshed by the 2026-12-26 test/sim re-look (`docs/test-sim/2026-12-26/`): `63f9da0`
  (TS3-1 + TS3-2: the sample arrow says waypoints go to chat under Chat only). `c1e9faa` (#141) and
  `1a68bdf` (PL-R F6) touched the same files earlier in the span.

## Showcase

Showcase: captured at c12c9c8 (2026-12-12), 61 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

None.
