# 03 — Evidence: Ka0s Character Ledger, 2026-12-31, second run

Every `file:line` below was read from the tree at `081ae7c` when this file was generated, and is quoted beside its
citation. A quote stops at 200 characters.

## Commands run

Every row was run on 2026-12-31 on this tree. `CL_LIB` is a scratch copy of `git archive v1.152.0` from `../LibKa0s`.

| Check | Command | Result |
|---|---|---|
| Start state | `git status --porcelain` | nothing printed |
| Last audit | `prerelease.py holds --step audit --libka0s-remote ../LibKa0s` | does not hold: `ceed221` changed code outside a chain |
| Lint | `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 241 files |
| Suite | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` | exit 0; 1483 passed, 0 failed, 1 skipped, 1484 total |
| Seeds | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 40 passed |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass; 0 warnings, max CCN 15, 7752 functions, 54690 NLOC |
| Frame budgets | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/perf.lua` | **exit 1**; 63 checks, 1 over (factor 2), the same in three runs |
| Line endings | the playbook's byte-count script over `git ls-files -z`, vendored files included | 0 of 1136 tracked files disagree with `eol=crlf` |
| LibKa0s copy | `diff -rq CL_LIB/LibKa0s libs/LibKa0s` | no file differs; only undeclared icons, sounds and the ten Forever files are absent, as declared |
| Test kit copy | `diff -r CL_LIB/testkit tests/_kit` | empty |
| Re-vendor records | the playbook's vendored-against-recorded loop over `docs/revendor/` | 38 tags, none unrecorded |
| File cap | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'`, then `wc -l` | 241 files, 0 over 1500, the largest 1491; `tests/` in, vendored trees out |
| Documentation map | each tracked `docs/*.md` outside the frozen stores, matched against the hub's rows | every page in exactly one row |
| README Usage | the playbook's word count | 1003 words; the longest of six sub-sections is 291 |
| Save box | `grep -rn SaveBox core modules settings` | nothing |
| Issues | `gh issue list --state all --limit 200 --json number,title,state,labels` | 20 issues, all closed; #5, #14, #15, #16 are `state:will-not-do` |

**Drift since the newest automated-test bundle** (`20261231-062622`, measured at `959480a`, 10 commits behind, complexity
only): max CCN is unchanged at 15 with 0 warned on, and functions went from 7736 to 7752.

**Not run.** The game client: every smoke row stays the owner's.

The reproductions below ran as temporary cases in a scratch clone, never in this repository. The mock proves the
logic, not the client.

## E-37 — a kept switch outlives the stand-down

The two switches are read into one record, which only a layout message drops:

- `modules/RowTooltip.lua:279` ``local shows ``
- `modules/RowTooltip.lua:282` ``shows = { show = NS.GetSetting("tooltips.row.show") ~= false, hints = NS.GetSetting("tooltips.row.hints") ~= false } ``
- `modules/RowTooltip.lua:288` ``if RT.events then RT.events:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() shows = nil end) end ``
- `modules/RowTooltip.lua:294` ``if #list == 0 or not look().hints then return end   -- Show click hints off: the divider goes with them ``
- `modules/RowTooltip.lua:716` ``if not (GameTooltip and owner and entry) or not look().show then return end ``

While the addon is stood down a setting's write sends no message, and the tooltip's own bus target is down too. The
stand-up re-applies the windows and sends nothing the target hears:

- `settings/OptionsSetup.lua:35` ``if NS.IsStoodDown and NS.IsStoodDown() then return end ``
- `core/CharacterLedger.lua:152` ``NS.BusStandDown() ``
- `core/CharacterLedger.lua:157` ``function NS.StandUp() ``
- `core/CharacterLedger.lua:162` ``if NS.MainWindow then NS.MainWindow.ApplySettings() end ``

It is the only record of settings the addon keeps this way: `grep -n 'shows = nil'` over `core modules settings` finds
this one line, and the other `LAYOUT_CHANGED` listeners redraw from the stored values. The rule: "A cache that one route
leaves stale is the finding" (options-ui-§29).

The sequence is hover, stand down, write *Show row tooltips* off, stand up, hover. The second pair skips the first hover:

```
hold disabled  hovered before true    stored false   tooltip shown true
               after another layout write:           tooltip shown false
hold disabled  hovered before false   stored false   tooltip shown false
hold perf      hovered before true    stored false   tooltip shown true
hold perf      hovered before false   stored false   tooltip shown false
```

## E-38 — the launcher's TOC line

