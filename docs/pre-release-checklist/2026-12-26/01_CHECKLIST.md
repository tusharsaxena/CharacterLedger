# CharacterLedger: checklist, 2026-12-26 (standard v2.142.0)

Last release: 2.1.0-release (2026-12-17), 55 commits since. HEAD c63b7cf on master.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; `git status --porcelain` empty (record left out); after `git fetch`, 0 behind origin/master (2 ahead: 76809a8, c63b7cf) |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:44 v1.142.0 = newest remote tag v1.142.0 (byte identity proved in Step 2's battery) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); docs/forever-quirks.md stamp v2.142.0 = current (8071c36) |
| releasing-§2.B4 | Four-suite battery | owed — Step 2 | bump-version Step 2 runs the battery (both halves); the commit gate was not run here |
| releasing-§2.B5 | Interface numbers current | pass | CharacterLedger.toc:1 `16001` + AllowLoadGameType camelot / ExcludeLoadGameType standard (Forever shape, toc-file-§3); 16001 = clients-§1 Forever row (clients.md:18); README badge Forever-1.60.1 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/forever-quirks.md present, stamp v2.142.0; no docs/midnight-quirks.md (not expected, Clients forever) |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is forever (single client) |
| releasing-§2.B8 | No smoke debt since last release | pass | 27 checks new since 2.1.0-release, all cleared (results dated 2026-12-19 to 2026-12-26); `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/CharacterLedger --state open --label bug --label severity:critical` and `severity:high`: both empty (rc 0) |
| releasing-§2.B10 | Changed schema has upgrade test | pass | NS.SCHEMA_VERSION 22 -> 23 (core/Database.lua:6), step `to = 23` waypointProviderShared; tests/test_round7.lua:281 seeds stamp-22 profiles with waypoints.method/provider, runs the migration runner, asserts the provider values and method gone; must pass in Step 2's battery |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a — owner waived for this release | base 2.1.0-release (newest capture docs/perf-analysis/20261210-122441 predates the tag). modules/RowTooltip.lua changes the GameTooltip row-tooltip fill (5711552, 80a815b). Owner ruling 2026-12-26 (CommonTasks docs/2026-12-26-RELEASE/00_PLAN.md): B11 waived for this release in CharacterLedger, no fresh in-game capture |
| releasing-§2.B12 | Version named everywhere | owed — Step 4 | TOC 2.1.0 = at tag 2.1.0; bump not yet run |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs analysis, this morning's full pass (clean) plus the delta since 33eb29a: README Tests badge 1437 = docs/test-cases.md Total 1437 (test_round7 38 -> 39 with TS3-1's case); docs/module-map.md WaypointArrow row names the new `sampleLabel` Chat-only wording (modules/WaypointArrow.lua:311-316); locale key added and used; nothing to change |
| releasing-§2.B14 | CurseForge page matches repo | owed — after the bump | published (CharacterLedger.toc X-Curse-Project-ID 1864857); docs/curseforge.json present at HEAD; `/dev-copilot:wow-update-curseforge-project apply` once the bump is on master and pushed (releasing-§4 step 6) |
| releasing-§2.B15 | Test and sim data re-looked at | owed — Step 1b | bump-version Step 1b records it in the release bundle's ANALYSIS.md |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 147 lines; counter: lead 0, Getting started 120, The window frame 166, Blocks and categories 144, Rows and the waypoint arrow 166, The Journal 113, Test mode, Sim mode and skins 245, configuration line README.md:87 26, total 980; no table. Slash parity: `/cl config` now in the configuration line (d45526b); `probe` left to help by the owner's 2026-12-26 B16 ruling. Other rules as this morning's pass |
| releasing-§2.W1 | Older smoke debt | warn | 227 checks not new and not cleared (themes below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | gh: bug+severity:medium 0, bug+severity:low 0, enhancement 0 |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots/ commit 2026-12-12; visual commits since the tag listed below. Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false (TOC, core/, modules/, settings/, locales/, libs/ changed) |

No id in the fetched releasing-§2 is missing from or retired against the command's descriptions; none of its descriptions is stale.

## B11: hot-path files (owner waived for this release)

- modules/RowTooltip.lua: the row tooltip written on GameTooltip on hover, now on LibKa0s-TooltipBlock-1.0's roles, rules and bands (5711552 #142, 80a815b). A tooltip fill: hot path.
- libs/LibKa0s/TooltipBlock.lua, TooltipBlockRoles.lua (re-vendors v1.137.0 to v1.142.0): the library that fill calls.
- core/DebugLogSetup.lua, libs/LibKa0s/DebugLogTiming.lua: the OnUpdate is the long-frame watch, set only while wanted (libs/LibKa0s/DebugLogTiming.lua:209): debug-only, n/a.
- modules/WaypointArrow.lua (TS3-1): the sample label only, read when test mode shows; no OnUpdate change.

## B8: checks new since 2.1.0-release (all cleared)

27 checks, each `cleared`; ids in facts.json `smoke.since_tag`.

## W1: older open checks, by theme (227)

SM-DISP 65, SM-OPT 24, SM-TEST 12, SM-R5 12, SM-WIN 9, SM-JRN 8, SM-TIP 7, SM-REP 7, SM-CUR 7, SM-STAT 6, SM-FB 5, SM-REV 5, SM-HB-CL 5, SM-SEAM 4, SM-PROBE 4, SM-FEED 4, SM-PIN 4, SM-RV124A-CL 4, SM-LOAD 3, SM-ALR 3, SM-BAR 3, SM-LDB 3, SM-SIM 3, SM-FB2 3, SM-R6 3, SM-CFG 2, SM-SKIN 2, SM-SMW 2, SM-CS-CL 2, SM-BRK 1, SM-OFF 1, ISF-SM-01 1, SM-DIAG 1, SM-R7 1, SM-RV129-CL 1. Full list in facts.json `smoke.older_open`.

## W3: visual commits since the tag, newer than 2026-12-12

5711552 row tooltip on the library's role table, rules and bands; 006d4d8 boxed lists on LibKa0s's pooled reorder list; c21909c family window titles bounded; 68d8353 icon art cropped 0.08; 0febc6a family window rows on VirtualBand; 63f9da0 test mode's sample arrow label; plus the re-vendors v1.137.0 to v1.142.0.
