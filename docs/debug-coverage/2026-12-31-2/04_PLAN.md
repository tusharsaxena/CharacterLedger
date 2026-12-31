# Ka0s Character Ledger: debug coverage, plan, 2026-12-31, second run

Status: closed

The owner ruled on 2026-12-31: "yes, as recommended".

The question is saved in `docs/pre-release-checklist/attempt.json` under the debug step.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/StatData.lua:read:raised` | yes | `tests/test_debug_trace.lua`, "the second run's DC-1" | none, the suite shows it | e404c31 |

## Counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 165 | 165 |
| Lines in a steady state of 100 passes | 3 | 3 |
| Lines in the diagnostics report | 91, and 92 while disabled | 91, and 92 while disabled |

The after counts come from the same script and session, at commit e404c31; `docs/debug-coverage/2026-12-31-3/` holds them. They did not
move, because no stat function raises in a normal session. When one does, the log gains one line per stat and error.
