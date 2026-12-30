# 04 — Technical design: Ka0s Character Ledger, 2026-12-31

## SM-35, SM-35a, SM-35b — a stand-down for the Statistics module (Medium)

**Before.** The module relies on a window's hide message to stop watching, and on `CancelAllTimers` for its timer. The
first does not come from a window never opened, and the second leaves `timer` set. The stepper is not canceled at all.

**After.** The module takes itself down, and `NS.StandDown` calls it before `addon:CancelAllTimers()`:

```lua
--- The stand-down: the stepped read, the waiting re-read and the watch all go. The queue is kept, so an
--- open window's next draw goes on from it.
function SD:StandDown()
    if stepper then stepper:Cancel() end
    if timer then NS.addon:CancelTimer(timer) timer = nil end
    if watching then SD.watch:UnregisterEvent(SD.EVENT) watching = false end
end
```

With `watching` false, the stand-up's existing `SD:Watch()` registers the event again and marks every category stale.
Where it answers true, `NS.StandUp` also asks for one debounced re-read, as it does for reputations and currencies,
so a counter that moved while the addon was off shows without waiting for the next one.

`onCriteria` should also ask whether the handle has time left, the idiom of `modules/StatData.lua` and
`tests/test_pending_timers.lua`. Either change cures the freeze; the second keeps it cured.

**Tests.** In `tests/test_disabled.lua`, step 4 stands down with a stepped read queued (`-- red under:` removing
`stepper:Cancel()`). Step 9 stands down with a re-read waiting and a pin, on a Statistics window whose frame was never
built, and asserts that the pin moves again, under both holds. The case has to run where that window does not exist
yet: with it built, the case passes on today's code.

**Risk.** Low. `SD:Watch` already refuses while stood down. The F-001 case in `tests/test_statistics.lua` pins the
registration after a stand-up.

## SM-34 — the diagnostics report's ceiling (Low)

**Before.** 186600 bytes, from a measured figure of about 182900 plus 2%.

**After.** The ceiling is set from the new measured figure plus about 2%: 187028 gives 190800. The `lines` ceiling of
90 against 89 and `api` of 96 against 94 still hold. The comment beside the ceilings names the figure, the date and the
cause: LibKa0s v1.151.0 adds two modules, and so one line, to the report's library list. No code changes. Measure
again after SM-35 and the settings work, because new schema rows also add to the report.

## SM-36 — the Tests badge (Low)

Set `<X>/<Y>` in `README.md` from the Total of `docs/test-cases.md`. The other fixes add cases, so this comes last, in
the change that moves the count.

## SM-28, SM-28a — the feed tooltip at stand-down (Medium)

As designed on 2026-12-30. `NS.StandDown` calls `NS.Broker.HideTooltip()` before the timers are canceled, guarded for
a shared `GameTooltip` another addon has taken since. `showEverything` shows the tooltip in both styles, and one case
repeats it under the `perf` hold. The same lines of `NS.StandDown` carry SM-35's call, so do the two together.

## SM-29 — the logical state (Low)

`NS.Fade.Shown(f)` at the five sites, with a case that docks the Statistics block while fades are live.

## SM-30 and its dependents — TOC annotations (Low)

Comments only; no line moves. Each of the twelve lines says LOAD-BEARING and names what it reads and from which file.
`modules\Journal.lua`'s comment also names `NS.Chrome` and `NS.JournalFilters`, which this run's scan added.

## SM-31 — the simulator panel (Low)

`panel.onShown = refreshScalars` in the descriptor; `hookPanel` and its flag go.

## SM-32 — the waiting row (Low)

The owner chose to keep the row and record it: one `performance-§13` row in *Documented deviations*, to be checked
again when the library offers a loading row for a list.

## SM-33 — the hub's store list (Low)

Name `docs/pre-release-checklist/` in the out-of-map paragraph and in its list of the stores that exist today.

## SM-19 — no change

Recorded only.
