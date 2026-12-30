# 04 — Technical design: Ka0s Character Ledger

## SM-28, SM-28a — the feed tooltip at stand-down (Medium)

**Before.** `NS.StandDown` calls `NS.Broker.Refresh()` last, which only rewrites the feed text to "Off".

**After.** `NS.StandDown` also takes the tooltip down, before `addon:CancelAllTimers()` and `NS.BusStandDown()`:

```lua
if NS.Broker then NS.Broker.HideTooltip() end   -- its leave check is a timer, canceled below
```

`B.HideTooltip` already stops the check, hides the frame, releases the lines and reports the feed as closed. In
the Classic style with the skin off the frame is the shared `GameTooltip`, which another addon may have taken
since. `HideTooltip` hides it without asking, so the stand-down's call should skip that hide unless `ownsTip`
holds.

**Test.** `showEverything` in `tests/test_disabled.lua` shows the feed's tooltip with the pointer on it, once per
style. Step 5 then covers it. `-- red under:` removing the new line from `NS.StandDown`. A second case repeats it
under the `perf` hold.

**Risk.** Low. The next hover builds the tooltip again.

## SM-29 — the logical state (Low)

**Before.** `f:IsShown()` at `modules/Blocks.lua:902`, `modules/StatisticsData.lua:454` and `:458`,
`modules/SubBlocks.lua:265` and `:268`.

**After.** `NS.Fade.Shown(f)`, which accepts nil and answers false from the start of a fade-out. The
`LAYOUT_CHANGED` that docks a block then unregisters `CRITERIA_UPDATE` in the same pass.

**Test.** With fades live, detach the Statistics block, dock it, finish the fade, and assert that no
`CRITERIA_UPDATE` registration is left. Red under the present reads.

## SM-30 and its dependents — TOC annotations (Low)

Comments only; no line moves. Each of the twelve lines gets the form
`# LOAD-BEARING: reads NS.Chrome (modules\Chrome.lua) at FILE SCOPE.` Where one group comment covers several
files, the file concerned gets its own comment. `settings\BoxList.lua`'s comment also gains that
`settings\Rows.lua` and `settings\Broker.lua` read `NS.OptionsList` at file scope.

## SM-31 — the simulator panel (Low)

**Before.** `hookPanel` finds `_G["CharacterLedgerSimPanel"]` and hooks two scripts on it.

**After.** `panel.onShown = refreshScalars` in `H.Descriptor()`, with `refreshScalars` declared above it, and
`hookPanel` with its two calls and `H.hooked` deleted. The library reports each change of the panel's shown
state once.

**Test.** Show and hide the panel through the instance and assert that the settings scalars refresh each time.

## SM-32 — the waiting row (Low)

Two routes; the first is recommended.

- **A, record it.** Add a `performance-§13` row to *Documented deviations*: the wait belongs to single categories
  inside a list that is otherwise drawn, the row says which category waits, and a pane-wide loading state would
  cover rows that are ready. Re-check when the library offers a loading row for a list.
- **B, conform.** Show one `W.LoadingState` over the Statistics block while the queue is not empty and drop the
  row. This covers rows the player could already read.

## SM-33 — the hub's store list (Low)

Add `` `docs/pre-release-checklist/` `` (the record of `/dev-copilot:wow-release-checklist`, with the living
`attempt.json` beside it) to the out-of-map paragraph and to its list of the stores that exist today.

## SM-19 — no change

Recorded only.
