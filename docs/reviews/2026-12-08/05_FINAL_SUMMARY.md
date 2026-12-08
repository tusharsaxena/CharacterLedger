# Final summary — Ka0s Character Ledger review, 2026-12-08

*This summary is written as if every change in `02_PROPOSED_CHANGES.md` has landed and every check in `03_SMOKE_TESTS.md` has passed.*

## Headline

This cycle made Character Ledger's off switch truly off, in two places where it was not:

- the character panel's Currency and Reputation tabs could still start a read, and quietly drop Journal rows, while the addon was disabled;
- a simulation run at the start of a session could make the Journal trim rows it had promised to keep.

It also brought the release gate back to zero functions above CCN 15. It removed library-version guards that described a state LibStub cannot reach, made three debounced repaints immune to a stand-down, and corrected the docs that claimed nothing polls.

## Counts

Critical fixed: 0, High fixed: 0, Medium fixed: 3 (F-001, F-002, F-003), Low fixed: 5 (F-004, F-005, F-006, F-007, F-008).

Deferred: none. F-004's exact shape depends on the owner's Theme D decision. If the owner keeps the guards, only their comments and the hand-stubbed suite case change. Record that decision in the docs for later review, not as an issue.

## Changes by theme

### A. The stand-down covers hooks that cannot be unhooked

- **What changed:** the Currency and Reputation tabs' `OnHide` hooks now do nothing while the addon is stood down.
- **Why it mattered:** a disabled addon armed timers and opened and closed the player's list headers. Its rebuilt model also hid every change made while disabled from the Journal.
- **Findings and changes:** F-001 / C-01.
- **Files:** `modules/CurrencyData.lua`, `modules/RepData.lua`, `tests/test_currencies.lua`, `tests/test_reputations.lua`.

### B. The Journal's trim floor belongs to the stored log

- **What changed:** a simulation's session-only list keeps its own trim floor, and the stored log's floor is restored when the simulation ends.
- **Why it mattered:** after `/cl sim`, the first real row could trim the stored log down to the active profile's *Entries kept*.
- **Findings and changes:** F-002, F-006 / C-02.
- **Files:** `modules/SessionLog.lua`, `tests/test_r5_review.lua`.

### C. The release gate

- **What changed:** the surface-looks mirror case was split into two named helpers. Its assertions are unchanged.
- **Why it mattered:** a function at CCN 16 blocked the next tag.
- **Findings and changes:** F-003 / C-03.
- **Files:** `tests/test_surface_options.lua`.

### D. Say only what LibStub can do

- **What changed:** the band marks and the LDB tab's switch composition no longer test library minors that cannot lose. The degraded band case now loads without the library.
- **Why it mattered:** the old guards and their suite case described an impossible state and counted it as coverage.
- **Findings and changes:** F-004 / C-04.
- **Files:** `modules/Chrome.lua`, `settings/Bars.lua`, `tests/test_hb_bands.lua`.

### E. Pending timers

- **What changed:** three debounced repaints track their timer handle instead of a boolean.
- **Why it mattered:** a stand-down at the wrong moment could have silenced them for the session.
- **Findings and changes:** F-005 / C-05.
- **Files:** `modules/SecureOverlay.lua`, `settings/OptionsSetup.lua`, `settings/Rows.lua`, plus their cases.

### F. Docs and test hygiene

- **What changed:** the README and the perf budget name every poller, and the HB band suite says what would turn each of its checks red.
- **Findings and changes:** F-007, F-008 / C-06, C-07.
- **Files:** `README.md`, `docs/performance.md`, `tests/test_hb_bands.lua`.

## API and behavior changes

- No slash verb, setting, saved-variable key or locale key added, renamed or removed.
- Behavior: while disabled, closing the character panel no longer reads currencies or reputations.

## Saved variables and migration

None. `NS.SCHEMA_VERSION` stays 20.

## Deprecated-API migrations

None.

## Performance impact

Omitted: no perf-tagged change was made.

## Test and complexity movement

- **Pass count:** 1205 → **1211**: +2 for C-01, +1 for C-02, +3 for C-05. C-03, C-04 and C-07 leave the count unchanged.
- **Inventory and badge:** `docs/test-cases.md` and the README `[tests]` badge moved in the same commits.
- **Complexity:** the sighted run is expected at 0 warnings and max CCN ≤ 15. The next release's regeneration of `docs/automated-tests/RESULTS.md` confirms it.

## Known follow-ups

- **Re-vendor:** CharacterLedger vendors LibKa0s v1.124.1, and the library is at v1.128.0, where LootHistory already is. Re-vendor with `/dev-copilot:wow-revendor-libka0s` as its own change. The cross-addon pass found the split latent: every newer file carries a higher minor.
- **File-size watch:** `tests/test_round6.lua` (1487) and `modules/Journal.lua` (1458) stay on the watch in `docs/ARCHITECTURE.md`.

## Verification evidence

The completed `03_SMOKE_TESTS.md` sign-off table, plus the commit range of tasks T1–T7 in `04_EXECUTION_PLAN.md`.

## Suggested commit message / PR description

```
Review 2026-12-08 remediation: a total stand-down and a safe Journal trim

- F-001: the Currency/Reputation tab OnHide hooks refuse while stood down (no timer, no header
  toggling, no hidden baseline that drops Journal rows)
- F-002/F-006: a simulation keeps its own trim floor; the stored log's floor is restored after
- F-003: split the surface-looks mirror case under CCN 15 (release gate green)
- F-004: drop the unreachable library-minor guards; the degraded band case loads without the library
- F-005: handle-based pending timers survive a stand-down
- F-007/F-008: docs name every poller; red-under comments on the HB band suite

Tests: 1205 -> 1211; docs/test-cases.md and the README badge move with them.
```
