# Test and sim mode re-look, 2026-12-26: coverage and the standards check

Rows are `01_INVENTORY.md`'s focus rows. One client column (Forever). Marks: `T` test mode draws it, `S:<scenario>#<step>`
a scenario step drives it, `P` a one-shot preview, `K:<file>` only a headless case, `M:<ID>` a smoke row, `—` not
covered, `n/a` cannot apply (reason in the note).

## The matrix

| Row | Feature or state | Test mode | Sim (fishing trip) | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| F1 | Test mode over two frames | T | n/a | K:test_perf_loads (F6 ×2), test_fade | M:SM-PL-7 | |
| F2 | Family window overflow on `VirtualBand` | T (Character Stats: 29 rows and 4 headers past 560 px) | S:trip (the same window, the world's sample) | K:test_perf_loads F1 | M:SM-PL-1, SM-PL-2 | |
| F3 | Rows in view bound, a scroll binds the next | T | S:trip | K | M | |
| F4 | Statistics *Loading...* row | n/a | n/a | K:test_perf_loads "perf F2" | M:SM-PL-3 | The sample's Statistics tab is a few rows built from `P.StatisticsList()`; a queue needs more than 250 rows in one unfold, a live-only transient lasting a frame or two. A sample big enough to queue would be noise. |
| F5 | Row tooltips on library roles, rules, bands | T (every sample skill, stat, weapon and tree tooltip) | S:trip (skill-ups, reputation, currencies) | K:test_tooltip_fonts, test_testsim | M:IR-CL-* | |
| F6 | Bounded title; folded mode word follows it | T ("Test mode" folded) | S ("Simulation" folded) | K:test_header_buttons | M | |
| F7 | Icon crop 0.08 | T | S | K:test_icon_crop | M | |
| F8a | Automatic: TomTom label / trainer name | T | n/a | K:test_round7:907, :921 | M:SM-FB-5 | The trip sets no waypoint. |
| F8b | TomTom (as Automatic) | T | n/a | K:test_round7 | M:SM-FB-5 | |
| F8c | Character Ledger's arrow: trainer name even with TomTom | T | n/a | K:test_round7:921 | M:SM-R8CL-5 | |
| F8d | **Chat only**: a real waypoint draws no arrow | **—** | n/a | **—** | **—** | Test mode draws the sample arrow labeled with the trainer's name, the label `sampleLabel` keeps for "the arrow a real waypoint would show" (`modules/WaypointArrow.lua:308-315`, its own comment). Under Chat only no arrow shows for a real waypoint, so the label claims what the live addon never draws. **TS-1.** |
| F9 | Shared chat line "Waypoint set: ..." | n/a | n/a | K:test_round7 | M:IR-CL-4 | A real action on a real trainer (a Set waypoint click), not a display test mode fills. |
| F10 | Journal Log through the filter cache | T (the sample Log) | S:trip (the session log) | K:test_perf_loads F8 | M | |
| F11 | LDB panel rows by view | T | S | K:test_perf_loads F9 | M | |
| F12 | Library window titles | n/a | n/a | K:test_window_titles | M:WT | Not a preview surface. |
| F13 | Boxed options lists | n/a | n/a | K:test_boxlist_pool | M | Settings panel only. |
| F14 | Open timers | n/a | n/a | K:test_perf_loads | M | Diagnostics only. |
| F15 | The trip plays to its end | n/a | S:trip#1..#end | K:test_sim, test_sim_start_panel | M:SM-SIM-* | Green headless at the baseline. |
| F16 | 2026-12-16's states (session gains, crit, Warrior stats, At war) | T | S (At war) | K:test_testsim "testsim 12-16 TS-1..4" | M:SM-TS-17..20 | Still drawn: the cases are green at the baseline on the #142 renderer. |

## Totals (Forever)

19 rows: **12** drawn by test mode (F1, F2, F3, F5, F6, F7, F8a, F8b, F8c, F10, F11, F16), **1** by the simulator
alone (F15), **0** `K` only, **1** not covered (F8d), **5** `n/a` (F4, F9, F12, F13, F14).

**Event-driven features with no step:** none new since `2.1.0-release`. The three 2026-12-09 left without a step (E4
a weapon gap toast, E8 a skill trained, E12 a statistic changing) stay deferred (`03_FIX_LIST.md`, *Deferred*).

## Fidelity, currency and coverage (preview-mode, *Kept current at every release*)

- **Coverage.** Every display element the release changed draws in test mode or the trip, except F8d.
- **Currency.** The fixture is unchanged since 2026-12-16 and `## Interface: 16001` is unchanged: every id checked
  then stands.
- **Fidelity.** Every fixture field is still read: the render rewrites (#142's roles, #162's `VirtualBand`, F4's
  values-only repaints) are fed the same `NS.Preview` rows, and the 2026-12-16 cases that read them stay green. No
  data set or step sets a removed option: the fixture sets no `waypoints.method` or old `waypoints.provider` value
  (schemaVersion 23 folded them). The one fidelity miss is F8d: the sample arrow's label rule ("never claims to be the
  arrow a real waypoint shows") does not know the Chat only choice #141 put on the same setting.

## The standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode* (session-only, ended by combat, refused in it, the Master-controls row options-ui-§15, the launcher entry launcher-§2, the skin picker skinning-§10) | Compliant, unchanged. F6's second frame is guarded so a combat start between the frames shows nothing more. |
| preview-mode, *A test mode MUST say so on the display*, *Where the strip sits* (anti-patterns #97, #118) | Compliant, unchanged: every window's strip under its title bar, the arrow's strip on its top edge, the folded word through `W.Fold`'s marker; the detached and merged windows' host-logic fold keeps the strip, named in `docs/module-map.md` (2026-12-16 TS-6). |
| preview-mode, *A display fades in and out* (anti-pattern #134) | Compliant: test mode's shows and hides go through `NS.Fade` and read the logical `IsShown`, pinned by test_fade's TS-5 case with F6's second frame. |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant, unchanged: the fixture names real Forever ids only. |
| preview-mode, *The in-game simulator* (Compat routing and `seam:Unwrapped()`, the refusals, no sends, no SavedVariables, a clean stop, the step panel on every start route anti-pattern #126, three surfaces onto one handler anti-pattern #112) | Compliant, unchanged since 2026-12-16 (no file of the simulator moved). |
| preview-mode, *Sample characters*, rules 1 to 6 (anti-pattern #128) | Compliant, unchanged. |
| preview-mode, *Kept current at every release* | One fidelity row, TS-1. |
| slash-commands (the `test` and `sim` verbs and their refusals, slash-commands-§7) | Compliant, unchanged. |
| localization | TS-1 adds one label through `L`; no name passes through `L`. |
| savedvariables | Test mode and the trip write nothing; F6's timer writes nothing. |
| testing (a test that cannot fail) | TS-1's case names its `-- red under:`. |
