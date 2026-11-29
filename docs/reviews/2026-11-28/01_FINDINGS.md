# Findings: Ka0s Character Ledger (principal-engineer review, 2026-11-28)

**Verdict: minor issues.** Nothing here blocks a normal session. There are two real functional gaps on the stand-up path (F-001), one perf-descriptor defect that makes a `/cl perf` report double-count (F-002), and the release gate is red on complexity (F-003). The CL-01 rename also left a trail of broken provenance pointers behind it (F-004).

**Resolved scope:** the whole addon at `d1662bd` on `chore/2026-11-28-audit-review`. The scope directive was empty, and the WoW default is the full addon (overlay `scope`). The tree was clean and the branch had no commits over `master`. The review covers the authored code (`core/`, `defaults/`, `modules/`, `settings/`, `locales/`, `tests/` outside `tests/_kit/`, `tools/`), the TOC, `Bindings.xml` and the docs that this code cites. `libs/` and `tests/_kit/` were read only as vendored copies.

Repo profile: `profile=wow kind=addon` (`dev-copilot-profile`). This matches the caller's line.

Standards cross-check: the **Ka0s WoW Addon Standard v2.122.0 (2026-11-28)**, fetched over the network from `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master` (32 section files). The sibling `../WowAddonStandards` checkout was not used: its HEAD `b83f039` does not equal `origin/master` `1647801`.

## Measurement run

Every run went through `~/.claude/dev-copilot/bin/ka0s-bounded`, wrote its output to the session scratchpad and wrote nothing into the repo. Roster Clients is `forever` (`roster_clients.py CharacterLedger`), so every Lua run carried `KA0S_KIT_CLIENT=forever`. `tests/client_pin.lua` pins it anyway. The kit is revision 65.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 208 files | `ka0s-bounded luacheck .` |
| Headless suite | **pass**: 1085 passed, 0 failed, 1 skipped, 1086 total (exit 0) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua` |
| Fresh `--list` inventory | **pass**: byte-identical to the committed `docs/test-cases.md` after CR-normalization (`diff` empty); the README badge `Tests-1085/1085_passing` agrees | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua --list` |
| Seed tool | **pass**: 26 passed | `python3 -m pytest -q -p no:cacheprovider tools/seeds` |
| Offline perf | **ran** (exit 0), 9 scenarios. `windowRenderOff` 8712.4 B/iter, 20 api/iter. `windowRenderOn` 8712.7 B/iter, 22 api/iter. `statisticsFullRead` 400624.6 B/iter, 2085 api/iter. `statisticsRefresh` 277832.5 B/iter, 1079 api/iter. Its timings are for orientation only. | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/perf.lua` |
| Complexity (sighted) | **pass** (non-gating): 15 warnings, max CCN 25, 5777 functions, 40902 NLOC. The console line names no blind or crashed files. | `KA0S_KIT_CLIENT=forever ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | not applicable: there is no root `Makefile` | — |
| Vendor sync | **pass**: every tracked `libs/LibKa0s/*` and `tests/_kit/*` file is CR-normalized identical to `LibKa0s` tag `v1.117.0` (`git archive v1.117.0`). Some files exist only upstream: trimmed icons and the `media/sounds/callout/*` set. That trimming matches the `CLAUDE.md` provenance line ("LibKa0s sounds: none"). | `git -C ../LibKa0s archive v1.117.0 LibKa0s testkit` then `cmp` per tracked file |
| Cross-addon class 1: slash tokens | **clean** for this addon. 36 roots over 19 roster addons, no duplicates; `cl` and `characterledger` are this addon's alone; no raw `SLASH_*` in any TOC load list. | the overlay's two loops, roster derived from `WowAddonStandards/standards/ADDONS.md` (`$#` = 19) |
| Cross-addon class 2: LibKa0s minors | **split, expected**. The consumers vendor different tags: 14 at v1.113.0, 2 at v1.114.0, and 1 each at v1.117.0 (this addon), v1.119.0 and v1.120.0. That is a re-vendor sweep in progress. **No live hazard**: across all 18 siblings, no file of this addon's `libs/LibKa0s` that shares a declared minor with a sibling's copy differs in CR-normalized bytes (0 hits). | the overlay's class-2 loop, plus a same-minor / different-bytes `cmp` over every sibling |
| Cross-addon class 3: payload bytes | **differs, explained by the tag split and per-consumer icon trimming** (reference: AbsorbTracker, 180 files; this addon ships 195) | `diff -rq AbsorbTracker/libs/LibKa0s <addon>/libs/LibKa0s` |
| Cross-addon class 4: `## Interface:` | **clean**. Forever slot `16001` everywhere it appears. This addon carries no Retail number, which is right for `forever`. | the overlay's class-4 loop |

