# Analysis — 20261210-233702

- **Addon:** CharacterLedger 0.1.0 (release run for 2.0.0, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** 1accde8 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261210-030804

## Headline

The release run for 2.0.0 is green on all four suites, run under the Forever kit profile
(`KA0S_KIT_CLIENT=forever`; this addon is Forever-only, clients-§6). Max CCN is 14 with 0 warnings,
`blindFiles` 0 and `crashedFiles` 0, so all six release gates passed. Five cases were added since the
previous run and no complexity figure moved in a way that needs action; the perf timings rose across
the board, which reads as host load (the run waited for a bounded slot), not as a code change.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-030804 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 219 files | [`lint.txt`](lint.txt) | no |
| tests | pass | 1275 passed, 1 skipped, 0 failed, 1276 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +5 cases (1271 → 1276) |
| perf | pass | 17 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | timings up, see below |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +207, functions +34 |

| Metric | Value |
|---|---|
| Total NLOC | 47000 |
| Functions | 6649 |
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

The one skipped case (`tests.txt` line 1193) is the diagnostics-contract opt-out case: this addon keeps
the default (`Kit.diagnostics.enablesLogging` is not false), so the case above it holds the behaviour.
It is a standing skip with its reason, not a regression, and it is in the total and not in `passed`.

## What moved

- **lint:** unchanged, 0/0 over 219 files.
- **tests:** 1271 → 1276 cases, 0 failed both times. The new cases came with the PF-CL-01 bonus refresh
  change and the LibKa0s v1.131.0 re-vendor (`c7067be`) since `098ce4a`.
- **perf:** the same 17 scenarios. Every `ms/iter` figure is roughly 1.6 to 3 times the previous run's
  (for example `skillScan` 0.22727 → 0.45597, `statisticsFullRead` 3.33012 → 6.38806), including
  scenarios whose code did not change and whose `api/iter` did not move, so the rise is host load, not
  the addon. The one structural change is `bonusRefresh`: `api/iter` 3.0 → 7.0 and `bytes/iter`
  8013.8 → 1492.4, the expected shape of PF-CL-01 (bonus refresh invalidates only and reads liveness
  from the enchant and buffs).
- **complexity:** NLOC 46793 → 47000, functions 6615 → 6649; the averages (6.6 NLOC, 2.5 CCN, 61.4
  tokens) and the max CCN (14) did not move. `blindFiles` and `crashedFiles` stayed 0.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Journal.lua` | 1464 | Already tracked as `F-007` |
| 1000–1500 (on notice) | `modules/Window.lua` | 1017 | Accepted — up from 1008 (PF-CL-01), watched under `F-007` |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1489 | Accepted — case count, watched under `F-007` |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | Accepted — case count, watched under `F-007` |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | Accepted — case count, watched under `F-007` |

Nothing newly crossed a band since the previous run. This is the first release run in the record, so no
Accepted entry has yet been carried across three release runs.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** test-mode data `defaults/Preview_Forever.lua`, `modules/Preview.lua`; simulator
  `core/SimSetup.lua`, `modules/Simulator.lua`; suites `tests/test_preview.lua`,
  `tests/test_preview_trees.lua`, `tests/test_sample_names.lua`, `tests/test_sim.lua`,
  `tests/test_sim_start_panel.lua`, `tests/test_testsim.lua`
- **Commits since the previous release touching them:** 35 (since `9a66b14`, the scaffold commit that
  set 0.1.0; the repo has no tag and the README's top row read "Unreleased"). For the gap the question
  weighs: 256 commits touched `core/`, `modules/` or `settings/` over the same span.
- **Note:** refreshed by the 2026-12-09 test-sim pass (`docs/test-sim/2026-12-09/`). Its fix commits that
  touched the files above: `c978ab3` (TS-1, TS-6), `b9eb0c4` (TS-2), `6691e23` (TS-3, TS-4, TS-19),
  `8dd1ab2` (TS-5), `3f1dc19` (TS-7, TS-8, TS-10 to TS-14, TS-20, TS-21), `0364fc5` (TS-15, TS-17),
  `43a317d` (TS-18), `a87bc22` (TS-16), `9e458b3` (TS-16 review), and `894a50d` (the plan, and the
  sample-names walk skipping `docs/test-sim/`). The same day's LG commits `065ceaf`, `9499015` and
  `69ecc6a` also touched them.

## Actions

None.
