# Performance — Ka0s Character Ledger

The harness is LibKa0s-Perf-1.0 (`core/PerfSetup.lua`), with captures in `CharacterLedgerPerfDB`.

## Buckets

| Bucket | Bracketed in | Measures | Within |
|---|---|---|---|
| `windowRender` | `modules/Window.lua` `W.Render`, and `W.RefreshValues` when it runs alone | one pass over a family window's body, or one value redraw in place (the `BONUSES_UPDATED` revalue, `modules/Blocks.lua`) | top level |
| `detachedRender` | `modules/Detached.lua` `D.Render`, `modules/Groups.lua` `G.Render`, and `D.RefreshValues` when it runs alone | one detached block's rows, or one merged window, or one value redraw over every shown detached block and merged window (the `BONUSES_UPDATED` revalue; noted only when one was shown) | top level |
| `skillScan` | `modules/SkillData.lua` `SD:Scan` | reading the skill list and building the model, before its messages | top level |
| `statScan` | `modules/StatData.lua` `S:Scan` | reading every stat (the throttled flush, a speed change) | top level |
| `bonusRefresh` | `modules/Bonuses.lua` `B.Refresh` | the invalidate and live-temp check, before `BONUSES_UPDATED`: the buffs and, while a temp enchant is on, the main-hand tooltip; never the 19 equipped tooltips, which the first `Breakdown` after reads: inside the `windowRender` or `detachedRender` of the shown display whose render or value redraw asks first (the revalue `BONUSES_UPDATED` sends), else inside an LDB or row tooltip, which no bucket times | top level |
| `statisticsRead` | `modules/StatisticsData.lua` `SD:Use`, `SD:Open`, `SD:Refresh` | the Statistics category tree's first build, an unfolded category's rows, the debounced re-read (SMW-10); `tests/perf.lua`'s `statisticsFullRead` and `statisticsRefresh` time it on a 1000-row fixture | declared `windowRender`; `SD:Use`, `SD:Open` and `SD:Refresh` pass the parent each observed |
| `repRead` | `modules/RepData.lua` `RD:Read`, `RD:Refresh` | the reputations' full read (every header opened, read, closed) and the by-id refresh, before `REP_CHANGED` / `REPS_UPDATED` (SM-06) | top level |
| `currencyRead` | `modules/CurrencyData.lua` `CD:Read`, `CD:Refresh` | the currencies' full read and the refresh, before `CURRENCY_CHANGED` / `CURRENCIES_UPDATED` (SM-06) | top level |

Each bracket closes before its module sends its message, so the displays the message repaints are
measured by their own buckets. One bucket nests: `statisticsRead` is declared `within = "windowRender"`
(F-002). A block's entries call `SD:Open` while a render's bracket is open, so its unfolded-row read runs
inside `windowRender` (a family window), `detachedRender` (a detached block or a merged window) or at top
level (the LDB tooltip). Each render bracket marks itself the open render bucket
(`NS.Blocks.SetRenderBucket`, a file-local string in `modules/Blocks.lua`, set only while capture is on)
and puts back the one it replaced when it closes; `SD:Open` passes `NS.Blocks.RenderBucket() or false` as
the observed parent, so the report says where the read ran instead of trusting the declaration. Never sum
`statisticsRead` with its parent: the parent's time already holds it (performance-§3). `SD:Use` and
`SD:Refresh` pass their observed parent the same way: the timer's re-read is top level, so a capture
that holds both says `statisticsRead` ran inside `windowRender` and at top level, and only the share
observed inside a render is already in that render's time. `statScan` can run inside `windowRender` on a cold start (the window asks
for a model before the first flush); nothing declares that nesting.

Each is reached by a real bracket of the gated shape (performance-§2), and `tests/test_perf.lua`
holds every declared bucket to being reached and to noting nothing while capture is off:

```lua
local t0 = Perf.on and debugprofilestop()
-- ... work ...
if t0 then Perf.Note("windowRender", debugprofilestop() - t0) end
```

The offline scenarios (`tests/perf.lua`, outside the gate) time each bucket's path plus the window
with capture off and on; `api/iter` counts the client's global functions (and `C_*` members) called
per iteration, frame methods excluded.

## Frame budgets