- `CharacterLedger.toc:94` ``# Conventional: builds the launcher object at load; Register() runs from OnEnable. ``
- `CharacterLedger.toc:95` ``core\LauncherSetup.lua ``
- `CharacterLedger.toc:68` ``# LOAD-BEARING: NS.Constants (the brand, the logos, LAYERS), read at FILE SCOPE by the setup files below. ``
- `core/LauncherSetup.lua:6` ``-- LOAD-BEARING: reads NS.Constants (the brand and the 128 px logo) at file load. ``
- `core/LauncherSetup.lua:47` ``icon    = NS.Constants.LOGO_ICON_PATH, ``
- `core/LauncherSetup.lua:48` ``label   = NS.Constants.BRAND,            -- plain text, never the TOC Title (launcher-§1) ``

Found by a token scan of all 111 TOC-listed files for `NS.<member>` reads outside any function whose member an earlier
file of the same section defines. Every other hit has its constraint named in a comment at its line or at the line
that opens its group.

## E-39 — a fading window as a drop target

- `modules/GroupsSnap.lua:128` ``if f and f:IsShown() and not excluded(exclude, id) then ``
- `modules/GroupsSnap.lua:133` ``for _, gid in ipairs(NS.Groups.Shown()) do ``
- `modules/Groups.lua:946` ``if NS.Fade.Shown(frames[gid]) then out[#out + 1] = gid end   -- logical (FF-2) ``
- `core/WidgetsSetup.lua:33` ``if W then return W.FadeShown(f) == true end ``
- `defaults/Profile.lua:13` ``fade = true, fadeIn = 0.2, fadeOut = 0.2, ``

`S.Rect` was stubbed, because the mock has no screen positions:

```
detached:         IsShown true    logical true    in the targets true
docked, fading:   IsShown true    logical false   in the targets true
fade over:                                        in the targets false
```

## E-35 — the Statistics timers

- `modules/StatisticsData.lua:480` ``if NS.IsStoodDown() or timer then return end ``
- `modules/StatisticsData.lua:481` ``timer = NS.addon:ScheduleTimer(flush, SD.DEBOUNCE) ``
- `modules/StatisticsData.lua:488` ``if want and not watching then ``
- `modules/StatisticsData.lua:494` ``if timer then NS.addon:CancelTimer(timer) timer = nil end ``
- `core/CharacterLedger.lua:151` ``addon:CancelAllTimers() ``
- `core/CharacterLedger.lua:170` ``if NS.StatisticsData then NS.StatisticsData:Watch() end ``
- `modules/StatisticsData.lua:357` ``lifecycle = NS.Lifecycle, ``
- `libs/LibKa0s/Stepper.lua:29` ``--   STAND-DOWN         The host's `standDown` calls `stepper:Cancel()`, which cancels the pending ``

A pinned statistic at 58, the Statistics window never built, the counter then moved to 888. `inflight` means a
`CRITERIA_UPDATE` arrived just before the stand-down:

```
hold perf      inflight false   feed "Times camped 888"
hold perf      inflight true    feed "Times camped 58"
hold disabled  inflight false   feed "Times camped 888"
hold disabled  inflight true    feed "Times camped 58"
               window opened, counter at 999: feed "Times camped 58"
```

**SM-35a.** Forty categories opened, then stood down. The same under both holds:

```
queued 30, timers armed 1
stood down: queued 30, timers armed 1
next frame: reads 0, timers armed 0
stood up, window open: queued 0
```

**SM-35b.** What the two steps look at:

- `tests/test_disabled.lua:113` ``assertEqual(#M.__timers(), 0, "timers left armed on a stood-down addon") ``
- `tests/test_disabled.lua:378` ``NS.SetByPath("scale", 1.25)   -- one setting changed while disabled ``
- `tests/test_disabled.lua:385` ``assertEqual(joined(regSet()), joined(R_on)) ``

## E-34 — the budget breach

- `tests/perf_budgets.lua:188` ``report_diagnostics  = { bytes = 186600, api = 96, frames = 1, widgets = 0, rows = 0, lines = 90 }, ``

```
budget: report_diagnostics frame OVER bytes=186797/186600 api=94/96 frames=1/1 lines=89/90 widgets=0/0 over=bytes
```

## E-7 — the rest of the disabled state

Measured fresh over the TOC-derived load list (111 files), not carried over.

- **Teardown.** One latch, two holds, the same `NS.StandDown` for both.
- **Registrations.** The addon object's go through `UnregisterAllEvents`, the player's `UNIT_*` events through
  `NS.UnitEvents.StandDown`, and every module's through its tracked target and `NS.BusStandDown`. The new row tooltip
  target is a tracked one.
- **Hooks.** No `hooksecurefunc`. The two Blizzard panel `OnHide` hooks return first while stood down.
- **Timers.** Every `ScheduleTimer` is the addon object's, so `CancelAllTimers` reaches it. The library stepper's is
  not (SM-35a).
- **Writes.** None is reachable from a game event. The logout snapshot is on a tracked target.
- **Commands.** `isEnabled` reads the `disabled` hold alone.

- `core/LifecycleSetup.lua:68` ``standDown = function() NS.StandDown() end, ``
- `core/CharacterLedger.lua:149` ``addon:UnregisterAllEvents() ``
- `core/CharacterLedger.lua:150` ``NS.UnitEvents.StandDown() ``
- `core/CharacterLedger.lua:147` ``if NS.Broker then NS.Broker.HideTooltip() end ``
- `modules/Alts.lua:213` ``NS.SafeRegisterEvent(A.events, "PLAYER_LOGOUT", function() A:Snapshot() end, NS.rejectedEvents) ``
- `modules/RepData.lua:180` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `modules/CurrencyData.lua:171` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `settings/Slash.lua:146` ``isEnabled    = function() return not NS.Lifecycle:IsHeld(NS.HOLD_DISABLED) end, ``

The conformance suite against the ten steps:

| Step | Line in `tests/test_disabled.lua` | Verdict |
|---|---|---|
| 1 baseline, non-empty | 89, 94, 95 | met |
| 2 through the write seam | 62 | met |
| 3 registrations empty, by count and name | 105; comment 101 | met |
| 4 no timer | 113 | partly: a dummy timer only (SM-35b) |
| 5 every frame hidden, both holds, the feed's tooltip in both styles | 129; comments 135, 150 | met |
| 6 every event fired, combat entry by name, reach counted | 199, 207, 214; comment 200 | met |
| 7 live verbs answer, feature verbs refuse | 239, 245, 264 | met |
| 8 launcher, both buttons, and the seven bindings | 322, 338, 340, 354; comment 311 | met |
| 9 re-enable restores | 385, 388 | partly: no pending re-read, no kept switch (SM-35b) |
| 10 both holds, both orders | 397; comment 394 | met |

## E-CLOSED — what the closed findings now read

- `modules/Blocks.lua:902` ``return NS.Fade.Shown(f)   -- logical: fading out reads hidden ``
- `modules/StatisticsData.lua:457` ``if s and s.docked == false and NS.Fade.Shown(f) then return true end ``
- `modules/StatisticsData.lua:461` ``if NS.Fade.Shown(g) then return true end ``
- `modules/SubBlocks.lua:265` ``if NS.Fade.Shown(f) then return true end   -- logical: fading out reads hidden ``
- `modules/SubBlocks.lua:268` ``if NS.Fade.Shown(g) then return true end ``
- `modules/Simulator.lua:557` ``onShown = refreshScalars, ``
- `docs/ARCHITECTURE.md:323` ``| performance-§13 (`W.LoadingState`) | While Statistics categories are read in steps, each queued category shows one row of the addon's own reading "Loading..." (`loadingEntry` in `modules/StatisticsD ``
- `docs/ARCHITECTURE.md:304` ```docs/pre-release-checklist/<date>/` (a `/dev-copilot:wow-release-checklist` run's record; `attempt.json` beside the ``
- `README.md:8` ``[![Tests](https://img.shields.io/badge/Tests-1483%2F1483_passing-green)](docs/automated-tests/RESULTS.md) ``
- `docs/test-cases.md:1980` ``| **Total** | **1483** | ``

## E-REG — the register

No re-check trigger was seen to have fired. The in-client halves of the triggers were not checked.

- **skinning-§1, library-stack-§7, launcher-§6 and performance-§13.** The v1.152.0 tag changes only the save box and the
  options pages (`git diff --stat v1.151.0 v1.152.0 -- LibKa0s testkit`: five files), so none of the library changes
  these rows wait for has come.
- **The other rows.** The standard's version has not moved since the last audit checked them.

## E-JUDGED — sites read and not filed

- `modules/Window.lua:658` ``tex:SetAtlas(spec.atlas) ``
- `modules/Detached.lua:527` ``f.parkOwed = f:IsShown() or nil ``
- `modules/Window.lua:967` ``if not (frame and frame:IsShown()) then return end ``
- `docs/settings/2026-12-30/04_PLAN.md:68` ``- The seven *Hide ...* labels over 40 characters are not findings: they are never drawn as a widget's label. ``
