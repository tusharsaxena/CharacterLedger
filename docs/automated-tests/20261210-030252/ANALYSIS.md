# Analysis — 20261210-030252

- **Addon:** Ka0s Character Ledger 0.1.0
- **Verdict:** red
- **Commit:** 098ce4a (feat/2026-12-10-side-findings), clean
- **Previous run:** 20261209-201439

## Headline

This run is **red because the headless suite's process died, not because a case failed**. It ran under
the Forever kit profile (`KA0S_KIT_CLIENT=forever`; the addon's Clients value is `Forever`, so no Retail
run was made). [`tests.txt`](tests.txt) stops after 1231 `PASS` lines, inside the kit's `test_skin_values`
suite. No case failed, no traceback was printed, and there is no summary line, so the runner recorded
0/0/0 and `fail` ([`manifest.json`](manifest.json)). A truncated output with a nonzero exit and no Lua
error matches a process killed from outside, most likely by the bounded runner's memory limits while
the machine was loaded. The runner does not record the exit code, so this is an inference. The same
tree passed the suite in isolation straight afterwards (`--suite tests --no-bundle`: 1270 passed,
1 skipped, 1271 total), and the next bundle, `20261210-030804`, is the full green run of this commit.
Nothing to act on in the addon.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-201439 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 219 files | [`lint.txt`](lint.txt) | files 218 → 219 (the new `tests/test_sf_ccn.lua`); still 0/0 |
| tests | fail | 0 passed, 0 skipped, 0 failed, 0 total (no summary line: the process died) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | not comparable: no count was read. The inventory lists 1270 cases plus 1 skip |
| perf | pass | 17 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 17 → 17 scenarios |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 0 → 0; max CCN 15 → 14 |

| Metric | Value |
|---|---|
| Total NLOC | 46793 |
| Functions | 6615 |
| Avg NLOC / function | 6.6 |
| Avg CCN | 2.5 |
| Max CCN | 14 |
| Avg tokens / function | 61.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**tests (fail).** The output ends partway through the kit's suites, after the last addon suite and the
kit's eol, prose, layout-cap and lizard-sighted suites. It has no `FAIL` line, no error and no summary.
This is not a regression in the addon: the same commit's headless suite passes in isolation and in the
next bundle. It is a harness-level kill. A 124 (timeout) cannot be the cause, because the run was far
inside the 900 s clock (tests took 52.6 s, manifest `durationMs`). The likely cause is a 137 from the
process or tree memory bound. Because the runner reads only the summary line, it recorded the kill as
a failed suite with zero cases.

## What moved

- **lint:** 218 → 219 files, still 0/0.
- **tests:** no count read (see above). The inventory in [`test-cases.md`](test-cases.md) lists 1270
  cases and 1 skip, 12 more than the previous run's 1258. The new ones are the characterization
  cases in `tests/test_sf_ccn.lua` and `tests/test_round5_snap.lua`.
- **perf:** 17 scenarios, unchanged.
- **complexity:** the 13 functions that sat at exactly CCN 15 in the previous run are split, and max CCN
  is 15 → 14. NLOC 46275 → 46793 and functions 6522 → 6615 (the new helpers and test file). Avg CCN
  holds at 2.5, avg NLOC at 6.6, and avg tokens is 61.5 → 61.4.

## Complexity watch list

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Journal.lua` | 1464 | Already tracked as `F-007` (carried) |
| 1000–1500 (on notice) | `modules/Window.lua` | 1008 | Accepted, watched under `F-007` (carried) |
| 1000–1500 (on notice) | `tests/test_round6.lua` | 1489 | Accepted, watched under `F-007` (carried) |
| 1000–1500 (on notice) | `tests/test_surface_looks.lua` | 1229 | Accepted, watched under `F-007` (carried) |
| 1000–1500 (on notice) | `tests/test_surface_options.lua` | 1139 | Accepted, watched under `F-007` (carried) |

## Actions

None in the addon. The run is superseded by `20261210-030804` on the same commit. One idea is new here
and has no owner yet: the runner could record the headless suite's exit code, so that a 124 or 137 is
named rather than read as `fail` with zero cases. That change belongs in LibKa0s's `testkit/`, never in
this repo's vendored copy. It is noted here and not filed (no GitHub writes in this run).
