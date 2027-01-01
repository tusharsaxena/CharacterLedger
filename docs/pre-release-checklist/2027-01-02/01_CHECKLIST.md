# CharacterLedger: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 99 commits since, merges included. HEAD 10c7f3df on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:44 v1.152.0 = newest remote tag v1.152.0; `test_vendor_sync` is part of the gate of B4, which passed at HEAD |
| releasing-§2.B3 | Standard reference current | pass | three places present; docs/forever-quirks.md stamp 2.154.0 = current 2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD 10c7f3df, in a clone of that commit: Total: 0 warnings / 0 errors in 242 files; Forever 1521 passed, 0 failed, 1 skipped, 1522 total (4 shards). The battery, docs/automated-tests/20270101-114059 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface number current | pass | CharacterLedger.toc:1 `16001`, Forever shape (lines 2 and 3) = clients-§1's table = the chain's `forever=16001`; README.md:3 badge 1.60.1, `badges_match` true. No Retail number is carried |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/forever-quirks.md present at 2.154.0; docs/midnight-quirks.md absent, as Clients forever asks |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is forever |
| releasing-§2.B8 | No smoke debt since the last release | pass | `smoke.blocking` is empty: all 40 checks new since 2.2.0-release are cleared. f5654f1 wrote 37 of them as `pass (the owner's word, 2027-01-01)`. Listed below |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/CharacterLedger --state open --label bug` with severity:critical and severity:high: both empty, rc 0 |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` false: NS.SCHEMA_VERSION 23 at the tag and at HEAD (core/Database.lua:6), no migration step added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | A tooltip fill changed (`RT.ShowEntry`, modules/RowTooltip.lua:720, ea9d59e) and so did code behind `UNIT_AURA` (modules/Bonuses.lua:189, 86cd9ba). The newest capture, docs/perf-analysis/20261210-122441 (890bfea, 2026-12-10), is older than the tag. No performance-§12 exemption. The waiver is in the attempt file (b654a5f). The change is small; see below |
| releasing-§2.B12 | Version named everywhere | owed | read after the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table |
| releasing-§2.B14 | CurseForge page matches the repo | owed | after the bump (`/dev-copilot:wow-update-curseforge-project apply`); docs/curseforge.json is at HEAD and the TOC carries project 1864857 |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-114059/ANALYSIS.md, *Preview and simulation data*: Deferred, for one P2 row the owner answered `leave` (SIM:2026-12-14:TS-9). docs/test-sim/2026-12-31-3/03_FIX_LIST.md: P1 none. `holds --step sim` names 0949188 as a change since that look; its diff is two comment lines and touches no sample data, and no new look was made |
| releasing-§2.B16 | README passes the README check | pass | No finding. Its changed lines were read against the code. 148 lines, Usage 1130 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-3 (standard v2.154.0) has one such row, SM-37. Closed by 17bde84: core/CharacterLedger.lua:164 calls `NS.RowTooltip.ForgetLook()` on the stand-up. Read at 62025bb; `git diff 62025bb..HEAD` touches only docs/smoke-tests.md and docs/pre-release-checklist/ |
| releasing-§2.B18 | The log can explain a bug, no unsafe debug line | pass | docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md: nothing to fix; 04_PLAN.md: closed. `holds --step debug` prints holds |
| releasing-§2.W1 | Older smoke debt | warn | 225 older checks not cleared (themes below; ids in facts.json `smoke.older_open`) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | bug severity:medium 0, bug severity:low 0, enhancement 0; the repo has no open issue |
| releasing-§2.W3 | Screenshots older than the look | warn | newest commit under media/screenshots/ 2026-12-27; later visual commits: 03337e3 (toast settings), d989fc6 (Journal settings), ea9d59e (Layout page), efce60c (Bars page), 2bd98c9 (Poisons row). Showcase: captured at c12c9c8 (2026-12-12), 93 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players` false: core/, defaults/, modules/, settings/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked against the current build | warn | `seeds.py status --flavor forever --foreverdb-tag v2027.01.01.381`: NEW. The game build has not moved (1.60.1.71619, the one last ruled); only the ForeverDB tag has, from v2026.12.31.377 |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none open: SM-34, SM-38 and SM-39 were fixed (below) |
| releasing-§2.W7 | Noisy debug output and small gaps | pass | no open row. Counts: 165 lines in a normal session, 3 in a steady state of 100 passes, 91 in the report (92 while disabled) |

## What changed since the last record (2027-01-01, at a4fd8f0a)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- 10c7f3d Docs: last sync before 2.3.0 (every entry of the minimap button's menu)
- 05a58e6 Docs: last sync before 2.3.0 (README missed the new window, tooltip and alert settings; a library minor)

## The last docs sync

- README.md did not name Tool window scale, the row tooltip and click hint switches, the Journal's scale, opacity and strata, the trainer popup's scale and height, and the toast's duration, scale and sound channel.
- docs/known-limitations.md cited Launcher minor 11; the vendored library is minor 12.
- docs/settings-panel.md left the library's Open settings and Open skin selector out of the minimap menu.
- Note, not a finding: SD:UnregisterEvents and B:SetAllCollapsed are called by tests only.

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of a4fd8f0a.

No id is missing from or retired against the fetched list, and no description of one is stale.

## B8: checks new since 2.2.0-release, all cleared

| Id | Line | State | Why it counts |
|---|---|---|---|
| SM-OFF-2 | docs/smoke-tests.md:702 | cleared | new since tag |
| SM-OFF-3 | docs/smoke-tests.md:706 | cleared | new since tag |
| SM-OFF-4 | docs/smoke-tests.md:711 | cleared | new since tag |
| SM-TEST-12 | docs/smoke-tests.md:723 | cleared | id line changed since tag |
| SM-FEED-4 | docs/smoke-tests.md:1181 | cleared | id line changed since tag |
| SM-CL21-1 | docs/smoke-tests.md:1888 | cleared | id line changed since tag |
| SM-FADE-11 | docs/smoke-tests.md:2015 | cleared | new since tag |
| SM-FADE-12 | docs/smoke-tests.md:2017 | cleared | new since tag |
| SM-FADE-13 | docs/smoke-tests.md:2019 | cleared | new since tag |
| SM-FIG-1 | docs/smoke-tests.md:2560 | cleared | new since tag |
| SET-1 | docs/smoke-tests.md:2572 | cleared | new since tag |
| SET-2 | docs/smoke-tests.md:2577 | cleared | new since tag |
| SET-3 | docs/smoke-tests.md:2583 | cleared | new since tag |
| SET-4 | docs/smoke-tests.md:2588 | cleared | new since tag |
| SET-5 | docs/smoke-tests.md:2593 | cleared | new since tag |
| SET-6 | docs/smoke-tests.md:2600 | cleared | new since tag |
| SET-7 | docs/smoke-tests.md:2607 | cleared | new since tag |
| SET-8 | docs/smoke-tests.md:2613 | cleared | new since tag |
| SET-9 | docs/smoke-tests.md:2619 | cleared | new since tag |
| SET-10 | docs/smoke-tests.md:2624 | cleared | new since tag |
| SET-11 | docs/smoke-tests.md:2628 | cleared | new since tag |
| SET-12 | docs/smoke-tests.md:2631 | cleared | new since tag |
| SM-TS-23 | docs/smoke-tests.md:2644 | cleared | new since tag |
| SM-TS-24 | docs/smoke-tests.md:2650 | cleared | new since tag |
| SM-TS-25 | docs/smoke-tests.md:2654 | cleared | new since tag |
| SM-TS-26 | docs/smoke-tests.md:2664 | cleared | new since tag |
| SM-SEED1231-1 | docs/smoke-tests.md:2675 | cleared | new since tag |
| SM-SEED1231-2 | docs/smoke-tests.md:2681 | cleared | new since tag |
| SM-SEED1231-3 | docs/smoke-tests.md:2685 | cleared | new since tag |
| SM-SEED1231-4 | docs/smoke-tests.md:2690 | cleared | new since tag |
| SM-SEED1231-5 | docs/smoke-tests.md:2693 | cleared | new since tag |
| SM-SEED1231-6 | docs/smoke-tests.md:2697 | cleared | new since tag |
| SM-DBG-1 | docs/smoke-tests.md:2708 | cleared | new since tag |
| SM-DBG-2 | docs/smoke-tests.md:2712 | cleared | new since tag |
| SM-DBG-3 | docs/smoke-tests.md:2717 | cleared | new since tag |
| SM-DBG-4 | docs/smoke-tests.md:2722 | cleared | new since tag |
| SM-DBG-5 | docs/smoke-tests.md:2727 | cleared | new since tag |
| SM-DBG-6 | docs/smoke-tests.md:2732 | cleared | new since tag |
| SM-DBG-7 | docs/smoke-tests.md:2737 | cleared | new since tag |
| REL-LOAD-1 | docs/smoke-tests.md:2744 | cleared | id line changed since tag |

## B11: what changed

In normal play:

- modules/RowTooltip.lua:720, `RT.ShowEntry`, the row tooltip's fill (ea9d59e, 17bde84): it returns first when *Show row tooltips* is
  off, and `hintLines` (line 298) skips the click hints when *Show click hints* is off. Both read one kept record, `look()` (line 280),
  which reads the settings once after a change and not at each hover. With both switches on, the default, the same lines are drawn.
- modules/Bonuses.lua:189, `parseBuffs`, reached from `UNIT_AURA` through a debounce (86cd9ba): one comparison for the debug trace.
- modules/StatData.lua:300, `S:Scan`, reached from `UNIT_STATS` and its kind through a debounce (86cd9ba, e404c31): a count of hidden
  stats, compared once a scan.
- modules/GroupsSnap.lua:124, `S.Targets`, reached from the drag's `OnUpdate` (line 281) while a window is dragged (1aee644): it asks
  `NS.Fade.Shown(f)` where it asked `f:IsShown()`.

The offline figures hold (perf 17 scenarios, budgets 63/63), but the offline suite never stands in for a capture. The owner waived B11 for this release.

Not hot paths, read from their diffs: libs/LibKa0s/TooltipBlockRoles.lua adds methods this addon does not call; the picker's `OnUpdate`
in libs/LibKa0s/OptionsSkinPicker.lua is outside the diff; no other vendored line adds an `OnUpdate`. modules/SecureOverlay.lua's combat
handlers gained a line built only while logging is on.

## B13: what was read

Report-only, at 62025bb, and not repeated at a4fd8f0, where only Result text and this record differ. By script over the live docs and the addon's own code comments: relative links, anchors, cited paths, line
numbers past the end of a file, the documentation map against docs/, the 1500-line cap, the 30 slash commands against
docs/slash-dispatch.md and the README, and the passed count in docs/testing.md:26 against docs/test-cases.md. The cited paths that
are not in the tree name other repos, the game's own files, retired files or planned splits, and each says so.

By hand: the three fixed findings, and the line each row of the settings page's fixed values cites. Since this morning's full read at
e97176f the only live files that changed are docs/smoke-tests.md, docs/automated-tests/RESULTS.md and the two comments; their diffs
were read. The dead-export search, the message and shim counts and the schema defaults rest on that read, because no line of code
has changed since.

## B17 and W6: rows of docs/audits/2026-12-31-3

| Row | Grade | Closed by | Read at HEAD |
|---|---|---|---|
| SM-37 | Medium | 17bde84 | core/CharacterLedger.lua:164 |
| SM-34 | Low | 1a61500 | tests/perf_budgets.lua:194: ceiling 200600 bytes; the battery measured 196601 |
| SM-38 | Low | b054d90 | CharacterLedger.toc:94: the line's comment says LOAD-BEARING and names `NS.Constants` and its file |
| SM-39 | Low | 1aee644 | modules/GroupsSnap.lua:128: reads `NS.Fade.Shown(f)` |

## W1: older open checks, by theme (225)

SM-DISP 65, SM-OPT 24, SM-R5 12, SM-TEST 11, SM-WIN 9, SM-JRN 8, SM-TIP 7, SM-REP 7, SM-CUR 7, SM-STAT 6, SM-FB 5, SM-REV 5, SM-HB-CL 5, SM-SEAM 4, SM-PROBE 4, SM-PIN 4, SM-RV124A-CL 4, SM-LOAD 3, SM-ALR 3, SM-BAR 3, SM-LDB 3, SM-SIM 3, SM-FB2 3, SM-FEED 3, SM-R6 3, SM-CFG 2, SM-SKIN 2, SM-SMW 2, SM-CS-CL 2, SM-BRK 1, SM-OFF 1, ISF-SM-01 1, SM-DIAG 1, SM-R7 1, SM-RV129-CL 1.
