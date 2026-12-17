# Analysis — 20261217-223251

- **Addon:** CharacterLedger 2.0.0 (release run for 2.1.0, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** 5e8785a (feat/2026-12-17-release-2.1.0)
- **Previous run:** 20261210-233702

## Headline

The release run for 2.1.0 is green on all four suites, run under the Forever kit profile
(`KA0S_KIT_CLIENT=forever`; this addon is Forever-only, clients-§6). Max CCN is 15 with 0 warnings,
`blindFiles` 0 and `crashedFiles` 0, so all six release gates passed. It is the second gate run of the
day: the first, on 2026-12-17, was refused with 13 functions over CCN 15, and the REL-FIX commit
`5e8785a` cleared it (see *What moved*). One file newly entered the 1000–1500 band
(`locales/enUS.lua`, 1005), and nothing else needs action.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233702 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 232 files | [`lint.txt`](lint.txt) | +13 files (219 → 232), still 0/0 |
| tests | pass | 1395 passed, 1 skipped, 0 failed, 1396 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +120 cases (1276 → 1396) |
| perf | pass | 17 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | timings down, see below |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +4586, functions +645, max CCN 14 → 15 |

| Metric | Value |
|---|---|
| Total NLOC | 51586 |
| Functions | 7294 |
| Avg NLOC / function | 6.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 62.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 6 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case (`tests.txt` line 1313) is the diagnostics-contract opt-out case: this addon keeps
the default (`Kit.diagnostics.enablesLogging` is not false), so the case above it holds the behavior.
It is a standing skip with its reason, the same one the previous run carried, not a regression. It is
in the total and not in `passed`.

## What moved

- **lint:** 0/0 both times; the file count rose 219 → 232 with the new modules, defaults and suites
  since 2.0.0 (specializations, stat explanations, fade, minimize, grip lock).
- **tests:** 1276 → 1396 cases, 0 failed both times. Five suites are new since the previous run:
  `test_fade`, `test_grip_lock`, `test_minimize`, `test_specs` and `test_statmeaning`. The rest came
  with the row-tooltip rework, the 2026-12-14 and 2026-12-16 test/sim passes (TS, TS2) and the
  `--jobs` fixes (JOBS).
- **perf:** the same 17 scenarios. `api/iter` did not move in any of them. Every `ms/iter` figure fell,
  by roughly a third to a half (for example `skillScan` 0.45597 → 0.27450, `statisticsFullRead`
  6.38806 → 3.97224, `barsPageRender` 4.71082 → 3.00354), including scenarios whose code did not change,
  so this reads as the previous run's host load going away rather than the addon getting faster. The
  previous analysis read its own rise the same way. `bytes/iter` fell in most scenarios (`bonusRefresh`
  1492.4 → 862.7, `detachedRender` 3848.2 → 3376.2, `statisticsFullRead` 266255.6 → 245155.5,
  `validateSchema` 32825.4 → 28962.9) and rose in two, `windowRenderOff` and `windowRenderOn`
  (8616.4 → 8840.4 each, +2.6%, in step with the window code that grew since 2.0.0).
  The three bars scenarios moved by under 0.1%. None is a regression.
- **complexity:** NLOC 47000 → 51586 and functions 6649 → 7294, while the averages held (6.6 NLOC,
  2.5 CCN) and tokens per function rose 61.4 → 62.0. Max CCN went 14 → 15, at the gate's limit and not
  over it: `plainList` (`modules/Chrome.lua`) and `altCell` (`tests/test_testsim.lua`) sit at 15.
  `blindFiles` and `crashedFiles` stayed 0.
- **The refused first run.** The first 2.1.0 gate run on 2026-12-17 (`20261217-214923`) was refused:
  13 functions over CCN 15, max 24 (`RT.ShowEntry`). Its record is in Ka0sAddonsCommonTasks
  `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/CharacterLedger/`. The REL-FIX commit that
  cleared it, with behavior unchanged and helpers extracted:
  - `5e8785a` REL-FIX: split CCN>15 functions for the 2.1.0 gate (`core/Database.lua`,
    `modules/CurrencyData.lua`, `modules/Specs.lua`, `modules/Window.lua`, `modules/Chrome.lua`,
    `modules/RowTooltip.lua`, `modules/StatMeaning.lua` and three test cases)

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `locales/enUS.lua` | 1005 | **Newly crossed** (969 at 2.0.0); a locale table, not logic; watched under `F-007` |
| 1000–1500 (on notice) | `modules/Journal.lua` | 1493 | Already tracked as `F-007`; 1464 → 1493, 7 lines short of the cap |
| 1000–1500 (on notice) | `modules/Window.lua` | 1166 | Accepted (second release run); 1017 → 1166, watched under `F-007` |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1490 | Accepted (second release run); case count, 10 lines short of the cap |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | Accepted (second release run); case count, unchanged |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | Accepted (second release run); case count, unchanged |

`locales/enUS.lua` is the one newly crossed file. This is the second release run in the record, so no
Accepted entry has yet been carried across three release runs; the four Accepted rows reach their third
at the next release.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21
  addons)
- **Files reviewed:** test-mode data `defaults/Preview_Forever.lua`, `modules/Preview.lua`; simulator
  `core/SimSetup.lua`, `modules/Simulator.lua`; suites `tests/test_preview.lua`,
  `tests/test_preview_trees.lua`, `tests/test_sample_names.lua`, `tests/test_sim.lua`,
  `tests/test_sim_start_panel.lua`, `tests/test_testsim.lua`. The discovery heuristic also matched
  `media/screenshots/showcase/social-preview.png` by name; it is a showcase image, not test-mode data,
  and is left out.
- **Commits since `2.0.0-release` touching them:** 17 (non-merge), against 32 that touched `core/`,
  `modules/` or `settings/` over the same span.
- **Note:** refreshed by the 2026-12-16 test/sim re-look of the pre-release run
  (`docs/test-sim/2026-12-16/`): `20daa0b` (TS2-0), `9674823` (TS2-1), `dec787b` (TS2-2), `14ce360`
  (TS2-3), `55eed7b` (TS2-4), `04a4364` (TS2-5), `81a52a0` (TS2-6) and `86e84a7` (TS2-REV). The
  2026-12-14 pass (`docs/test-sim/2026-12-14/`, TS-0 to TS-8) touched the same files earlier in the span.

## Showcase

Showcase: captured at c12c9c8 (2026-12-12), 33 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

None.
