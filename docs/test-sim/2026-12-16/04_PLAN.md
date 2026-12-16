# Test and sim mode re-look, 2026-12-16: the plan (Phase 2b)

Files 01 to 03 are frozen from this approval on; only the ledger below moves.

## Approval

The fix list in `03_FIX_LIST.md` was approved under the owner's instruction for this run: "update test/sim mode
data (we'll be releasing changes soon) for all addons that support it". The run lead's task approved TS-1 to TS-6
(every P1 row, and every P2 or P3 row on a feature changed since `2.0.0-release`) and left TS-7 and TS-8 deferred.
Work lands on `feat/2026-12-16-pre-release`, the branch the run started on. Commit subjects start `TS2-<n>: `
(`TS2-0` is the Phase 1 bundle, `20daa0b`), so they do not collide with the 2026-12-14 run's `TS-<n>: ` subjects.
No version bump, no push, no merge, no tag. Smoke rows continue at SM-TS-17 under *Test and sim mode re-look (TS,
2026-12-16)* in `docs/smoke-tests.md`, each with its Result blank.

## Baseline

Before the first fix (`20daa0b`, the Phase 1 bundle), Forever the one client (`roster_clients.py CharacterLedger`
answers `forever`):

- `KA0S_KIT_CLIENT=forever lua tests/run.lua`: 1389 passed, 0 failed, 1 skipped (1390).
- `luacheck .`: 0 warnings / 0 errors in 231 files.
- `KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto` (16 shards): 1378 passed, **11 failed**, 1 skipped. The
  eleven are suites that lean on state an earlier suite in the serial order left (`test_round8`, `test_sr1`,
  `test_broker`, `test_smw_review`, `test_sim`, `test_sim_start_panel`, the characterization suite's Fishing
  case and the kit's skin-switch broker cases). They fail the same way on every run at this tree; none is touched by
  this run's rows. Recorded below as a side finding; every case this run adds stands alone in its shard.

## The approved rows

| ID | Priority | Fix | Characterization case |
|---|---|---|---|
| TS-1 | P1 | The reputation and currency tree tooltips' session line reads `NS.Preview.Log()` | `tests/test_testsim.lua`, "testsim 12-16 TS-1" |
| TS-2 | P2 | In test mode the weapon table's crit row reads the sample's own crit (`P.Stat`) | `tests/test_testsim.lua`, "testsim 12-16 TS-2" |
| TS-3 | P2 | The Warrior alt carries a melee stat set; `buildAlts` builds it through `StatData.Build` and `Alts.StatsOf` | `tests/test_testsim.lua`, "testsim 12-16 TS-3" |
| TS-4 | P2 | Bloodsail Buccaneers is at war; `faction()` copies `atWar` as `atWarWith` | `tests/test_testsim.lua`, "testsim 12-16 TS-4" |
| TS-5 | P3 | A case pins test mode's windows fading in and out, and a toggle inside the fade-out | `tests/test_fade.lua`, "fade 12-16 TS-5" |
| TS-6 | P3 | Doc lines: the host-logic fold's strip marker, TS-1 to TS-4 in module-map, the fixture's field doc and tooltip-colors; testing.md, test-cases.md, the badge | none |

## Open decisions (Claude's calls, recorded in `03_FIX_LIST.md`)

D1 both tree readers ask `NS.Preview.Log()`; D2 the default sample, no new state word; D3 the Warrior carries the
stats; D4 a session's crit row stays "Crit chance lost"; D5 the collapsed detached and merged windows keep the strip,
documented; D6 the IDs (commits `TS2-<n>: `, as the run lead's task names them).

## Found while executing

(Filled as the run goes.)

## Left for later

| ID | Why |
|---|---|
| TS-7 | Deferred: a session's Character Stats window predates the release (an older feature, the owner's to choose). |
| TS-8 | Deferred: 2026-12-09's E4, E8 and E12, carried forward with that bundle's D3 and 2026-12-14's TS-10. |

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | The tree tooltips' session line reads the displays' log | done | 9674823 |
| TS-2 | "Your crit chance" in test mode | done | dec787b |
| TS-3 | The Warrior alt's stats | done | 14ce360 |
| TS-4 | Bloodsail Buccaneers at war | done | 55eed7b |
| TS-5 | Test mode's windows fade, pinned | done | the `TS2-5: ` commit |
| TS-6 | Doc lines | open | |
