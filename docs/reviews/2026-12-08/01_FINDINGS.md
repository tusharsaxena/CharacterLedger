# Review findings — Ka0s Character Ledger (2026-12-08)

**Verdict: minor issues.** Nothing blocks a normal install. Three Medium correctness or gate findings are worth fixing before the next tag.

**Resolved scope:** `all`, the whole repository at `80bf6c1` (branch `feat/2026-12-08-collection-sweep`, clean tree). The review covered authored source (`core/`, `defaults/`, `modules/`, `settings/`, `locales/`, `tools/`), `tests/`, the TOC, `Bindings.xml` and the docs. `libs/` and `tests/_kit/` are vendored and were reviewed only for sync. Profile: `wow`, kind `addon`. Clients: `forever` (`roster_clients.py`).

Standards cross-check: done against the sibling checkout `../WowAddonStandards` at `969d90b` (clean, and equal to `origin/master` by `git ls-remote`), standard **v2.127.0**.

## Measurement run

Every suite below ran fresh today, through `~/.claude/dev-copilot/bin/ka0s-bounded`, with output written to a scratch path outside the repo. No exit was 124 or 137.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 213 files | `ka0s-bounded luacheck .` |
| Headless suite (Forever profile) | **pass**: 1205 passed, 0 failed, 1 skipped, 1206 total. The skip is `diagnostics contract: an addon that opts out …`, by design: this addon keeps the default. | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua` |
| Test-case inventory | **pass**: Total 1205, Skipped 1. Every per-suite row matches the committed `docs/test-cases.md` (empty `diff` of the `| test…` rows). The README badge reads `1205/1205`. | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua --list` |
| Offline perf runner | **ran**, 17 scenarios. Capture off vs on: `windowRenderOff` 8616.4 B/iter against `windowRenderOn` 8616.4 B/iter, so the dormant bracket allocates nothing. | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/perf.lua` |
| Complexity (sighted, kit rev 68) | **pass (non-gating)** with **1 warning**: 44987 NLOC, 6357 functions, avg CCN 2.5, **max CCN 16**. The console line names no blind and no crashed files. | `KA0S_KIT_CLIENT=forever ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| Seed-tool tests | **pass**: 35 passed | `python3 -m pytest -q -p no:cacheprovider tools/seeds` |
| `make test` | not applicable: no root `Makefile` | — |
| Vendor sync, `libs/LibKa0s` | **clean** against `git -C ../LibKa0s archive v1.124.1` (the tag `CLAUDE.md` names). Two kinds of difference, both intended: icons absent here that the `CLAUDE.md` icon list does not name, and `media/sounds/callout` (`LibKa0s sounds: none`). Every shipped icon, phosphor ones included, is byte-identical. | `diff -rq libs/LibKa0s <scratch>/LibKa0s` |
| Vendor sync, `tests/_kit` | **clean**: identical to `testkit/` at v1.124.1 | `diff -rq tests/_kit <scratch>/testkit` |
| Cross-addon class 1, slash tokens | **clean**: 40 roots across 21 roster repos, no duplicate token, no raw `SLASH_*` in loaded source. This addon registers `cl` and `characterledger`. | the two loops of the review brief, from `/mnt/d/Profile/Users/Tushar/Documents/GIT`, `$@` derived from `ADDONS.md` (21 rows) |
| Cross-addon class 2, vendored minors | **mid-sweep split, latent**: 2 distinct lines. 19 repos are on v1.124.1. LootHistory (v1.128.0) and TradeCraft (v1.127.0) are ahead (`Feed:5 ForeverDB:5 Recipes:1 …` against `Feed:4 ForeverDB:4`). Every differing file carries a higher file minor (DebugLogDiagnostics 15→16, FeedRowFit 2→3, WidgetsHeader 3→4, FeedModel 6→7/8, FeedRow 5→6/7). That is a re-vendor in progress, not a same-minor divergence. | the brief's class-2 loop |
| Cross-addon class 3, payload bytes | reference AbsorbTracker: differences only in the two ahead repos, all explained by the higher minors above. TradeCraft and LootHistory differ only at FeedModel 7/8 and FeedRow 6/7. | `diff -rq AbsorbTracker/libs/LibKa0s <a>/libs/LibKa0s` |
| Cross-addon class 4, `## Interface:` | **clean per slot**: Retail `120105`, Forever `16001`. This addon has `16001` alone, correct for `forever`. | the brief's class-4 loop |

**Committed artifacts that disagree with today's run:**

