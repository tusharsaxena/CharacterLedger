# Test and sim mode re-look, 2026-12-09: the fix list

Phase 2a. One row per gap, ranked, each with a stable ID. Matrix rows are `02_COVERAGE.md`'s. Every row
applies to **Forever**, the one client. Nothing here is executed until the fix list is approved
(Phase 2b writes `04_PLAN.md`).

**Coverage now:** 75 rows. 43 shown by test mode or the trip, 18 reached only by a suite (four of them
combat states no mode can show), 12 with no source at all, 2 not applicable. All twelve gaps are
markers or lifetime rules. The standard's rules on the sample people, the step panel's start routes, the
seam and the refusals are met.

## P1: wrong or unsafe

| ID | Gap | Cells | Kind | Files | Characterization test (red without the fix) | Smoke |
|---|---|---|---|---|---|---|
| TS-1 | **Reset all settings does not end test mode.** options-ui-§15 ("ended by *Reset all settings* (the row declares `default = false`)") and preview-mode ("ends only by its own switch, by combat start, or by *Reset all settings*"). The composer emits the *Test mode* row with no `default` (`libs/LibKa0s/OptionsComposeMaster.lua:149-158`), so `NS.ApplyDefault` skips it; measured: on → `NS.Helpers.RestoreAllDefaults()` → `NS.HideSkinPicker()` → still on. The skin picker reopening after the reset hides it on screen until the picker closes. Fix: `settings/General.lua` gives the composed row `default = false` where it binds the row's get and set (`:93-97`); the library half is a gap row (below). | 68, 69 | standard | `settings/General.lua`; a case in `tests/test_sim.lua` or a new `tests/test_testsim_reset.lua` | test mode on, `RestoreAllDefaults()`, `HideSkinPicker()`: `IsTestMode()` is false (red today: true). Same case: a session running, Reset all: `IsActive()` and `IsPanelShown()` false (green today, pinned) | new SM-TS-1: test mode on, Reset all settings, close the picker: the strip is gone and your own data shows |
| TS-2 | **Detached and merged windows carry no test or sim marker.** They draw the sample (`NS.Blocks.source`, `modules/Blocks.lua:27,339-343`) and the session's data, have a title band, and build no `TestStrip` (`modules/Detached.lua`, `modules/Groups.lua`): anti-pattern #97; preview-mode, *Where the strip sits* (MUST from the re-vendor of v1.103.0; vendored v1.129.0). With Title band *On hover* or *Never* the header is hidden while the body shows, so the marker must not ride the band (the measured meter case). Fix: a test and a sim strip per detached frame and per merged window, `dock = "title"` on the band while it shows; with the band hidden, the strip on the frame's top edge (`dock = "hud"`, target the frame), never anchored by hand. | 31, 32, 33, 34 | standard | `modules/Detached.lua`, `modules/Groups.lua` (and `modules/SubBlocks.lua` if it builds its own frame), `docs/module-map.md:126-129` | test mode on with a block detached: the frame's strip shows; two merged: the group's strip shows; Title band *Never*: a strip still shows; a session running: the cyan strip shows and the amber does not (red today: no strip field) | new SM-TS-2 (test mode, a detached block, a merged pair, each Title band setting); new SM-TS-3 (the same during the trip) |
| TS-3 | **The Journal carries no sim marker** while the session's Log draws (`NS.SessionLog:Override`, `modules/Simulator.lua:348`); its only strip is test mode's (`modules/Journal.lua:1109-1120`, `:1304-1313`). Measured: Journal open, a session running, no sim strip field. preview-mode, the simulator's marker bullet; anti-pattern #97. Fix: a `kind = "sim"` strip at the same dock, the body offset by the larger of the two (as `modules/Window.lua:568-572` does). | 44 | standard | `modules/Journal.lua` | Journal open, a session started: a sim strip shows and the tabs sit under it (red today) | amend SM-SIM-1 (the Journal shows the cyan strip too); its Results stay as they are (none) |
| TS-4 | **The Main window style LDB tooltip carries no sim marker** although it draws the feeds' simulated data (`modules/BrokerPanel.lua:220-232`, `:381`). It is a window by preview-mode's definition (it has a title bar and already carries test mode's strip). Fix: a `kind = "sim"` strip, mouse off like the test strip. | 51 | standard | `modules/BrokerPanel.lua` | a session running, the panel built: a sim strip shows, takes no mouse (red today) | amend SM-SIM-1 (hover the feed: the cyan strip sits under the tooltip's title) |
| TS-5 | **The test toasts and the sample waypoint arrow carry no marker.** Both are HUD displays (drawn over the world, no window chrome) that test mode fills with placeholder data (`modules/Alerts.lua:262-313`, `modules/WaypointArrow.lua:304-338`). The arrow's label names the test only with the arrow off or TomTom loaded; by default it is the sample trainer's name (`:306-311`). preview-mode, *Where the strip sits* (a HUD display's strip on its top edge, outside it); anti-pattern #97. Fix: a `TestStrip` with `dock = "hud"` on the toast stack (`A.toast:Frame()`, Toast `:714`) and on the arrow (`WaypointArrow` `:1233`), shown while test mode's toasts or sample show. | 59, 61 | standard | `modules/Alerts.lua`, `modules/WaypointArrow.lua` | test mode on: the toast stack's strip and the arrow's strip show; off: both hide (red today) | amend SM-TEST-2 and SM-TEST-4 (an amber strip on the toast stack's top edge, and on the arrow's) |
| TS-6 | **The step panel can be closed while a session runs with nothing else marking it.** A session starts with no window opened (`H.Prepare`, `modules/Simulator.lua:335-357`); the panel keeps its close mark and its Escape close (`:440-445`, no `close`). preview-mode, the simulator's marker bullet ("a host whose session no window strip marks builds it with no close mark"); Sim 7's `d.panel.close` is vendored. Fix: `close = false` in `d.panel`. The panel then closes only by the toggle verb, the box, the launcher entry or the stop (Sim doc, *`d.panel` fields*). | 63 | standard | `modules/Simulator.lua` | the descriptor's `panel.close` is false and the built panel has no close button (red today) | amend SM-FB2-1: "close the panel while the session runs" becomes "untick and re-tick Sim mode"; its Result stays blank |
| TS-7 | **Currency: Honor Points' id and caps are not Forever's.** The fixture names id 1901, max 75,000, weekly 10,000 and earned 800 (`defaults/Preview_Forever.lua:101,139-140,166`), and the trip's currency step uses 1901 (`modules/Simulator.lua:35`). Forever 1.60.1.71139 has no 1901: Honor Points is **1792**, `MaxQty` 25,000, no weekly cap (`CurrencyTypes`, wago.tools `wowf`). Its icon is 0 in the DB2 row, so 1455894 is unverified. Fix: id 1792 everywhere the sample names Honor Points (the currency, its Log row, the tree pin, the trip's step), max 25,000, no weekly or earned field; the icon read in game. | 23, 26, 35, 45 | data | `defaults/Preview_Forever.lua`, `modules/Simulator.lua` | the sample's Honor Points row: `currencyID == 1792`, `maxQuantity == 25000`, no weekly cap; the trip's step raises 1792 (red today) | new SM-TS-4: `/cl test`, the Currencies window: Honor Points shows its icon (not a blank square) and "1,200 / 25,000"; open the character panel's Currency tab on Forever and compare the name and cap. Amend SM-PRE-1, SM-PRE-2 ("1,200 / 25,000") |
| TS-8 | **Currency: the *Other* reputation header and four statistic ids are not Forever's.** Faction 1169 (*Other*) does not exist on Forever and no faction is named *Other* (`defaults/Preview_Forever.lua:133-135`). Statistics: 1532 is *Highest Blacksmithing skill* (*Times camped* is 64222), 1533 does not exist (*Talent tree respecs* is 1149), 1149 is *Talent tree respecs* (*Auctions posted* is 329), and 1197 *Total kills* sits under *Kills* (128), not *Combat* (141) (`:146-165`, `:166`). Fix: the right statistic ids and parents (a *Kills* category for Total kills, or a Combat row that is Forever's); the Darkmoon Faire row moved out of the invented header to where Forever's Reputation tab lists it (probe P12 in `docs/forever-probes.md` has no Result yet, so the placement is a smoke read, not a guess). | 20, 27, 29 | data | `defaults/Preview_Forever.lua` | the sample's statistic ids are each a Forever `Achievement` row under the named category, and no faction id is outside Forever's `Faction` table (a case over a checked-in id list from this bundle's DB2 read; red today) | new SM-TS-5: on Forever, the Reputation tab's header for Darkmoon Faire, and the Statistics tab's *Times camped*, *Talent tree respecs*, *Auctions posted* and *Total kills* categories, compared with `/cl test` |
| TS-9 | **Fidelity: SM-TEST-1 describes a Guns bonus the sample no longer draws** ("Guns 105 +5", `docs/smoke-tests.md:704-708`), dropped by GitHub issue #10 (`defaults/Preview_Forever.lua:75-76`; SM-10-1 and `tests/test_preview.lua:65` say no bonus). | 9, 13 | smoke | `docs/smoke-tests.md` | none (a doc line) | SM-TEST-1's text corrected to "Guns 105/110, no bonus"; it has no Result line to clear |

