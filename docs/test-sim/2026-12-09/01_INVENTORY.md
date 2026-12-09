# Test and sim mode re-look, 2026-12-09: inventory

Run by `/dev-copilot:wow-test-sim-mode-data` (Phase 1). Read-only on addon code. Whole addon, no focus
area.

- **Standard:** v2.128.0 (2026-12-08), fetched from `tusharsaxena/WowAddonStandards@master` (the
  index and the section files below, each read whole): preview-mode, options-ui, launcher,
  slash-commands, skinning, standalone-windows, frame-layering, compat, clients, client-quirks,
  forever-quirks, events-frames-taint, localization, savedvariables, library-stack, testing,
  automated-tests, documentation, anti-patterns.
- **Sim major:** `LibKa0s-Sim-1.0` version 7.3.12.5 (`Sim.lua` 7, `SimPanel.lua` 12, `SimTimeline.lua` 3,
  `SimPanelRender.lua` 5), read at the vendored tag `v1.129.0` from the sibling checkout
  (`git show v1.129.0:docs/api/Sim/version-7.3.12.5-docs.md`): *The host contract (H1–H10)*, *What the
  library enforces, and what it only documents*, the `d.panel` table and *Sample characters*.
- **Provenance:** `CLAUDE.md` names LibKa0s v1.129.0. Every binding tag the preview-mode rules name is at
  or below it: v1.103.0 (the strip's docking, *Where the strip sits*), v1.105.0 (the sample data, rules
  1 to 5), v1.113.0 (every start shows the step panel; rule 6, the shared crowd). Nothing here is a
  re-vendor item: every miss is a finding.
- **Clients:** `forever` (`roster_clients.py CharacterLedger`). One client column; Retail does not list
  the addon (clients-§9).
- **Earlier answers:** the one release record with `## Preview and simulation data` is
  `docs/automated-tests/20261110-025504/ANALYSIS.md` (answer *Current*, a scaffold record from before
  the sample data and the simulator existed). No earlier `docs/test-sim/` bundle. The newest audit
  (`docs/audits/2026-12-08/`) raised no preview-mode finding. So nothing is carried forward as Deferred.
