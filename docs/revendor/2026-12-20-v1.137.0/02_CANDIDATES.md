# 02 Candidates: LibKa0s v1.135.0 -> v1.137.0

Sources: the tag's `CHANGELOG.md` v1.136.0 and v1.137.0 blocks and the `docs/api/` documents of the
moved majors. The run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`) pre-decides the
adoptions per `01_AUDIT.md` section 5 (CharacterLedger) and section 6 (X-n / S-n).

## A. Delivered on the copy (no host change)

- `Skin:Repaint` replays only shown frames (Skin 20); a hidden window or detached block paints on show.
- `RefreshAllPanels` / `RefreshScalars` leave hidden pages dirty (Options 42, stated, no code change).
- The skin picker's list builds when opened (OptionsSkinPicker 15, OptionsSkinPickerQueue 4).
- Settings-page fonts load off the settings frame (OptionsScroll 14, OptionsMedia 6).
- The diagnostics header names Stepper (DebugLogDiagnostics 18).
- Kit 78: the ForeverDB load gate suite and `perf_budget.lua` helpers.

## B. Host change required

| # | Surface | Evidence | Files | Blast radius |
|---|---|---|---|---|
| B1 | `W.VirtualList` for the family windows' rows (Statistics, Reputations tree blocks, LDB panel) | CHANGELOG v1.137.0 (X-6, WidgetsVirtualList 1) | `modules/Blocks.lua`, `modules/Window.lua` | replaces host row layout |
| B2 | `W.LoadingState` while Statistics categories step in | CHANGELOG v1.137.0 (WidgetsLoading 1) | `modules/StatisticsData.lua`, window modules | additive |
| B3 | `D:OpenTimer` / `D.TimingSection` / `D:WatchLongFrames` (DebugLogTiming 1) | `docs/api/DebugLog/version-26.18.2.6.1-docs.md` | `core/DebugLogSetup.lua`, window modules | additive |
| B4 | `stepReports = true` and `D:CancelReport()` in standDown (DebugLog 26) | same document | `core/DebugLogSetup.lua`, `core/CharacterLedger.lua` | additive |
| B5 | Options `keep = true` / `O.ViewSwitch`, `fontPreload = "idle"`, `skinPickerWarm = "idle"` | CHANGELOG v1.137.0 (X-1, X-7, X-8, S-2) | `settings/` | additive |
| B6 | `perf_budget.lua` budget scenarios per window in `tests/perf.lua` | `testkit/perf_budget.lua`, kit 78 | `tests/perf.lua` | additive (tests) |
| B7 | `W.SearchBox` clear mark and debounce | WidgetsSearchBox 1 | none today (the addon has no search box) | n/a |

## C. Whole-module adoption

| # | Major | Evidence | Note |
|---|---|---|---|
| C1 | `LibKa0s-Stepper-1.0` (stepped Statistics unfold / Expand all, test mode spread over frames, idle work) | CHANGELOG v1.137.0 (LibKa0s#149) | audit items 2 and 6 |
| C2 | `LibKa0s-ForeverDB-1.0` scheduler (ForeverDBLoad 1) | CHANGELOG v1.137.0 (LibKa0s#150) | settled: the addon reads no ForeverDB (ISF-SM-01, `tests/test_no_foreverdb.lua`) |
| C3 | `LibKa0s-Verdict-1.0`, `LibKa0s-Feed-1.0`, `LibKa0s-IconBrowser-1.0` moves | CHANGELOG v1.137.0 | not consumed; no premise moved |
