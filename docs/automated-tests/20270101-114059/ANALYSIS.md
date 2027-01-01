# Analysis — 20270101-114059

- **Addon:** CharacterLedger 2.2.0 (release run for 2.3.0, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** 0949188 (feat/2026-12-30-pre-release)
- **Previous run:** 20270101-040454, the first release run for 2.3.0

## Headline

The second release run for 2.3.0 passed all four suites and every row of the release gate. It was made because two
Lua comments changed after the first one (`0949188`), and a release run has to cover the tree that ships. Every
count matches the first run, except the bytes of three perf figures. It ran under the Forever kit profile
(`KA0S_KIT_CLIENT=forever`), the only one this addon has (clients-§6). One P2 test-data gap stays open by the
owner's answer (see *Preview and simulation data*).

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

| Suite | Status | Result | Artifact | Moved since 20270101-040454 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 242 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1521 passed, 1 skipped, 0 failed, 1522 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged, the same cases |
| perf | pass | 17 scenarios, budgets 63/63 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | times mostly up; see *What moved* |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged |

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
addon keeps the default, and the case above it covers that. The first run carried the same skip.

**Frame budgets (performance-§13).** 63 checks, none over. Every check also holds a count (API calls, frames,
widgets, rows or console lines), so none passes on ms alone. The largest ms of each kind: open `open_stats`
12.878 of 100, transition `statsExpandAll` 15.248 of 32, repaint `statsRelayout` 7.063 of 32, frame
`hoverStats1000` 17.672 of 32, step `statsExpandSteps` 1.398 of 10 (`perf.txt`). The headless mocks understate
what a frame costs in the client.

## What moved

- **lint, tests, complexity:** nothing. The two changed lines are comments, in `defaults/Trainers_Forever.lua` and
  `tests/test_surface_looks.lua`.
- **perf, counts:** the API calls, rows, frames, widgets and lines of all 63 checks are the same. Three byte figures
  differ: `barsMainPaired` (1516226.4 → 1478152.1 bytes/iter), `statisticsFullRead` (1036250.7 → 1036249.2) and
  `simStart` (980860 → 980861, ceiling 1000500).
- **perf, times:** most are higher than in the first run, `hoverStats1000` the most in ms (10.296 → 17.672). No code
  changed between the two runs, so this is the host and not the addon. All are inside their budgets.
- **Since 2.2.0:** `20270101-040454/ANALYSIS.md` compares this release with the 2.2.0 run, and its counts still
  stand.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1055 | Already tracked as `F-007`; a locale table |
| 1000–1500 (on notice) | `modules/Blocks.lua` | 1014 | Already tracked as `F-007` |
| 1000–1500 (on notice) | `modules/Journal.lua` | 1478 | Already tracked as `F-007`; 22 lines short of the cap |
| 1000–1500 (on notice) | `modules/Window.lua` | 1252 | Already tracked as `F-007` |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1491 | Already tracked as `F-007`; 9 lines short of the cap |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | Already tracked as `F-007` |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | Already tracked as `F-007` |
| 1000–1500 (on notice) | `tests/test_testsim.lua` | 1120 | Already tracked as `F-007`; crossed in this release, at the first run |

Nothing newly crossed at this run. `docs/module-map.md` › *File-size watch* lists all eight files.

## Preview and simulation data

- **Answer:** Deferred
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The bundle is `docs/test-sim/2026-12-31-3/`, the third
  re-look made for this release. No new look was made for this run. The helper's `holds --step sim` no longer holds
  that bundle, and names `0949188` as the change since. That commit changes one comment line in each of two Lua
  files and no sample data, so the bundle's findings are carried over.
- **Files reviewed:** test-mode data `defaults/Preview_Forever.lua`, `modules/Preview.lua` and the sample arrow in
  `modules/WaypointArrow.lua`; simulator `modules/Simulator.lua`, `core/SimSetup.lua`; suites
  `tests/test_testsim.lua`, `tests/test_preview.lua`, `tests/test_preview_trees.lua`, `tests/test_sim.lua`,
  `tests/test_sim_start_panel.lua`, `tests/test_sample_names.lua`.
- **Commits since `2.2.0-release` touching them:** 8 (without merges), none after the first run
- **Note:** one P2 row is left for later: TS-2 in `docs/test-sim/2026-12-31-3/03_FIX_LIST.md`, question
  `SIM:2026-12-14:TS-9`. A session's Character Stats window draws the player's own stats, not the sample's. The
  owner answered `leave` for this release. No P1 row is open.

## Actions

None.
