# 03 — Evidence: Ka0s Character Ledger, 2026-12-31

Every `file:line` below was read from the tree at `5dfa51c` when this file was generated, and is quoted beside its
citation. A quote stops at 200 characters.

## Commands run

Every row was run on 2026-12-31. `CL_LIB` is a scratch copy of `git archive v1.151.0` from `../LibKa0s`.

| Check | Command | Result |
|---|---|---|
| Start state | `git status --porcelain` | nothing printed |
| Last audit | `prerelease.py holds --step audit --libka0s-remote ../LibKa0s` | does not hold: `2c0a957` changed `tests/test_sample_names.lua` outside a chain |
| Lint | `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 239 files |
| Suite | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` | exit 0; 1446 passed, 0 failed, 1 skipped, 1447 total |
| Seeds | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 40 passed |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass; 0 warnings, max CCN 15, 7588 functions, 53567 NLOC |
| Frame budgets | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/perf.lua` | **exit 1**; 62 checks, 1 over (factor 2), the same in four runs |
| Line endings | the playbook's byte-count script over `git ls-files -z`, vendored files included | 0 of 1101 tracked files disagree with `eol=crlf` |
| LibKa0s copy | `diff -rq CL_LIB/LibKa0s libs/LibKa0s` | no file differs; only undeclared icons, sounds and the ten Forever files are absent, as declared |
| Test kit copy | `diff -r CL_LIB/testkit tests/_kit` | empty |
| Re-vendor records | the playbook's vendored-against-recorded loop over `docs/revendor/` | no unrecorded tag |
| File cap | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'`, then `wc -l` | 239 files, 0 over 1500, the largest 1491; `tests/` in, vendored trees out |
| Issues | `gh issue list --state all --limit 200 --json number,title,state,labels` | 20 issues, all closed; #5, #14, #15, #16 are `state:will-not-do` |

**Drift since the newest automated-test bundle** (`20261226-112106`, measured at `c63b7cf`, 34 commits behind): max
CCN is unchanged at 15 with 0 warned on, and functions went from 7555 to 7588.

**Not run.** The game client: every smoke row stays the owner's. The settings labels were not read row by row; the
2026-12-30 settings bundle did that.

The reproductions below ran as temporary cases in a scratch clone, never in this repository. The mock proves the
logic, not the client.

## E-35 — the Statistics timers

The guard, the timer, and the one line on the stand-down's path that clears the handle (`Reset`, for the suites, and
`Adopt`, for the simulator, also do):

- `modules/StatisticsData.lua:50` ``SD.DEBOUNCE = 1   -- seconds: one re-read per burst of CRITERIA_UPDATE (the spec) ``
- `modules/StatisticsData.lua:477` ``if NS.IsStoodDown() or timer then return end ``
- `modules/StatisticsData.lua:478` ``timer = NS.addon:ScheduleTimer(flush, SD.DEBOUNCE) ``
- `modules/StatisticsData.lua:485` ``if want and not watching then ``
- `modules/StatisticsData.lua:491` ``if timer then NS.addon:CancelTimer(timer) timer = nil end ``

The stand-down reaches that last line only through a message a window sends as it hides, and a window that was never
built sends none:

- `modules/Window.lua:1095` ``if not frame then return end ``
- `modules/Window.lua:1098` ``NS.bus:SendMessage(NS.MSG.WINDOW_TOGGLED, fid, false)   -- the same ``
- `core/CharacterLedger.lua:149` ``addon:CancelAllTimers() ``
- `core/CharacterLedger.lua:150` ``NS.BusStandDown() ``
- `core/CharacterLedger.lua:168` ``if NS.StatisticsData then NS.StatisticsData:Watch() end ``

So `watching` stays true and `timer` keeps a dead handle; the stand-up's `Watch` finds nothing to do. The sibling
module asks whether the handle still has time left, which is the idiom `tests/test_pending_timers.lua` pins:

- `modules/StatData.lua:320` ``return handle ~= nil and NS.addon:TimeLeft(handle) > 0 ``

Reproduced with a pinned statistic at 58 and the Statistics window never built. `inflight` means a `CRITERIA_UPDATE`
arrived just before the stand-down:

