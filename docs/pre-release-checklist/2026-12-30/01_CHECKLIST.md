# CharacterLedger: checklist, 2026-12-30 (check, standard v2.153.1)

Last release: 2.2.0-release (2026-12-26), 16 commits since. HEAD d09919f on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` = 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:44 v1.150.0 = newest remote tag v1.150.0; the vendor-sync cases pass in the gate run of B4 |
| releasing-§2.B3 | Standard reference current | pass | three places present; docs/forever-quirks.md stamp v2.153.1 = current |
| releasing-§2.B4 | Four-suite battery | block | quick gate at HEAD is red: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` 1444 passed, 1 failed, 1 skipped, the same with `--jobs auto`; `ka0s-bounded luacheck .` 0/0 in 239 files; `pytest tools/seeds` 40 passed. No release battery for 2.3.0 (`holds --step tests --version 2.3.0`: "there is no release battery for 2.3.0 under docs/automated-tests/"). Detail below |
| releasing-§2.B5 | Interface number current | pass | CharacterLedger.toc:1 `16001`, Forever shape (lines 2 and 3); clients-§1 table 16001 = the chain's `forever=16001`; README.md:3 badge 1.60.1, `badges_match` true. No Retail number is carried |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/forever-quirks.md present at v2.153.1; docs/midnight-quirks.md absent, as Clients forever asks |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is forever |
| releasing-§2.B8 | No smoke debt since the last release | block | 2 of 5 checks new since 2.2.0-release have a blank Result: SM-FADE-13 (docs/smoke-tests.md:2005) and SM-FIG-1 (docs/smoke-tests.md:2546) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/CharacterLedger --state open --label bug` with `severity:critical` and `severity:high`: both empty, rc 0 |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` false: NS.SCHEMA_VERSION 23 at the tag and at HEAD (core/Database.lua:6), no migration step added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed since 2.2.0-release: the diff of the listed files adds or edits no OnUpdate, combat event or tooltip-fill handler this addon runs. Detail below |
| releasing-§2.B12 | Version named everywhere | owed | read after the bump |
| releasing-§2.B13 | No doc drift outside the README | block | 5 findings, listed below. The chain stopped before its docs step |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json present at HEAD; published (CharacterLedger.toc:15). After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | block | no release bundle for 2.3.0, so no write-up records the re-look; the newest one (docs/automated-tests/20261226-112106) is 2.2.0's. The newest fix list, docs/test-sim/2026-12-26/03_FIX_LIST.md, has no P1 row |
| releasing-§2.B16 | README passes the README check | pass | README.md, 148 lines, no finding. Usage counter: lead 0, Getting started 120, The window frame 166, Blocks and categories 144, Rows and the waypoint arrow 166, The Journal 113, Test mode, Sim mode and skins 245, configuration line README.md:87 26, total 980. Badges, section order, Credits, links and slash parity hold; Tests badge 1445 = the docs/test-cases.md Total |
| releasing-§2.B17 | No open MUST deviation at Medium or above | block | docs/audits/2026-12-30 (standard v2.153.1): SM-28, Medium, MUST, open. No commit claims it, and at HEAD NS.StandDown (core/CharacterLedger.lua) still never calls NS.Broker.HideTooltip |
| releasing-§2.B18 | The log can explain a bug, no unsafe debug line | not evaluated | `holds --step debug`: "there is no debug coverage bundle yet". It blocks; the chain stopped before its debug step |
| releasing-§2.W1 | Older smoke debt | warn | 227 older checks not cleared (themes below; ids in facts.json `smoke.older_open`) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | bug severity:medium 0, bug severity:low 0, enhancement 0; the repo has no open issue |
| releasing-§2.W3 | Screenshots older than the look | warn | newest commit under media/screenshots/ 2026-12-27; later visual commits: 2a86511 (new Tool window scale row, default sentences in tooltips), 74f45d8 (that row's tooltip). Showcase: captured at c12c9c8 (2026-12-12), 68 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `nothing_for_players` false: core/, defaults/, modules/, settings/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked against the current build | warn | `tools/seeds/seeds.py status --flavor forever`: "NEW 1.60.1.71619 (last ruled 1.60.1.71139, 2026-11-29-forever)". The seeds step could not run (`foreverdb.py` fails on ForeverDB_API.lua) |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 5 roots: SM-29 (open-window checks), SM-30 (TOC load-order comments), SM-31 (simulator panel hook), SM-32 (Loading row), SM-33 (documentation map); 17 with dependents (SM-28a, SM-30a to SM-30k) |
| releasing-§2.W7 | Noisy debug output and small gaps | not evaluated | no debug coverage bundle to read |

No id is missing from or retired against the fetched list, and no description of one is stale.

## B4: the failing case

`tests/test_sample_names.lua:42`, "sample names: no Sample\*/Mock\* name literal outside tests/, libs/ and the frozen docs", fails on
`docs/settings/2026-12-30/03_PROPOSAL.md:31`. The case reads every tracked file for a made-up character name, and that line's one-word
heading has the same shape. No addon code is wrong. The file came in with d09919f; the settings step reported a green gate, but HEAD is red.
The case's `SKIP` list (line 15) names the other frozen stores and not `docs/settings/`, which d09919f added to the documentation map.
Two ways to clear it: add `^docs/settings/` to `SKIP`, or reword the heading.

The battery also waits for the open questions and for the steps after seeds.

## B8: checks new since 2.2.0-release

| Id | Line | State | Why it counts |
|---|---|---|---|
| SM-CL21-1 | docs/smoke-tests.md:1874 | cleared | id line changed since tag |
| SM-FADE-11 | docs/smoke-tests.md:2001 | cleared | new since tag |
| SM-FADE-12 | docs/smoke-tests.md:2003 | cleared | new since tag |
| SM-FADE-13 | docs/smoke-tests.md:2005 | blank | new since tag |
| SM-FIG-1 | docs/smoke-tests.md:2546 | blank | new since tag |

## B11: what changed, and why none of it is a hot path

- modules/Journal.lua: the side cards' anchors and colors and the removed rule under the tabs, all built once. No handler.
- core/WidgetsSetup.lua, defaults/Profile.lua, settings/General.lua: a comment, a default and a settings row.
- libs/LibKa0s/TooltipBlockRoles.lua: three new methods (`Header`, `Gap`, `Hint`). This addon calls none of them; the methods
  modules/RowTooltip.lua fills with are unchanged.
- libs/LibKa0s/OptionsSkinPicker.lua: has an OnUpdate, but the diff touches only where the window is placed.
- libs/LibKa0s/Charts\*, StepperIndex, Verdict\*, CalloutSettings, Export and Icon files: this addon calls none of them.
- libs/LibKa0s/DebugLog\*, PerfPanel, SimPanel\*: window placement and scale, no handler.
- The remaining Options\* and Widgets\* files: settings rows and tool window scale, run on a click or a hover in the panel.

## B13: findings

The documentation map, slash table, schema and settings rows, comment citations, doc links and uncalled functions were checked too, with no
other finding. This was a report-only read; `/dev-copilot:sync-docs` itself has not run since the last release.

| Where | Finding |
|---|---|
| docs/testing.md:26 | says 1444 passed, 1445 in all; the suite declares 1446 cases, and the docs/test-cases.md Total is 1445 |
| docs/ARCHITECTURE.md:325 | `modules/Journal.lua` (1487 lines); it has 1490 |
| docs/module-map.md:294, 298 | the same count, and "13 lines short" of the cap; it is 10 short |
| docs/ARCHITECTURE.md:327, docs/module-map.md:296 | `locales/enUS.lua` (1005 lines); it has 1006 |
| docs/ARCHITECTURE.md:292 | the list of frozen stores leaves out `docs/pre-release-checklist/` (asked as SM-33) |

## B17: open rows of docs/audits/2026-12-30

- SM-28 (Medium, MUST): core/CharacterLedger.lua, NS.StandDown. The broker feed's tooltip stays up when the addon is disabled or a
  performance capture starts while the pointer rests on it. No commit closes any row of this audit.

## W1: older open checks, by theme (227)

SM-DISP 65, SM-OPT 24, SM-TEST 12, SM-R5 12, SM-WIN 9, SM-JRN 8, SM-TIP 7, SM-REP 7, SM-CUR 7, SM-STAT 6, SM-FB 5, SM-REV 5, SM-HB-CL 5, SM-SEAM 4, SM-PROBE 4, SM-FEED 4, SM-PIN 4, SM-RV124A-CL 4, SM-LOAD 3, SM-ALR 3, SM-BAR 3, SM-LDB 3, SM-SIM 3, SM-FB2 3, SM-R6 3, SM-CFG 2, SM-SKIN 2, SM-SMW 2, SM-CS-CL 2, SM-BRK 1, SM-OFF 1, ISF-SM-01 1, SM-DIAG 1, SM-R7 1, SM-RV129-CL 1.
