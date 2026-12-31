# Test and sim mode re-look, 2026-12-31: Phase 2b plan

**Approval:** the owner's ruling of 2026-12-28, under which a release run closes what it can in the data, the
scenarios, their suites, the smoke rows and the docs, with no question. Branch: `feat/2026-12-30-pre-release`.

## Claude's calls

- Take TS-1 to TS-3 now. The run of 2026-12-26 left them for their cost, under an earlier way of working; each fits in
  the scenario file.
- The level goes from 22 to 23, once. Bows (82) and Daggers (74) are then 25 or more behind 115, which is where the
  alert starts by default.
- The trained skill is Fist Weapons, which a Hunter can learn and the sample has not.
- The statistic is Total kills (1197), already in the sample, one more.
- Nothing in the sample itself changes, so every earlier smoke result on it stands.
- TS-5 goes to the owner as a question and is not built here.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the `TS4-1 to TS4-4:` commit that adds this bundle |
| TS-2 | done | the same |
| TS-3 | done | the same |
| TS-4 | done | the same |
| TS-5 | left for later | question `SIM:2026-12-14:TS-9` in `docs/pre-release-checklist/attempt.json` |

## The gate after the fixes

`KA0S_KIT_CLIENT=forever lua tests/run.lua`: **1484 passed, 0 failed, 1 skipped** serial, and the same with `--jobs 4`. `luacheck .`:
**0 / 0**. Seed tool tests: **40 passed**. `lua tests/perf.lua`: one check over, `report_diagnostics` bytes, as before (SM-34).
Smoke rows owed: SM-TS-23, SM-TS-24, SM-TS-25.
