# 03 — Evidence: Ka0s Character Ledger, 2026-12-31, third run

Every `file:line` below was read from the tree at `58b5081` when this file was generated, and is quoted beside its
citation. A quote stops at 200 characters.

## Commands run

Every row was run on 2026-12-31 on this tree. `CL_LIB` is a scratch copy of `git archive v1.152.0` from `../LibKa0s`.

| Check | Command | Result |
|---|---|---|
| Start state | `git status --porcelain` | nothing printed |
| Last audit | `prerelease.py holds --step audit` | does not hold: `58b5081` changed code outside a chain |
| Lint | `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 241 files; excludes `libs/`, `_dev/`, `tests/_kit/` and three bundle stores; no top-level `ignore` |
| Suite | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua --jobs 4` | exit 0; 1486 passed, 0 failed, 1 skipped, 1487 total |
| Seeds | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 40 passed |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass; 0 warnings, max CCN 15, 7764 functions, 54767 NLOC |
| Frame budgets | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/perf.lua` | **exit 1**; 63 checks, 1 over (factor 2) |
| Line endings | the playbook's byte-count script over `git ls-files -z`, vendored files included | 0 of 1141 tracked files disagree with `eol=crlf` |
| LibKa0s copy | `diff -rq CL_LIB/LibKa0s libs/LibKa0s` | no file differs; only undeclared icons, sounds and the ten Forever files are absent, as declared |
| Test kit copy | `diff -r CL_LIB/testkit tests/_kit` | empty |
| Quirks block | the text inside the markers of `docs/forever-quirks.md` against `forever-quirks.md` of the standard | equal |
| Re-vendor records | the playbook's vendored-against-recorded loop over `docs/revendor/` | 38 tags, none unrecorded |
| File cap | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'`, then `wc -l` | 241 files, 0 over 1500, the largest 1491; `tests/` in, vendored trees out |
| Documentation map | each tracked `docs/*.md` outside the frozen stores, matched against the hub's rows | every page in exactly one row |
| Text boxes | `grep -rnE '"EditBox"\|InputBoxTemplate\|SearchBoxTemplate\|OnEditFocusLost\|OnEnterPressed\|SaveBox\|SearchBox'` over `core modules settings` | 2 lines: a list of skin names and the settings text row |
| TOC order | a token scan of the TOC's own files for `NS.<member>` reads outside any function | one line whose comment does not name what it reads: `core\LauncherSetup.lua` |
| Release tags | `git ls-remote --tags origin` against `git for-each-ref refs/tags` | three tags, equal |
| Issues | `gh issue list --state all --limit 200 --json number,title,state,labels` | 20 issues, all closed; #5, #14, #15, #16 are `state:will-not-do` |

**Drift since the newest automated-test bundle** (`20261231-062622`, measured at `959480a`, 13 commits behind, complexity
only): max CCN is unchanged at 15 with 0 warned on, and functions went from 7736 to 7764.

**Not run.** The game client: every smoke row stays the owner's.

The reproductions and mutations below ran in a scratch clone, never in this repository. The mock proves the logic, not
the client.

## E-37 — a kept switch outlives the stand-down

- `modules/RowTooltip.lua:279` ``local shows ``
- `modules/RowTooltip.lua:282` ``shows = { show = NS.GetSetting("tooltips.row.show") ~= false, hints = NS.GetSetting("tooltips.row.hints") ~= false } ``
- `modules/RowTooltip.lua:288` ``if RT.events then RT.events:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() shows = nil end) end ``
- `modules/RowTooltip.lua:294` ``if #list == 0 or not look().hints then return end   -- Show click hints off: the divider goes with them ``
- `modules/RowTooltip.lua:716` ``if not (GameTooltip and owner and entry) or not look().show then return end ``
- `settings/OptionsSetup.lua:35` ``if NS.IsStoodDown and NS.IsStoodDown() then return end ``
- `core/CharacterLedger.lua:153` ``NS.BusStandDown() ``
- `core/CharacterLedger.lua:158` ``function NS.StandUp() ``

