# CharacterLedger: release checklist, 2027-01-02

HEAD 946f7b9a on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 1977f46b^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 946f7b9a after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:44 v1.152.0 = newest remote tag v1.152.0; `test_vendor_sync` is part of the gate of B4, which passed at HEAD |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: three places present; docs/forever-quirks.md stamp 2.154.0 = current 2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (1977f46b, the same tree as HEAD): Total: 0 warnings / 0 errors in 242 files; 1521 passed, 0 failed, 1 skipped, 1522 total (4 shards). The battery docs/automated-tests/20270101-114059 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface number current | pass | carried from the ready record of 2027-01-02: CharacterLedger.toc:1 `16001`, Forever shape (lines 2 and 3) = clients-§1's table = the chain's `forever=16001`; README.md:3 badge 1.60.1, `badges_match` true. No Retail number is carried |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/forever-quirks.md present at 2.154.0; docs/midnight-quirks.md absent, as Clients forever asks |
| releasing-§2.B7 | Dual-client loads clean | n/a | carried from the ready record of 2027-01-02: roster Clients is forever |
| releasing-§2.B8 | No smoke debt since the last release | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: all 40 checks new since 2.2.0-release are cleared. f5654f1 wrote 37 of them as `pass (the owner's word, 2027-01-01)`. Listed below |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/CharacterLedger --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: `schema.changed` false: NS.SCHEMA_VERSION 23 at the tag and at HEAD (core/Database.lua:6), no migration step added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf", no further reason given) | carried from the ready record of 2027-01-02: A tooltip fill changed (`RT.ShowEntry`, modules/RowTooltip.lua:720, ea9d59e) and so did code behind `UNIT_AURA` (modules/Bonuses.lua:189, 86cd9ba). The newest capture, docs/perf-analysis/20261210-122441 (890bfea, 2026-12-10), is older than the tag. No performance-§12 exemption. The waiver is in the attempt file (b654a5f). The change is small; see below |
| releasing-§2.B12 | Version named everywhere | pass | `CharacterLedger.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:10` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 5 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 946f7b9a: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-114059/ANALYSIS.md, *Preview and simulation data*: Deferred, for one P2 row the owner answered `leave` (SIM:2026-12-14:TS-9). docs/test-sim/2026-12-31-3/03_FIX_LIST.md: P1 none. `holds --step sim` names 0949188 as a change since that look; its diff is two comment lines and touches no sample data, and no new look was made |
| releasing-§2.B16 | README passes the README check | pass | carried from the ready record of 2027-01-02: No finding. Its changed lines were read against the code. 148 lines, Usage 1130 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31-3 (standard v2.154.0) has one such row, SM-37. Closed by 17bde84: core/CharacterLedger.lua:164 calls `NS.RowTooltip.ForgetLook()` on the stand-up. Read at 62025bb; `git diff 62025bb..HEAD` touches only docs/smoke-tests.md and docs/pre-release-checklist/ |
| releasing-§2.B18 | The log can explain a bug, no unsafe debug line | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-3/03_FIX_LIST.md: nothing to fix; 04_PLAN.md: closed. `holds --step debug` prints holds |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 225 older checks not cleared (themes below; ids in facts.json `smoke.older_open`) |
| releasing-§2.W2 | Open lesser bugs and enhancements | pass | carried from the ready record of 2027-01-02: bug severity:medium 0, bug severity:low 0, enhancement 0; the repo has no open issue |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: newest commit under media/screenshots/ 2026-12-27; later visual commits: 03337e3 (toast settings), d989fc6 (Journal settings), ea9d59e (Layout page), efce60c (Bars page), 2bd98c9 (Poisons row). Showcase: captured at c12c9c8 (2026-12-12), 93 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `nothing_for_players` false: core/, defaults/, modules/, settings/ and libs/ changed |
| releasing-§2.W5 | Seed lists checked against the current build | warn | carried from the ready record of 2027-01-02: `seeds.py status --flavor forever --foreverdb-tag v2027.01.01.381`: NEW. The game build has not moved (1.60.1.71619, the one last ruled); only the ForeverDB tag has, from v2026.12.31.377 |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: none open: SM-34, SM-38 and SM-39 were fixed (below) |
| releasing-§2.W7 | Noisy debug output and small gaps | pass | carried from the ready record of 2027-01-02: no open row. Counts: 165 lines in a normal session, 3 in a steady state of 100 passes, 91 in the report (92 while disabled) |

## B13: the files changed since the ready record

- `CharacterLedger.toc`
- `README.md`
- `core/Namespace.lua`
- `docs/ARCHITECTURE.md`
- `tests/wow_mock.lua`
