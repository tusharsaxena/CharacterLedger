# Ka0s Character Ledger: debug coverage, inventory, 2026-12-31, third run

- **Standard:** v2.154.0
- **Evaluated:** e404c314a90e8b8023868a38a2833b268a90f645
- **Clients:** WoW Forever only (roster). No code for another client was checked.
- **LibKa0s:** v1.152.0, read from the vendored files.
- **Earlier bundles:** `docs/debug-coverage/2026-12-31/` (21 rows) and `docs/debug-coverage/2026-12-31-2/` (one row), all built
  and closed.
- **Commit gate:** Forever 1520 passed, 0 failed, 1 skipped, serial and with 4 jobs; luacheck 0 warnings, 0 errors in 242 files;
  the seed tool's 40 tests passed; `tests/perf.lua` 63 checks, 0 over; no function above CCN 15.

This run follows the second run's one fix. It read the Lua that changed since that run, looked at every `pcall` the addon owns again,
and checked each `file:line` below. The changed code is the row tooltip's switches after a stand-up, a block that is fading out no
longer being a merge target, the sample Rogue in test mode, two trainers, and the stat line itself. None of it adds a flow without a
trace.

## Flows and decision points

| Flow | Class | Where | Trace |
|---|---|---|---|
| Login, enable, session summary | main | `core/DebugLogSetup.lua:118` | Library `[Init]` and `[Launcher]` |
| Schema migration | main | `core/Database.lua:388` | `[Migrate]`, held until logging is on |
| Stand-down and stand-up | main | `core/CharacterLedger.lua:132`, `:158` | Library `[Lifecycle]`; `[Bus]` for a rejected event |
| Profile switched, copied, reset | main | `core/CharacterLedger.lua:214` | `[Set]`, one line each |
| Setting written or refused | main | `settings/Schema.lua:217` | Library `[Set]`, with a list's or a color's values; `[Cmd]`, `[Cfg]` |
| Skill list read | main | `modules/SkillData.lua:253` | `[Skills]`: counts when they change, or an empty list |
| Skill-up noticed and stored | main | `modules/SkillData.lua:240` | `[Skills] up:`, both ranks, and whether the Journal has it |
| Reputation or currency change noticed and stored | main | `modules/SharedList.lua:115` | `[Reps]`, `[Currencies]` changed. The store refuses none of them |
| Full list read: done, partial, held | main | `modules/SharedList.lua:95`, `:107` | `[Reps]`, `[Currencies]`, with the reason |
| This character saved for the Alts tab | main | `modules/Alts.lua:159` | `[Alts]`: saved with counts, or not saved and why |
| Log cleared or trimmed, character forgotten, new session | main | `modules/Journal.lua:1364`, `modules/SessionLog.lua:120` | `[Journal]`, one line each |
| Pins and hand-set specializations | main | `modules/Pins.lua:140`, `modules/Specs.lua:309` | `[Click]`, `[Set]`, refusals with a reason |
| Windows and the Journal drawn | main | `modules/Window.lua:1009`, `modules/JournalFilters.lua:108` | `[Window]`, `[Journal]` on change; `[TIMING]` on an opening |
| Alerts: shown, or not | main | `modules/Alerts.lua:172` | `[Alerts]`; the reason once per skill and session |
| Sections detached, docked, merged, split, resized | minor | `modules/Groups.lua:422` | `[Layout]` |
| Clicks on marks, folds, hidden rows restored | minor | `modules/Interact.lua:296` | `[Click]`, a refusal with its reason |
| Work held for combat, and its flush | minor | `modules/SecureOverlay.lua:81`, `:513` | `[Combat]` when queued and when run |
| Waypoints, the arrow, the trainer popup | minor | `modules/Waypoints.lua:166`, `modules/WaypointArrow.lua:452` | `[Waypoint]`, `[Trainers]`, `[Arrow]` |
| Stats and gear or buff bonuses | minor | `modules/StatData.lua:222` | `[Stats]`, `[Bonus]` when the game hides them; `[Stats]` for a stat function that raises |
| Statistics read | minor | `modules/StatisticsData.lua:296` | `[Statistics]`, `[TIMING]` |
| Broker feeds | minor | `modules/Broker.lua:684`, `modules/Template.lua:123` | `[Broker]`: the library missing, a token that raised |
| Test mode on, off, refused, ended by combat | minor | `core/CharacterLedger.lua:79` | `[Test]` |
| Simulation started, stepped, stopped | minor | `modules/Simulator.lua:545` | Library `[Sim]` |
| Probe | minor | `modules/Probe.lua:203` | `[Probe]` |

