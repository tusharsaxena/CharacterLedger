# Test and sim mode re-look, 2026-12-09: coverage and the standards check

One table for the whole addon, by surface. Rows are 01's features and states; columns are the data
sources 01 found. Forever is the one client, so there is one column per source.

- **Test mode**: the one data set, `NS.Preview_Forever` (`T`), through `NS.Preview`.
- **Unlock**: not a preview in this addon (01, B), so every cell is `n/a` and the column is left out.
- **fishingTrip**: the one scenario, step numbers as 01 lists them (`S:#n`).
- **Picker**: the skin picker's preview is test mode, so a `T` row is also a `P` row; the column is left
  out and a picker-only row is marked in the Test mode column.
- **Suites** (`K:<file>:<line>`) and **Smoke** (`M:<ID>`).

**Class** is the row's coverage for the totals: *Shown* (a `T`, `S` or `P` reaches it), *K only*, *Gap*
(`—`), *n/a*.

## The matrix

| # | Row (surface · state) | Test mode | fishingTrip | Suites | Smoke | Class |
|---|---|---|---|---|---|---|
| 1 | W1 · a family window drawing data (all six) | T | S:#1-#12 (the four windows the trip feeds) | K:test_preview:36, K:test_preview_trees:88 | M:SM-TEST-1, M:SM-PRE-1 | Shown |
| 2 | W1 · the test-mode marker under the title bar | T | — | K:test_window_chrome:66, K:test_mainwindow:27 | M:SM-TEST-6, M:SM-WIN-3 | Shown |
| 3 | W1 · the sim marker under the title bar | n/a | S:#1 onward | K:test_sim:201 | M:SM-SIM-1 | Shown |
| 4 | W1 · summary strip: class icon, sample name, level line | T | S (the world's level, class, race) | K:test_fb2_chrome:221, K:test_preview:79 | M:SM-TEST-1 | Shown |
| 5 | W1 · summary strip: session gains and next alert | T (+14) | S:#1 | K:test_preview:79 | M:SM-TEST-1 | Shown |
| 6 | W1 · bonus legend footer | T | S:#2 | K (window chrome cases) | M:SM-TEST-7 | Shown |
| 7 | W1 · overflow: a window past its max height scrolls | T (Character Stats: 29 rows and 4 headers past the 560 px default) | — | K (window size cases) | — | Shown |
| 8 | W1 · empty: "No skills / stats / reputations / currencies / statistics to show yet." | — | — | K (window and model cases) | — | K only |
| 9 | W2 · skill row, learned, below cap | T | S:#1,#3,#4,#6,#7,#10 | K:test_preview:36 | M:SM-TEST-1 | Shown |
| 10 | W2 · skill row, unlearned (Show unlearned on) | T (Fist Weapons, Polearms, Thrown, Riding) | — | K:test_preview:36 | M:SM-TEST-1 | Shown |
| 11 | W2 · skill row **at its cap** (full bar, the `atCap` filter, the next-rank hint) | — (no sample row at its cap; the `atCap` filter draws "No rows match this filter.") | — | K (Blocks filter cases on live fixtures) | — | K only |
| 12 | W2 · every category: Primary, Secondary, Weapon, Other | T | S | K:test_preview:36 | M:SM-TEST-1 | Shown |
| 13 | W2 · temporary bonus segment and its timer | T (Fishing lure, 4:12) | S:#2, #9 | K:test_preview:65, K:test_sim:122 | M:SM-DISP-2, M:SM-SIM-1 | Shown |
| 14 | W2 · **permanent bonus segment** (item, racial, Other) and the legend's permanent swatch in use | — (`modules/Preview.lua:157-164` builds every candidate as `temp`) | — | K:test_bonuses (live fixtures) | — | K only |
| 15 | W2 · a bonus timer expiring | T (the lure runs out 252 s after the toggle) | S:#9 (lure off) | K:test_bonuses | — | Shown |
| 16 | W2 · unknown skill line (`other:`, the question-mark icon) | — | — | K:test_skilldata | — | K only |
| 17 | W2 · stat row, every group | T | S:#5, #8 (Speed) | K:test_preview:36 | M:SM-TEST-1 | Shown |
| 18 | W2 · stat at zero, the `nonZero` filter | T (spell damage, parry, resists 0) | — | K | — | Shown |
| 19 | W2 · stat thresholds (markers on the window) | T (with Markers on) | — | K | — | Shown |
| 20 | W2 · reputation bar, reactions 4 to 7 (Neutral to Revered) | T | S:#11 | K:test_preview_trees:88 | M:SM-PRE-1 | Shown |
| 21 | W2 · **reputation at Hated, Hostile or Unfriendly; at Exalted** | — | — | K:test_reputations (live fixtures) | — | K only |
| 22 | W2 · a reputation sub-header with its own bar (`withRep`) | — (the fixture supports it, none is set) | — | K:test_reputations | — | K only |
| 23 | W2 · currency with a cap, below it | T (Honor Points) | S:#12 | K:test_preview_trees:88 | M:SM-PRE-1 | Shown |
| 24 | W2 · **currency at its cap** | — | — | K:test_currencies:234 | — | K only |
| 25 | W2 · currency with no cap | T (Darkmoon Prize Ticket) | — | K:test_preview_trees:88 | M:SM-PRE-1 | Shown |
| 26 | W2 · a weekly-capped currency | T (Honor Points' weekly 10,000) | — | K | — | n/a (Forever has no weekly-capped currency: `MaxEarnablePerWeek` is 0 on every `CurrencyTypes` row; the sample draws a state the client cannot reach, TS-7) |
| 27 | W2 · statistics: nested, folded, a zero drawn `--` | T | — | K:test_preview_trees:67,88 | M:SM-PRE-1 | Shown |
| 28 | W2 · block header marks: sort, filter, collapse, detach | T | — | K (Blocks cases) | M (SM-DISP rows) | Shown |
| 29 | W2 · tree folds in test mode go to a session store | T | — | K:test_tree:142 | M:SM-PRE-1 | Shown |
| 30 | W3 · a detached block drawing data | T | S | K:test_r5_subdetach, K:test_round5_style | M:SM-TEST-1 | Shown |
| 31 | W3 · **a detached window's test marker** | — (no strip, `modules/Detached.lua`) | n/a | — | — | Gap |
| 32 | W3 · **a detached window's sim marker** | n/a | — | — | — | Gap |
| 33 | W3 · **a merged window's test and sim markers** | — (`modules/Groups.lua`) | — | — | — | Gap |
| 34 | W3 · **a marker with Title band On hover or Never** (the header hidden, the body showing) | — | — | — | — | Gap |
| 35 | W4 · Log tab: skill-up, reputation and currency rows, a spend, a standing crossed | T (18 rows) | S:#1,#3,#4,#6,#7,#10,#11,#12 | K:test_preview:95, K:test_r5_journal:360 | M:SM-R5-12, M:SM-PRE-3 | Shown |
| 36 | W4 · Log ETA | T | S | K:test_preview:95 | M:SM-TEST-1 | Shown |
| 37 | W4 · **Log range picks that differ** (1d, 3d, 7d, 30d against all) | — (every sample row is under 2 h old) | — | K (Journal range cases on live fixtures) | — | K only |
| 38 | W4 · Log column filters and Clear filters | T | — | K | M:SM-R6-2 | Shown |
| 39 | W4 · empty Log ("Nothing logged yet.") and no filter match | — | — | K:test_journal | — | K only |
| 40 | W4 · Alts tab: four characters, this one first, Samplerealm and Mockrealm | T | n/a (the session stands alts aside, H4) | K:test_preview:109,150 | M:SM-TEST-12 | Shown |
| 41 | W4 · Alts tab: an alt with no stats (a dash), the tree sub-tabs | T | — | K:test_preview_trees:148 | M:SM-PRE-2 | Shown |
| 42 | W4 · Alts tab empty ("No characters recorded yet.") | — | — | K:test_journal | — | K only |
| 43 | W4 · the Journal's test marker | T | — | K:test_round6:119, K:test_window_chrome:130 | M:SM-TEST-3 | Shown |
| 44 | W4 · **the Journal's sim marker** | n/a | — (no sim strip, `modules/Journal.lua:1109-1120`) | — | — | Gap |
| 45 | W5 · the six feeds' text and one pin each | T | S | K:test_m5_leftovers:242, K:test_preview_trees:121 | M:SM-PIN-6, M:SM-PRE-2 | Shown |
| 46 | W5 · **a feed with several pins** (`{pinned}` joining, `{pinned1}`..`{pinned5}`) | — (one pin per feed, `modules/Preview.lua:217-222`) | — | K:test_pins | — | K only |
| 47 | W5 · the skill-up flash | n/a | S:#1,#3,#4,#6,#7,#10 | K:test_sim:102 | M:SM-SIM-1 | Shown |
| 48 | W5 · a feed with nothing pinned (reads its family's short name) | — | — | K:test_pins | — | K only |
| 49 | W6 · Classic tooltip, the sample, its test line | T | S | K:test_round6:173 | M:SM-TEST-3 | Shown |
| 50 | W6 · Main window style tooltip, the sample, its test strip | T | S | K:test_round6:1042, K:test_window_chrome:155 | M:SM-TEST-6 | Shown |
| 51 | W6 · **Main window style tooltip's sim marker** | n/a | — (no sim strip, `modules/BrokerPanel.lua:220-232,381`) | — | — | Gap |
| 52 | W6 · Classic tooltip's sim line | n/a | — | — | — | Gap |
| 53 | W7 · row tooltip: rank, breakdown, log, ETA, helper lines | T | S | K:test_preview:79 | M:SM-TIP-5 | Shown |
| 54 | W8 · trainer popup from a sample row | T | — | K:test_trainers | M:SM-DISP-41 | Shown |
| 55 | W9 · cap toast (next rank, trainer) | T (Leatherworking at 150) | — | K:test_round5:206 | M:SM-TEST-2 | Shown |
| 56 | W9 · weapon-gap toast | T (Daggers) | — | K:test_round5:206 | M:SM-TEST-2 | Shown |
| 57 | W9 · skill-up toast | T (Bows) | S:#1,#3,#4,#6,#7,#10 | K:test_round5:206, K:test_alerts:243 | M:SM-TEST-2 | Shown |
| 58 | W9 · currency cap toast | — | — | K:test_currencies:234 | — | K only |
| 59 | W9 · **the toasts' test marker** | — (`modules/Alerts.lua:262-313`) | n/a | — | — | Gap |
| 60 | W10 · the sample arrow, its labels (arrow off, TomTom) | T | n/a | K:test_round6:1362, K:test_round7:767-792 | M:SM-TEST-4, M:SM-FB-5 | Shown |
| 61 | W10 · **the arrow's test marker** (the label is the trainer's name by default) | — (`modules/WaypointArrow.lua:304-311`) | n/a | — | — | Gap |
| 62 | W11 · the step panel on every start route | n/a | S | K:test_sim_start_panel (5 cases) | M:SM-FB2-1, M:SM-FB2-2 | Shown |
| 63 | W11 · **the step panel stays while a session runs with no window shown** | n/a | — (its close mark and Escape close it) | — | — | Gap |
| 64 | W12 · refusals and stop lines | n/a | S | K:test_sim:75,94,165,193 | M:SM-SIM-2 | Shown |
| 65 | W13 · launcher Test mode and Sim mode entries | T | S | K:test_sim:175, K:test_sim_start_panel:74 | M:SM-FB2-2 | Shown |
| 66 | Mode · locked and unlocked under test mode (re-locking does not end it) | T | — | K | — | Shown |
| 67 | Mode · test mode refused while stood down; the stand-down ends it | — | — | K:test_disabled | M:SM-OFF-1 | K only |
| 68 | Mode · **Reset all settings ends test mode** | — | — | — | — | Gap |
| 69 | Mode · Reset all settings stops a session and hides the panel | n/a | — | — (measured in this run's probe; no case) | — | Gap |
| 70 | Mode · every skin, through the picker | T (the picker previews in test mode) | — | K:test_skinsetup:21 | M:SM-SKIN-5, M:SM-LOAD-3 | Shown |
| 71 | Combat · test mode ends on combat start | — | — | K:test_mainwindow:38, K:test_preview:139, K:test_round5:258 | M:SM-WIN-3 | K only |
| 72 | Combat · a session stops on combat | n/a | — | K:test_sim:193 | M:SM-SIM-2 | K only |
| 73 | Combat · secret stat reads keep the last plain value | n/a | — | K:test_statdata:290 (Kit.secret) | — | K only |
| 74 | Combat · secret aura expiry, bar width, arrow facing, map reads | n/a | — | K:test_bonuses:376, K:test_bar:154, K:test_round6:1188, K:test_round5_followups:227-438 (Kit.secret) | — | K only |
| 75 | Client · a Forever-only feature | n/a (no per-client feature: the addon is Forever-only) | n/a | — | — | n/a |

## Totals

Counted from the Class column (`awk` over the table's rows, 2026-12-09). Forever is the one client.

| Class | Rows | Which |
|---|---|---|
| Shown (`T`, `S` or `P`) | 43 | the rest |
| K only | 18 | 8, 11, 14, 16, 21, 22, 24, 37, 39, 42, 46, 48, 58, 67, 71, 72, 73, 74 (71 to 74 are combat states, which no mode can show by rule: `K` is their ceiling, 1.5) |
| Gap (`—`) | 12 | 31, 32, 33, 34, 44, 51, 52, 59, 61, 63, 68, 69 |
| n/a | 2 | 26, 75 |
| **All** | **75** | |

## Event-driven features with no scenario step

| # | Feature | A step that would exercise it, or why a scenario cannot |
|---|---|---|
| E3 | A skill reaches its cap: the cap toast, its chat line and the trainer | A skill-up on a skill one point below its cap (`H.NewWorld` sets the world's Cooking to 149/150, as it already resets the lure, then a `skillUp("cooking")` step), TS-15. Test mode shows the toast already (row 55); the step shows the live path. |
| E4 | A weapon falls behind a raised cap: the gap toast | Needs a level-up (the weapon cap is 5 × level): a `level` step raising the world's level fires the cap change. Cheap in the world, but a level step also moves every weapon max; left for the owner (TS-17). |
| E6 | A skill buff goes on or off | The lure already shows a temporary bonus through `UNIT_AURA`'s neighbor; a buff step would add a second source of the same segment. Not worth a step. |
| E8 | A skill is trained (a new learned line) | A `train` step turning Fist Weapons from unlearned to 1/110 with `SKILL_LINES_CHANGED`. P3 (TS-17). |
| E9 | The equipped weapon changes | The world has no equipment model; the weapon block's equipped marker reads the live gear. A step would need a new provider. P3 (TS-17). |
| E10 | A reputation crosses a standing | Step #11 raises Stormwind by 250 from 12,672 and crosses nothing. Raising the amount to cross Honored → Revered (to 21,000) shows the crossing row and the bar's reset. P3 (TS-17). |
| E11 | A currency reaches its cap | Off by default (`alerts.currencyCap`); a step to the cap shows the bar full and, with the alert on, the toast. P3 (TS-17). |
| E12 | A statistic changes | The world's Statistics tab is static; `CRITERIA_UPDATE` is read only while a category is open. P3 (TS-17). |
| E13 | An alt snapshot is written | Cannot: the session stands the alt store aside so nothing is saved (H4, `modules/Simulator.lua:13-15`). |
| E14 | A stat changes | Steps #5 and #8 move Speed; no other stat moves. Enough. |
| E15 | Combat starts | Cannot: a simulation stops on combat by rule (preview-mode). |

## The standards check (v2.128.0)

### preview-mode, the test mode

| Rule | Evidence | Verdict |
|---|---|---|
| Ships a test mode, the *Test mode* row in Master controls (options-ui-§15; anti-pattern #80) | `settings/General.lua:41-56`, `:93-97` | compliant |
| Session-only, on until turned off, independent of the lock | `core/State.lua:9`; nothing in `NS.MasterReactions.locked` touches it (`settings/General.lua:68-72`) | compliant |
| Ended by combat, refused in it | `core/CharacterLedger.lua:48-52`, `:68-76` | compliant |
| **Ended by Reset all settings** (preview-mode: "ends only by its own switch, by combat start, or by *Reset all settings*"; options-ui-§15: "ended by *Reset all settings* (the row declares `default = false`)") | the composed row has no `default` (`libs/LibKa0s/OptionsComposeMaster.lua:149-158`); measured: on → `RestoreAllDefaults` → picker closed → still on | **finding TS-1** |
| The launcher's Test mode entry drives the same handler, grayed while disabled (launcher-§2) | `core/LauncherSetup.lua:58` | compliant |
| The skin picker enters test mode and puts it back (skinning-§10) | `core/SkinSetup.lua:155-160`, `tests/test_skinsetup.lua:21` | compliant |
| Same render path as live data | `modules/Preview.lua:1-19`, `:301-312` | compliant |
| A marker on every display drawing placeholder data, in every layout (anti-pattern #97) | the six windows, the Journal, the Main window style tooltip: strips; the Classic tooltip: its line. **Detached and merged windows, the toasts and the arrow: none** | **findings TS-2, TS-5** |
| In a window or a HUD display the marker is the library's `TestStrip`, docked (*Where the strip sits*, v2.110.0; anti-pattern #118) | `modules/Window.lua:429-446`, `modules/Journal.lua:1111-1120`, `modules/BrokerPanel.lua:224-232`, each `dock = "title"`, none anchored by hand | compliant where present |
| One marker per mode on screen | `modules/Window.lua:716-719`: the title word only without a strip | compliant |

### preview-mode, the simulator

| Rule | Evidence | Verdict |
|---|---|---|
| On `LibKa0s-Sim-1.0` (library-stack-§7; anti-pattern #47) | `modules/Simulator.lua:26`, `:449-455` | compliant |
| Every simulated read and outward action through `NS.Compat`; the seam straight after the compat family; `Unwrapped()` empty in a suite (H1, H2) | `CharacterLedger.toc:60-62`, `core/SimSetup.lua:33`, `tests/test_sim.lua:49-56` | compliant |
| The refusals: stood down, test mode, combat, instance, group, each leaving the box unticked (H5) | `modules/Simulator.lua:315-325`, `tests/test_sim.lua:75` | compliant |
| Test mode refuses while a session runs | `core/CharacterLedger.lua:53-57`, `tests/test_sim.lua:94` | compliant |
| Sends nothing, acts on no real player, writes no SavedVariables (H4) | the three header toggles guarded (`core/SimSetup.lua:13-19`); `tests/test_sim.lua:144` byte-identical | compliant |
| A clean stop (`OnStop`, `sim:After`) | `modules/Simulator.lua:360-381`, `:452` | compliant |
| **The step panel marks the session for its whole length: a host whose session no window strip marks builds it with `close = false`** | the session runs with every window closed (`H.Prepare` opens none, `modules/Simulator.lua:335-357`) and the panel keeps its close mark and its Escape close (`:440-445`, no `close`; Sim 7's `d.panel.close`, vendored) | **finding TS-6** |
| Every window and HUD display drawing simulated data carries the cyan strip (from the re-vendor of v1.103.0) | the six windows: yes (`modules/Window.lua:437-446`). **The Journal (its Log is the session's), the Main window style tooltip, the detached and merged windows: no** | **findings TS-2, TS-3, TS-4** |
| The step panel on every start (anti-pattern #126, from v1.113.0) | `tests/test_sim_start_panel.lua` (five routes) | compliant |
| Three surfaces onto one handler and the Master-controls *Sim mode* checkbox, no key binding (anti-pattern #112) | `settings/Slash.lua:55`, `core/LauncherSetup.lua:61`, `settings/General.lua:50-53`, `modules/Simulator.lua:480-499` | compliant |
| Host members off the library instance (C.4) | `NS.SimHost`, `modules/Simulator.lua:22-23` | compliant |
| Diagnostics `sim` section and a `Sim` debug tag (H8) | `modules/Diagnostics.lua:208`, `modules/Simulator.lua:439` | compliant |
| The degradation stub with surface parity (H9) | `modules/Simulator.lua:387-410`, `tests/test_sim.lua:58` | compliant |

### preview-mode, the sample characters

| Rule | Evidence | Verdict |
|---|---|---|
| 1. `Sample`/`Mock` names | every person is a `Sim.Sample("forever")` row | compliant |
| 2. Fixed fictional realms | `Samplerealm`, `Mockrealm`, carried only in the store key | compliant |
| 3. Forever's shape: `First Surname`, no realm in the identity, a Forever class | `modules/Preview.lua:44-51` (`fullName`), Hunter, Warrior, Mage, Paladin | compliant |
| 4. A pet only on a Hunter or Warlock | no pet drawn | compliant |
| 5. Names never localized | names come from the library; only the fixture's skill, race and class labels go through `NS.L` | compliant |
| 6. Every name from the library, no list of the addon's own (anti-pattern #128, from v1.113.0) | `modules/Preview.lua:37-40`; `tests/test_sample_names.lua:42` asserts no literal | compliant |
| A library-absent load draws no named person of its own | `modules/Preview.lua:53-63`, `tests/test_preview.lua:183` | compliant |

### preview-mode, *Kept current at every release*

- **Coverage:** 1.3. Twelve rows have no source at all, every one a marker or a lifetime rule; eighteen
  rows are reached only by a suite, four of them combat states no mode can show.
- **Currency:** 1.4. Honor Points' id and caps, the *Other* reputation header and four of the eight
  statistic ids are wrong for Forever (TS-7, TS-8). The season content does not apply (Forever has no
  Mythic+ season); the level and skill ranges fit level 22.
- **Fidelity:** every fixture field is read by a renderer (`meta` is documentation); no step sets an option
  or drives a control; the scenario plays all 12 steps headless. One smoke row (SM-TEST-1) describes a Guns
  bonus the data dropped in GitHub issue #10 (TS-9).

### Neighbors

| Section | Evidence | Verdict |
|---|---|---|
| slash-commands-§3, -§7: the `test` and `sim` rows, refused while disabled | `settings/Slash.lua:53-55`, `docs/slash-dispatch.md:18-19` | compliant |
| events-frames-taint-§11: nothing sent under either mode | the toasts and alert lines print locally; the arrow's Share opens the chat box and sends nothing (`locales/enUS.lua:884`) | compliant |
| localization: strip and step labels through `NS.L`, names never | `locales/enUS.lua:19,672`, `locales/enUS_Windows.lua:99-100`; names from the library | compliant; the strip's wording names "skills" on windows that show none (TS-18) |
| savedvariables: session-only stores | `NS.State`, the Preview file-local, the session log override | compliant |
| testing-§5: the case inventory and badge | unchanged in Phase 1 | n/a |
| automated-tests-§5, documentation-§3: where the re-look is recorded | this bundle; `docs/test-sim/` is registered in `## Documentation map` in Phase 2b | owed in 2b |
| options-ui-§15: *Sim mode* ended by Reset all settings | measured: a running session stops and the panel hides | compliant (no case, TS-1 adds one) |
