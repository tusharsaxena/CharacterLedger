# Test and sim mode re-look, 2026-12-26: inventory

Run by `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0, Phase 1), read-only on addon code, ahead of a
release of every roster addon. The owner's request (2026-12-26): "regenerate test/sim mode data for all addons in the
roster". Branch `feat/2026-12-26-release`.

**Focus.** The last deep re-look is `docs/test-sim/2026-12-16/` (frozen; TS-1 to TS-6 landed, its `04_PLAN.md`
ledger), and the last release answer is `docs/automated-tests/20261217-223251/ANALYSIS.md` (*Refreshed*, citing it).
This file cites that bundle for everything it covered and records only what moved since the tag `2.1.0-release`
(`b880ef2`, 2026-12-17). `git diff --stat 2.1.0-release HEAD -- defaults/Preview_Forever.lua modules/Preview.lua
core/SimSetup.lua modules/Simulator.lua` is **empty**: the test-mode fixture, its builder, the seam and the scenario
table are unchanged. What moved is the render code they feed:

| Commit(s) | Change | Surface |
|---|---|---|
| `6a754bd` F1, `0febc6a` #162 | The family window binds only the rows in view, on LibKa0s `VirtualBand` | every family window, test mode's overflow sample |
| `7428e6a` F2 | A big Statistics unfold reads one step and steps the rest; a queued category shows one *Loading...* row | the Statistics window |
| `09bce74` F3, `0a2c98d` F4 | A fold or collapse re-lays only its window; values-only repaints touch only bound rows | every window |
| `9039e3f` F5, `c334cad` F8 | The Journal's Alts rows build a cell per shown column; a Log wheel tick re-filters nothing | the Journal |
| `1a68bdf` F6 | Test mode's surfaces come up over two frames (the window now; the Journal, toasts and arrow next) | test mode's start |
| `bba247a` F7, `f8fd27d` F9 | Open timers; the LDB panel binds only the rows its view reaches | windows, the LDB panel |
| `c21909c` #140 | Family window titles bounded by the library | every titled window, the folded mode word |
| `c1e9faa` #141 | *Show waypoints with* (`waypoints.provider`: Automatic, TomTom, Character Ledger's arrow, Chat only) on LibKa0s's shared provider list; the shared chat line *Waypoint set: ... shown by ...*; schemaVersion 23 migration | the trainer popup, the arrow, test mode's sample arrow label |
| `5711552` #142 | The row tooltip on the library's line roles, rules and bands | every skill, stat and tree tooltip |
| `68d8353` | Icon art cropped 0.08 through the library | every icon |
| `006d4d8` | The options panel's boxed lists on LibKa0s's pooled reorder list | settings panel only |
| `f6a433f` | The debug console and perf panel read "Character Ledger" | library windows |
| re-vendors | LibKa0s v1.137.0, v1.138.0, v1.139.0, v1.142.0 | none of the preview or sim surfaces adopted |

The standards check and the inventory still cover the whole addon.

- **Standard:** v2.142.0 (2026-12-26), read from the sibling `WowAddonStandards` checkout, clean and at
  `git ls-remote origin master` (`10ff37b`): the index and, by its Sections list, preview-mode, options-ui, launcher,
  slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks, forever-quirks,
  events-frames-taint, localization, savedvariables, library-stack, testing, automated-tests, documentation and
  anti-patterns. `standards/preview-mode.md` last changed in `b72fee3` (v2.140.1, the Search Master rename, a mention
  only): no preview-mode rule moved since the 2026-12-16 bundle's v2.134.0.
- **Sim major:** `LibKa0s-Sim-1.0` version 9.3.13.8 (`Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 13,
  `SimPanelRender.lua` 8), the same minors as the 2026-12-16 bundle, read at the vendored tag `v1.142.0`
  (`git -C ../LibKa0s show v1.142.0:docs/api/Sim/version-9.3.13.8-docs.md`): *The host contract (H1–H10)*, *What the
  library enforces, and what it only documents*, *Sample characters*. Nothing new for a host.
- **Provenance:** `CLAUDE.md:44` names LibKa0s v1.142.0. Every binding tag preview-mode names (v1.103.0, v1.105.0,
  v1.113.0, v1.130.0, v1.134.0) is at or below it, so a miss is a finding, not a re-vendor item.
