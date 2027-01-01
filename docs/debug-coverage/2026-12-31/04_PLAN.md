# Ka0s Character Ledger: debug coverage, plan, 2026-12-31

Status: closed

The owner ruled on 2026-12-31: every row "yes, as recommended".

The 21 questions are saved in `docs/pre-release-checklist/attempt.json` under the debug step.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/RepData.lua:Read` | yes | `tests/test_debug_trace.lua`, "DC-1" | SM-DBG-3 | d6bf764 |
| DC-2 | `DEBUG:missing:modules/SkillData.lua:Scan` | yes | `tests/test_debug_trace.lua`, "DC-2" | SM-DBG-1 | d6bf764 |
| DC-3 | `DEBUG:missing:modules/RepData.lua:publish` | yes | `tests/test_debug_trace.lua`, "DC-3" | SM-DBG-2 | d6bf764 |
| DC-4 | `DEBUG:missing:modules/RepData.lua:readNow` | yes | `tests/test_debug_trace.lua`, "DC-4" | SM-DBG-2 | d6bf764 |
| DC-5 | `DEBUG:missing:modules/Alts.lua:Snapshot` | yes | `tests/test_debug_trace.lua`, "DC-5" | SM-DBG-5 | 5501b5b |
| DC-6 | `DEBUG:missing:modules/Journal.lua:ClearLog` | yes | `tests/test_debug_trace.lua`, "DC-6" | SM-DBG-5 | 5501b5b |
| DC-7 | `DEBUG:missing:modules/Pins.lua:Remove` | yes | `tests/test_debug_trace.lua`, "DC-7" | SM-DBG-5 | 5501b5b |
| DC-8 | `DEBUG:missing:modules/Window.lua:Render` | yes | `tests/test_debug_trace.lua`, "DC-8" | SM-DBG-4 | 5501b5b |
| DC-9 | `DEBUG:missing:modules/Alerts.lua:CheckCap` | yes | `tests/test_debug_trace.lua`, "DC-9" | SM-DBG-5 | 5501b5b |
| DC-10 | `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skills.hidden` | yes | `tests/test_debug_trace.lua`, "DC-10" | none, the suite shows it | 5501b5b |
| DC-11 | `DEBUG:missing:modules/SecureOverlay.lua:onCombatEnd` | yes | `tests/test_debug_trace.lua`, "DC-11" | SM-DBG-3 | d6bf764 |
| DC-12 | `DEBUG:missing:modules/Waypoints.lua:Set` | yes | `tests/test_debug_trace.lua`, "DC-12" | SM-DBG-6 | 86cd9ba |
| DC-13 | `DEBUG:missing:modules/StatData.lua:read` | yes | `tests/test_debug_trace.lua`, "DC-13" | SM-DBG-6 | 86cd9ba |
| DC-14 | `DEBUG:missing:modules/Broker.lua:main` | yes | `tests/test_debug_trace.lua`, "DC-14" | none, the suite shows it | 86cd9ba |
| DC-15 | `DEBUG:missing:modules/Template.lua:resolveToken` | yes | `tests/test_debug_trace.lua`, "DC-15" | none, the suite shows it | 86cd9ba |
| DC-16 | `DEBUG:missing:diagnostics:lists` | yes | `tests/test_diagnostics.lua`, "(DC-16)" | SM-DBG-7 | 86cd9ba |
| DC-17 | `DEBUG:noise:modules/SkillData.lua:Scan` | yes | `tests/test_debug_trace.lua`, "DC-17" | SM-DBG-1, SM-DBG-2 | d6bf764 |
| DC-18 | `DEBUG:noise:modules/Blocks.lua:relayout` | yes | `tests/test_debug_trace.lua`, "DC-18" | SM-DBG-4 | 5501b5b |
| DC-19 | `DEBUG:noise:modules/SecureOverlay.lua:postClick` | yes | `tests/test_debug_trace.lua`, "DC-19" and `tests/test_interact.lua` | SM-DBG-3 | d6bf764 |
| DC-20 | `DEBUG:noise:modules/Preview.lua:Apply` | yes | `tests/test_debug_trace.lua`, "DC-20" | none, the suite shows it | 5501b5b |
| DC-21 | `DEBUG:noise:modules/Bonuses.lua:Compute` | yes | `tests/test_debug_trace.lua`, "DC-21" | none, the suite shows it | 86cd9ba |

## Counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 127 | 165 |
| Lines in a steady state of 100 passes | 700 | 3 |
| Lines in the diagnostics report | 84, and 85 while disabled | 91, and 92 while disabled |

The after counts come from the same script and session, at commit 86cd9ba; `docs/debug-coverage/2026-12-31-2/` holds them step by step.
The session has more lines because each window says what it shows when it opens or changes (DC-8, the largest share), and because
skill-ups, changed standings, waypoints, held actions, removed data and alerts that did not show now have a line. The steady state
has three left, each written once: a list that turned partial, the window that lost a row with it, and a bonus that does not add up.

The ceiling of `report_diagnostics` in `tests/perf_budgets.lua` moved with DC-16: bytes 190600 to 200600 (measured 196601), api 96
to 106 (103), lines 90 to 97 (96). No other ceiling moved.