Closing a window writes no line, and none is proposed: the report says which windows show.

## The addon's debug lines

`docs/debug.md` lists every tag with what it writes. What changed since the first run's table:

| Where | Tag | What it writes |
|---|---|---|
| `modules/SkillData.lua:240`, `:246`, `:249` | `[Skills]` | what rose; an empty list; the counts, on change |
| `modules/SharedList.lua:98`, `:101`, `:109`, `:124` | `[Reps]`, `[Currencies]` | a full read, a partial one, one that waits, what changed |
| `modules/Alts.lua:151`, `:155` | `[Alts]` | saved with counts; not saved |
| `modules/SessionLog.lua:120`, `:305`, `modules/Journal.lua:1360`, `:1366`, `:1397`, `modules/JournalFilters.lua:111`, `:116` | `[Journal]` | trimmed, new session, cleared, forgotten; what a tab lists |
| `modules/Window.lua:103`, `:112`, `modules/Blocks.lua:988` | `[Window]` | what a window shows; a changed layout |
| `modules/Alerts.lua:176` | `[Alerts]` | why an alert did not show |
| `modules/Pins.lua:151`, `:166`, `:177`, `modules/Specs.lua:312`, `:314`, `:330`, `:340` | `[Set]` | pins refused, removed, moved; specializations |
| `modules/Interact.lua:94`, `:128`, `:157` | `[Click]` | a refused click |
| `modules/SecureOverlay.lua:191`, `:209`, `:513` | `[Click]`, `[Combat]` | one line a click; what ran after combat |
| `modules/Waypoints.lua:160`, `modules/WaypointArrow.lua:452` | `[Waypoint]` | who shows it or why it went to chat; why the arrow went |
| `modules/TrainerPopup.lua:801` | `[Trainers]` | no trainer recorded |
| `modules/StatData.lua:216`, `:293`, `:295` | `[Stats]` | a stat whose game function raised, with the error; stats the game hides, counted |
| `modules/Bonuses.lua:183`, `:185`, `:322` | `[Bonus]` | buffs the game hides; a bonus past its modifier, on change |
| `modules/Broker.lua:684`, `modules/Template.lua:123` | `[Broker]` | the library missing, held; a token that raised |

The sample data's own line (`modules/Preview.lua`) is gone.

## Lines the library writes for the addon

| Line | Turned on by |
|---|---|
| `[Set]` a setting written | `settings/Schema.lua:217`, with `format` for lists and colors |
| `[Cmd]` a refused command | `settings/Slash.lua:159` |
| `[Cfg]` settings panel | `settings/OptionsSetup.lua:274` |
| `[Launcher]` | `core/LauncherSetup.lua:79` |
| `[Lifecycle]` | `core/LifecycleSetup.lua:72` |
| `[Alerts]` toast queued, shown, expired | `modules/Alerts.lua:550` |
| `[Sim]` | `modules/Simulator.lua:545`, `core/SimSetup.lua:37` |
| `[Arrow]` | `modules/WaypointArrow.lua:222` |
| `[TIMING]` | `modules/OpenTimers.lua:32`, `modules/StatisticsData.lua:358` |

## Diagnostics sections

Twelve, in `modules/Diagnostics.lua`: identity, settings, state, skin, model, lists, probe, bonuses, layout, sim, rejected, timing.