- **Deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations` (eleven rows). None covers a
  test or sim marker, the sample data or the simulator. The `library-stack-§7` row (the header's class
  color from `RAID_CLASS_COLORS`, so the sample character draws its own color) is why the sample's
  Hunter color is right.

## 1.1 What the addon draws

Sources: `docs/module-map.md`, `docs/scope.md`, the README feature list, `defaults/Families.lua`,
`defaults/Profile.lua` and the render code under `core/` and `modules/`.

### Surfaces

| # | Surface | Where |
|---|---|---|
| W1 | Six family windows (Professions, Skills, Character Stats, Currencies, Reputations, Statistics): title bar and marks, the summary strip (class icon, name, level line, session gains, next alert), the docked blocks, the bonus legend footer, the corner grip | `modules/Window.lua`, `defaults/Families.lua:38-70` |
| W2 | Blocks and rows: a skill row (icon, bar, bonus segments, expiry timer, text template, markers, spark), a stat row, a tree row (reputation standing bar, currency amount or capped bar, statistic counter), block headers with sort, filter, collapse and detach marks | `modules/Blocks.lua`, `modules/Rows.lua`, `modules/Tree.lua`, `modules/BlockProviders.lua` |
| W3 | Detached block windows, detached sub-categories, merged (group) windows, each with its title band (Always, On hover, Never) | `modules/Detached.lua`, `modules/SubBlocks.lua`, `modules/Groups.lua` |
| W4 | The Journal: Log tab (date, time, type, name, change, zone; the range picker; the column filters; the ETA) and Alts tab (one column per character, a sub-tab per block, the tree families' sub-tabs) | `modules/Journal.lua`, `modules/JournalFilters.lua`, `modules/AltsTrees.lua` |
| W5 | Six LibDataBroker feeds: the feed text (templates, `{pinned}`, `{pinned1}`..`{pinned5}`, `{gains}`, `{equippedWeapon}`), the skill-up flash, "Off" while stood down | `modules/Broker.lua`, `modules/Pins.lua` |
| W6 | The LDB tooltip, Classic style (a skinned `GameTooltip`, its test-mode line) and Main window style (a titled frame with its own strip) | `modules/BrokerTooltip.lua`, `modules/BrokerFolds.lua`, `modules/BrokerPanel.lua` |
| W7 | The row tooltip (rank, bonus breakdown, log and ETA, the gathering and fishing helper lines, the trainer hint) | `modules/RowTooltip.lua` |
| W8 | The trainer popup (rank headings, trainer cards, distances, waypoint buttons) | `modules/TrainerPopup.lua` |
| W9 | Toasts: rank cap (with next rank and trainer, plus a chat line), weapon gap, skill-up, currency cap (off by default) | `modules/Alerts.lua` |
| W10 | Character Ledger's waypoint arrow (look, text, units, label, right-click menu) | `modules/WaypointArrow.lua` |
| W11 | The step panel (library-drawn, host-described) | `modules/Simulator.lua:440-445` |
| W12 | Chat lines: alert lines, refusals, the simulator's start and stop lines | `modules/Alerts.lua`, `modules/Simulator.lua:385,432-437` |
| W13 | The launcher tooltip and right-click menu (Enabled, Locked, Test mode, Sim mode, Show window, Journal) | `core/LauncherSetup.lua:55-61` |
| W14 | `/cl probe` and `/cl diagnostics` (debug surfaces in the debug console) | `modules/Probe.lua`, `modules/Diagnostics.lua` |

### Options that change rendering

Every one of these is read by a render path, and test mode draws the sample through the same path under
whatever the player has set, so each value's look is reachable in test mode by changing the setting
while it is on. The rows in the matrix name the ones whose look depends on *data* the sample must carry.

- Window: width, max height, Fit height, one or two columns, summary on or off, strata, block gap, Open a
  row from (row or icon), per-block shown, docked, order, collapsed, scale, width, sort (name, value,
  value ascending, progress) and filter (primary and secondary `all`, `belowCap`, `atCap`; weapon `all`,
  `learned`, `equipped`, `belowCap`; other `all`, `learned`, `belowCap`; stats `all`, `nonZero`),
  `weapon.belowCapOnly`.
- Detached windows: scale, alpha, background, border, Title band `always`, `hover`, `never`.
- Bars: heights, row display (`both`, `bar`, `text`), text template and anchor, fill direction, color mode
  and the category and bonus colors, Rank tier colors, markers on the window and in the tooltip, spark,
  timer, texture, border, font and its companions; the per-surface looks (detached, row tooltip, broker,
  Journal), each linked or its own.
- Icons: shown, size, zoom, border.
- Skills: Show unlearned, the hidden sets (window and tooltip), the helper tooltip lines and hint.
- Broker: each feed's template, the flash seconds, the tooltip style (`window`, `classic`), its
  sections, its hidden rows, its folds and size.
- Journal: keep, range (`session`, `1d`, `3d`, `7d`, `30d`, `all`), the Alts sub-tab filter.
- Waypoints: method, arrow shown, scale, style (flat, ridge, raised, faceted, ground), skin colors, far and
  near colors, font block, text position (below, above, left, right, hidden), label line, units (yards,
  compact).
- Alerts: cap, weapon gap and its mode and mutes, skill-up, currency cap, sounds.
- Skin: every skin the picker offers, the panel and font ignores, the font, texture and outline.

### States per surface (the categories walked)

- **Amount:** empty (no skills, stats, reputations, currencies or statistics yet; Journal "Nothing logged
  yet." and "No rows match the filters."; Alts "No characters recorded yet."; a filter that matches no
  row; "Nothing to show in this tooltip."; "Nothing pinned."), one item, typical, full, overflow (a
  window past its max height scrolls; the Journal scrolls; the LDB tooltip scrolls in Main window style).
- **Values:** zero (a statistic drawn `--`, a zero stat), the largest plausible (a capped currency, an
  Exalted bar, a 300/300 skill), a long name (two-word Forever names, "Gnomeregan Exiles"), a currency
  spend (a negative change in the Log), an unknown skill line (`other:`, the question-mark icon).
- **Variety:** every category (Primary, Secondary, Weapon, Other), learned and unlearned, below cap and
  at cap, temporary and permanent bonuses (item, racial, Other), every reputation reaction (1 Hated to 8
  Exalted) and a header with its own bar, a capped and an uncapped currency, nested statistics, the
  class color, own character against alts, Samplerealm against Mockrealm.
- **Time:** a lure timer counting down, a bonus expiring, a fresh and an old alt snapshot, Log rows inside
  and outside each range.
- **Mode:** locked and unlocked, stood down, test mode, a simulation, every skin, the skin picker up.
- **Client:** Forever only. No per-client feature to gate.
- **Combat and restriction:** test mode ends on combat and refuses in it; a simulation stops on combat
  and refuses in it; Forever answers secret values in combat (forever-quirks-§3: `UnitStat`, the aura
  readers, tooltip-anchored geometry); the crafting rows' secure overlays queue in combat.

### Event-driven features (the player's words)

| # | Feature | Handler |
|---|---|---|
| E1 | A skill point is gained: the row moves, the feed flashes, the Log records it, the ETA updates | `CHAT_MSG_SKILL` → `NS.SkillData.OnEvent` → `SKILL_UP` |
| E2 | A skill-up toast shows | `SKILL_UP` → `NS.Alerts.OnSkillUp` |
| E3 | A skill reaches its cap: the cap toast with its next rank and trainer, and a chat line | `SKILL_UP` → `A.CheckCap` |
| E4 | A weapon falls `weaponGap` behind a raised cap: the gap toast | `SKILLS_UPDATED` → `A.OnSkillsUpdated` (`modules/Alerts.lua:250-258`) |
| E5 | A fishing lure goes on or off: the teal segment and its timer | `UNIT_INVENTORY_CHANGED`, `SKILL_LINES_CHANGED` → Bonuses |
| E6 | A buff with a skill bonus goes on or off | `UNIT_AURA` → Bonuses |
| E7 | Mounting or dismounting changes Run Speed | the speed ticker (`hook:speedTick`), `UNIT_AURA` |
| E8 | A skill is trained (a new learned line) | `SKILL_LINES_CHANGED` |
| E9 | The equipped weapon changes: the weapon block's equipped marker, `{equippedWeapon}` | `UNIT_INVENTORY_CHANGED` / equipment events |
| E10 | A reputation moves, and may cross a standing (the Log's "+25, Revered") | `UPDATE_FACTION` → `NS.RepData.OnEvent` |
| E11 | A currency is gained or spent; a currency reaches its cap (toast, off by default) | `CURRENCY_DISPLAY_UPDATE` → `NS.CurrencyData.OnEvent`, `CURRENCY_CHANGED` → `A.CheckCurrencyCap` |
| E12 | A statistic changes while its category is open or pinned | `CRITERIA_UPDATE` → `NS.StatisticsData` |
| E13 | An alt snapshot is written (login, logout, a skill change) | `modules/Alts.lua` |
| E14 | A stat changes (gear, level, buffs) | unit events → `NS.StatData` |
| E15 | Combat starts: test mode ends, a session stops, the overlays queue | `PLAYER_REGEN_DISABLED` |

## 1.2 Inventory of test and sim data

Discovery ran both the name pattern and the switch grep over tracked files outside `libs/`,
`tests/_kit/` and `docs/`. Name hits: `core/SimSetup.lua`, `defaults/Preview_Forever.lua`,
`modules/Preview.lua`, `modules/Simulator.lua`, and under `tests/`: `fixture_icon_widget.lua`,
`fixture_statistics.lua`, `fixture_windows.lua`, `test_preview.lua`, `test_preview_trees.lua`,
`test_sample_names.lua`, `test_sim.lua`, `test_sim_start_panel.lua`, `wow_mock.lua`. The switch grep added
the test-mode readers in `core/CharacterLedger.lua`, `core/LauncherSetup.lua`, `core/SkinSetup.lua`,
`modules/Alerts.lua`, `modules/WaypointArrow.lua`, `modules/Interact.lua`, `modules/Window.lua`,
`modules/Journal.lua`, `modules/BrokerPanel.lua`, `modules/BrokerTooltip.lua`, `modules/Diagnostics.lua`,
`settings/General.lua` and `settings/Slash.lua`. No `Mock*`-named data file exists.

### A. Test mode

- **The one handler:** `NS.ToggleTestMode` (`core/CharacterLedger.lua:45-65`), state `NS.State.testMode`
  (`core/State.lua:9`), session-only.
- **Surfaces onto it:** the `test` verb (`settings/Slash.lua:53`), the launcher's Test mode entry
  (`core/LauncherSetup.lua:58`), the Master-controls *Test mode* row, composed from
  `testModePath = "state.testMode"` with get and set bound to the handler (`settings/General.lua:41-56`,
  `:93-97`), and the skin picker's enter and exit (`core/SkinSetup.lua:157-158`).
- **What turns it off:** its own switch; combat (`addon:OnEnterCombat`, `core/CharacterLedger.lua:68-76`);
  the stand-down (`:92-97`). It refuses to start while stood down, in combat, or while a simulation
  runs (`:45-57`). **Reset all settings does not turn it off** (finding TS-1): the composed row carries no
  `default` (`libs/LibKa0s/OptionsComposeMaster.lua:149-158`), so `NS.ApplyDefault` answers false for it.
  Measured headless: test mode on, `NS.Helpers.RestoreAllDefaults()`, `NS.HideSkinPicker()`: test mode
  still on (`IsTestMode() == true` at each step).
- **What it opens:** the Professions window and the Journal if closed, three sticky toasts, the sample
  waypoint arrow (`core/CharacterLedger.lua:25-32`); turning off puts each back (`:34-41`).
- **The one data set:** `NS.Preview_Forever` (`defaults/Preview_Forever.lua:39-184`), a level-22 Dwarf
  Hunter. Built by `NS.Preview.Build` (`modules/Preview.lua:238-250`) through the live pipelines
  (`SkillData.Build`, `StatData.Build`, `Bonuses.Compute`, `RepData.Build`, `CurrencyData.Build`,
  `StatisticsData.Build`, `SessionLog.View`, `Alts.View`). Deterministic: a static table; times are
  offsets from `time()` at the toggle. Stored in a file-local (`data`, `modules/Preview.lua:25`), never in
  SavedVariables; tree folds in test mode go to a session store (`tests/test_tree.lua:142`).
- **Its size, as drawn (measured headless):** primary 2 rows, secondary 3, weapon 13, other 2 (four
  skill rows unlearned across the blocks: Fist Weapons, Polearms and Thrown, and Riding in Other), stats 11 / 5 / 9 / 4, currencies 4 (2
  headers, 2 currencies), reputations 11 (3 headers, 8 factions), statistics 3 folded categories, the Log
  18 rows (14 skill-ups, 2 reputation, 2 currency), the Alts tab 4 characters, one bonus source (the
  lure, temporary), no skill at its cap, no permanent bonus.
- **The read path that switches:** `NS.Preview.Apply` sets `NS.Blocks.source`, `NS.Bonuses.source` and
  `NS.Broker.source` (`modules/Preview.lua:301-312`); the Journal, the row tooltip, the summary and the
  toasts ask `P.Log()`, `P.Alts()`, `P.Skill()`, `P.Character()` (`:262-284`).
- **State words:** none. `/cl test` takes no argument.

### B. The unlock preview

Not used. Character Ledger ships an explicit test mode; unlocking only frees the drags (`locked`,
`settings/General.lua:60-73`) and draws no placeholder. Not the preview-mode exception.

### C. The simulator

- **Setup file:** `core/SimSetup.lua`, TOC slot straight after `core/Compat.lua` with its LOAD-BEARING
  comment (`CharacterLedger.toc:60-62`). `Sim:NewSeam(NS.Compat, { guarded = … })` (`core/SimSetup.lua:33-38`).
- **Guarded members:** `SetSkillHeaderExpanded`, `SetFactionHeaderExpanded`, `SetCurrencyHeaderExpanded`
  (`core/SimSetup.lua:13-19`), the three header toggles that would change the character panel.
- **Descriptor** (`modules/Simulator.lua:419-447`): `seam`, `slash = "/cl sim"`, `deliver = H.Deliver`,
  `isStoodDown`, one scenario, `prepare = H.Prepare`, `play = H.Play`, `refusal = H.Refusal`,
  `stepDelay = 3`, `stopText` (standDown, combat, profile), `L.STARTED`, `panel` (`title`, `stepLabel`,
  `anchorTo` the Professions window while shown, `check`). No `gate` (nothing settles asynchronously), no
  host `verbs`, **no `panel.close`** (the default `true`: the panel keeps its close mark and Escape closes
  it; finding TS-6).
- **The world `prepare` builds:** `H.NewWorld` (`:43-52`), the sample's skill lines, level, class, race,
  speeds, factions, currencies and Statistics, lure off. `Prepare` adopts empty models, overrides the
  session log, resets the alerts and reads afresh (`:335-357`); `Restore` puts every store back
  (`:360-381`).
- **Providers:** `NumSkillLines`, `SkillLineInfo`, `PlayerLevel`, `PlayerName`, `PlayerClass`,
  `PlayerRace`, `WeaponEnchantInfo`, `InventoryTooltipData`, `UnitSpeed` and the tree reads
  (`:85-178`). **Deliver:** `H.HANDLERS` (`:185-194`), skipping rejected events (`:196-209`).
- **Refusal** (`:315-325`): stood down, test mode, combat, instance, group.
- **Scenario table:**

| Scenario | Label | Steps | Events fired | Clients |
|---|---|---|---|---|
| `fishingTrip` | "A fishing trip: skill-ups, a lure and a mount" | 12: #1 skill-up Fishing, #2 lure on, #3 skill-up Fishing, #4 skill-up Leatherworking, #5 mount (160%), #6 skill-up Guns, #7 skill-up Bows, #8 dismount, #9 lure off, #10 skill-up Skinning, #11 Stormwind +250, #12 Honor Points +150 | `CHAT_MSG_SKILL` (#1, 3, 4, 6, 7, 10), `UNIT_INVENTORY_CHANGED` and `SKILL_LINES_CHANGED` (#2, 9), `UNIT_AURA` and `hook:speedTick` (#5, 8), `UPDATE_FACTION` (#11), `CURRENCY_DISPLAY_UPDATE` (#12) | Forever (the only client) |

  Measured headless: all 12 steps play and the 13th answers `done`.
- **Surfaces onto it:** the `sim` verb (`settings/Slash.lua:55`), the launcher's Sim mode
  (`core/LauncherSetup.lua:61`), the Master-controls *Sim mode* checkbox (`settings/General.lua:50-53`),
  all three through `NS.ToggleSim` / `NS.Sim:RunVerb` (`modules/Simulator.lua:480-499`). No key binding.

### D. One-shot previews and showcases

- The skin picker's preview is test mode itself (`core/SkinSetup.lua:155-160`, skinning-§10).
- No showcase screen, no toast preview button, no `debug hold`.

### E. Sample people

- **The protagonist:** `Sim.Sample("forever")` row 1, *Samplehunter Mockstride* (`modules/Preview.lua:37-63`,
  fixture `sample = 1`, `defaults/Preview_Forever.lua:48`). The simulator's world is the same person
  (`modules/Simulator.lua:44`).
- **The alts:** rows 5 (*Mockshield Sampleforge*, Warrior), 3 (*Mockflame Samplewick*, Mage) and 2
  (*Sampleblade Mockvale*, Paladin) (`defaults/Preview_Forever.lua:168-183`), names and realms from the
  library (`modules/Preview.lua:44-51`).
- **No crowd** (`Sim.SampleCrowd` unused; four people are all the Alts tab needs).
- **No person literal** outside `tests/`: `tests/test_sample_names.lua:42-58` walks the shipped files and
  finds none. No real realm; the realms are `Samplerealm` and `Mockrealm`, carried in the store key only.
- **Library absent:** a nameless *Sample character* and no alts (`modules/Preview.lua:53-63`, `:203`).

### F. Suites

| Suite | What it asserts | Red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_preview.lua` (8 cases) | every block draws the sample; the bonuses (no Guns racial, the lure's timer); broker, summary, row tooltip read it; the Log and Alts; off restores every source; combat ends it; the people are `Sim.Sample`'s; no hand-kept people; the library-absent stand-in | yes: each reads the rendered entries or the sources |
| `tests/test_preview_trees.lua` (6) | the tree records in the panels' shapes; the three windows draw them (exact row text); the tree feeds' pins; the Alts record; the simulator's tree steps; the currency-cap alert state | yes |
| `tests/test_sample_names.lua` (2) | the matcher works; no `Sample*`/`Mock*` literal in shipped files | yes (falsified by its first case) |
| `tests/test_sim.lua` (11) | `Unwrapped()` empty (H2); stub parity (H9); the absent-library verb; the refusals leave Sim mode unticked (H5); test mode refuses during a session; a sim skill-up flashes and logs; the lure and the mount; a whole session byte-identical (H4); stand-down stops first (H6); one handler; combat stops it; the window's sim strip | yes |
| `tests/test_sim_start_panel.lua` (5) | every start route shows the step panel (#126) | yes |
| `tests/test_mainwindow.lua:27,38` | the window's strip; combat ends test mode | yes |
| `tests/test_window_chrome.lua:66,75,130,155` | the strips dock under the title bar (window, Journal, Main window style tooltip) | yes |
| `tests/test_round5.lua:206,234,258` | `/cl test` opens the windows and the three toasts; off puts them back; combat | yes |
| `tests/test_round6.lua:76,119,173,1042,1362,1382,1474` | the test toasts' look; the Journal's strip; the Classic tooltip's line; the Main window style's strip; the sample arrow | yes |
| `tests/test_round7.lua:62,767,780,792`, `tests/test_round9.lua:241` | the sample arrow's labels with TomTom and the arrow off | yes |
| `tests/test_m5_leftovers.lua:242`, `tests/test_pins.lua:217`, `tests/test_m5_review.lua:112` | the feeds' sample pins and weapon; a sample row cannot be pinned | yes |
| `tests/test_fb2_chrome.lua:221` | the summary names the sample with its class icon | yes |
| `tests/test_r5_journal.lua:360` | the sample Log's reputation and currency rows | yes |
| `tests/test_statistics.lua:293`, `tests/test_tree.lua:142` | test mode reads nothing of the live Statistics; folds go to a session store | yes |
| `tests/test_m5_seams.lua:161` | diagnostics report test mode's data | yes |
| `tests/test_skinsetup.lua:21` | the picker previews through test mode | yes |
| `tests/test_slash.lua:51`, `tests/test_schema.lua:23` | `/cl test` flips the mode; the Master-controls row exists | yes |

**Not covered by any case:** a detached or merged window's marker, the Journal's or the Main window
style's sim marker, a HUD marker on the toasts or the arrow, Reset all settings ending test mode, the
step panel's close mark during a session.

### G. Smoke rows

| ID | Client | What it runs | Results |
|---|---|---|---|
| SM-WIN-3 | Forever | `/cl test` amber band; combat ends it | no Result line (pre-Result format) |
| SM-LOAD-3 | Forever | first-run skin picker previews in test mode | no Result line |
| SM-TEST-1, -2, -3, -4, -5, -6, -12 | Forever | the sample everywhere; the toasts; the Journal strip; the arrow; the docked strips; the Alts names | no Result line |
| SM-TEST-7 .. -11 | Forever | window chrome (footer, title marks); test mode only incidental | no Result line |
| SM-SIM-1, -2 | Forever | the checkbox, the trip, the cyan strip; stop and refusals | no Result line |
| SM-SIM-3 | Forever | diagnostics in test and sim | `Result:` blank |
| SM-FB2-1, -2, -4 | Forever | every start route shows the panel; the sample names in test and sim | `Result:` blank |
| SM-PRE-1, -2, -3 | Forever | the tree windows, feeds and the trip's tree steps | `Result:` blank |
| SM-PIN-6, SM-OPT-12, SM-SKIN-5, SM-DISP-41, -47, -58, -63, SM-FB-5, SM-TIP-5, SM-R5-12, SM-R6-2 | Forever | test mode as a step inside another check | mixed; none signed off by this run |
| SM-10-1 | Forever | `/cl test`: Guns 105/110 with no bonus segment | PASS (owner-waived 2026-11-27) |

SM-TEST-1 (`docs/smoke-tests.md:704-708`) still says "Guns 105 +5", which the sample has not drawn since
GitHub issue #10 (`defaults/Preview_Forever.lua:75-76`; SM-10-1 and `tests/test_preview.lua:65` say no
bonus). Finding TS-9.

### H. Docs

- README usage (`README.md:32-34`) and its troubleshooting row (`:70`).
- `docs/scope.md:22-24`, `docs/slash-dispatch.md:18-19`, `docs/debug.md:9,47,53`.
- `docs/module-map.md:39,82-83` (the files) and `:126-129` (*Window chrome*, which names the windows that
  carry a strip: the main window, the Journal and the Main window style; the detached and merged windows
  are not among them).
- `docs/testing.md` lists the suites.

## 1.4 The client split

A `forever` addon: one column. Every id in the data was checked against WoW Forever's own DB2 at the
build the seed bundle pins (`1.60.1.71139`, `docs/seed-research/2026-11-29-forever/`), product `wowf`,
from wago.tools (clients-§10): `CurrencyTypes`, `Faction`, `Achievement`, `Achievement_Category`, fetched
into the session scratchpad.

| Data | Fixture | Forever 1.60.1.71139 | Verdict |
|---|---|---|---|
| Honor Points | id 1901, max 75,000, weekly 10,000, icon 1455894 | **no 1901**; Honor Points is **1792**, `MaxQty` 25,000, `MaxEarnablePerWeek` 0, `InventoryIconFileID` 0 | **wrong** (TS-7) |
| Darkmoon Prize Ticket | id 515, no cap, icon 134481 | 515, no cap, icon 134481 | ok |
| Factions 469, 47, 72, 54, 69, 169, 21, 369, 470, 909 | Alliance, Ironforge, Stormwind, Gnomeregan Exiles, Darnassus, Steamwheedle Cartel, Booty Bay, Gadgetzan, Ratchet, Darkmoon Faire | all present, same names | ok |
| Faction header "Other" | id 1169 | **no 1169**; no faction named *Other*; Darkmoon Faire (909) has parent 0 | **wrong** (TS-8) |
| Statistics categories 130, 140, 145, 141, 122 | Character, Wealth (in 130), Consumables (in 130), Combat, Deaths | same names and parents (a root's parent is 1, the Statistics root) | ok |
| Statistic 1532 "Times camped" | — | 1532 is *Highest Blacksmithing skill* (category 173); *Times camped* is **64222** (130) | **wrong** (TS-8) |
| Statistic 1533 "Talent tree respecs" | — | **no 1533**; *Talent tree respecs* is **1149** (130) | **wrong** (TS-8) |
| Statistic 1149 "Auctions posted" | — | 1149 is *Talent tree respecs*; *Auctions posted* is **329** (140) | **wrong** (TS-8) |
| Statistic 328, 346, 344, 60 | Total gold acquired, Beverages consumed, Bandages used, Total deaths | same names and categories | ok |
| Statistic 1197 "Total kills" under Combat (141) | — | 1197 *Total kills* is in **Kills (128)**, not Combat | **wrong parent** (TS-8) |
| Skill names (the fixture's `lines`) | catalog English names | every one resolves through `NS.SkillNameToKey` (measured headless) | ok |
| Level 22, weapon max 110, professions at 150 | — | 5 × level, Journeyman | ok |
| Lure *Shiny Bauble* +25, zones Loch Modan, Wetlands, Ironforge | — | not id data; names only | not checked offline: names |

Test mode draws every name from the fixture, so none of the wrong ids draws *Unknown* on screen today:
the harm is a sample that misstates Forever (a 75,000 Honor cap with a weekly cap Forever does not have),
pins and a simulated step keyed on an id the client has not got, and a Statistics tab the client cannot
show. The Honor Points icon is unresolved: the DB2 row carries icon 0, so the fixture's 1455894 needs an in
game read (a smoke row, TS-7).

## 1.5 Secret values and combat

- **Neither mode shows a combat-only state:** test mode ends on `PLAYER_REGEN_DISABLED` and refuses to
  start in combat (`core/CharacterLedger.lua:48-52,68-76`); a session stops on it and refuses in combat
  (`modules/Simulator.lua:319`, `core/CharacterLedger.lua:69`). No scenario step simulates a combat edge
  (no `PlayerInCombat` provider); none is needed, because nothing in the windows draws differently in
  combat except the secure overlays.
- **Secret values on Forever** (forever-quirks-§3, measured on this addon): `UnitStat` and the crit reads
  can answer a secret → `modules/StatData.lua:62,204-214` keeps the last plain value marked stale, which
  draws the same as a plain value. Covered with the kit's simulator: `tests/test_statdata.lua:290-293`.
  The aura reader's secret `expirationTime` → `modules/Bonuses.lua:37`, covered at
  `tests/test_bonuses.lua:376-380`. A secret bar width (`tests/test_bar.lua:154-157`), a secret facing for
  the arrow (`tests/test_round6.lua:1188-1271`), secret map positions and map ids
  (`tests/test_round5_followups.lua:227-438`), a secret merged-window size (`modules/Groups.lua:302`).
  Every combat path that receives a secret is driven with `Kit.secret`, none with plain numbers alone.
- **The combat transition:** test mode ending on combat (`tests/test_mainwindow.lua:38`,
  `tests/test_preview.lua:139`, `tests/test_round5.lua:258`), a session stopping on combat
  (`tests/test_sim.lua:193`), each display left on live data afterwards (the same cases assert the live
  sources back). In game: SM-WIN-3, SM-TEST-2, SM-TEST-4, SM-SIM-2.
- **Restriction model:** none beyond combat. The crafting rows' secure overlays queue in combat
  (`modules/SecureOverlay.lua`), covered by suites and SM-DISP-5/-6/-8, SM-CS-CL-1/-2; neither mode reaches
  them (a sample row's overlay is the live crafting button's, and combat ends test mode first).

## 1.7 The baseline

Run once, foreground, through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the scratchpad:

| Gate | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 216 files |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` (Forever only; `tests/client_pin.lua` pins it) | 1225 passed, 0 failed, 1 skipped (1226) |
| `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 35 passed |

Green. Phase 2 can measure what it changes.