The fresh run disagrees with these committed artifacts:

- **`docs/automated-tests/RESULTS.md`** and its newest bundle `20261110-063942` (manifest `git.sha` `21b1936`, `addon` `"SkillMaster"`) record **0 CCN warnings, max CCN 15, 0 band files**. The fresh run finds **15 warnings, max 25, and 3 files in the 1000–1500 band**. The runner says the record is "278 commit(s) behind HEAD". The record is stale, not wrong for its SHA. See F-003 and F-007.
- `docs/performance.md` carries no figures, so there is nothing for the fresh perf run to contradict.

Censuses in this file use the overlay's default scope unless stated otherwise: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`.

---

## Medium

### F-001 `[correctness]` Stand-up restores reputations but not currencies, and not the Statistics watch
- **Where:** `core/CharacterLedger.lua:115-127`, `NS.StandUp`. It re-reads only one tree model: line 123 `if NS.RepData then NS.RepData:Request(false) end   -- SMW-08: by id, or the first full read`. Nothing calls `NS.CurrencyData:Request` or `NS.StatisticsData:Watch`.
- **Problem, part 1 (currencies).** While the addon is down, `CURRENCY_DISPLAY_UPDATE` is not registered (`modules/CurrencyData.lua:280-283`, a tracked bus target), so an amount earned or spent then goes unseen. On stand-up the model is never re-read. After that, `CD:Refresh(set)` re-reads only the ids an event names (`modules/CurrencyData.lua:207-223`). The full re-read waits for the next `PLAYER_ENTERING_WORLD` (`:266`).
- **Problem, part 2 (Statistics).** Disabling hides the windows. `W.Hide` sends `WINDOW_TOGGLED` (`modules/Window.lua:831`) while the latch already reads down, so `SD:Watch` computes `local want = SD.watch ~= nil and not NS.IsStoodDown() and SD.Wanted()` (`modules/StatisticsData.lua:380`) as false. It unregisters `CRITERIA_UPDATE`, which also drops the entry from the Bus record, and sets `watching = false`. `NS.StandUp` never calls `SD:Watch` again, and the Bus replay cannot bring back an entry that was unregistered.
- **Impact:** currency rows, the Currencies feed and its pins show pre-disable amounts after re-enabling. A pinned statistic's feed text stops moving until something else re-arms the watch: a window toggle, a layout change, or a loading screen.
- **Reachability:** any player who turns the addon off and back on in one session (`/cl disable` then `/cl enable`, the General page's Enabled box, or the launcher's Enabled entry) and gains or spends a currency meanwhile. The currency half also reaches **anyone who runs a `/cl perf` capture**, because the `perf` hold drives the same `NS.StandDown` / `NS.StandUp` (`core/LifecycleSetup.lua:66-69`). The Statistics half additionally needs a pinned statistic and a family window open at the moment of disabling.
- **Coverage:** `tests/test_disabled.lua` step 9 (`:289`) compares the registration set against `R_on`. But `bringUp` (`:60-71`) opens no Statistics surface and pins nothing, so `CRITERIA_UPDATE` is never in `R_on`. No case reads a tree model after a stand-up. This is a gap, not a sleeping test.

### F-002 `[perf]` `statisticsRead` runs inside `windowRender` and `detachedRender`, but the descriptor declares no `within` and says nothing nests
- **Where:** the descriptor is `core/PerfSetup.lua:31-38`. Line 39 says `-- Each bracket closes before its module sends its message, so no bucket runs inside another.`
- **The nesting chain:** `W.Render` opens its bracket at `modules/Window.lua:741` (`local t0 = Perf.on and debugprofilestop()`). It calls `plan(models)` (`:745`), which calls `NS.Blocks.EntriesFrom` (`:553`). That reaches `provider.entries(...)` (`modules/Blocks.lua:638`). The Statistics provider then calls `m = SD:Open(read)` (`modules/BlockProviders.lua:134`), and `SD:Open` notes `Perf.Note("statisticsRead", ...)` (`modules/StatisticsData.lua:307`). The `windowRender` bracket closes only afterwards, at `modules/Window.lua:765`. The same holds for `Detached.Render` (`modules/Detached.lua:503`/`:527`) and `Groups.Render` (`modules/Groups.lua:807`/`:841`). `SD:Refresh` (`:335`) and `SD:Use` (`:265`) also note it at top level.
- **Also stale:** line 32 attributes `windowRender` to `modules/MainWindow.lua Render`. The bracket is in `modules/Window.lua:765`, and `MainWindow.lua` is the shim.
- **Impact:** a capture report treats `statisticsRead` and the render buckets as disjoint. A reader who sums them double-counts the Statistics read, which performance-§3 forbids ("MUST NOT sum a parent bucket and its children"). The descriptor comment asserts the opposite of what runs.
- **Reachability:** only a player or maintainer who runs the documented `/cl perf` capture with the Statistics window, a detached Statistics block or a merged window holding it on screen, and then reads the report. There is no gameplay effect.