- `docs/automated-tests/RESULTS.md`: the newest row, `20261129-030054` at `195598b`, records 1105/1/1106 tests, max CCN 15 and 0 CCN warnings. The runner itself says it is "49 commit(s) behind HEAD". Today's run has 1205/1/1206, max CCN 16 and 1 warning. The record is stale, not wrong: it is regenerated at release (automated-tests-§4).
- `docs/test-cases.md` and the README badge agree with today's run.
- `docs/performance.md` does not tabulate per-scenario figures, so there is no numeric drift. Its *Budget* paragraph is behind the code (F-007).

---

## Medium

### F-001 `[correctness]` The currency and reputation panels' `OnHide` hooks arm timers and run full reads while the addon is stood down

- **Where:** the hook bodies are not gated on the stand-down:
  - `modules/CurrencyData.lua:170-172`: `f:HookScript("OnHide", function()` / `if not model.complete then CD:Request(true) end`
  - `modules/RepData.lua:179-181`: the same, with `RD:Request(true)`
- **Problem:** `NS.StandDown` cancels every timer and unregisters every event (`core/CharacterLedger.lua:107-109`: `addon:UnregisterAllEvents()`, `NS.UnitEvents.StandDown()`, `addon:CancelAllTimers()`). A `HookScript` on a Blizzard frame cannot be taken down that way, and these two bodies never ask `NS.IsStoodDown()`.
  - Hiding `TokenFrame` or `ReputationFrame` while the model is partial calls `CD:Request(true)`. `pendingTimer()` reads the canceled handle as not pending, so it schedules a fresh AceTimer (`:264-265`).
  - 0.2 s later `flush` runs `CD:Read()`, which goes through `NS.SharedList.Read`. That expands every collapsed header of the player's own Currency or Reputation list, reads it, and collapses it again (`modules/SharedList.lua:66-79`).
  - The model is then rebuilt and published.
  - The event handlers do refuse while down (`CD.OnEvent`: `if NS.IsStoodDown() then return 0 end`, `:282`). These hooks are the one path that gets around that refusal.
- **Impact:**
  - A disabled addon arms timers and toggles the client's list headers, which breaks slash-commands-§7's "every timer canceled".
  - Data is lost too. The rebuilt model becomes the next baseline for `announceChanges` (`modules/CurrencyData.lua:146-153`). Its `CURRENCY_CHANGED` and `REP_CHANGED` messages go out while the bus is stood down, so nobody hears them. After stand-up, the full read compares against that silently moved baseline. **Every currency and reputation change between disabling and that hidden read never becomes a Journal Log row.**
- **Reachability:** any player whose first currency or reputation read of the session happened while that character-panel tab was open. That arms the hook, once per session, and leaves the model partial (`why == "panel shown"`). The player then turns the addon off (`/cl disable`, the General page's Enabled box, the launcher's Enabled entry) or runs a `/cl perf` capture (the `perf` hold uses the same stand-down), and later closes that tab.
- **Coverage:** none. `tests/test_currencies.lua:179` stubs `TokenFrame` with `HookScript = function() end`, so the hook body never runs in any suite. `tests/test_disabled.lua` never touches the panels. This is a gap, not a sleeping test.

### F-002 `[correctness]` A simulation run before the session's first real write sets the Journal's trim floor to zero, and the next real write trims stored rows

- **Where:** `modules/SessionLog.lua:73-81`. The floor is taken from whichever list receives the first write: `if not floorS then floorS, floorC = sortCounts(log) end`. `SL:Override(list, start)` (`:240-245`) points writes at the simulation's session-only list but leaves the floor alone. `modules/Simulator.lua:348` calls `NS.SessionLog:Override(s.log, time())` with `s.log = {}`.
- **Problem:** the floor exists so that a profile whose `journal.keep` is lower than what the character's log already holds never trims that log (the comment cites review F-015). If the first write of the session is a simulated one, the floor becomes `sortCounts({})`, which is 0 and 0. After `/cl sim` stops, the first real skill-up, reputation or currency row calls `trimTo(log, max(keep, 0), …)` and drops every row above `keep`.
- **Impact:** stored Journal rows are deleted, which is exactly what the floor was written to prevent. The loss is permanent, and nothing asked to delete anything.
- **Reachability:** a player whose character log holds more rows of a sort than the active profile's `journal.keep`, which happens after using a profile with a higher keep. The player starts `/cl sim` (or the Sim mode box) before any real skill-up, reputation or currency change has been logged this session, then earns any real row after the simulation ends. The first-write precondition is narrow, because reputation and currency rows come quickly in play.
- **Coverage:** the floor suites (`tests/test_r5_review.lua:13-49`, `tests/test_m6_fixes.lua:277-288`) call `SL:ResetFloor()` and never cross a simulation. `tests/test_m5_seams.lua:142-151` checks that `Override` routes writes and never checks the floor afterwards.

