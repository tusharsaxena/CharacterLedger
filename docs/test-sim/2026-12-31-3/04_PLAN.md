# Test and sim mode re-look, 2026-12-31, third run: Phase 2b plan

**Approval:** the owner's ruling of 2026-12-28, under which a release run closes what it can in the data, the
scenarios, their suites, the smoke rows and the docs, with no question. Branch: `feat/2026-12-30-pre-release`.

## Claude's calls

- The mock's clock holds its latest value until the machine's clock passes it again. No addon code changes: in the game a
  step back of a second or two costs at most a session count, and nothing saved is lost.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done | the `TS6-1:` commit that adds this bundle |
| TS-2 | left for later | the owner's `leave` on `SIM:2026-12-14:TS-9` in `docs/pre-release-checklist/attempt.json` |

## The gate after the fix

`KA0S_KIT_CLIENT=forever lua tests/run.lua`: **1521 passed, 0 failed, 1 skipped** serial, and the same with `--jobs 4`.
The new case was seen failing twice: before the fix, and with the mock's clock left free to go back. `luacheck .`:
**0 / 0**. Seed tool tests: **40 passed**. `lua tests/perf.lua`: 63 checks, 0 over. No smoke row owed.