### F-003 `[complexity]` The release gate is red: 15 functions above CCN 15. The committed record still says 0.
- **Where:** the fresh sighted run, warned functions as `lizard` prints them:
  - `Compat.TradeSkillLink@327-358@./core/Compat.lua` (CCN 25)
  - `M.Merge@120-160@./modules/Groups.lua` (21)
  - `SO.MouseFoci@361-377@./modules/SecureOverlay.lua` (21)
  - `D.Refresh@535-565@./modules/Detached.lua` (19)
  - `bindCell@949-965@./modules/Journal.lua` (19)
  - `postClick@179-197@./modules/SecureOverlay.lua` (18)
  - `C.TooltipFontSize@155-172@./modules/Chrome.lua` (18)
  - `M.Normalize@181-211@./modules/Groups.lua` (18)
  - `groups@131-146@./modules/Diagnostics.lua` (17)
  - `lines@301-322@./modules/RepData.lua` (16)
  - `C.SetIcon@319-350@./modules/Chrome.lua` (16)
  - `G.Render@803-842@./modules/Groups.lua` (16)
  - three test functions: `tests/test_round7.lua:576`, `tests/test_journal.lua:108` and `checkMark@250` in `tests/test_round6.lua`
- **Problem:** `docs/automated-tests/RESULTS.md:14` reads "**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**". The newest committed bundle (`20261110-063942`, sha `21b1936`) records 0 warnings and max 15. The 15 warnings above are **newly measured since that record**: they arrived over 278 commits, not in one regression.
- **Kind of complexity:** in most of these the CCN is dense `and`/`or` defaulting and type guards rather than tangled control flow. Examples are `Compat.TradeSkillLink`'s four-way presence guard at `:329-331`, `SO.MouseFoci`'s per-focus name fallbacks, and `C.TooltipFontSize`. `M.Merge` and `M.Normalize` carry real branching.
- **Impact:** the next `/dev-copilot:bump-version` cannot tag. Separately, the dated record misdescribes the code to anyone who reads it.
- **Reachability:** only the maintainer at release time. There is no runtime effect.

### F-004 `[naming]` The CL-01 rename rewrote provenance paths to files that do not exist (41 lines in 40 files)
- **Where:** for example `docs/ARCHITECTURE.md:11`, which cites `` (`docs/superpowers/specs/2026-11-26-characterledger-windows-design.md`) ``. The file on disk is `docs/superpowers/specs/2026-11-26-skillmaster-windows-design.md`, and the pre-rename text named it correctly (`git show 1fe01ec^:docs/ARCHITECTURE.md` carries `skillmaster-windows-design` once). Others:
  - `core/Database.lua:165`, which cites `docs/superpowers/specs/2026-11-26-characterledger-windows-design.md`
  - the header of every SMW module and test, e.g. `modules/Window.lua:3`, `modules/Tree.lua:3`, `tests/test_windows.lua:2`, all citing `docs/superpowers/plans/2026-11-26-characterledger-windows.md` (on disk: `2026-11-26-skillmaster-windows.md`)
  - `docs/forever-quirks.md:324`, citing `...-characterledger-windows-recon.md`
  - `tests/test_r5_review.lua:2` and three siblings, citing `docs/2026-11-26-OWNER_FEEDBACK_ROUND5/A1_CHARACTERLEDGER_MORE.md` (the Ka0sAddonsCommonTasks folder holds `A1_SKILLMASTER_MORE.md`)
- **Census:** run `git grep -n -E 'characterledger-windows|A1_CHARACTERLEDGER_MORE' -- ':!docs/reviews' ':!docs/audits' | wc -l` and you get **41**. The same pattern with `git grep -l` gives **40** files. Scope: the whole tracked checkout minus the frozen review and audit bundles. `libs/` holds no hits.
- **Impact:** the design trail breaks at its first hop, starting with the hub doc CLAUDE.md tells readers to open first. A maintainer chasing why `SharedList` or `Tree` behaves as it does lands on a missing file.
- **Reachability:** comment and doc text only; no runtime effect. Graded Medium rather than Low for breadth: it breaks every SMW provenance pointer in the addon.

## Low