### F-003 `[complexity]` The release gate is red again: one function above CCN 15

- **Where:** today's sighted run warns on one function, `./tests/test_surface_options.lua:356: warning: (anonymous) has 30 NLOC, 16 CCN`. That is the case `surface looks (b): each tab's mirror rows are main's look re-prefixed, less what it does not draw`, which arrived with OI-06 (#1, S7b).
- **Problem:** `docs/testing.md:65` states the gate: "the tag needs zero functions above CCN 15". The last committed record (`20261129-030054`) has 0 warnings and max CCN 15, so this one is **newly measured since that record**. Most of the CCN is real nesting rather than `and`/`or` defaulting: a `for` over surfaces, a `for` over main's rows with a two-way skip, a `for` over tab rows with three guards, then two more loops.
- **Impact:** the next `/dev-copilot:bump-version` cannot tag.
- **Reachability:** only the maintainer at release time. There is no runtime effect.

## Low

### F-004 `[design]` The "older copy can win LibStub" guards describe a configuration LibStub cannot produce, and a suite pins it by hand-stubbing a library field

- **Where:**
  - `modules/Chrome.lua:659-667`: `C.LibraryMarks` falls back to this addon's own band marks when `W.MODULES.WidgetsHeader < 3`. The comment gives the reason as "while an older copy can win LibStub".
  - `settings/Bars.lua:84-90`: `hasAllForm()` makes the same test on `MODULES.OptionsSwitch >= 2`.
  - `tests/test_hb_bands.lua:292-296` sets `Widgets.MODULES.WidgetsHeader = 2` by hand and asserts the fallback.
- **Problem:** each LibKa0s file guards itself on its own file minor (`libs/LibKa0s/WidgetsHeader.lua:83-89`: `if lib.__headerMinor and lib.__headerMinor >= HEADER_MINOR … then return end`; `OptionsSwitch.lua:30-36`), so whatever loads first, the highest file minor wins. This addon ships WidgetsHeader 3 and OptionsSwitch 2, so neither number can read lower once its own copy has loaded. Two branches are therefore unreachable: the minor-2 branch and its suite case. The library-absent half of the fallback is real, and it is already covered by a real degraded load (`tests/test_header_buttons.lua:219`, `tests/degraded_env.lua`).
- **Impact:** the code and its comment teach a wrong model of LibStub. The suite case counts toward the badge while testing a state that cannot occur, by stubbing the very member it checks (testing-§8).
- **Reachability:** nobody, as long as library releases keep file minors monotonic (library-stack). Code and test inventory only.

### F-005 `[robustness]` Three boolean "pending" flags guard timers that `CancelAllTimers` can drop, unlike the `TimeLeft` pattern used elsewhere

- **Where:**
  - `modules/SecureOverlay.lua:473-478`: `if raisePending … then return end` / `raisePending = true` / `ScheduleTimer(afterRaise, 0)`
  - `settings/OptionsSetup.lua:35-38`: `if pending then return end` / `pending = true`
  - `settings/Rows.lua:49-51`: the same
  - Compare `modules/Alts.lua:192` (`if pending and NS.addon:TimeLeft(pending) > 0 then return end`) and `modules/StatData.lua:318-320` (`pending(handle)`).
- **Problem:** if a stand-down's `CancelAllTimers` (`core/CharacterLedger.lua:109`) lands between arming and firing, the flag stays `true`. Every later request is then dropped for the session: overlays not re-leveled after a raise, a bulk run's `LAYOUT_CHANGED` never sent, the Rows page never re-rendered.
- **Impact:** a latent hang of three repaint paths. No path that triggers it was found today. The windows of exposure are one frame long, and no current bulk run writes `enabled = false`.
- **Reachability:** nobody today. The flag sticks only if a stand-down lands inside that one-frame window, and no current code path puts one there.

### F-006 `[naming]` `SL:ResetFloor`'s comment names a caller that does not exist

- **Where:** `modules/SessionLog.lua:122`: `--- Forget the floor (a profile reload, the suites): the next write takes it again.`
- **Problem:** no shipped file calls `ResetFloor`. `git grep -n ResetFloor -- '*.lua'` finds only the definition and test suites, and `reloadProfile` (`core/CharacterLedger.lua:138-158`) does not call it. Keeping the floor across a profile switch is the behavior F-015 wanted, so the code is right and the comment is wrong.
- **Reachability:** a comment; no runtime effect.

