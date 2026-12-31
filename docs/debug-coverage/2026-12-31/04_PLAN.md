# Ka0s Character Ledger: debug coverage, plan, 2026-12-31

Status: awaiting rulings

The 21 questions are saved in `docs/pre-release-checklist/attempt.json` under the debug step.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/RepData.lua:Read` | | | | |
| DC-2 | `DEBUG:missing:modules/SkillData.lua:Scan` | | | | |
| DC-3 | `DEBUG:missing:modules/RepData.lua:publish` | | | | |
| DC-4 | `DEBUG:missing:modules/RepData.lua:readNow` | | | | |
| DC-5 | `DEBUG:missing:modules/Alts.lua:Snapshot` | | | | |
| DC-6 | `DEBUG:missing:modules/Journal.lua:ClearLog` | | | | |
| DC-7 | `DEBUG:missing:modules/Pins.lua:Remove` | | | | |
| DC-8 | `DEBUG:missing:modules/Window.lua:Render` | | | | |
| DC-9 | `DEBUG:missing:modules/Alerts.lua:CheckCap` | | | | |
| DC-10 | `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skills.hidden` | | | | |
| DC-11 | `DEBUG:missing:modules/SecureOverlay.lua:onCombatEnd` | | | | |
| DC-12 | `DEBUG:missing:modules/Waypoints.lua:Set` | | | | |
| DC-13 | `DEBUG:missing:modules/StatData.lua:read` | | | | |
| DC-14 | `DEBUG:missing:modules/Broker.lua:main` | | | | |
| DC-15 | `DEBUG:missing:modules/Template.lua:resolveToken` | | | | |
| DC-16 | `DEBUG:missing:diagnostics:lists` | | | | |
| DC-17 | `DEBUG:noise:modules/SkillData.lua:Scan` | | | | |
| DC-18 | `DEBUG:noise:modules/Blocks.lua:relayout` | | | | |
| DC-19 | `DEBUG:noise:modules/SecureOverlay.lua:postClick` | | | | |
| DC-20 | `DEBUG:noise:modules/Preview.lua:Apply` | | | | |
| DC-21 | `DEBUG:noise:modules/Bonuses.lua:Compute` | | | | |

## Counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 127 | |
| Lines in a steady state of 100 passes | 700 | |
| Lines in the diagnostics report | 84, and 85 while disabled | |
