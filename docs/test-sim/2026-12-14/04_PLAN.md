# Test and sim mode re-look, 2026-12-14: the plan (Phase 2b)

Files 01 to 03 are frozen from this approval on; only the ledger below moves.

## Approval

The fix list in `03_FIX_LIST.md` was approved under the owner's instruction for this run: "add test mode/sim
mode data for all the new features you added". The run lead's task approved TS-1 to TS-8 (every P1 row, and
every P2 or P3 row on a 2026-12-13 batch feature) and left TS-9 and TS-10 deferred. Work lands on
`feat/2026-12-14-test-sim`. Commit subjects start `TS-<n>: `. No version bump, no push, no merge, no tag.
Smoke rows continue at SM-TS-11 under *Test and sim mode re-look (TS, 2026-12-14)* in `docs/smoke-tests.md`,
each with its Result blank.

## Baseline

Before the first fix (`d2b09a0`, the Phase 1 bundle): `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1321 passed,
0 failed, 1 skipped; `luacheck .` 0 warnings / 0 errors in 229 files; the seed tool's tests 40 passed. Forever is
the one client (`roster_clients.py CharacterLedger` answers `forever`).

## The approved rows

| ID | Priority | Fix | Characterization case |
|---|---|---|---|
| TS-1 | P1 | `S.Mine()` answers nil while a session runs; the world answers `Compat.SpellKnown` false | `tests/test_testsim.lua`, "testsim 12-14 TS-1" |
| TS-2 | P2 | The Paladin alt holds Weaponsmith (spell) and Master Hammersmith (manual); `buildAlts` copies `specs` | `tests/test_testsim.lua`, "testsim 12-14 TS-2" |
| TS-3 | P2 | The held state word `/cl test specs`: Leatherworking at Expert 225/225, the Log rebased | `tests/test_testsim.lua`, "testsim 12-14 TS-3" |
| TS-4 | P2 | The Warrior alt carries Swords 205/205 and Maces 188/205 | `tests/test_testsim.lua`, "testsim 12-14 TS-4" |
| TS-5 | P2 | A stat row's explanation in a session is the live one | `tests/test_statmeaning.lua`, "statmeaning TS-5" |
| TS-6 | P3 | Suite cases pin the fold's markers in a session and on the Journal, detached and merged windows | `tests/test_minimize.lua`, "minimize TS-6" |
| TS-7 | P3 | The readers' secret path runs on the kit's secret simulator | `tests/test_statmeaning.lua` |
| TS-8 | P3 | Doc lines: E16 in the no-step list, `/cl test specs`, module-map rows, header comments | none |

## Open decisions (Claude's calls, recorded in `03_FIX_LIST.md`)

D1 the word is `specs`; D2 `specs` draws Leatherworking at Expert 225/225 with the Log rebased; D3 the Paladin
holds Weaponsmith and Master Hammersmith, the Warrior none; D4 the Warrior carries Swords 205/205 and Maces
188/205; D5 TS-5 makes a stat row's explanation live in a session (sample stats are TS-9, deferred); D6 TS-1
takes both halves; D7 the IDs.

## Found while executing

- **TS-3: test mode off kept the held state.** `P.Apply(false)` left `held` at the last word, so after `/cl test
  empty` (or `specs`) and `/cl test` off, the simulator's world (`NS.SimHost.NewWorld`, built from the same
  fixture readers) played that state rather than the sample. TS-3 puts the state back to `sample` on off, with its
  own case ("testsim 12-14 TS-3: test mode off puts the held state back"), since the new word would otherwise put
  Leatherworking 225 into the world.
- **Side finding, left alone:** one run of the suite failed "preview trees: the simulator's world is read through
  the seam" at "the session log's line" (expected 21172, got nil); three reruns at the same tree passed. A timing
  flake in the session log's `Since(nil)` read, not touched here.

## Left for later

| ID | Why |
|---|---|
| TS-9 | Deferred: the Character Stats window in a session predates the batch (an older feature, the owner's to choose). |
| TS-10 | Deferred: 2026-12-09's E4, E8 and E12, carried forward with that bundle's D3. |

## Ledger

| ID | Fix | Status | Commit |
|---|---|---|---|
| TS-1 | A session draws no live specialization | done | 12b0546 |
| TS-2 | The Paladin alt holds a school and its master | done | b0a917e |
| TS-3 | `/cl test specs` | done | 126363b |
| TS-4 | The Warrior alt's weapon skills | done | ea7aca3 |
| TS-5 | A stat row's explanation is live in a session | done | 3b13cfa |
| TS-6 | The fold's markers pinned | done | bef2a56 |
| TS-7 | The secret path on the kit's simulator | done | 6c6a10d |
| TS-8 | Doc lines | done | the `TS-8: ` commit |

## Result

The gate after the last fix: `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1331 passed, 0 failed, 1 skipped (1332;
ten cases more than the baseline); `luacheck .` 0 warnings / 0 errors in 229 files; the seed tool's tests 40
passed. Every file stays under the 1500-line cap (`tests/test_testsim.lua` 800 lines). Coverage of the 49 focus
rows moves from 19 shown by test mode or the trip / 13 suite-only / 11 gaps / 6 n/a to 31 / 12 / 0 / 6, as
`02_COVERAGE.md` projected. Smoke rows owed: SM-TS-11 to SM-TS-16, each with its Result blank. The next
`/dev-copilot:bump-version` asks Step 1b's preview and simulation question; this bundle and its `TS-<n>: ` commits
are the evidence for a *Refreshed* answer.