A write made while stood down sends no message, the tooltip's own bus target is down, and nothing in `NS.StandUp`
touches the record. The sequence is hover, stand down, write *Show row tooltips* off, stand up, hover; the second pair
skips the first hover:

```
hold disabled  hovered before true    stored false   tooltip shown true
               after another layout write:           tooltip shown false
hold disabled  hovered before false   stored false   tooltip shown false
hold perf      hovered before true    stored false   tooltip shown true
               after another layout write:           tooltip shown false
hold perf      hovered before false   stored false   tooltip shown false
```

## E-38 — the launcher's TOC line

- `CharacterLedger.toc:94` ``# Conventional: builds the launcher object at load; Register() runs from OnEnable. ``
- `CharacterLedger.toc:95` ``core\LauncherSetup.lua ``
- `core/LauncherSetup.lua:6` ``-- LOAD-BEARING: reads NS.Constants (the brand and the 128 px logo) at file load. ``
- `core/LauncherSetup.lua:47` ``icon    = NS.Constants.LOGO_ICON_PATH, ``
- `core/LauncherSetup.lua:48` ``label   = NS.Constants.BRAND,            -- plain text, never the TOC Title (launcher-§1) ``

## E-39 — a fading window as a drop target

- `modules/GroupsSnap.lua:128` ``if f and f:IsShown() and not excluded(exclude, id) then ``
- `modules/GroupsSnap.lua:133` ``for _, gid in ipairs(NS.Groups.Shown()) do ``
- `modules/Groups.lua:946` ``if NS.Fade.Shown(frames[gid]) then out[#out + 1] = gid end   -- logical (FF-2) ``

`S.Rect` was stubbed, because the mock has no screen positions, and the library's fade ran live, because the test kit
makes it instant:

```
detached:         IsShown true    logical true    in the targets true
docked, fading:   IsShown true    logical false   in the targets true
```

## E-34 — the budget breach

- `tests/perf_budgets.lua:188` ``report_diagnostics  = { bytes = 186600, api = 96, frames = 1, widgets = 0, rows = 0, lines = 90 }, ``

```
budget: report_diagnostics frame OVER ms=3.201/32 bytes=186797/186600 api=94/96 rows=0/0 frames=1/1 lines=89/90 widgets=0/0 over=bytes
```

## E-7 — the rest of the disabled state

Measured fresh over the TOC-derived load list (111 files), not carried over.

- **Teardown.** One latch, two holds, the same `NS.StandDown` for both.
- **Registrations.** The addon object's go through `UnregisterAllEvents`, the player's `UNIT_*` events through
  `NS.UnitEvents.StandDown`, and every module's through its tracked target and `NS.BusStandDown`. No `RegisterCallback`
  but AceDB's profile three, which are setup.
- **Hooks.** No `hooksecurefunc`. The two Blizzard panel `OnHide` hooks return first while stood down.
- **Timers.** No `C_Timer` anywhere. Every `ScheduleTimer` is the addon object's, so `CancelAllTimers` reaches it; the
  library stepper's is canceled by `SD:StandDown`. The three `OnUpdate` drivers go with their frame, or with the drag
  the stand-down cancels.
- **Writes.** None is reachable from a game event. The logout snapshot is on a tracked target.
- **Commands.** `isEnabled` reads the `disabled` hold alone.

- `core/LifecycleSetup.lua:68` ``standDown = function() NS.StandDown() end, ``
- `core/CharacterLedger.lua:147` ``if NS.Broker then NS.Broker.HideTooltip() end ``
- `core/CharacterLedger.lua:148` ``if NS.StatisticsData then NS.StatisticsData:StandDown() end   -- SM-35: its timers and its watch ``
- `core/CharacterLedger.lua:150` ``addon:UnregisterAllEvents() ``
- `core/CharacterLedger.lua:151` ``NS.UnitEvents.StandDown() ``
- `core/CharacterLedger.lua:152` ``addon:CancelAllTimers() ``
- `core/CharacterLedger.lua:172` ``if NS.StatisticsData and NS.StatisticsData:Watch() then NS.StatisticsData.OnCriteria() end ``
- `modules/StatisticsData.lua:481` ``if NS.IsStoodDown() or (timer and NS.addon:TimeLeft(timer) > 0) then return end ``
- `modules/StatisticsData.lua:503` ``if stepper then stepper:Cancel() end   -- on the library's timer, which addon:CancelAllTimers cannot reach ``
- `modules/Groups.lua:978` ``if NS.GroupsSnap then NS.GroupsSnap.Cancel() end ``
- `modules/Alts.lua:213` ``NS.SafeRegisterEvent(A.events, "PLAYER_LOGOUT", function() A:Snapshot() end, NS.rejectedEvents) ``
- `modules/RepData.lua:180` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `modules/CurrencyData.lua:171` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `settings/Slash.lua:146` ``isEnabled    = function() return not NS.Lifecycle:IsHeld(NS.HOLD_DISABLED) end, ``

The suite was checked for being able to fail. Each line was removed from `NS.StandDown` or `NS.StandUp` in the clone:

| Removed | Cases that went red |
|---|---|
| `addon:UnregisterAllEvents()` | disabled 2-3, disabled 10, and F-010 |
| `NS.Broker.HideTooltip()` | the three disabled 5 cases, and one diagnostics case |
| `NS.StatisticsData:StandDown()` | the stepped-read case of step 4, and the pinned-statistic case of step 9 |
| the stand-up's `OnCriteria()` | the pinned-statistic case of step 9 |

The conformance suite against the ten steps:

| Step | Line in `tests/test_disabled.lua` | Verdict |
|---|---|---|
| 1 baseline, non-empty | 115, 120, 121 | met |
| 2 through the write seam | 62 | met |
| 3 registrations empty, by count and name | 131; comment 127 | met |
| 4 no timer | 139, 154; comment 144 | met |
| 5 every frame hidden, both holds, the feed's tooltip in both styles | 175; comments 181, 196 | met |
| 6 every event fired, combat entry by name, reach counted | 245, 253, 260; comment 246 | met |
| 7 live verbs answer, feature verbs refuse | 285, 291, 310 | met |
| 8 launcher, both buttons, and the seven bindings | 368, 384, 386, 398; comment 357 | met |
| 9 re-enable restores | 431, 434, 460; comments 428, 440 | met; SM-37 adds a case here |
| 10 both holds, both orders | 476; comment 473 | met |

## E-CLOSED — what the closed findings now read

- `modules/StatisticsData.lua:502` ``function SD:StandDown() ``
- `README.md:8` ``[![Tests](https://img.shields.io/badge/Tests-1486%2F1486_passing-green)](docs/automated-tests/RESULTS.md) ``
- `docs/test-cases.md:1983` ``| **Total** | **1486** | ``

## E-REG — the register

No re-check trigger was seen to have fired. The in-client halves of the triggers were not checked.

- **Rows waiting on the library or the standard.** The payload vendored at v1.152.0 is the one the last audit read, and v2.154.0
  touches no rule a row cites except standalone-windows, where it adds a part and leaves the window marks as they were.
- **The `events-frames-taint-§10` row (SM-20).** Its `CharacterFrame.lua` lines were not compared again.

## E-JUDGED — sites read and not filed

- `modules/Window.lua:658` ``tex:SetAtlas(spec.atlas) ``
- `modules/Window.lua:967` ``if not (frame and frame:IsShown()) then return end ``
- `core/SkinSetup.lua:230` ``"StateButtonLabel", "EditBox", "Checkbox", "Dropdown", "ScrollBar", "Tab", "SetTabSelection", ``
- `settings/OptionsSetup.lua:202` ``dialogControl = "EditBox", wide = true, default = spec.default, ``