## P2: a player-visible gap

| ID | Gap | Cells | Kind | Files | Characterization test | Smoke |
|---|---|---|---|---|---|---|
| TS-10 | **No skill at its cap.** The full bar, the `atCap` filter (which draws "No rows match this filter." in test mode) and the next-rank hint are never shown by the sample. Fix: First Aid 150/150 in the fixture (a Journeyman cap the Hunter reaches; Cooking keeps 133). | 11 | data | `defaults/Preview_Forever.lua` | test mode: the secondary block under `atCap` lists First Aid (red today: empty) | new SM-TS-6: `/cl test`, the secondary block's filter *At cap*: First Aid 150/150 |
| TS-11 | **No permanent bonus.** Every sample bonus is built `temp` (`modules/Preview.lua:157-164`), so the permanent segment, its legend swatch in use and the breakdown's item and *Other* lines never draw. Fix: a fixture `perm` list built as `kind = "perm"`, one item bonus on a skill the Hunter has (the item chosen in 2b from Forever's `ItemSparse` and named only as a label). | 14 | data | `defaults/Preview_Forever.lua`, `modules/Preview.lua` | the breakdown of that skill carries a `perm` source with `source = "item"` (red today) | new SM-TS-7: `/cl test`: that row shows the permanent segment beside its rank, and its tooltip names the item |
| TS-12 | **Reputations span only Neutral to Revered, and no header carries its own bar.** Hated, Hostile, Unfriendly and Exalted, and a `withRep` sub-header, are never drawn. Fix: Bloodsail Buccaneers (87, on Forever) at Hostile, one faction at Exalted, and one sub-header with `withRep`. | 21, 22 | data | `defaults/Preview_Forever.lua` | the sample's reputation model has a reaction below 4 and one at 8, and a header with a bar (red today) | new SM-TS-8: the Reputations window shows a red Hostile bar, an Exalted bar and a header with its own bar |
| TS-13 | **No currency at its cap.** Fix: Tarnished Undermine Real (3469, Forever `MaxQty` 165) at 165/165. | 24 | data | `defaults/Preview_Forever.lua` | the sample's currency model has one row at its max (red today) | new SM-TS-9 (the capped bar) |
| TS-14 | **One pin per feed.** `{pinned}` joining several and `{pinned1}`..`{pinned5}` never show. Fix: two more pins on the Professions feed in the sample (`samplePins`, `modules/Preview.lua:217-222`). | 46 | data | `modules/Preview.lua`, `defaults/Preview_Forever.lua` | the Professions feed's text under `{pinned}` names three pins (red today) | amend SM-PIN-6; SM-OPT-12's "starts `Fishing 107+25/150`" still holds (the first pin) |
| TS-15 | **No step reaches a cap** (E3): the cap toast, its chat line and the trainer, driven live. Fix: `H.NewWorld` sets the world's Cooking to 149/150 and a `skillUp("cooking")` step plays after #10. | E3 | step | `modules/Simulator.lua`, `locales/enUS*.lua` (none: the label reuses "Skill-up: %s") | a whole session: a cap toast for Cooking and its chat line (red today) | amend SM-SIM-1 (the Cooking cap toast) |
| TS-16 | **The empty views** (rows 8, 39, 42, 48): the windows' "No … to show yet.", the empty Log and Alts tab, a feed with nothing pinned. Fix: a held state word, `/cl test empty`, drawing an empty sample through the same path. | 8, 39, 42, 48 | state | `core/CharacterLedger.lua`, `modules/Preview.lua`, `settings/Slash.lua`, `locales/enUS.lua` | `/cl test empty`: each window draws its empty text and the Journal its empty lines | new SM-TS-10 |

