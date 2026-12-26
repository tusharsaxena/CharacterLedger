# CharacterLedger: checklist, 2026-12-26 (standard v2.142.0)

Last release: 2.1.0-release (2026-12-17), 57 commits since. HEAD 098bd62 on master (the record commit of an earlier re-check; the code is c6a1699 "Release 2.2.0"). Re-run after the bump (c6a1699, merged and pushed), the owner's 2.2.0 ruling and both CurseForge sync passes.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; `git status --porcelain` empty (record left out); after `git fetch`, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:44 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); docs/forever-quirks.md stamp v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | check: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` 1437 passed, 0 failed, 1 skipped (1438); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 239 files; `pytest tools/seeds` 40 passed. bump: docs/automated-tests/20261226-112106/manifest.json (committed in c6a1699, run at c63b7cf, release 2.2.0) verdict green, lint/tests/perf/complexity all `pass`, complexity warnings 0, maxCcn 15, blindFiles 0 |
| releasing-§2.B5 | Interface numbers current | pass | CharacterLedger.toc:1 `16001` + AllowLoadGameType camelot / ExcludeLoadGameType standard (Forever shape, toc-file-§3); 16001 = clients-§1 Forever row; README badge Forever-1.60.1 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/forever-quirks.md present, stamp v2.142.0; no docs/midnight-quirks.md (not expected, Clients forever) |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is forever (single client) |
| releasing-§2.B8 | No smoke debt since last release | pass | 27 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/CharacterLedger --state open --label bug --label severity:critical` and `severity:high`: both empty (rc 0) |
| releasing-§2.B10 | Changed schema has upgrade test | pass | NS.SCHEMA_VERSION 22 -> 23 (core/Database.lua:6), step `to = 23` waypointProviderShared; tests/test_round7.lua:281 seeds stamp-22 profiles with waypoints.method/provider, runs the migration runner, asserts the provider values and method gone; passes in B4 |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a — owner waived for this release | base 2.1.0-release (newest capture docs/perf-analysis/20261210-122441 predates the tag). modules/RowTooltip.lua changes the row-tooltip fill (5711552, 80a815b). Since the morning's run only 76809a8 (modules/StatisticsData.lua, SD:Open's read split into locals) touched addon Lua: no hot handler. Owner ruling 2026-12-26 (CommonTasks docs/2026-12-26-RELEASE/00_PLAN.md): B11 waived for this release in CharacterLedger |
| releasing-§2.B12 | Version named everywhere | pass | CharacterLedger.toc `## Version: 2.2.0`; README.md Version History top row `2.2.0 | 2026-12-26`; core/Namespace.lua `NS.version = "2.2.0"`; docs/ARCHITECTURE.md build line 2.2.0; tests/wow_mock.lua `Version = "2.2.0"`; no README version badge; `git grep 2.1.0` outside history rows and frozen bundles: none |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs analysis: the morning's pass (clean) plus the delta 857c6ee..c6a1699 (76809a8, c63b7cf, c6a1699), then 098bd62 (docs/pre-release-checklist/2026-12-26/ only): local helpers in modules/StatisticsData.lua and tests/perf_budgets.lua, no doc names or cites them (`git grep 'StatisticsData.lua:[0-9]'` none); README Tests badge 1437 = docs/test-cases.md:1930 Total 1437 = gate total; version strings rolled by the bump; nothing to change |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (CharacterLedger.toc:15 X-Curse-Project-ID 1864857); docs/curseforge.json present at HEAD. Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md: the lead ran `/dev-copilot:wow-update-curseforge-project apply` for every published addon after the push; this addon's save PUT answered 200 with the 2.2.0 row and its public page shows 2.2.0 dated 2026-12-26; name, slug and summary equal the repo; no other managed source changed since the 2026-12-24/25 sync. Its *Second pass* section: this addon was already at 2.2.0 and its README has not changed since the first pass (only docs/pre-release-checklist/ did), so every published page names 2.2.0. No browser opened by this run (one browser, the lead's) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20261226-112106/ANALYSIS.md:101-114 "Preview and simulation data", Answer: Refreshed (2026-12-26 re-look, docs/test-sim/2026-12-26/, 63f9da0) |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 148 lines; the bump added only the 2.2.0 Version History row (`- ` items, `<br>` only, no placeholder); Usage counter unchanged from the morning: lead 0, Getting started 120, The window frame 166, Blocks and categories 144, Rows and the waypoint arrow 166, The Journal 113, Test mode, Sim mode and skins 245, configuration line README.md:87 26, total 980; Tests badge 1437 = test-cases Total. Other rules as the morning's pass |
| releasing-§2.W1 | Older smoke debt | warn | 227 checks not new and not cleared (themes below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | gh: bug+severity:medium 0, bug+severity:low 0, enhancement 0 |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots/ commit 2026-12-12; visual commits since the tag listed below. Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false (TOC, core/, modules/, settings/, locales/, libs/ changed) |

No id in the fetched releasing-§2 is missing from or retired against the command's descriptions; none of its descriptions is stale.

## B11: hot-path files (owner waived for this release)

- modules/RowTooltip.lua: the row tooltip written on GameTooltip on hover, on LibKa0s-TooltipBlock-1.0's roles, rules and bands (5711552 #142, 80a815b). A tooltip fill: hot path.
- libs/LibKa0s/TooltipBlock.lua, TooltipBlockRoles.lua (re-vendors v1.137.0 to v1.142.0): the library that fill calls.
- core/DebugLogSetup.lua, libs/LibKa0s/DebugLogTiming.lua: the OnUpdate is the long-frame watch, set only while wanted (libs/LibKa0s/DebugLogTiming.lua:209): debug-only, n/a.
- modules/WaypointArrow.lua (TS3-1): the sample label only, read when test mode shows; no OnUpdate change.
- modules/StatisticsData.lua (76809a8): SD:Open's read split into openTodo and readOrQueue, behavior unchanged; opened from the Statistics window, not a hot handler.

## B8: checks new since 2.1.0-release (all cleared)

27 checks, each `cleared`; ids in facts.json `smoke.since_tag`.

## W1: older open checks, by theme (227)

SM-DISP 65, SM-OPT 24, SM-TEST 12, SM-R5 12, SM-WIN 9, SM-JRN 8, SM-TIP 7, SM-REP 7, SM-CUR 7, SM-STAT 6, SM-FB 5, SM-REV 5, SM-HB-CL 5, SM-SEAM 4, SM-PROBE 4, SM-FEED 4, SM-PIN 4, SM-RV124A-CL 4, SM-LOAD 3, SM-ALR 3, SM-BAR 3, SM-LDB 3, SM-SIM 3, SM-FB2 3, SM-R6 3, SM-CFG 2, SM-SKIN 2, SM-SMW 2, SM-CS-CL 2, SM-BRK 1, SM-OFF 1, ISF-SM-01 1, SM-DIAG 1, SM-R7 1, SM-RV129-CL 1. Full list in facts.json `smoke.older_open`.

## W3: visual commits since the tag, newer than 2026-12-12

5711552 row tooltip on the library's role table, rules and bands; 006d4d8 boxed lists on LibKa0s's pooled reorder list; c21909c family window titles bounded; 68d8353 icon art cropped 0.08; 0febc6a family window rows on VirtualBand; 63f9da0 test mode's sample arrow label; plus the re-vendors v1.137.0 to v1.142.0.