`tests/perf.lua` runs the frame-budget checks of performance-§13 first, from `tests/perf_budgets.lua`, on a session
where no window has been built, through the kit's `tests/_kit/perf_budget.lua`. Each prints one `budget:` line and
the run exits 1 on any breach (a release check, never a commit gate). Wall clock is judged against the owner's
budgets times the kit's factor (2): first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The
deterministic figures are judged strictly against ceilings, the figures measured on 2026-12-20 plus about 2%:
bytes, client API calls, frames created, AceGUI widgets made, rows laid (`NS.Rows.Acquire` calls) and, for the
report verbs, console lines written. The data is test mode's sample character (`defaults/Preview_Forever.lua`)
drawn without test mode's surfaces, so the first opens stay first.

What is measured:

- **Windows:** the first open of each of the six family windows, a full repaint of each, the values-only repaint,
  the Character Stats window's re-open; a block's collapse, the window's fold to its title bar, a reputation
  header's fold and the Reputations window's Expand / Collapse all; the Journal's first open, its Log and Alts
  tab switch, its Alts chips, a wheel tick, the range picker and a column filter; the trainer popup's first open
  and re-open; an LDB hover of each feed in the panel style; the simulator's start and stop.
- **Settings pages of the addon's own building:** Rows (each tab a boxed list, `settings/BoxList.lua`), Layout (the
  Block order list), Broker (the Pins tab) and Bars (the bar text's preset and Custom rows): each page's first draw
  and a tab switch.
- **Report verbs:** `/cl probe`, `/cl diagnostics` and `/cl list` (it walks the profile's settings). `/cl list`
  writes about 620 chat lines in its one frame, past `REPORT_SYNC_LINES` (100); it is the library's settings
  list, written to chat by the report-routing ruling.

Not measured yet: the rows the perf audit of 2026-12-19 found over budget (Ka0sAddonsCommonTasks
`docs/2026-12-19-PERF_LOADS_WINDOWS/inputs/audit/CharacterLedger.md`): the Statistics window at about 1000 rows
(Expand all, one category fold, a full relayout, a same-shape repaint), the `LAYOUT_CHANGED` fan-out with all six
windows shown, the Journal's first switch to Alts, turning test mode on (a transition, 16 ms), the Journal Log at
keep = 2000 and the LDB panel over a feed with many unfolded rows. The kit cannot mark a check as expected over, so
each arrives with its fix.

## Capture

`/cl perf` prints the workflow. A capture holds the latch's `perf` hold: the addon stands down
through the same teardown as `disabled`, with no `/reload`, and feature verbs answer "Not available
during a performance capture." until it ends.

## Budget

The design's anti-goal: nothing polls unless what it draws is on screen. Skills update on skill
events and stats on throttled unit events (ARCHITECTURE.md, Event Subscriptions). The pollers, each
armed only while its surface is up or its gesture lasts, and taken down with it:

- the temp-bonus ticker (`modules/Bonuses.lua`, `B.TICK` 1 s) while a temp bonus (a lure, a skill buff) lives;
- the speed read (`modules/StatData.lua`, `S.SPEED_TICK` 0.5 s) while a stat display showing speed is visible;
- the trainer popup's distance ticker (`modules/TrainerPopup.lua`, `P.TICK` 1 s) while the popup is open;
- the waypoint arrow (LibKa0s-WaypointArrow-1.0's OnUpdate, throttled to 0.03 s) while it is shown;
- a row's action-mark hover watch (`modules/Rows.lua`, `watchAct`, per frame) while the pointer is on a
  row whose mark is shown;
- the merge driver (`modules/GroupsSnap.lua`, `S.THROTTLE` 0.05 s) while a window or section drag is on;
- the LDB tooltip's leave check (`modules/Broker.lua`, `HIDE_POLL` 0.1 s) from the pointer leaving the
  feed until the tooltip hides;
- the layout's one-shot coalescing pass (`modules/Chrome.lua`), one OnUpdate that clears itself on the
  next frame.
In-game captures live in [perf-analysis/README.md](perf-analysis/README.md). The first,
[20261210-122441](perf-analysis/20261210-122441/ANALYSIS.md) (WoW Forever, 0.1.0), measured the background
data path only (no window or detached block shown): 0.393 ms/s, almost all `bonusRefresh` at ~4.5 ms a call,
which PF-CL-01 then took off the hot path (the refresh no longer reads the 19 equipped tooltips).