## P3: depth

| ID | Gap | Cells | Kind | Files | Characterization test | Smoke |
|---|---|---|---|---|---|---|
| TS-17 | The trip's other event-driven features (02, *Event-driven features with no scenario step*): a reputation crossing a standing (E10: raise step #11's amount so Stormwind reaches Revered), a trained skill (E8), a level-up's weapon-gap toast (E4), a currency reaching its cap (E11), a statistic update (E12). | E4, E8, E10, E11, E12 | step | `modules/Simulator.lua` | per step taken | amend SM-PRE-3 if E10 is taken |
| TS-18 | The strips' and the Classic line's wording says "the skills shown are sample data" on the Reputations, Currencies and Statistics windows and the Journal, which show no skills (`locales/enUS.lua:19`, used at `modules/Window.lua:430`, `modules/Journal.lua:1113`, `modules/BrokerPanel.lua:225`, `modules/BrokerTooltip.lua:554`). Fix: one localized line that names no data kind. | 2, 43, 49, 50 | doc (locale) | `locales/enUS.lua`, the four call sites | the window's strip text for the Reputations window names no skills | amend SM-TEST-3 (its quoted line) |
| TS-19 | The Classic LDB tooltip shows a test line but no sim line. It is neither a window nor a HUD display, so preview-mode leaves the form to the addon and no sim marker is required there. | 52 | data | `modules/BrokerTooltip.lua` | a session running: the tooltip carries a sim line | none |
| TS-20 | The sample Log spans 1 h 52 m, so the 1d, 3d, 7d and 30d ranges draw the same rows as All. Fix: three entries days old. | 37 | data | `defaults/Preview_Forever.lua` | the 1d and 7d ranges list different counts | none (a suite case suffices) |
| TS-21 | The currency cap toast is not among test mode's toasts. Fix: a fourth test toast while `alerts.currencyCap` is on (after TS-13). | 58 | data | `modules/Alerts.lua` | with the setting on, `TestToasts()` answers four | amend SM-TEST-2 |
| TS-22 | The unknown skill line (`other:`, the question mark) has no sample. It comes from the 1.12 positional fallback that Forever does not reach (the localization-§4 row in `## Documented deviations`), so a sample would show a state the client never draws. | 16 | none | — | — | — |

