# Analysis — 20261209-201439

- **Addon:** Ka0s Character Ledger 0.1.0
- **Verdict:** green
- **Commit:** 916ea99 (feat/2026-12-09-addon-polish), clean
- **Previous run:** 20261129-030054

## Headline

The record after the 2026-12-09 addon-polish run (settings rework, test-sim re-look, LibKa0s v1.130.0
re-vendor, standard v2.129.0) is green on all four suites under the Forever kit profile
(`KA0S_KIT_CLIENT=forever`; the addon's Clients value is `Forever`, so the one bundle is the Forever run
and no Retail run was made): lint 0/0 over 218 files, 1258 of 1259 cases passed with the same single
declared skip, 17 offline perf scenarios, and **0 functions above CCN 15, 0 blind files, 0 crashed
files** ([`manifest.json`](manifest.json)). The previous record measured `195598b`, 106 commits behind
this one. Five files now sit in the 1000–1500 on-notice band, two of them newly (the settings-surface
suites), and thirteen functions sit exactly at the CCN 15 ceiling.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261129-030054 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 218 files | [`lint.txt`](lint.txt) | files 208 → 218; still 0/0 |
| tests | pass | 1258 passed, 1 skipped, 0 failed, 1259 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1106 → 1259 cases; skip count unchanged at 1 |
| perf | pass | 17 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 9 → 17 scenarios |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 0 → 0; max CCN 15 → 15; band files 3 → 5 |

| Metric | Value |
|---|---|
| Total NLOC | 46275 |
| Functions | 6522 |
| Avg NLOC / function | 6.6 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 61.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The figures are sighted: the manifest carries `blindFiles: 0` and `crashedFiles: 0`, so every
function in the tree was measured.

The one skip is the same kit diagnostics-contract case as every earlier run: it covers an addon that
opts out of the report turning logging on, and this addon keeps the default
(`Kit.diagnostics.enablesLogging is not false`), so the case does not apply ([`tests.txt`](tests.txt)).
It is counted in the total and not as a pass.

Complexity passes with the ceiling reached exactly by thirteen functions, each at CCN 15
([`complexity.txt`](complexity.txt)): `NS.ToggleTestMode` (`core/CharacterLedger.lua`),
`Compat.MapWorldPos` (`core/Compat.lua`), `A.Snapshot` (`modules/Alts.lua`), `onHeadEnter` and
`renderAlts` (`modules/Journal.lua`), `B.UpdateSpeedWatch` (`modules/Blocks.lua`), `JF.Label`
(`modules/JournalFilters.lua`), `C.PaintBorder` and `paint` (`modules/Chrome.lua`), `addTreeRow`
(`modules/BrokerTooltip.lua`), `Trainers.LearnDetail` (`modules/Trainers.lua`), `showGlow`
(`modules/GroupsSnap.lua`) and one anonymous case body in `tests/test_mainwindow.lua`. None is a
warning. One more branch in any of them fails the release gate.

## What moved

- **lint:** 0/0 at both runs. The file count rose from 208 to 218 with the settings-surface and
  test-sim suites and the new modules. The `.luacheckrc` exclusions are unchanged at six paths
  (`libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/`; `RESULTS.md`,
  *Lint*).
- **tests:** 1106 → 1259 cases, 1105 → 1258 passed, 1 → 1 skipped, 0 → 0 failed
  ([`test-cases.md`](test-cases.md)). The growth is the settings-rework, options-ui composer, test-sim
  (TS-1 to TS-21) and LibKa0s v1.130.0 adoption cases.
- **perf:** 9 → 17 scenarios. New: `repRead`, `repRefresh`, `currencyRead`, `currencyRefresh`,
  `validateSchema`, `barsPageRender`, `barsMainPaired`, `barsDetachedTabRender`
  ([`perf.json`](perf.json)). Among the nine carried scenarios, the deterministic counts moved as
  follows: `windowRenderOff` 20.0 → 18.0 and `windowRenderOn` 22.0 → 20.0 `api/iter` (the On/Off gap
  stays 2 calls; bytes 8616.4 at both, so the bytes gap is now 0); `skillScan` 42.0 → 32.0 `api/iter`
  but 4159.5 → 15090.1 `bytes/iter`; `detachedRender` 14.0 → 6.0 `api/iter`, 4656.2 → 3848.2
  `bytes/iter`; `bonusRefresh` 9975.2 → 8021.5 `bytes/iter`; `statisticsRefresh` 1079.0 → 1069.0
  `api/iter`, and both Statistics scenarios dropped in bytes (`statisticsFullRead` 381816.3 →
  266308.1, `statisticsRefresh` 259809.5 → 171901.1). `settingsRead` and `statScan` did not move, nor
  did `statisticsFullRead`'s API count (2085.0). Timings are not compared across runs.
