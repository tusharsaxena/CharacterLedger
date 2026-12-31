# Ka0s Character Ledger: debug coverage, plan, 2026-12-31, second run

Status: building

The owner ruled on 2026-12-31: "yes, as recommended".

The question is saved in `docs/pre-release-checklist/attempt.json` under the debug step.

## Ledger

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/StatData.lua:read:raised` | yes | `tests/test_debug_trace.lua`, "the second run's DC-1" | none, the suite shows it | |

## Counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 165 | |
| Lines in a steady state of 100 passes | 3 | |
| Lines in the diagnostics report | 91, and 92 while disabled | |