```
hold disabled  inflight false   want 888     got 888   feed "Times camped 888"
hold perf      inflight false   want 888     got 888   feed "Times camped 888"
hold disabled  inflight true    want 888     got 58    feed "Times camped 58"
               window opened    want 999     got 58
               window closed    want 1,111   got 58
hold perf      inflight true    the same three results
```

With the Statistics window built earlier in the session the same sequence recovers, which is why the existing F-001
case passes.

**SM-35a.** The stepped read and what the library asks of a stand-down:

- `modules/StatisticsData.lua:348` ``stepper = lib:New({ ``
- `modules/StatisticsData.lua:357` ``lifecycle = NS.Lifecycle, ``
- `libs/LibKa0s/Stepper.lua:29` ``--   STAND-DOWN         The host's `standDown` calls `stepper:Cancel()`, which cancels the pending ``
- `libs/LibKa0s/Stepper.lua:30` ``--                      handle and any combat wait, so a stood-down host has nothing left to wake. ``

`grep -n 'stepper:Cancel' modules/StatisticsData.lua` finds three calls (`Reset`, `Adopt`, `Finish`), none on the
stand-down's path. Expanding forty categories and then standing down, under each hold:

```
queued 30, timers armed 1
stood down: queued 30, timers armed 1
next frame: reads 0, timers armed 0
stood up, window open: queued 0
```

**SM-35b.** What the two steps look at:

- `tests/test_disabled.lua:106` ``NS.addon:ScheduleTimer(function() end, 5) ``
- `tests/test_disabled.lua:108` ``assertEqual(#M.__timers(), 0, "timers left armed on a stood-down addon") ``
- `tests/test_disabled.lua:321` ``NS.SetByPath("scale", 1.25)   -- one setting changed while disabled ``
- `tests/test_disabled.lua:328` ``assertEqual(joined(regSet()), joined(R_on)) ``

## E-34 — the budget breach

- `tests/perf_budgets.lua:182` ``report_diagnostics  = { bytes = 186600, api = 96, frames = 1, widgets = 0, rows = 0, lines = 90 }, ``

`lua tests/perf.lua` at three commits, in scratch clones:

```
3036f8a  report_diagnostics ok    bytes=185703/186600  api=93/96  lines=88/90
2c0a957  report_diagnostics ok    bytes=185703/186600  api=93/96  lines=88/90
5dfa51c  report_diagnostics OVER  bytes=187028/186600  api=94/96  lines=89/90
```

`5dfa51c` is the re-vendor. The report's `LibKa0s running:` block names every module, and the tag adds two:

- `libs/LibKa0s/LibKa0s.xml:82` ``<Script file="WidgetsSaveBox.lua"/> ``
- `libs/LibKa0s/LibKa0s.xml:120` ``<Script file="OptionsSaveBox.lua"/> ``

## E-36 — the Tests badge

- `README.md:8` ``[![Tests](https://img.shields.io/badge/Tests-1445%2F1445_passing-green)](docs/automated-tests/RESULTS.md) ``
- `docs/test-cases.md:1939` ``| **Total** | **1446** | ``
- `docs/testing.md:160` ``README's tests badge. Regenerate it, and the badge, whenever the suite changes. ``

`git show --stat 5dfa51c` lists `docs/test-cases.md` and not `README.md`.

## E-28 — the feed tooltip survives the stand-down

- `core/CharacterLedger.lua:132` ``function NS.StandDown() ``
- `core/CharacterLedger.lua:149` ``addon:CancelAllTimers() ``
- `core/CharacterLedger.lua:151` ``if NS.Broker then NS.Broker.Refresh() end   -- the feed reads "Off" (T4.1) ``
- `modules/Broker.lua:586` ``function B.HideTooltip() ``
- `modules/Broker.lua:645` ``poll = NS.addon:ScheduleRepeatingTimer(function() ``
- `tests/test_disabled.lua:42` ``local function showEverything() ``

```
window   disabled   before true   after true   pointer gone, still shown true
window   perf       before true   after true   pointer gone, still shown true
classic  disabled   before true   after true   pointer gone, still shown true
classic  perf       before true   after true   pointer gone, still shown true
```

## E-7 — the rest of the disabled state

Measured fresh over the TOC-derived load list, not carried over.

- **Teardown.** One latch, two holds, the same `NS.StandDown` for both.
- **Registrations.** The addon object's go through `UnregisterAllEvents`, the player's `UNIT_*` events through
  `NS.UnitEvents.StandDown`, and every module's through its tracked target and `NS.BusStandDown`. What stays is
  AceDB's three profile callbacks, which are setup.
- **Hooks.** No `hooksecurefunc`. The two Blizzard panel `OnHide` hooks return first while stood down.
- **Writes.** None is reachable from a game event; the logout snapshot is on a tracked target.
- **Commands.** `isEnabled` reads the `disabled` hold alone, and no verb is held back by a `liveVerbs` list.

- `core/LifecycleSetup.lua:25` ``NS.Lifecycle:Set(NS.HOLD_DISABLED, NS.GetSetting("enabled") == false) ``
- `core/LifecycleSetup.lua:68` ``standDown = function() NS.StandDown() end, ``
- `core/CharacterLedger.lua:147` ``addon:UnregisterAllEvents() ``
- `core/CharacterLedger.lua:148` ``NS.UnitEvents.StandDown() ``
- `modules/Alts.lua:213` ``NS.SafeRegisterEvent(A.events, "PLAYER_LOGOUT", function() A:Snapshot() end, NS.rejectedEvents) ``
- `modules/RepData.lua:180` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `modules/CurrencyData.lua:171` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `settings/Slash.lua:146` ``isEnabled    = function() return not NS.Lifecycle:IsHeld(NS.HOLD_DISABLED) end, ``

The conformance suite against the ten steps:

| Step | Line in `tests/test_disabled.lua` | Verdict |
|---|---|---|
| 1 baseline, non-empty | 84, 89, 90 | met |
| 2 through the write seam | 57 | met |
| 3 registrations empty, by count and name | 100; comment 96 | met |
| 4 no timer | 108 | partly: a dummy timer only (SM-35b) |
| 5 every frame hidden | 122 | partly: the feed tooltip is not shown (SM-28a) |
| 6 every event fired, combat entry by name, reach counted | 142, 149 to 152, 157; comment 143 | met |
| 7 live verbs answer, feature verbs refuse | 185, 188, 207, 217 | met |
| 8 launcher, both buttons, and the seven bindings | 265, 281, 283, 288, 297, 311 | met |
| 9 re-enable restores | 328, 331 | partly: no pending re-read (SM-35b) |
| 10 both holds, both orders | 340; comment 337 | met |

## E-29 — physical reads of a fading window

- `modules/Blocks.lua:902` ``return f and f:IsShown() ``
- `modules/StatisticsData.lua:454` ``if f and f:IsShown() then return true end ``
- `modules/StatisticsData.lua:458` ``if g ~= nil and g:IsShown() == true then return true end ``
- `modules/SubBlocks.lua:265` ``if f and f:IsShown() then return true end ``
- `modules/SubBlocks.lua:268` ``if g and g:IsShown() then return true end ``
- `core/WidgetsSetup.lua:33` ``if W then return W.FadeShown(f) == true end ``

```
docked, fading:       IsShown true   logical false   Wanted true
fade over:            IsShown false  CRITERIA_UPDATE registrations 1
after another Watch:  CRITERIA_UPDATE registrations 0
```

## E-30 — file-scope reads the TOC calls conventional

Found by a token scan of every TOC-listed file for `NS.<member>` reads outside any function whose member an earlier
file of the same section defines, then read by hand. Reads whose constraint a comment already names as an ordering
need were dropped.

- `modules/Rows.lua:37` ``R.GO_W, R.EDGE = NS.Chrome.SIZE, 4 ``
- `CharacterLedger.toc:134` ``# Conventional: NS.Rows, one skill or stat row (T3.2); reaches Bar, Trainers and Bonuses at CALL time. ``
- `CharacterLedger.toc:132` ``# Conventional: NS.Chrome, the shared icon controls (T3.2); reads NS.Icon and NS.Skin at CALL time. ``
- `locales/enUS_Windows.lua:5` ``local L = NS.L ``
- `locales/enUS_StatMeaning.lua:5` ``local L = NS.L ``
- `modules/BlockProviders.lua:13` ``local B = NS.Blocks ``
- `modules/RowTooltip.lua:57` ``local Bar = NS.BarStyle   -- the bar's settings; the bar itself is NS.Widgets.Bar (AD-80-SM) ``
- `modules/ProbeSections.lua:12` ``local P = NS.Probe ``
- `modules/Journal.lua:38` ``for _, id in ipairs(NS.BLOCKS) do ``
- `modules/Journal.lua:39` ``local d = NS.BlockDefs[id] ``
- `modules/Journal.lua:74` ``local TITLE_H = NS.Chrome.TITLE_BOTTOM ``
- `modules/Journal.lua:146` ``local JF = NS.JournalFilters ``
- `modules/BrokerTooltip.lua:20` ``local B = NS.Broker ``
- `modules/BrokerPanel.lua:42` ``local TITLE_H, SCROLLBAR_W = NS.Chrome.TITLE_BOTTOM, 16 ``
- `settings/Rows.lua:243` ``beforeRender = NS.OptionsList.Cancel, ``
- `settings/Broker.lua:139` ``beforeRender = NS.OptionsList.Cancel, ``
- `settings/Alerts.lua:58` ``for _, key in ipairs(NS.SortedSkillKeys) do ``

## E-31 — the simulator panel by its global name

- `modules/Simulator.lua:507` ``local f = _G[addonName .. "SimPanel"] ``
- `modules/Simulator.lua:510` ``f:HookScript("OnShow", refreshScalars) ``
- `modules/Simulator.lua:511` ``f:HookScript("OnHide", refreshScalars) ``
- `libs/LibKa0s/Sim.lua:664` ``-- `onShown` (minor 7) is a notification, not a hook point into the window: a function, or absent. ``

## E-32 — the waiting row

- `modules/StatisticsData.lua:177` ``local words = W and type(W.LOADING_STRINGS) == "table" and rawget(W.LOADING_STRINGS, "LOADING") or L["Loading..."] ``
- `modules/StatisticsData.lua:178` ``return { key = "c:" .. tostring(c.id) .. ":loading", categoryID = c.id, name = words, category = c.name, ``
- `modules/StatisticsData.lua:188` ``local e = loadingEntry(c) ``

## E-33 — the store the hub does not name

`grep -c pre-release-checklist docs/ARCHITECTURE.md` prints 0; `git ls-files docs/pre-release-checklist` lists 12
files. The two lists that should name it:

- `docs/ARCHITECTURE.md:292` ``Frozen and generated material is out of the map and named once per directory (documentation-§3): ``
- `docs/ARCHITECTURE.md:302` ``and `docs/investigations/`. Of these, `docs/audits/`, ``

## E-REG — the register

No re-check trigger was seen to have fired. The in-client halves of the triggers were not checked.

- **events-frames-taint-§10 (SM-20).** `Camelot/CharacterFrame.lua` is byte-identical at `wow-ui-source@e52e9b1`, on
  `live` and on `forever` (`2b3f093`). The smoke row SM-CS-CL-1 stays the owner's.
- **skinning-§1, library-stack-§7 and launcher-§6.** The v1.151.0 tag changes only the options pages and adds the
  save box. `Core.ClassColor(unit, standIn)` still takes a unit, not a class file, and the launcher still takes two extra
  entries.
- **localization-§4, frame-layering-§1, standalone-windows (two rows) and slash-commands-§8.** The standard's version
  has not moved since the last audit checked them, and the locale files that would settle the first are still stubs.

## E-JUDGED — sites read and not filed

- `modules/Window.lua:658` ``tex:SetAtlas(spec.atlas) ``
- `modules/Blocks.lua:712` ``NS.Chrome.SetIcon(self.detach, "external-link", docked and "+" or "-", not docked) ``
- `modules/Broker.lua:322` ``local mark = icon and ("|T%s:0|t"):format(icon) or "+" ``
- `modules/Broker.lua:641` ``function B.OnLeave() ``