- **Clients:** `forever` (`roster_clients.py CharacterLedger`). One client column (clients).
- **Deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations`. None covers a test or sim marker, the
  sample data, the simulator or the waypoint arrow's sample.

## 1.1 What the addon draws (the focus rows)

The full row list is `docs/test-sim/2026-12-09/02_COVERAGE.md` plus the 2026-12-14 and 2026-12-16 additions, re-read
against today's code and unchanged in meaning. The rows below are what the release since `2.1.0-release` added or
changed, plus the 2026-12-16 states re-checked for fidelity.

| Row | Feature or state | Source |
|---|---|---|
| F1 | Test mode's start over two frames: the main window in the toggle's frame; the Journal, test toasts and sample arrow in the next; nothing in the second frame when test mode ended first | `core/CharacterLedger.lua:25-45` |
| F2 | A family window past its max height scrolls, rows bound on `VirtualBand` (overflow) | `modules/Window.lua` |
| F3 | Only rows in view bound; a scroll binds the next | `modules/Window.lua` |
| F4 | Statistics: a queued category's *Loading...* row (an unfold over `SD.STEP_ROWS` = 250 rows) | `modules/StatisticsData.lua:170-180` |
| F5 | Row tooltips on the library's roles, rules and bands (skill, stat, weapon table, tree rows) | `modules/RowTooltip.lua` |
| F6 | A family window's title bounded by its marks; folded, the mode word follows it | `modules/Window.lua` (#140) |
| F7 | Icon art cropped 0.08 | library, every icon |
| F8a | *Show waypoints with* = Automatic: TomTom loaded → test mode's sample arrow labeled "Sample: TomTom's arrow points to real waypoints"; not loaded → the trainer's name | `modules/WaypointArrow.lua:310-315` |
| F8b | = TomTom: as Automatic (TomTom's arrow when loaded, else the pin and our arrow) | same |
| F8c | = Character Ledger's arrow: the trainer's name, even with TomTom loaded | same |
| F8d | = Chat only: a real Set waypoint draws no arrow at all (the button is grayed, Print to chat gives directions) | `modules/Waypoints.lua:53-90` |
| F9 | The shared chat line "Waypoint set: <trainer> (<zone>, x, y), shown by <who>." | `modules/Waypoints.lua:94-108` |
| F10 | The Journal Log filtered through the generation cache | `modules/JournalFilters.lua` |
| F11 | The LDB panel's rows bound by view | `modules/BrokerPanel.lua` |
| F12 | The debug console and perf panel titles | `core/DebugLogSetup.lua`, `core/PerfSetup.lua` |
| F13 | The options panel's boxed lists (pooled reorder list) | `settings/BoxList.lua` |
| F14 | Open timers' `[TIMING]` lines | `modules/OpenTimers.lua` |
| F15 | The fishing trip (sim) plays to its end | `modules/Simulator.lua` |
| F16 | The 2026-12-16 states: the sample's own session gains on tree tooltips, "Your crit chance", the Warrior alt's stats, "At war" | `docs/test-sim/2026-12-16/04_PLAN.md` |

**Event-driven features new since `2.1.0-release`:** none. F4 and F9 react to a player's action (an unfold, a click
on Set waypoint), not to a game event a scenario could play.

## 1.2 Inventory of test and sim data (groups A to H)

Unchanged in content since `docs/test-sim/2026-12-16/01_INVENTORY.md` (groups A to H there). What moved:

- **A. Test mode.** The switch and its one handler are unchanged (`NS.ToggleTestMode`, `core/CharacterLedger.lua`).
  `showTestSurfaces` now spreads over two frames (`later`, `core/CharacterLedger.lua:28-33`): the second step runs
  only while `openedForTest` is still the same token and test mode is still on. The data set is unchanged:
  `defaults/Preview_Forever.lua` through `modules/Preview.lua` (deterministic, session-only, read through
  `NS.Preview`). State words `empty` and `specs` unchanged (`/cl test empty`, `/cl test specs`).
- **B. Unlock preview.** None (test mode is explicit); unchanged.
- **C. Simulator.** `core/SimSetup.lua` (the seam) and `modules/Simulator.lua` (the descriptor and the one *fishing
  trip* scenario) unchanged since `2.1.0-release`. It plays to its end headless (the baseline below).
- **D. One-shot previews.** The skin picker enters test mode through the same handler (skinning); the sample arrow
  (`WA.ShowTest`, `modules/WaypointArrow.lua:322-335`), whose label reads `sampleLabel` (`:310-315`): "Sample:
  Character Ledger's arrow is off" when the arrow is off, "Sample: TomTom's arrow points to real waypoints" when
  `Waypoints:UsesTomTom()`, else the trainer's name. `sampleLabel` has no branch for `Waypoints:Provider() ==
  "chat"`.
- **E. Sample people.** Unchanged: `Sim.Sample("forever")` for the protagonist, no addon-owned person literal outside
  `tests/` (2026-12-16 group E).
- **F. Suites.** `tests/test_testsim.lua`, `tests/test_preview.lua`, `tests/test_sim.lua`,
  `tests/test_sim_start_panel.lua`, `tests/test_fade.lua` (TS-5's case gains `M.__fireTimers()` for F6). New cases
  that touch test mode: `tests/test_perf_loads.lua` "perf F6: test mode on shows the window now, and the Journal and
  toasts in the next frame" and "perf F6: test mode turned off before its second frame never shows the Journal";
  "perf F2: ..." for F4. The sample arrow's label is pinned for the arrow-off and TomTom cases only
  (`tests/test_round7.lua:907`, `:921`); no case sets `waypoints.provider = "chat"` and reads the label.
- **G. Smoke rows.** SM-PL-7 (F6, test mode over two frames); IR-CL-4 and IR-CL-8 (#141's setting, its chat line and
  Chat only's grayed button); SM-FB-5 (the sample arrow's two labels). No row covers the sample arrow under Chat only.
- **H. Docs.** README *Test mode, Sim mode and skins*; `docs/module-map.md` (`modules/Preview.lua`,
  `modules/WaypointArrow.lua`); `docs/smoke-tests.md`.

## 1.4 The client split

Forever only. No new id in any data set; the fixture is unchanged and the TOC's `## Interface: 16001` is unchanged
since the 2026-12-16 bundle checked every currency, faction and statistic id, so currency stands.

## 1.5 Secret values and combat

Forever has no secret values (forever-quirks). Test mode ending on combat start and the simulator's combat refusal are
unchanged and pinned (2026-12-16 group F). F6's second frame is guarded by `NS.IsTestMode()`, so a combat start
between the two frames shows nothing more (pinned by "perf F6: test mode turned off before its second frame").

## 1.7 The baseline

Run once at `HEAD` (`e7bf3f4`) on the working tree (the uncommitted quirks restamp is docs only), through
`~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: **1436 passed, 0 failed, 1 skipped** (1437).
- `luacheck .`: **0 warnings / 0 errors** in 239 files.

Green: Phase 2 has a clean base.
