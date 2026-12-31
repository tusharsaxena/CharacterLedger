# Ka0s Character Ledger: debug coverage, inventory, 2026-12-31

- **Standard:** v2.153.1
- **Evaluated:** 0cfd168f9a43a09db39c547e6e7aae112106c19f
- **Clients:** WoW Forever only (roster). No code for another client was checked.
- **LibKa0s:** v1.151.0, read from the vendored files.
- **Earlier bundles:** none.
- **Commit gate:** Forever 1480 passed, 0 failed, 1 skipped; luacheck 0 warnings, 0 errors in 241 files; the seed tool's tests
  passed.

## Flows and decision points

| Flow | Class | Where | Trace today |
|---|---|---|---|
| Login, enable, session summary | main | `core/CharacterLedger.lua:165` | Library `[Init]` and `[Launcher]` |
| Schema migration | main | `core/Database.lua:388` | `[Migrate]`, held until logging is on |
| Stand-down and stand-up | main | `core/LifecycleSetup.lua:72` | Library `[Lifecycle]`; `[Bus]` for a rejected event (DC-1) |
| Profile switched, copied, reset | main | `core/CharacterLedger.lua:212` | `[Set]`, one line each |
| Setting written or refused | main | `settings/Schema.lua:203` | Library `[Set]`, `[Cmd]`, `[Cfg]`; lists and colors print no value (DC-10) |
| Skill list read | main | `modules/SkillData.lua:231` | `[Skills]` counts on every scan (DC-17) |
| Skill-up noticed and stored | main | `modules/SkillData.lua:238` | None that names the skill (DC-2) |
| Reputation or currency change noticed and stored | main | `modules/RepData.lua:160` | None (DC-3) |
| Full list read: done, partial, held | main | `modules/RepData.lua:187` | `[Reps]`, `[Currencies]` when it ran (DC-1, DC-17); held is silent (DC-4) |
| This character saved for the Alts tab | main | `modules/Alts.lua:144` | None (DC-5) |
| Log cleared or trimmed, character forgotten, new session | main | `modules/Journal.lua:1356` | None (DC-6) |
| Pins and hand-set specializations | main | `modules/Pins.lua:140` | `[Click]` for the row menu only (DC-7) |
| Windows and the Journal drawn | main | `modules/Window.lua:981` | `[TIMING]` on an opening (DC-8); `[Set] relayout` (DC-18) |
| Alerts: shown, or not | main | `modules/Alerts.lua:165` | `[Alerts]` when one shows (DC-9) |
| Sections detached, docked, merged, split, resized | minor | `modules/Groups.lua:422` | `[Layout]` (DC-1) |
| Clicks on marks, folds, hidden rows restored | minor | `modules/Interact.lua:135` | `[Click]` (DC-1, DC-19); a refusal is chat only (DC-11) |
| Work held for combat, and its flush | minor | `modules/SecureOverlay.lua:74` | `[Combat]` when queued (DC-11) |
| Waypoints, the arrow, the trainer popup | minor | `modules/Waypoints.lua:153` | `[Arrow]` for a failure; `[TIMING]` for the popup (DC-12) |
| Stats and gear or buff bonuses | minor | `modules/StatData.lua:283` | `[Bonus]` when the sum is off (DC-21); hidden values silent (DC-13) |
| Statistics read | minor | `modules/StatisticsData.lua:296` | `[Statistics]` for the category tree, `[TIMING]` for the stepped read |
| Broker feeds | minor | `modules/Broker.lua:669` | One line that never lands (DC-14); a caught error is silent (DC-15) |
| Test mode on, off, refused, ended by combat | minor | `core/CharacterLedger.lua:79` | `[Test]` (DC-20) |
| Simulation started, stepped, stopped | minor | `modules/Simulator.lua:480` | Library `[Sim]` |
| Probe | minor | `modules/Probe.lua:203` | `[Probe]` |

Closing a window writes no line, and none is proposed: the report says which windows show.

## The addon's debug lines

| Where | Tag | What it writes |
|---|---|---|
| `core/Bus.lua:51` | `[Bus]` | events rejected on stand-up |
| `core/Database.lua:388` | `[Migrate]` | old and new schema version |
| `core/CharacterLedger.lua:79`, `:84`, `:99`, `:112` | `[Test]` | refused, on, off, ended by combat |
| `core/CharacterLedger.lua:212`, `:216`, `:220` | `[Set]` | profile switched, copied, reset |
| `modules/Alerts.lua:160` | `[Alerts]` | the key of an alert shown |
| `modules/Blocks.lua:436`, `:996` | `[Click]`, `[Set]` | hidden rows restored; windows drawn again |
| `modules/Bonuses.lua:309` | `[Bonus]` | more bonus found than the skill has |
| `modules/Broker.lua:684` | `[Broker]` | broker library absent |
| `modules/BrokerFolds.lua:42`, `modules/Tree.lua:101` | `[Click]` | a fold opened or closed |
| `modules/CurrencyData.lua:182`, `modules/RepData.lua:192` | `[Currencies]`, `[Reps]` | a full read: rows, and why it was partial |
| `modules/Groups.lua:422`, `:468`, `:484`, `:711` | `[Layout]` | merged, split, unmerged, resized |
| `modules/GroupsSnap.lua:367`, `modules/SubBlocks.lua:153`, `:164` | `[Layout]` | a drop; a sub-category detached or docked |
| `modules/Interact.lua:79`, `:112`, `:146` to `:150` | `[Click]` | the Skills tab; no profession window; no button armed |
| `modules/Pins.lua:146`, `:152` | `[Click]` | unpinned, pinned |
| `modules/Preview.lua:404` | `[Test]` | sample data on or off |
| `modules/Probe.lua:203` | `[Probe]` | lines and headers seen |
| `modules/SecureOverlay.lua:81` | `[Combat]` | an action queued |
| `modules/SecureOverlay.lua:164`, `:206`, `:215`, `:249` | `[Click]` | a crafting or panel button's press, release and cast |
| `modules/SkillData.lua:240` | `[Skills]` | lines and rows of a scan |
| `modules/StatisticsData.lua:296` | `[Statistics]` | categories in the tree |
| `modules/WaypointArrow.lua:330` | `[Arrow]` | test mode has no trainer to show |

## Lines the library writes for the addon

| Line | Turned on by |
|---|---|
| `[Set]` a setting written | `settings/Schema.lua:203` |
| `[Cmd]` a refused command | `settings/Slash.lua:159` |
| `[Cfg]` settings panel | `settings/OptionsSetup.lua:274` |
| `[Launcher]` | `core/LauncherSetup.lua:79` |
| `[Lifecycle]` | `core/LifecycleSetup.lua:72` |
| `[Alerts]` toast queued, shown, expired | `modules/Alerts.lua:527` |
| `[Sim]` | `modules/Simulator.lua:480`, `core/SimSetup.lua:37` |
| `[Arrow]` | `modules/WaypointArrow.lua:222` |
| `[TIMING]` | `modules/OpenTimers.lua:32`, `modules/StatisticsData.lua:358` |

`docs/debug.md` does not list `[TIMING]`. A fix that touches that page should add it.

## Diagnostics sections

Eleven, in `modules/Diagnostics.lua`: identity, settings, state, skin, model, probe, bonuses, layout, sim, rejected, timing. DC-16
names what they leave out. The missing APIs in the probe section are left alone: they tell one client build from the next.
