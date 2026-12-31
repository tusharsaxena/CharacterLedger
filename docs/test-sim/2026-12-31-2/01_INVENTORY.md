# Test and sim mode re-look, 2026-12-31, second run: inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), the `sim` step of the pre-release chain, on
`feat/2026-12-30-pre-release` at `d5b4443`. A release run: Phase 2 follows at once, on the owner's ruling of
2026-12-28, and the whole addon is in scope.

The last re-look is `docs/test-sim/2026-12-31/`, the same day (landed at `894562d`). The addon's code changed after it:
the dead exports went, the seed answers were applied and the debug trace was widened. What the earlier bundles covered
is cited, not repeated. `git diff 894562d..HEAD` shows no change to the sample (`defaults/Preview_Forever.lua`), the
scenario (`modules/Simulator.lua`) or the seam (`core/SimSetup.lua`), and one dropped debug line in `modules/Preview.lua`.

- **Standard:** v2.154.0 (2026-12-31), from the sibling checkout, clean and equal to `git ls-remote origin master`
  (`e0d5927`). `preview-mode` did not change since the last bundle's version. The release added save boxes for an
  addon's own windows; no sample or simulated surface has a text box, so nothing here follows from it.
- **Sim major:** `LibKa0s-Sim-1.0` 9.3.14.9, unchanged. **Provenance:** LibKa0s v1.152.0.
- **Clients:** `forever` (`roster_clients.py`), so one column.
- **Deviations read:** `docs/ARCHITECTURE.md`, `## Documented deviations`. None covers a marker, the sample or the
  simulator.

## 1.1 What the addon draws (rows new or changed since the last re-look)

| Row | Feature or state | Source |
|---|---|---|
| P1 | **Poisons,** a skill row of its own under Other skills, a rogue's | `defaults/SkillCatalog_Forever.lua` |
| P2 | Poisons and Lockpicking in the Journal's Alts tab, listed only when a rogue is among the characters; a dash for every other class | `modules/Journal.lua` `J.CanLearn` |
| P3 | Galestrider Riding read as the one Riding row | `defaults/SkillCatalog_Forever.lua` |
| P4 | Five trainers' roles, one trainer gone, Undercity's district names | `defaults/Trainers_Forever.lua` |
| P5 | The Statistics watch and its timers end with a stand-down | `modules/StatisticsData.lua` |
| P6 | The debug trace: about 20 new or changed lines, some marked "(simulation)" or "(sample data)" | `docs/debug-coverage/2026-12-31/` |
| P7 | The `lists` section of `/cl diagnostics` | `modules/Diagnostics.lua` |

**Event-driven features new since the last re-look:** none. P6's lines report features that already have steps.

## 1.2 Test and sim data (groups A to H)

- **A. Test mode.** Unchanged: one handler, states `sample`, `empty`, `specs`. Before this run the sample's characters
  were a Hunter, a Mage, a Warrior and a Paladin, so no surface could list Lockpicking or Poisons.
- **B. Unlock preview.** None.
- **C. Simulator.** One scenario, `fishingTrip`, 17 steps. Its world is the Hunter.
- **D. One-shot previews.** The skin picker (through test mode) and the sample arrow.
- **E. Sample people.** `Sim.Sample("forever")` before this run; its five rows hold no Rogue.
  `Sim.SampleCrowd("forever", 3, 1)[3]` is one, and answers the same person on every call.
- **F. Suites.** For the P rows: `test_skilldata` (P1, P3), `test_journal` (P2's rule, on hand-built characters),
  `test_trainers` (P4), `test_disabled` (P5), `test_debug_trace` (P6), `test_diagnostics` (P7).
- **G. Smoke rows.** SM-SEED1231-1 to -5, SM-DBG-1 to -7 and SM-OFF-3, all with blank Results. SM-SEED1231-3 needs a
  real rogue who has learned Poisons.
- **H. Docs.** `docs/scope.md`, `docs/module-map.md`, `docs/testing.md`.

## 1.4 Client and currency

Forever only. `## Interface:` is 16001 and the live build the last bundle read, 1.60.1.71619, is the one this release's
seed run used, so the sample's currencies, factions and statistics stand as read there. The new content is two skill
lines: Lockpicking 633 and Poisons 40, both checked against that build in `docs/seed-research/2026-12-31-forever/`.

## 1.5 Secret values and combat

Both modes end when combat starts and refuse in it. The code since the last re-look counts the stats the game hides and
never shows a value; `test_debug_trace` drives it with the kit's secret values.

## 1.7 The baseline

At `d5b4443`: `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4`, **1515 passed, 0 failed, 1 skipped**; `luacheck .`
**0 / 0** in 242 files. `lua tests/perf.lua` is over on one check, `report_list` lines (636 of 634), the owner's open
question `TEST:perf:report_list`.
