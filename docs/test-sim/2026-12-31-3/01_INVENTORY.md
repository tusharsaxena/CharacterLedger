# Test and sim mode re-look, 2026-12-31, third run: inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release chain, on
`feat/2026-12-30-pre-release` at `1f7ba6e`. A release run: Phase 2 follows at once, on the owner's ruling of
2026-12-28, and the whole addon is in scope.

The last re-look is `docs/test-sim/2026-12-31-2/` (landed at `94cc801`). What the earlier bundles covered is cited, not
repeated. `git diff 94cc801..HEAD` shows no change to the sample (`defaults/Preview_Forever.lua`, `modules/Preview.lua`),
the scenario (`modules/Simulator.lua`), the seam (`core/SimSetup.lua`), the settings, the locales or `libs/`.

- **Standard:** v2.154.0 (2026-12-31), from the sibling checkout, clean and equal to `git ls-remote origin master`
  (`e0d5927`); the version the last bundle names.
- **Sim major:** `LibKa0s-Sim-1.0` 9.3.14.9, unchanged. **Provenance:** LibKa0s v1.152.0.
- **Clients:** `forever`, so one column.
- **Deviations read:** `docs/ARCHITECTURE.md`, `## Documented deviations`. None covers a marker, the sample or the
  simulator.

## 1.1 What the addon draws (rows changed since the last re-look)

| Row | Feature or state | Source |
|---|---|---|
| Q1 | The row tooltip follows its two switches after `/cl enable` | `modules/RowTooltip.lua` `RT.ForgetLook`, `NS.StandUp` |
| Q2 | A block just docked is no merge target while it fades out | `modules/GroupsSnap.lua` `S.Targets` |
| Q3 | Two more trainers in Durotar, Horde only: Kagil (Skinning), Zor'la (Herbalism) | `defaults/Trainers_Forever.lua` |
| Q4 | A debug line for a stat whose game function raised | `modules/StatData.lua` `noteRaised` |

The launcher's TOC line changed in its comment alone.

**Event-driven features new since the last re-look:** none.

## 1.2 Test and sim data (groups A to H)

A to E are as the last bundle records them: one handler with the states `sample`, `empty` and `specs`; no unlock
preview; one scenario, `fishingTrip`, 17 steps; two one-shot previews; every sample person from the library.

- **F. Suites.** `test_disabled` (Q1), `test_round5_snap` (Q2), `test_trainers` (Q3), `test_debug_trace` (Q4). The
  trip's log is read back in `test_preview_trees`, `test_testsim` and `test_sim`, by the machine's real clock.
- **G. Smoke rows.** SM-OFF-4 (Q1) and SM-SEED1231-6 (Q3), both with a blank Result.
- **H. Docs.** Unchanged.

## 1.4 Client and currency

Forever only. `## Interface:` is 16001 and the live build is still 1.60.1.71619, the one the last bundle's ids were read
at. The two trainers are checked in `docs/seed-research/2026-12-31-r2-forever/`; the sample names neither.

## 1.5 Secret values and combat

Both modes end when combat starts and refuse in it. Q4 is the one change on a path that runs in combat, and its case
drives it with the kit's secret values, a hidden error among them.

## 1.7 The baseline

At `1f7ba6e`: `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 1`, **1520 passed, 0 failed, 1 skipped**; `luacheck .`
**0 / 0** in 242 files; seed tool tests 40 passed; `lua tests/perf.lua` 63 checks, 0 over.

The first run with `--jobs 4` **failed one case** ("the simulator's world is read through the seam", no reputation row in
the session's log); three more runs passed. The cause is the machine's clock: over 60 seconds it stepped back twice, by
1.73 and 1.77 seconds. The trip's session starts at `time()`, so a row stamped just after such a step reads as older than
the session. That is TS-1 in `03_FIX_LIST.md`.