### F-007 `[docs]` The "nothing ticks" claims in the README and `docs/performance.md` miss three pollers

- **Where:**
  - `README.md:42`: "never on a timer. The only thing that ticks is a bonus timer you can see."
  - `docs/performance.md:53`: "nothing polls per frame except visible expiry timers and the shown waypoint arrow".
- **Problem:** neither line mentions three things that also poll:
  - the title band's hover check, a 0.1 s throttled `OnUpdate` on every shown detached window while Title band is *On hover* (`modules/Detached.lua:268`, `:340-345`, `:372-374`);
  - the trainer popup's 1 s distance ticker while it is open (`modules/TrainerPopup.lua:61`, `:696-700`);
  - in the README only, the 0.5 s speed read (`modules/StatData.lua:19`), which `performance.md` does mention.
- **Reachability:** any reader of the README or the budget, and the next perf reviewer. No runtime effect.

### F-008 `[tests]` `tests/test_hb_bands.lua` carries no `-- red under:` comments over its negative assertions

- **Where:** 9 cases and 0 `red under` comments. Count with `grep -cE '^test[A-Za-z]*\(' tests/test_hb_bands.lua` and `grep -c 'red under' tests/test_hb_bands.lua`. The sibling suites added in the same window carry one per case: `test_surface_looks.lua` 41 for 38 cases, `test_surface_options.lua` 32 for 32, `test_tooltip_fonts.lua` 8 for 8.
- **Problem:** most negatives here are paired with a positive in the same case (badge shown, then gone), so they can fail. Three cannot, and none says what would turn it red (testing-§12):
  - `:210` `assertTrue(D.PlaceInward == nil, "the host's placement is retired")`
  - `:219` and `:239` `hb.offsets.restore == nil`
- **Reachability:** test inventory only.

---

## Measured non-findings (recorded so the next pass need not repeat them)

- **The prior review's findings (2026-11-28) are closed.**
  - F-001: `NS.StandUp` now re-reads currencies and re-arms the Statistics watch (`core/CharacterLedger.lua:124-128`).
  - F-002: `statisticsRead` declares `within = "windowRender"` (`core/PerfSetup.lua:42`).
  - F-003: the complexity count fell from 15 warnings to the 1 in F-003 above.
  - F-004: `git grep -nE 'characterledger-windows|A1_CHARACTERLEDGER_MORE' -- ':!docs/reviews' ':!docs/audits'` finds 1 hit, and that hit is the remediation plan quoting the grep.
  - F-005, F-006 (no `SKM_TEST` left), F-008 and F-009 (`L["%s. %s"]`) are fixed.
- **The stand-down re-arm paths hold**, apart from F-001 and F-005. `B.RegisterRuntime` clears `__ticker`/`__pending` before `Bonuses.Refresh` (`modules/Bonuses.lua:352-355`). StatData, CurrencyData, RepData and Alts all read `TimeLeft`, and TrainerPopup always starts a fresh ticker (`modules/TrainerPopup.lua:696-697`).
- **The trainer popup's tier tint survives a skin switch.** The library repaints recorded roles first and then notifies listeners (`libs/LibKa0s/Skin.lua` `SetOutline`: `self:Repaint(owner)` then `notify(o)`), so `paintHeading`'s `SetTextColor` lands last.
- **Per-surface looks (#1).** Unlinking shows addon defaults rather than main's look, which follows owner ruling Q4. *Copy settings from* is the remedy, and its tooltip says so (`docs/superpowers/specs/2026-11-29-surface-looks-design.md:11,86`). Migration 20 (`core/Database.lua:272-281`) compares against the default, never against presence, as savedvariables-§1 requires.
- **Taint, combat, client gating and hooks.** Every `HookScript` targets an owned frame, `GameTooltip`, the sim panel, or the two character-panel tabs' `OnHide` (F-001), and none is a secure hook on a Blizzard function. No `C_Timer`, no `_G` write and no raw `SLASH_*` in shipped code.
- **File sizes.** `modules/Journal.lua` (1458) and `tests/test_round6.lua` (1487) sit in layout-§1's on-notice band. Census: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000'` (default scope, `tests/` in), which finds 5 files. All five, with the planned splits, are already recorded in `docs/ARCHITECTURE.md:308-313`, so they are not a new finding.
- **Bindings.xml.** 7 bindings, each with `category="BINDING_HEADER_CHARACTERLEDGER"`, none with `header=` or `default=`, and Show window first.
