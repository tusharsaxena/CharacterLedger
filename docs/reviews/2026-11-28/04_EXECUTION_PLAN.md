# Execution plan: review 2026-11-28

Read this file alongside `01_FINDINGS.md` (F-001 to F-009) and `02_PROPOSED_CHANGES.md` (C-1 to C-7). There is **no upstream milestone**: no finding is `[upstream]`, and vendor sync with LibKa0s v1.117.0 is clean.

Green gate for every commit (CLAUDE.md):
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0)
- `python3 -m pytest -q -p no:cacheprovider tools/seeds`

Never stage, commit, push or bump the version without the owner's instruction.

## M1: Stand-up correctness (F-001)
**Done when:** C-1's two new cases are green with their `-- red under:` falsification shown (drop the line, see red, restore). `docs/test-cases.md` is regenerated and the README badge reads 1087/1087 in the same commit.

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T1.1 | test-author | F-001 / C-1 (cases first, red against HEAD) | `tests/test_disabled.lua` (or `tests/test_currencies.lua` + `tests/test_statistics.lua`) |
| T1.2 | lua-fixer | F-001 / C-1 | `core/CharacterLedger.lua` |
| T1.3 | doc-sync | inventory and badge | `docs/test-cases.md` (via `--list`), `README.md` |

T1.1, then T1.2, then T1.3 run serially.

**Checkpoint 1:** a human runs C-1 in client (`03_SMOKE_TESTS.md`) before M2.

## M2: Perf descriptor truth (F-002)
**Done when:** `tests/test_perf.lua` pins observed parents for `statisticsRead` (window, detached, top level). The descriptor declares `within`, and lines 32 and 39 are corrected. `windowRenderOff` `bytes/iter` equals `windowRenderOn` within the same `tests/perf.lua` run. The inventory and badge move in the same commit.

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T2.1 | lua-fixer | C-2 | `core/PerfSetup.lua`, `modules/Blocks.lua`, `modules/Window.lua`, `modules/Detached.lua`, `modules/Groups.lua`, `modules/StatisticsData.lua` |
| T2.2 | test-author | C-2 tests | `tests/test_perf.lua` |
| T2.3 | doc-sync | inventory, badge, `docs/performance.md` bucket row (`statisticsRead` within `windowRender`) | `docs/test-cases.md`, `README.md`, `docs/performance.md` |

**Checkpoint 2:** the first in-client capture (C-2 in `03`), recorded as a frozen `docs/perf-analysis/<stamp>/` bundle.

## M3: Rename completion and text fixes (F-004, F-005, F-006, F-008, F-009)
**Done when:** `git grep -n -E 'characterledger-windows|A1_CHARACTERLEDGER_MORE' -- ':!docs/reviews' ':!docs/audits'` prints nothing, `docs/perf-analysis/README.md` names `/cl` and `CharacterLedgerPerfDB`, and the locale suite is green.

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T3.1 | doc-sync | F-004 / C-4 | the 40 files that `git grep -l` lists. These include `modules/Window.lua`, `modules/Blocks.lua`-adjacent SMW headers, `modules/StatisticsData.lua`, `core/Database.lua`, `docs/ARCHITECTURE.md` and many `tests/*.lua` |
| T3.2 | doc-sync | F-005 / C-5 | `docs/perf-analysis/README.md` |
| T3.3 | ux-cleanup | F-008 / C-6, F-009 / C-7 | `settings/Slash.lua`, `modules/Alerts.lua`, `locales/enUS.lua` |
| T3.4 | test-refactorer (optional) | F-006 / C-5 | `tests/run.lua` + 88 `tests/*.lua` |

## M4: Complexity under the release gate (F-003; F-007 watched)
**Done when:** a scratch run of `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` reports **0 warnings** with no blind or crashed files, and every refactored function has a characterization case that was green **before** its refactor commit.

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T4.1 | lua-refactorer | `Compat.TradeSkillLink` | `core/Compat.lua` |
| T4.2 | lua-refactorer | `M.Merge`, `M.Normalize`, `G.Render` | `modules/Groups.lua` |
| T4.3 | lua-refactorer | `postClick`, `SO.MouseFoci` | `modules/SecureOverlay.lua` |
| T4.4 | lua-refactorer | `C.TooltipFontSize`, `C.SetIcon` | `modules/Chrome.lua` |
| T4.5 | lua-refactorer | `D.Refresh` | `modules/Detached.lua` |
| T4.6 | lua-refactorer | `bindCell` | `modules/Journal.lua` |
| T4.7 | lua-refactorer | `groups` (Diagnostics), `lines` (RepData) | `modules/Diagnostics.lua`, `modules/RepData.lua` |
| T4.8 | test-refactorer | the 3 test functions | `tests/test_round7.lua`, `tests/test_journal.lua`, `tests/test_round6.lua` |

Each T4.x is preceded by its characterization case in the module's suite. Any added case moves the inventory and badge in that commit.

**Checkpoint 3:** a human runs C-3's nine in-client checks (overlay clicks, combat refusal, merges) after T4.2 and T4.3.

## Critical path and concurrency map

- **Must serialize:**
  - **T2.1 and T4.2** both touch `modules/Groups.lua` (C-2 sets the render bucket in `G.Render`, which T4.2 refactors). Do T2.1 first.
  - **T2.1 and T4.5** both touch `modules/Detached.lua`. T2.1 first.
  - **T2.1 and T3.1** both touch the SMW header comments of `modules/Window.lua`, `modules/StatisticsData.lua` and `modules/Groups.lua`'s neighbors. Land T3.1 before or after M2, never interleaved.
  - **T3.1 and T4.8** share `tests/test_round7.lua` (line 618 cites the broken spec path). Serialize them. (T3.1 and T4.6 are disjoint: `modules/Journal.lua` carries no broken reference.)
  - **T3.3 and T3.4** both touch locale-adjacent tests only if `tests/test_slash.lua` asserts help text. Serialize when it does.
  - **T1.3, T2.3 and every task that adds cases** write `docs/test-cases.md` and `README.md`. Each regenerates the inventory at its own commit, so they serialize by commit order.
- **Parallelizable:**
  - T4.1, T4.3, T4.4, T4.7 (disjoint files), alongside each other and alongside M3's T3.2 and T3.3.
  - T1.2 against T3.2 and T3.3.

## Commit strategy (one commit per task; the owner stages and commits)

Commit subjects:
- `CL-03: stand-up re-reads currencies and re-arms the Statistics watch (F-001)`
- `CL-04: declare and observe statisticsRead's nesting under the render buckets (F-002)`
- `CL-05: point the SMW provenance references back at the dated docs (F-004)`
- `CL-06: perf-analysis README and help/alert text after the rename (F-005, F-008, F-009)`
- `CL-07: rename the test harness global to CL_TEST (F-006)` (optional)
- `CL-08..CL-15: characterize and simplify <function> under CCN 15 (F-003)`, one per T4.x

Every commit body ends with the session's attribution lines.
