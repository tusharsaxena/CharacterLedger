# Proposed changes — Ka0s Character Ledger review, 2026-12-08

Standard: **v2.127.0** (2026-12-07), read from the sibling checkout `../WowAddonStandards` at `969d90b`. The checkout is clean and equals `origin/master` (`git ls-remote`). The changes below target only this addon's own files; none touches `libs/` or `tests/_kit/`.

## HLD

### Theme A: The stand-down is total, including hooks that cannot be unhooked (F-001)

A `HookScript` on a Blizzard frame outlives `UnregisterAllEvents` and `CancelAllTimers`, so every such hook body must ask the latch itself. The two panel `OnHide` hooks are the only Blizzard-frame hooks whose bodies do work. The other hooks (GameTooltip in `Broker`/`Chrome`, the sim panel) only release this addon's own lines or refresh scalars.

- **Chosen fix:** gate both bodies on `NS.IsStoodDown()`, the same early return `CD.OnEvent`/`RD.OnEvent` already use. Nothing is lost by refusing. `NS.StandUp` already runs `CD:Request(true)` and `RD:Request(false)`, which read in full from current state (`core/CharacterLedger.lua:123-125`), and the hook stays armed for the next hide.
- **Rejected:** unhooking at stand-down. `HookScript` has no inverse, and swapping the script would taint the Blizzard frame.
- **Rejected:** a second teardown path. The fix stays on the one latch (slash-commands-§7, *Don't propose a second teardown path*).

### Theme B: The Journal's trim floor belongs to the stored log, never to a simulation's list (F-002, F-006)

The floor is a fact about the character's stored log. Taking it from whichever list received the first write lets a session-only list stand in for the stored one.

- **Chosen fix:** keep the floor out of the override path. In `append`, take the floor only when `log` is the stored list, not while an override is active. Simplest form: `SL:Override` saves and clears `floorS`/`floorC` when it installs a list and restores them when it removes it. A simulated list then takes its own floor, and the stored log's floor (taken or not yet taken) comes back unchanged. This keeps preview-mode's H4: nothing simulated reaches SavedVariables, and nothing simulated changes how stored rows are kept.
- **Rejected:** having `H.Prepare` call `ResetFloor()`. That would discard a floor the stored log already had.
- **F-006:** rewrite the `ResetFloor` comment to name its real callers (the suites only) and say why a profile reload keeps the floor (F-015).

### Theme C: Restore the release gate (F-003)

Split the warned case's body into named helpers in the same file: `wantedMirrors(s, mainLook)` builds the expected set, and `assertMirrors(s, want)` walks the tab rows. Each name must describe what it computes, so neither is a `part2` (anti-pattern #52). The assertions and their `-- red under:` comment stay as they are. The case name does not change, so the pass count and `docs/test-cases.md` do not move.

- **Rejected:** a lizard exemption or a raised threshold. The gate is the standard's (automated-tests-§3, *The release gate*), and gating commits on complexity is a documented anti-pattern.

### Theme D: Say only what LibStub can do (F-004)

Simplify `C.LibraryMarks` to "does the library's HeaderButtons exist". Drop `hasAllForm()` from `settings/Bars.lua` and always write the `{ all = … }` form. Each library file admits only a higher file minor, and this addon vendors WidgetsHeader 3 and OptionsSwitch 2, so no lower number can win. Fix the comments to match. The library-absent fallback (`plainMarks`, the stub) stays: it is real and covered by `tests/degraded_env.lua`.

Then rewrite the `test_hb_bands.lua:292` case as a real library-absent load through `tests/degraded_env.lua`, as `test_header_buttons.lua:219` already does (testing-§8: exercise the degraded path by loading without the module, never by stubbing the member under test).

- **Alternative kept open:** if the owner would rather keep the minor guards as cheap insurance against a non-monotonic library release, keep the code and fix only the comments, and record the reason in the code. Either way the hand-stubbed case is replaced. This is an owner call. If the owner declines to drop the guards, write that decision into the docs for later review. Do not file a GitHub issue for it.

### Theme E: Pending flags that survive a stand-down (F-005)

Store the timer handle and test it with `TimeLeft`, the pattern `modules/Alts.lua:192` and `modules/StatData.lua:318-320` already use: a canceled handle reads as not pending. This puts one idiom on all six debounced paths.

### Theme F: Docs and test hygiene (F-007, F-008)

- **F-007:** correct the two "nothing ticks" sentences to name every poller: the title-band hover check (non-default), the trainer popup's distance ticker while it is open, the 0.5 s speed read while a speed display shows, the expiry timers, and the waypoint arrow.
- **F-008:** add `-- red under:` comments naming the mutation that turns each negative assertion red, or pair the bare retirement check (`D.PlaceInward == nil`) with a positive assertion.

## Upstream change-set

None. Every finding lands in this repo. The vendored `libs/LibKa0s` and `tests/_kit` match v1.124.1 byte for byte. CharacterLedger trails the library's newest tag (v1.128.0), which is a normal re-vendor question for `/dev-copilot:wow-revendor-libka0s`, not a defect.

## LLD

### C-01: Gate the panel `OnHide` hooks (F-001)

- **Files:** `modules/CurrencyData.lua` (`retryOnPanelHide`, `:166-173`) and `modules/RepData.lua` (`retryOnPanelHide`, `:175-182`).

```lua
-- before
f:HookScript("OnHide", function()
    if not model.complete then CD:Request(true) end
end)
-- after: a hook outlives the stand-down's unregister and cancel, so it asks the latch (slash-commands-§7)
f:HookScript("OnHide", function()
    if NS.IsStoodDown() or model.complete then return end
    CD:Request(true)
end)
```

- **Tests:** add a case to `tests/test_currencies.lua`, and a matching one to `tests/test_reputations.lua`.
  - Stub `TokenFrame` with a `HookScript` that records the handler.
  - Drive one partial read (`IsShown` true), so the hook is armed.
  - Stand down, then call the recorded handler.
  - Assert that `M.__timers` gained nothing, that the list's toggle stub was never called, and that the model is unchanged.
  - Add `-- red under: drop the IsStoodDown gate in retryOnPanelHide`.
  - A positive control in the same case: with the addon up, the same call schedules exactly one timer.
- **Pass count:** +2. `docs/test-cases.md` and the README badge (`1205` → `1207`) move in the same change (testing-§5).
- **Risk:** low. Stand-up already reads in full.

### C-02: Keep the trim floor off the simulation's list (F-002, F-006)

- **File:** `modules/SessionLog.lua`. The override has to reach the floor, so the floor state moves where `SL:Override` can save it: give `newLog` a pair of methods, `SL:SwapFloor(sS, sC)`, which answers the old pair and installs the new one.

```lua
-- in newLog
function SL:SwapFloor(s, c) local os, oc = floorS, floorC floorS, floorC = s, c return os, oc end
-- in SL:Override, installing a list
if not override then saved = SL:SessionStart() savedFloorS, savedFloorC = SL:SwapFloor(nil, nil) end
-- removing it
if override then ... SL:SwapFloor(savedFloorS, savedFloorC) savedFloorS, savedFloorC = nil, nil end
```

- **Comment fix:** `:122` becomes `--- Forget the floor (the suites; a profile reload deliberately keeps it, review F-015): the next write takes it again.`
- **Tests:** add a case to `tests/test_r5_review.lua`.
  - Store 12 skill-ups with `journal.keep = 5`, then `ResetFloor()`.
  - Run `Override({})`, add 1, then `Override(nil)`.
  - Add 1 real skill-up and assert that 13 skill-ups remain stored.
  - Add `-- red under: SL:Override leaves floorS untouched`.
- **Pass count:** +1, moving the inventory and badge in the same change.
- **Risk:** low. The floor logic is unchanged for the stored log.

### C-03: Split the warned case (F-003)

- **File:** `tests/test_surface_options.lua:356-386`. Lift the two inner computations into file-local helpers named for what they compute (above). The body keeps its assertions and its `-- red under:` comment.
- **Pass count:** unchanged.
- **Release note:** the next release regeneration should confirm 0 warnings and max CCN ≤ 15 in `docs/automated-tests/RESULTS.md`. Do not regenerate it here.
- **Risk:** none at runtime. Run the suite before and after; the case count must stay 1205 (+ C-01/C-02).

### C-04: Remove the unreachable minor guards (F-004)

- **`modules/Chrome.lua:659-667`:** `C.LibraryMarks` answers `W ~= nil and type(W.HeaderButtons) == "function"`, and the `stateMarks` parameter is dropped from its callers.
- **`settings/Bars.lua:84-107`:** `shownWhen` always composes `{ all = { r.shownWhen, when } }`, and `hasAllForm` is deleted.
- **`tests/test_hb_bands.lua:292-315`:** replaced by a case on `dofile("tests/degraded_env.lua")()`. It builds a detached band in the library-absent load and asserts the same state the current case checks: the dock mark fitted and turned, the restore mark hidden then shown, the host badge.
- **Pass count:** unchanged (one case replaced by one).
- **Risk:** low. It depends on the owner call in Theme D.

### C-05: Make the pending flags handle-based (F-005)

- **Files:** `modules/SecureOverlay.lua:466-478` (`raisePending` becomes `raiseTimer`), `settings/OptionsSetup.lua:28-39` and `settings/Rows.lua:45-52`. Each stores the `ScheduleTimer` handle and tests `handle and NS.addon:TimeLeft(handle) > 0`. The callback clears the handle.
- **Tests:** one case per file: arm, `CancelAllTimers()`, request again, and assert a new timer is scheduled. Add `-- red under: the boolean flag`.
- **Pass count:** +3.
- **Risk:** low.

### C-06: Docs (F-007)

- **Files:** `README.md:42` and `docs/performance.md:53-56`. Rewrite the sentences to list each poller with its throttle and the condition that arms it. No version bump.

### C-07: `red under` for the HB suite (F-008)

- **File:** `tests/test_hb_bands.lua`. Add comments on the cases at `:195`, `:214` and `:247`, and pair `:210` with a positive assertion that `NS.Chrome.TitleMarks` placed the strip. Assertions do not change.
- **Pass count:** unchanged.

## Standards conformance

| Change | Conformance |
|---|---|
| C-01 | slash-commands-§7, the total stand-down. It uses the existing latch, adds no second teardown path, and writes nothing to SavedVariables while down. |
| C-02 | preview-mode (H4): nothing simulated alters stored state. No schema change, so no migration (savedvariables-§1). |
| C-03 | automated-tests-§3: the release gate is met by restructuring, not by an exemption. Characterization is the existing case, which stays green before and after (testing-§13). Anti-pattern #52 avoided: the helpers' names describe what they compute. |
| C-04 | library-stack: keeps the degradation stub, removes only an unreachable guard. testing-§8: the degraded path is exercised by a real library-absent load. |
| C-05 | Introduces no deviation. It aligns with the in-repo idiom. |
| C-06, C-07 | US English (localization-§5). testing-§12 (`red under`). |

No change adds a deviation row to `docs/ARCHITECTURE.md` → `## Documented deviations`.
