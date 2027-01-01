# Analysis — 20270101-040454

- **Addon:** CharacterLedger 2.2.0 (release run for 2.3.0, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** a3cb617 (feat/2026-12-30-pre-release)
- **Previous run:** 20261231-062622, which ran the complexity suite alone. The other three suites are
  compared with 20261226-112106, the release run for 2.2.0 and the last to run them.

## Headline

The release run for 2.3.0 passed all four suites and every row of the release gate. It ran under the Forever
kit profile (`KA0S_KIT_CLIENT=forever`), the only one this addon has (clients-§6). No function is above
CCN 15, `blindFiles` and `crashedFiles` are 0, and all 63 frame-budget checks hold.
`tests/test_testsim.lua` is new in the 1000–1500 band. One P2 test-data gap stays open by the owner's answer
(see *Preview and simulation data*).

**RELEASE GATE PASSED: 2.3.0** (`manifest.json`)

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 242 files |
| Tests | PASS | 0 failed of 1522 |
| Perf | PASS | 17 scenarios, budgets 63/63 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 242 files | [`lint.txt`](lint.txt) | +3 files since 20261226-112106 (239 → 242), still 0/0 |
| tests | pass | 1521 passed, 1 skipped, 0 failed, 1522 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +84 cases since 20261226-112106 (1438 → 1522) |
| perf | pass | 17 scenarios, budgets 63/63 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | +1 budget check since 20261226-112106 (62 → 63) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | since 20261231-062622: NLOC +1353, functions +289, max CCN 15 → 15 |

| Metric | Value |
|---|---|
| Total NLOC | 55931 |
| Functions | 8025 |
| Avg NLOC / function | 6.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 61.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 8 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case (`tests.txt` line 1435) is the diagnostics-contract case for an addon that opts out. This
addon keeps the default, and the case above it covers that. The 2.2.0 run carried the same skip.

**Frame budgets (performance-§13).** 63 checks, none over. Every check also holds a count (API calls, frames,
widgets, rows or console lines), so none passes on ms alone. The largest ms of each kind: open `open_stats`
11.802 of 100, transition `statsExpandAll` 13.937 of 32, repaint `statsExpandRepaint` 5.929 of 32, frame
`hoverStats1000` 10.296 of 32, step `statsExpandSteps` 0.925 of 10 (`perf.txt`). The headless mocks understate
what a frame costs in the client.

## What moved

- **lint:** 0/0 both times, over 3 more files.
- **tests:** 1438 → 1522 cases, 0 failed both times.
- **perf, scenarios:** the same 17. `ms/iter` fell in all of them, which says more about the host than the code.
  `api/iter` fell by one in `skillScan` (33 → 32), `repRead` and `currencyRead` (12 → 11) and held elsewhere.
  `bytes/iter` rose most in `windowRenderOff` and `windowRenderOn` (8456.4 → 10072.5) and in `barsMainPaired`
  (1474747.3 → 1516226.4).
- **perf, budgets:** `rowTooltip` is the new check. Some ceilings were set again since the 2.2.0 run, and each
  figure is inside its new one: `open_professions` (bytes), `journalTab` (API calls), `simStart` (bytes, API
  calls, frames), `simStop` (bytes), `page_layout` (bytes, widgets 37 → 44), `tab_layout` (bytes),
  `report_diagnostics` (bytes, API calls, lines 88 → 96), `report_list` (lines 621 → 636) and `testModeOn`
  (bytes). No time budget changed.
- **complexity:** the addon grew and its averages did not: average CCN 2.5 both times, average NLOC 6.7 → 6.6.
  Max CCN is 15, at the limit and not over it.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1055 | Already tracked as `F-007`; a locale table |
| 1000–1500 (on notice) | `modules/Blocks.lua` | 1014 | Already tracked as `F-007`; 1021 at 2.2.0 |
| 1000–1500 (on notice) | `modules/Journal.lua` | 1478 | Already tracked as `F-007`; 1493 at 2.2.0, 22 lines short of the cap |
| 1000–1500 (on notice) | `modules/Window.lua` | 1252 | Already tracked as `F-007`; 1222 at 2.2.0 |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1491 | Already tracked as `F-007`; unchanged, 9 lines short of the cap |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | Already tracked as `F-007`; unchanged |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | Already tracked as `F-007`; unchanged |
| 1000–1500 (on notice) | `tests/test_testsim.lua` | 1120 | **Newly crossed** (967 at the previous run); already tracked as `F-007` |

`docs/module-map.md` › *File-size watch* lists all eight files. It gives a split plan for `modules/Journal.lua`,
`tests/test_round6.lua` and `tests/test_surface_looks.lua`.

## Preview and simulation data

- **Answer:** Deferred
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The bundle is `docs/test-sim/2026-12-31-3/`, the third
  re-look made for this release, after `docs/test-sim/2026-12-31/` and `docs/test-sim/2026-12-31-2/`. It still holds
  at this commit.
- **Files reviewed:** test-mode data `defaults/Preview_Forever.lua`, `modules/Preview.lua` and the sample arrow in
  `modules/WaypointArrow.lua`; simulator `modules/Simulator.lua`, `core/SimSetup.lua`; suites
  `tests/test_testsim.lua`, `tests/test_preview.lua`, `tests/test_preview_trees.lua`, `tests/test_sim.lua`,
  `tests/test_sim_start_panel.lua`, `tests/test_sample_names.lua`.
- **Commits since `2.2.0-release` touching them:** 8 (without merges)
- **Note:** one P2 row is left for later: TS-2 in `docs/test-sim/2026-12-31-3/03_FIX_LIST.md`, question
  `SIM:2026-12-14:TS-9`. A session's Character Stats window draws the player's own stats, not the sample's. The
  owner answered `leave` for this release; the fix sends about 20 stat reads through `NS.Compat`. No P1 row is
  open. The three re-looks closed the rest: `894562d` (the trip plays a level-up, a trained weapon and a
  statistic), `94cc801` (a sample Rogue shows Poisons and Lockpicking) and `ed2d5e0` (the suites' clock never
  steps back).

## Actions

None.
