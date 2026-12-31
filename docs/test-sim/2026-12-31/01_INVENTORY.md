# Test and sim mode re-look, 2026-12-31: inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), the `sim` step of the pre-release chain, on
`feat/2026-12-30-pre-release` at `903cbd5`. A release run: Phase 2 follows at once, on the owner's ruling of
2026-12-28, and the whole addon is in scope.

The last re-look is `docs/test-sim/2026-12-26/` (landed at `63f9da0`). What it and the three bundles before it covered
is cited, not repeated. `git diff 63f9da0..HEAD` shows **no change** to the sample (`defaults/Preview_Forever.lua`),
its builder (`modules/Preview.lua`) or the seam (`core/SimSetup.lua`). `modules/Simulator.lua` changed in one place:
the panel's show and hide now reach the Sim mode checkbox through the library (`d2ab83d`).

- **Standard:** v2.153.1 (2026-12-30), from the sibling checkout, clean and equal to `git ls-remote origin master`
  (`2a41941`). `preview-mode` moved since the last bundle's v2.142.0 only in *Kept current at every release*: who runs
  the re-look (v2.150.0, v2.151.0). No rule about data, markers or the simulator moved. Of its neighbors, options-ui
  gained *Tool window scale* (§24), skinning its figure boxes (§12) and standalone-windows the bare tab strip.
- **Sim major:** `LibKa0s-Sim-1.0` 9.3.14.9 (`Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 14,
  `SimPanelRender.lua` 9), its document read at the vendored tag `v1.151.0`. The session, the timeline and the sample
  people are the minors of the last re-look; only the panel's two files moved, and the host owes nothing for it.
- **Provenance:** `CLAUDE.md` names LibKa0s v1.151.0, past every tag at which a preview-mode rule binds.
- **Clients:** `forever` (`roster_clients.py`), so one column.
- **Deviations read:** `docs/ARCHITECTURE.md`, `## Documented deviations`. None covers a marker, the sample or the
  simulator.

## 1.1 What the addon draws (rows new or changed since the last re-look)

| Row | Feature or state | Source |
|---|---|---|
| N1 | How long a toast stays: *Toast duration*, *Skill-up toast duration* | `modules/Alerts.lua` `A.NewToast` |
| N2 | *Toast scale* (0.5 to 2), live on a toast already up | `settings/Alerts.lua`, `A.Refresh` |
| N3 | *Print rank cap alerts in chat*, on or off | `A.CheckCap` |
| N4 | *Sound channel* | `A.NewToast` |
| N5 | The Journal's own scale, opacity and strata | `modules/JournalLook.lua` |
| N6 | The Journal's session and ETA cards as figure boxes, and the ETA card's empty note | `modules/Journal.lua` `buildCard` |
| N7 | The Journal's tabs with no line under them | `modules/Journal.lua` `buildTabs` |
| N8 | The trainer popup's scale and maximum height, past which its list scrolls | `modules/TrainerPopup.lua` |
| N9 | *Show row tooltips* and *Show click hints* off | `modules/RowTooltip.lua` `look` |
| N10 | *Tool window scale* on the library's own windows | `core/WidgetsSetup.lua` |
| N11 | A detached or merged window fading out counts as hidden | `modules/Blocks.lua`, `modules/SubBlocks.lua`, `modules/StatisticsData.lua` |
| N12 | The feed's tooltip closes when the addon stands down | `modules/Broker.lua` `B.HideTooltip` |
| N13 | *Reset position* also moves the Journal and the toasts | `settings/General.lua` |
| N14 | The Sim mode checkbox follows the step panel's show and hide | `modules/Simulator.lua` `onShown` |
| N15 | Settings rows only: the feed texts' section, rows that gray, the custom text's Save box | `settings/` |
| N16 | The sample arrow's label under Chat only (the last bundle's fix) | `modules/WaypointArrow.lua` |

Carried from earlier bundles and re-read here: E4 (a weapon falls behind a raised cap), E8 (a skill is trained), E12 (a
statistic changes) with no step, and the Character Stats window in a session (ST).

**Event-driven features new since the last re-look:** none. Every N row follows a setting, a click or a window.

## 1.2 Test and sim data (groups A to H)

- **A. Test mode.** One handler, `NS.ToggleTestMode` (`core/CharacterLedger.lua`); states `sample`, `empty`, `specs`.
  Its toasts are sticky (`NS.Alerts.ShowTestToasts`), so a duration never shows on them, by design: the player has to
  be able to drag them. The scale and the place do.
- **B. Unlock preview.** None.
- **C. Simulator.** One scenario, `fishingTrip`, 14 steps before this run, one every 3 seconds; refusals in
  `H.Refusal`; session-only stores put back by `H.Restore`. No step for E4, E8, E12.
- **D. One-shot previews.** The skin picker (through test mode) and the sample arrow.
- **E. Sample people.** `Sim.Sample("forever")` alone; `tests/test_sample_names.lua` guards it.
- **F. Suites.** `test_testsim`, `test_preview`, `test_preview_trees`, `test_sim`, `test_sim_start_panel`,
  `test_sample_names`; `test_settings_review` for N1 to N5, N8, N9 and N13 on hand-built entries.
- **G. Smoke rows.** SET-2, SET-3, SET-5, SET-6, SET-7, SET-9, SM-FIG-1, SM-FADE-11, SM-OFF-2 for the N rows. No
  row for E4, E8 or E12.
- **H. Docs.** `README.md` (the test and sim paragraph), `docs/scope.md`, `docs/known-limitations.md`,
  `docs/data-flow.md`, `docs/module-map.md`, `docs/testing.md`.

## 1.4 Client and currency

Forever only. `## Interface:` is still 16001, but the live build moved to **1.60.1.71619**, so the sample's ids were
read again from that build's DB2 on wago.tools (`CurrencyTypes`, `Faction`, `Achievement`, `Achievement_Category`):
all 3 currencies with their caps, 11 factions with their parents and 9 statistics with their categories are
unchanged. The sample's glove enchant, item 273516, is in the build's `ItemSparse` table (this release's seed bundle).
The seed questions still open concern trainers and labels, not a row the sample names.

## 1.5 Secret values and combat

Both modes end when combat starts and refuse in it, so neither can show a combat-only state. Nothing since the last
re-look added a combat path. Forever does answer some stat reads as secret numbers (forever-quirks-§3). The stat scan
and the tooltip explanations are driven with the kit's secret values headless (`test_statmeaning`, TS-7 of 2026-12-14).

## 1.7 The baseline

At `903cbd5`: `KA0S_KIT_CLIENT=forever lua tests/run.lua` serial, **1480 passed, 0 failed, 1 skipped**; `luacheck .`
**0 / 0** in 241 files. `lua tests/perf.lua` is over on one check, `report_diagnostics` bytes, the audit's open question SM-34.