## Trade-offs weighed

- **One data set against many states.** The addon has one data set and no state words. Every P2 row
  but TS-16 adds a row to the default sample, because each is one row in a list the player scrolls
  anyway (a capped skill, a permanent bonus, two reputations, a capped currency, two pins). The empty
  views are the opposite of the default view, so they get the state word, not a default.
- **Overflow without noise.** The Character Stats window already overflows its 560 px default at the
  default bar height, and TS-10 to TS-14 add at most two rows to any one window, so nothing else is
  tuned for overflow; a wider overflow sample is not proposed.
- **Determinism.** The data set and the trip are both deterministic today; every fix keeps them static
  tables, with times as offsets.
- **A scenario against a suite case.** TS-15 spends a step on the cap because a player wants to watch a
  cap toast arrive; the rest of the event list (TS-17) is cheaper as cases and stays P3.
- **Per-client scenarios.** Forever only; none.
- **Test churn.** TS-7 and TS-8 move exact strings in `tests/test_preview_trees.lua` ("1,200 / 75,000",
  the statistics order string, "Times camped=58" keeps its name but its pin key moves). TS-10, TS-12,
  TS-13, TS-14 and TS-20 move row counts in `tests/test_preview.lua` (18 Log entries) and
  `tests/test_preview_trees.lua`, and the feed text in `tests/test_m5_leftovers.lua:242` and
  `tests/test_pins.lua:217`. TS-15 moves the trip's step count (12 → 13) and the cases that step it to
  the end. The grep over `tests/` for the fixture's exact values is re-run in 2b; its other hits use their
  own fixtures.

## Side findings (reported, left alone)

- None outside the preview and sim surfaces. The probe runs for this bundle (scratchpad only) found no
  render error: every sample block builds, all 12 steps play, the stop restores every model.

## Upstream items

Recorded as rows in the run's gaps file (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/plan-data/gaps/CharacterLedger.md`), not filed from here:

- **LibKa0s, `OptionsComposeMaster`:** the composed *Test mode* row declares no `default = false`, which
  options-ui-§15 says it does, so every host's *Reset all settings* leaves test mode on unless the host
  adds it. TS-1's local fix stands until the composer carries it.
- **Standard, preview-mode:** whether a toast stack, shown by test mode and dragged into place, is a *HUD
  display* that owes the strip (TS-5 treats it as one).

## Deferred carry-overs

None. No earlier `docs/test-sim/` bundle exists, and the one release answer (2026-11-10, *Current*)
predates the sample data and the simulator.