### F-005 `[naming]` `docs/perf-analysis/README.md` still documents Skill Master's slash and saved variable
- **Where:** `docs/perf-analysis/README.md:1` `# Perf analysis — Ka0s Skill Master`; `:6` and `:16` say `/sm perf finish` and `/sm perf`; `:7` names `SkillMasterPerfDB`.
- **Impact:** anyone following the capture steps types `/sm`, which no longer exists (CL-01: "no old aliases"), and looks for the wrong SavedVariables file.
- **Reachability:** a maintainer or the owner following that doc to take the first in-game capture (none has been taken yet, per `docs/performance.md`).

### F-006 `[naming]` The test harness global still carries the old initials: `_G.SKM_TEST`
- **Where:** `tests/run.lua` and every suite, e.g. `tests/test_disabled.lua:2` `local T = _G.SKM_TEST`. The census `git grep -c 'SKM_TEST' -- tests` gives 90 hits in 89 files.
- **Reachability:** test code only.

### F-007 `[complexity]` Three files sit in layout-§1's 1000–1500 on-notice band, one of them 55 lines from the cap
- **Where:** `modules/Journal.lua` (1445), `modules/Window.lua` (1004) and `tests/test_round6.lua` (1471). Census: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>=1000'` (default scope, `tests/` in).
- **Problem:** `docs/ARCHITECTURE.md` › *Files over the 1500-line cap* is still true ("Nothing is over the cap today"). But the committed record's `bandFiles: 0` is stale, and the next Journal feature crosses the cap.
- **Reachability:** maintainers only; no runtime effect.

### F-008 `[ux]` `lock` / `unlock` help says "the window" while the verb holds all six windows
- **Where:** `settings/Slash.lua:51` reads `{"lock",        L["Lock the window in place"], ...}`, and `:52` reads `L["Unlock the window so it can be dragged"]`. The stored `locked` key is read by every family window's `W.ApplySettings` (`modules/Window.lua:802`, `local locked = NS.GetSetting("locked")`).
- **Impact:** `/cl help` undersells what the verb does, now that there are six windows (SMW-04). Compare `hide`, which says "every Character Ledger window" (`:36`).
- **Reachability:** any player reading `/cl help`.

### F-009 `[locale]` The cap alert's chat line joins two strings with a hard-coded template
- **Where:** `modules/Alerts.lua:171` `NS.Print(("%s. %s"):format(p.title, p.detail))`.
- **Impact:** the sentence break `". "` is not routed through `NS.L`, so a translation cannot reorder or re-punctuate the line (localization: format strings, not concatenated fragments). The enUS output is correct.
- **Reachability:** any non-enUS player whose locale file gets filled in. Today the locale files are stubs.

---

## Measured non-findings (recorded so the next pass need not repeat them)

- **Taint surface.** The one secure surface is `modules/SecureOverlay.lua`:
  - Every attribute, anchor, strata and show goes through `SO:Sync`, which refuses in combat (`:382-385`).
  - Overlays are disarmed on `PLAYER_REGEN_DISABLED` before lockdown (`:467-471`).
  - They are parented to `UIParent` at absolute coordinates (`:245-258`).
  - `SO.KindFor` cannot hand one key two kinds, because an unlearned row is `"trainer"` (`modules/Interact.lua:35`) and gets no overlay.
  - No hook on a Blizzard function was found. Every `HookScript` targets an owned frame, `GameTooltip`, or a panel's `OnHide`, which does not taint.
- **Disabled state.** `tests/test_disabled.lua` walks all ten slash-commands-§7 steps. It asserts on the mock's registration set, proves each fired event reached a handler (`:145-149`), and carries `-- red under:` comments on steps 2-3, 6, 8, 9 and 10. The only hole found is F-001.
- **SharedList's header restore** (`modules/SharedList.lua:67-83`) closes what it opened even on a raise (`opened` lives outside the `pcall`).
- **Client gating and deprecated APIs.** No interface-number or `WOW_PROJECT_*` read. `GetBuildInfo` appears only in the probe report (`modules/Probe.lua:187`). `GetSpellInfo` sits behind a presence check (`core/Compat.lua:315`). There is no raw `print(` outside the fallback printer (`core/CoreSetup.lua:59,63`). There is no literal `SetFrameStrata("…")` or numeric `SetFrameLevel(n)` in shipped code.
- **Load lists.** `tests/run.lua:16-18` and `tests/perf.lua:24-25` derive from `Loader.xmlFiles` / `Loader.tocFiles`. No wall-clock assertion exists in `tests/perf.lua`; `os.clock` feeds only the printed column.
- **Saved variables.** CL-01 renamed `SkillMasterDB` to `CharacterLedgerDB` with no migration, by owner waiver (commit `1fe01ec` message). This is not a finding for a 0.1.0 build that was never released.
