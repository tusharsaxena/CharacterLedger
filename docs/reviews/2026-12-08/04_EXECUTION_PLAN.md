# Execution plan — Ka0s Character Ledger review, 2026-12-08

All work stays in this repo. There is no upstream milestone: the review raised no `[upstream]` finding.

## Milestones

### M1: Correctness (F-001, F-002, F-006)

Done when C-01 and C-02 have landed with their cases, the suite is green at 1208 passed, `docs/test-cases.md` and the README badge have moved in the same commits, and luacheck reads 0/0.

| Task | Role | Implements | Files |
|---|---|---|---|
| T1 | lua-fixer | F-001 / C-01 | `modules/CurrencyData.lua`, `modules/RepData.lua`, `tests/test_currencies.lua`, `tests/test_reputations.lua`, `docs/test-cases.md`, `README.md` (badge) |
| T2 | lua-fixer | F-002, F-006 / C-02 | `modules/SessionLog.lua`, `tests/test_r5_review.lua`, `docs/test-cases.md`, `README.md` (badge) |

### M2: Gate and robustness (F-003, F-005)

Done when the sighted complexity run reports 0 warnings, C-05 has landed with its 3 cases (1211 passed), and the inventory and badge have moved.

| Task | Role | Implements | Files |
|---|---|---|---|
| T3 | test-author | F-003 / C-03 | `tests/test_surface_options.lua` |
| T4 | lua-fixer | F-005 / C-05 | `modules/SecureOverlay.lua`, `settings/OptionsSetup.lua`, `settings/Rows.lua`, new cases (in `tests/test_m6_fixes.lua` or a new `tests/test_pending_timers.lua`), `docs/test-cases.md`, `README.md` (badge) |

### M3: Design, docs and test hygiene (F-004, F-007, F-008)

Done when the owner has decided Theme D, C-04, C-06 and C-07 have landed, and the suite is green with the count unchanged from M2.

| Task | Role | Implements | Files |
|---|---|---|---|
| T5 | lua-refactorer | F-004 / C-04 | `modules/Chrome.lua`, `settings/Bars.lua`, `tests/test_hb_bands.lua` |
| T6 | docs | F-007 / C-06 | `README.md`, `docs/performance.md` |
| T7 | test-author | F-008 / C-07 | `tests/test_hb_bands.lua` |

## Critical path and concurrency

- T1 and T2 both touch `docs/test-cases.md` and `README.md` (the regenerated inventory and badge) and must **serialize**. Run T1 first.
- T4 also touches `docs/test-cases.md` and `README.md`, so it serializes after T2.
- T5 and T7 both touch `tests/test_hb_bands.lua` and must **serialize**. Run T5 first, because it replaces the `:292` case.
- T6 touches `README.md` and serializes with T1, T2 and T4's badge edits. Run it last.
- T3 (`tests/test_surface_options.lua`) is **parallelizable** with T1, T2, T5 and T7. Its file set is disjoint.

## Checkpoints

1. **After M1:** the owner runs `03_SMOKE_TESTS.md` C-01 and C-02 in the client before M2 starts.
2. **Before T5:** the owner decides Theme D. Either drop the minor guards, or keep them and fix only the comments. If the guards stay, record that decision in the docs for later review, not as a GitHub issue.
3. **After M3:** run the full pre-flight gate, then the regression suite in `03_SMOKE_TESTS.md`.

## Commits

Commit on `feat/2026-12-08-collection-sweep` (or the branch the owner names) only on the owner's instruction. Use one commit per task, each passing the commit gate (lint + harness):

- T1 `fix(review): the panel OnHide hooks refuse while stood down (F-001)`
- T2 `fix(review): a simulation no longer sets the Journal's trim floor (F-002, F-006)`
- T3 `test(review): split the surface-looks mirror case under CCN 15 (F-003)`
- T4 `fix(review): handle-based pending timers survive a stand-down (F-005)`
- T5 `refactor(review): drop the unreachable library-minor guards; degraded band case on a real absent load (F-004)`
- T6 `docs(review): name every poller in the README and the perf budget (F-007)`
- T7 `test(review): red-under comments for the HB band suite (F-008)`

No version bump. The next release regenerates `docs/automated-tests/RESULTS.md`.
