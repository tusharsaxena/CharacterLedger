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
deterministic figures are judged strictly against ceilings, the figures measured when each check was added (most on 2026-12-20) plus about 2%,
moved since only with the cause noted beside the row:
bytes, client API calls, frames created, AceGUI widgets made, rows laid (`NS.Rows.Acquire` calls) and, for the
report verbs, console lines written. The data is test mode's sample character (`defaults/Preview_Forever.lua`)
drawn without test mode's surfaces, so the first opens stay first.

What is measured:

- **Windows:** the first open of each of the six family windows, a full repaint of each, the values-only repaint,
  the Character Stats window's re-open; a block's collapse, the window's fold to its title bar, a reputation
  header's fold and the Reputations window's Expand / Collapse all; the Journal's first open, its Log and Alts
  tab switch, its first switch to Alts, its Alts chips, a wheel tick, the range picker and a column filter; the trainer popup's first open
  and re-open; an LDB hover of each feed in the panel style; the row tooltip over every Skills row; the simulator's
  start and stop.
- **Settings pages of the addon's own building:** Rows (each tab a boxed list, `settings/BoxList.lua`), Layout (the
  Block order list), Broker (the Pins tab) and Bars (the bar text's preset and Custom rows): each page's first draw
  and a tab switch.
- **Report verbs:** `/cl probe`, `/cl diagnostics` and `/cl list` (it walks the profile's settings). `/cl list`
  writes about 636 chat lines in its one frame, past `REPORT_SYNC_LINES` (100); it is the library's settings
  list, written to chat by the report-routing ruling.

At scale (`tests/perf_budgets_scale.lua`, called at the end of `tests/perf_budgets.lua` in the same run): the rows
the perf audit of 2026-12-19 found over budget (Ka0sAddonsCommonTasks
`docs/2026-12-19-PERF_LOADS_WINDOWS/inputs/audit/CharacterLedger.md`), each arriving with its fix, on invented
fixtures only:

- **The Statistics window at about 1000 rows** (`tests/fixture_statistics.lua`'s `fx.large(40, 25)`): Expand all
  cold, the stepped read of the rest, the repaint after its last step, one category's fold, a full relayout, the
  same-shape repaint and a `STATISTICS_UPDATED` with the Professions window shown too. `statApi` counts the
  Statistics API calls.
- **The `LAYOUT_CHANGED` fan-out** with all six sample windows shown: a tree fold and a block collapse.
- **Turning test mode on:** the toggle's frame and the next one.
- **The Journal Log at keep = 2000** (2000 invented skill-ups and 2000 reputation changes this session): a wheel
  tick and a Type filter on and off.
- **The LDB panel over the Statistics feed with 1000 open rows:** a hover, the same hover again, a wheel tick.

The fixes (PL-R-CharacterLedger step 3, one commit each, the before and after figures in each commit):

| Item | Fix | Mock before → after |
| --- | --- | --- |
| F1 | The family window lays every row's place as a slot and binds rows only within half a view above and below the scroll (`W.BindRows`, `W.Slots`); a scroll past the band binds the new view's | Expand all 610 ms, 118 MB, 1040 rows → 25 ms, 6.4 MB, 41 rows; a fold 194 ms → 10-12 ms |
| F2 | The Statistics read is stepped (LibKa0s-Stepper-1.0, `SD.STEP_ROWS` 250 rows a step, `NS.Lifecycle`); a category still queued shows one "Loading..." row; one repaint after the last step | the click's frame 2040 → 510 statistic reads; steps 1.4-2.3 ms |
| F3 | `LAYOUT_CHANGED` carries a scope (`{ [family] = true }`): a fold, a collapse or a window's Expand all re-lays only the windows showing that family; an unscoped change still re-lays every one | a tree fold with six windows 31.6 ms, 69 rows → 3.3-4.6 ms, 11 rows |
| F4 | A tree family's update repaints only the windows docking its source; a re-open with nothing changed lays no row | Character Stats re-open 505 KB, 29 rows → 176 KB, 0 rows |
| F5 | An Alts row builds a cell per column shown, not `J.MAX_COLS`; a wider Journal grows them | first Alts switch 27.1 ms, 4.55 MB, 201 frames → 8-18 ms, 2.48 MB, 105 frames |
| F6 | Test mode on shows the window in the toggle's frame, and the Journal, the toasts and the arrow in the next | the toggle's frame 5.5 ms, 24 frames → 3.2 ms, 0 frames |
| F7 | Every family window's open, the Journal's open and tab switch and the trainer popup's open run under the library's open timer (`modules/OpenTimers.lua`); `/cl diagnostics` has a `timing` section; the long-frame watch is on | each open adds two clock reads |
| F8 | The Journal Log caches its filtered rows (`JF.Filtered`) and redraws its side cards only when what they show moved; the ETA card reads every key in one walk (`SL:ETAs`) | a wheel tick at keep = 2000: 6.9 ms, 205 KB → 1.2-2.0 ms, 32 KB |
| F9 | The LDB panel binds rows only within its view's band (`P.Slots`), as F1 | a hover over 1000 rows 518 ms, 118 MB, 6280 frames → 18-27 ms, 3.4 MB, 106 frames |

F1's band is the library's since IR-R-CharacterLedger (LibKa0s#162, 2026-12-22): one LibKa0s-Widgets-1.0
`VirtualBand` a column over the window's own scroll frame, its entries the column's slots (a row's height plus the
header, note and gap above it, `pre`), its frames the window's pooled rows (`NS.Rows.Acquire` on make,
`NS.Rows.Restyle` on a later bind, `NS.Rows.Park` on release), the same half-view margin. `W.BindRows` and
`W.Slots` keep their answers. The band's own layout arrays cost 0.3-2.9 % more bytes a layout (open_statistics
851978 → 865402, repaint_professions 114879 → 117407, blockCollapse 123657 → 125577, windowFold 114733 → 118077,
treeFold 176317 → 179373), and those five ceilings in `tests/perf_budgets.lua` rose with the figures noted; API
calls, rows drawn and frames did not move. A row's icon crop (0.08, LibKa0s `CropIcon` with `IconFloor`, the same
commit series) is drawn by `CropIcon` directly, not `SetIcon`, so the draw keeps its byte figures.

Owed, each with its reason (the audit asked for more than landed):

- **F3, one layout pass a frame.** The audit asked for the `LAYOUT_CHANGED` passes of one frame to coalesce into
  one. The scope alone took the fan-out under budget; a deferred pass would move every fold's redraw a frame later
  and change what the suites and the player see in the click's frame, so it waits for its own change.
- **F4, per-provider generation counters.** The audit asked each block provider to carry a generation, so a
  repaint skips the blocks whose provider did not move. The repaint now goes only to the windows docking the
  family that moved, which took it under budget; the counters would touch every provider and are left out.
- **F5, an idle pre-warm of the Alts tab.** Building the Alts rows ahead of the first switch, while nothing else
  runs, was not done: the first switch fits its 16 ms budget with the column-count fix, and a pre-warm would build
  frames the player may never look at.
- **F9, the LDB panel's dirty flag.** The audit asked for no rebuild on a re-hover when nothing changed. No message
  covers every input of the panel (settings writes, pins, skin and look changes reach it without one), so a skipped
  fill could show a stale tooltip. With the rows bound to the view, the re-hover fits the frame budget without it
  (`hoverStats1000Again`, 13.8-17.0 ms on the mock).

The login, `PLAYER_ENTERING_WORLD` and combat-end frames (performance-§13, §14) run nothing unasked: the
reputation and currency reads that `PLAYER_ENTERING_WORLD` asks for are debounced to a later frame and refused in
combat (they run as combat ends); the Statistics feed reads at login only for a pinned statistic; the Alts snapshot
is debounced (`A.DEBOUNCE`, 2 s) and writes the current character's record alone. No login timer walks the
SavedVariables, so none needs a combat gate. The addon loads no large data (DEPENDENCIES.md, Runtime), so
`/cl diagnostics` has no load to time; its `timing` section lists each timed open's count, first, last and largest
milliseconds, and `/cl debug` writes one `[TIMING]` line per open.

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
- the long-frame watch (LibKa0s-DebugLog-1.0's `WatchLongFrames`, per frame) while `/cl debug` logging is on:
  a frame over 100 ms writes one line naming the last timed open;
- the Statistics stepped read (LibKa0s-Stepper-1.0, one step a frame) while categories are queued.
In-game captures live in [perf-analysis/README.md](perf-analysis/README.md). The first,
[20261210-122441](perf-analysis/20261210-122441/ANALYSIS.md) (WoW Forever, 0.1.0), measured the background
data path only (no window or detached block shown): 0.393 ms/s, almost all `bonusRefresh` at ~4.5 ms a call,
which PF-CL-01 then took off the hot path (the refresh no longer reads the 19 equipped tooltips).
