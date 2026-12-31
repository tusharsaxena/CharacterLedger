# Test and sim mode re-look, 2026-12-31, second run: Phase 2b plan

**Approval:** the owner's ruling of 2026-12-28, under which a release run closes what it can in the data, the
scenarios, their suites, the smoke rows and the docs, with no question. Branch: `feat/2026-12-30-pre-release`.

## Claude's calls

- The Rogue is level 28, where the cap is 140: Poisons 120, Lockpicking 96, Daggers 138, Cooking 88 of 150.
- No stats and no specialization: the Mage already shows that dash, the Paladin the specializations.
- Two performance ceilings are pinned again, under the owner's standing ruling for explained growth, each at the
  measured figure plus about 2%, with the cause beside it. No time budget moved.
  - `testModeOn` bytes: 309300 to 327600 (measured 321144). The crowd is shuffled each time test mode turns on.
  - `journalTab` API calls: 298 to 309 (measured 303). One more column to fill.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the `TS5-1:` commit that adds this bundle |
| TS-2 | left for later | the owner's `leave` on `SIM:2026-12-14:TS-9` in `docs/pre-release-checklist/attempt.json` |

## The gate after the fix

`KA0S_KIT_CLIENT=forever lua tests/run.lua`: **1516 passed, 0 failed, 1 skipped** serial, and the same with `--jobs 4`.
`luacheck .`: **0 / 0**. Seed tool tests: **40 passed**. `lua tests/perf.lua`: one check over, `report_list` lines, as
before. Smoke row owed: SM-TS-26.