- **complexity:** NLOC 41850 → 46275 and functions 5955 → 6522, which is growth. The averages measure
  density: avg NLOC/function 6.5 → 6.6, avg CCN 2.5 → 2.5, avg tokens 60.4 → 61.5, essentially flat.
  Max CCN 15 → 15 and warnings 0 → 0. The CCN-15 set went from twelve to thirteen: `BS.Resolve`
  (`modules/BarStyle.lua`) left it, `NS.ToggleTestMode` and `Trainers.LearnDetail` joined it. Band
  files 3 → 5; over-cap, blind and crashed files 0 → 0.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Journal.lua` | 1449 | **Already tracked as `F-007`** (review 2026-11-28): split the Alts tab out into `modules/JournalAlts.lua` along the Log / Alts seam before the next Journal feature lands (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `modules/Window.lua` | 1008 | **Accepted** — 8 lines into the band, well short of the cap; watched under `F-007` (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1489 | **Accepted** — case count, not tangle (one round's suite); 11 lines short of the cap — split the R6-11 cases into `tests/test_round6_arrow.lua` before the next case lands |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | **Accepted** — case count, not tangle (one settings-surface suite, grown by GitHub issue #1); 271 lines short of the cap, watched under `F-007` (`docs/module-map.md` › *File-size watch*) |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | **Accepted** — case count, not tangle (one settings-surface suite, grown by GitHub issue #1); 361 lines short of the cap, watched under `F-007` (`docs/module-map.md` › *File-size watch*) |

`tests/test_surface_looks.lua` and `tests/test_surface_options.lua` newly crossed into the band since
the previous run. `modules/Journal.lua` shrank 1458 → 1449; `tests/test_round6.lua` grew 1481 → 1489
and is the file closest to the cap. No entry has yet been carried as *Accepted* across a release run
(the addon has no tag), so none is owed a fix or a deviation ID under automated-tests-§4.

## Preview and simulation data

Non-release run: this answer is recorded at the 2026-12-09 addon-polish run's request, after that run's
test-sim re-look. The release run still owes its own answer (preview-mode, *Kept current at every
release*).

- **Answer:** Deferred
- **Asked:** 2026-12-09, by hand (the addon-polish run plan; no `/dev-copilot:bump-version` run)
- **Files reviewed:** test-mode data `defaults/Preview_Forever.lua`, `modules/Preview.lua`; simulator
  scenarios `modules/Simulator.lua`; their suites `tests/test_preview.lua`,
  `tests/test_preview_trees.lua`, `tests/test_sample_names.lua`, `tests/test_sim.lua`,
  `tests/test_sim_start_panel.lua`, `tests/test_testsim.lua`; the frozen re-look bundle
  `docs/test-sim/2026-12-09/`
- **Commits since the previous release touching them:** the addon has no release tag, so there is no
  previous release to count from; 13 commits touched these files since the previous record
  (`195598b`), 33 in all history
- **Note:** The 2026-12-09 re-look refreshed the sample and the scenarios (TS-1 to TS-21, every ledger
  row done in `docs/test-sim/2026-12-09/04_PLAN.md`; commits `894a50d`, `c978ab3`, `b9eb0c4`,
  `6691e23`, `8dd1ab2`, `3f1dc19`, `0364fc5`, `43a317d`, `a87bc22`, `9e458b3`, then the v1.130.0
  follow-ups `065ceaf`, `9499015`, `69ecc6a`). Three event-driven features it found are still in no
  scenario step: E4 (a weapon falls behind a raised cap: the gap toast), E8 (a skill is trained: a new
  learned line) and E12 (a statistic changes) (`docs/test-sim/2026-12-09/02_COVERAGE.md`, rows E4, E8
  and E12). The reason is cost (decision D3 in `04_PLAN.md`): E4 needs a level step that moves every
  weapon's max, E8 a new step kind, and E12 a statistic read only while its category is open; E4's
  toasts are drawn in test mode already. The reason lives only in the frozen bundle, not in the
  scenario list itself, and no GitHub issue tracks it yet (none was filed under the run's
  no-GitHub-writes fence; recorded as a side finding for the run lead).

## Actions

1. `tests/test_round6.lua` (1489 lines): before the next case lands, split the `R6-11` and
   `R6-11 review` sections into `tests/test_round6_arrow.lua` (`docs/module-map.md` › *File-size
   watch*). Tracked under review `F-007`.
2. `modules/Journal.lua` (1449 lines): split the Alts tab into `modules/JournalAlts.lua` before the
   next Journal feature (review `F-007`).
3. The thirteen functions at CCN 15 have no headroom: a change that adds a branch to one must split it
   in the same commit (performance-§11), or the release gate fails. Carried from the previous run's
   analysis; still no finding owns it.
4. `modules/Simulator.lua`'s scenario list: either add steps for E4, E8 and E12, or state there why
   they have none (preview-mode, *Kept current at every release*, Coverage), and track it in a GitHub
   issue. New here; recorded as a side finding, not filed.
