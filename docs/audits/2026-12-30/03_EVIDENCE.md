# 03 — Evidence: Ka0s Character Ledger

Every citation below was read from the tree at `a0741ea` when this file was generated, and is quoted beside its
line. A quote cut at 230 characters ends there.

## Commands run

Every row was run in this repository on 2026-12-30.

| Check | Command | Result |
|---|---|---|
| Start state | `git status --porcelain` | nothing printed |
| Last audit | `prerelease.py holds --step audit` | does not hold: v2.127.0 against v2.153.1 |
| Lint | `ka0s-bounded luacheck .` | exit 0; 0 warnings, 0 errors in 239 files |
| Suite | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | exit 0; 1445 passed, 0 failed, 1 skipped, 1446 total |
| Seeds | `python3 -m pytest -q -p no:cacheprovider tools/seeds` | 40 passed |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass; 0 warnings, max CCN 15, 7571 functions, 53521 NLOC |
| Frame budgets | `ka0s-bounded lua tests/perf.lua` | exit 0; 62 checks, 0 over (factor 2) |
| Line endings | the playbook's byte-count script over `git ls-files -z` | 0 of 1079 tracked files disagree with `eol=crlf` |
| LibKa0s copy | `diff -r` of the v1.150.0 archive's `LibKa0s/` against `libs/LibKa0s` | no file differs; only undeclared icons, sounds and the ten Forever files are absent, as declared |
| Test kit copy | `diff -r` of the archive's `testkit/` against `tests/_kit` | empty |
| File cap | `git ls-files '*.lua' \| grep -vE '^(libs/\|tests/_kit/)'`, then `wc -l` | 239 files, 0 over 1500; `tests/` in, vendored trees out |
| Packaging | tracked files minus `.pkgmeta`'s `ignore:` | only `README.md`, `LICENSE`, `Bindings.xml`, the TOC, shipped Lua, `libs/` and the two logo TGAs |
| Issues | `gh issue list --state all --limit 200 --json number,title,state,labels` | 20 issues, all closed; #5, #14, #15, #16 are `state:will-not-do` |

**Drift since the newest automated-test bundle** (`20261226-112106`, measured at `c63b7cf`, 27 commits behind):
max CCN is unchanged at 15 with 0 warned on, functions went from 7555 to 7571, and the 1000 to 1500 line band
still holds seven files.

**Not run.** The game client: every smoke row stays the owner's. The settings label and tooltip wording was not
walked row by row (see `01_CURRENT_STATE.md`).

## E-28 — the feed tooltip survives the stand-down

The stand-down hides ten surfaces and never the feed's tooltip. The check that hides the tooltip is an AceTimer
on the addon, and line 149 cancels it.

- `core/CharacterLedger.lua:132` ``function NS.StandDown() ``
- `core/CharacterLedger.lua:138` ``if NS.MainWindow then NS.MainWindow.StandDown() end ``
- `core/CharacterLedger.lua:146` ``NS.HideSkinPicker() ``
- `core/CharacterLedger.lua:149` ``addon:CancelAllTimers() ``
- `core/CharacterLedger.lua:151` ``if NS.Broker then NS.Broker.Refresh() end   -- the feed reads "Off" (T4.1) ``
- `modules/Broker.lua:347` ``if NS.IsStoodDown() then clearFlash() end ``
- `modules/Broker.lua:475` ``ownTip = CreateFrame("GameTooltip", B.TIP_NAME, UIParent, "GameTooltipTemplate") ``
- `modules/Broker.lua:586` ``function B.HideTooltip() ``
- `modules/Broker.lua:645` ``poll = NS.addon:ScheduleRepeatingTimer(function() ``
- `tests/test_disabled.lua:40` ``--- Every addon surface that can be on screen while enabled: the window, a detached block, the ``
- `tests/test_disabled.lua:42` ``local function showEverything() ``

Reproduced by a temporary suite in a scratch copy of the tree (`git archive HEAD`), never in this repository. It
hovers a feed, moves the pointer onto the tooltip, disables, then moves the pointer away:

```
window   own frame true   shown before true   shown after disable true   stood down true
window   pointer gone, still shown: true      perf hold: shown true
classic  own frame true   shown before true   shown after disable true   stood down true
classic  pointer gone, still shown: true      perf hold: shown true
```

The mock proves the logic, not the client. The scratch copy has no git index, so the kit suites that read one
failed there; the results above do not depend on them.

## E-7 — the rest of the disabled state

Measured fresh, not carried over from the last bundle.

- **Teardown.** One latch, two holds; `standDown` is the same function for both.
- **Registrations.** The addon's own go through `UnregisterAllEvents`, the unit frame through
  `NS.UnitEvents.StandDown`, and every module's bus target through `NS.BusStandDown`.
- **Hooks with no unregister.** Both panel hooks return first while stood down, and `NS.StandUp` asks for the read
  they skipped.
- **Writes.** No write is reachable from a game event: `PLAYER_LOGOUT`'s snapshot is on a bus target, which goes.
- **Commands.** `isEnabled` reads the `disabled` hold alone, and the reserved verbs, bare command and schema CLI
  answer.

- `core/LifecycleSetup.lua:25` ``NS.Lifecycle:Set(NS.HOLD_DISABLED, NS.GetSetting("enabled") == false) ``
- `core/LifecycleSetup.lua:68` ``standDown = function() NS.StandDown() end, ``
- `core/CharacterLedger.lua:147` ``addon:UnregisterAllEvents() ``
- `core/CharacterLedger.lua:148` ``NS.UnitEvents.StandDown() ``
- `core/CharacterLedger.lua:150` ``NS.BusStandDown() ``
- `modules/RepData.lua:180` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `modules/CurrencyData.lua:171` ``if NS.IsStoodDown() then return end   -- disabled means not running (slash-commands-§7); StandUp re-reads ``
- `core/CharacterLedger.lua:163` ``if NS.RepData then NS.RepData:Request(false) end   -- SMW-08: by id, or the first full read ``
- `core/CharacterLedger.lua:165` ``if NS.CurrencyData then NS.CurrencyData:Request(true) end ``
- `settings/Slash.lua:146` ``isEnabled    = function() return not NS.Lifecycle:IsHeld(NS.HOLD_DISABLED) end, ``

The conformance suite against the ten steps:

| Step | Line in `tests/test_disabled.lua` | Verdict |
|---|---|---|
| 1 baseline, non-empty | 84, 89, 90 | met |
| 2 through the write seam | 57 | met |
| 3 registrations empty, by name | 100, falsification comment 96 | met |
| 4 no timer | 108 | met |
| 5 every frame hidden | 122 | met for what it shows; the feed tooltip is not shown (SM-28a) |
| 6 every event fired, combat entry by name, reach counted | 142, 149, 150 to 152, 157; comment 143 | met |
| 7 live verbs answer, feature verbs refuse | 185, 188 | met |
| 8 launcher, both buttons | 265, 281, 283, 288 | met |
| 9 re-enable restores | 328, 331 | met |
| 10 both holds, both orders | 340; comment 337 | met |

## E-29 — physical reads of a fading window

- `modules/Blocks.lua:902` ``return f and f:IsShown() ``
- `modules/StatisticsData.lua:454` ``if f and f:IsShown() then return true end ``
- `modules/StatisticsData.lua:458` ``if g ~= nil and g:IsShown() == true then return true end ``
- `modules/SubBlocks.lua:265` ``if f and f:IsShown() then return true end ``
- `modules/SubBlocks.lua:268` ``if g and g:IsShown() then return true end ``
- `core/WidgetsSetup.lua:33` ``if W then return W.FadeShown(f) == true end ``
- `modules/StatisticsData.lua:509` ``SD.events:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() SD:Watch() end) ``

In the same scratch copy, with fades live, the Statistics block was detached and docked back:

```
docked, fading: IsShown true   logical false   Wanted true
fade over:      IsShown false  logical false   Wanted false
CRITERIA_UPDATE registrations still held: 1
after another Watch(): 0
```

## E-30 — file-scope reads the TOC calls conventional

Found by a scan of all TOC-listed files for `NS.<member>` reads outside any function whose member an earlier
file of the same section publishes, then read by hand. Reads whose constraint either line already annotates
were dropped. Consumer line, then what the TOC says above it.

- `modules/Rows.lua:37` ``R.GO_W, R.EDGE = NS.Chrome.SIZE, 4 ``
- `CharacterLedger.toc:134` ``# Conventional: NS.Rows, one skill or stat row (T3.2); reaches Bar, Trainers and Bonuses at CALL time. ``
- `CharacterLedger.toc:132` ``# Conventional: NS.Chrome, the shared icon controls (T3.2); reads NS.Icon and NS.Skin at CALL time. ``
- `locales/enUS_Windows.lua:5` ``local L = NS.L ``
- `CharacterLedger.toc:39` ``# Conventional: the six windows' strings, a topic file of NS.L (after locales\enUS.lua, which creates it). ``
- `locales/enUS_StatMeaning.lua:5` ``local L = NS.L ``
- `CharacterLedger.toc:41` ``# Conventional: the stat and weapon-skill explanations' strings (GitHub issue #20), a topic file of NS.L. ``
- `modules/BlockProviders.lua:13` ``local B = NS.Blocks ``
- `CharacterLedger.toc:139` ``# Conventional: NS.Blocks.PROVIDERS, the block engine's data providers (SMW-02); reads NS.Blocks at ``
- `modules/RowTooltip.lua:57` ``local Bar = NS.BarStyle   -- the bar's settings; the bar itself is NS.Widgets.Bar (AD-80-SM) ``
- `CharacterLedger.toc:154` ``# T3.3, each conventional (reached at CALL time): the combat queue and the crafting rows' secure ``
- `modules/ProbeSections.lua:12` ``local P = NS.Probe ``
- `CharacterLedger.toc:183` ``# Conventional: the probe's factions, currencies and statistics sections; reads NS.Probe at FILE SCOPE. ``
- `modules/Journal.lua:38` ``for _, id in ipairs(NS.BLOCKS) do ``
- `modules/Journal.lua:39` ``local d = NS.BlockDefs[id] ``
- `CharacterLedger.toc:214` ``# T4.3: the Journal window; reads NS.SessionLog and NS.Alts at call time. ``
- `modules/BrokerTooltip.lua:20` ``local B = NS.Broker ``
- `CharacterLedger.toc:234` ``# Conventional: the feeds' tooltip content and the Classic lines (SMW-05, split out of modules\Broker.lua); ``
- `modules/BrokerPanel.lua:42` ``local TITLE_H, SCROLLBAR_W = NS.Chrome.TITLE_BOTTOM, 16 ``
- `CharacterLedger.toc:239` ``# R6-10: the LDB tooltip in the main window's style; reads NS.Broker, NS.Blocks, NS.Rows and NS.Journal at CALL time. ``
- `settings/Rows.lua:243` ``beforeRender = NS.OptionsList.Cancel, ``
- `settings/Broker.lua:139` ``beforeRender = NS.OptionsList.Cancel, ``
- `CharacterLedger.toc:254` ``# NS.OptionsList, the boxed list row the Layout and Rows pages draw at RENDER time. ``
- `settings/Alerts.lua:58` ``for _, key in ipairs(NS.SortedSkillKeys) do ``
- `settings/Skills.lua:20` ``NS.SortedSkillKeys = keys ``

## E-31 — the simulator panel by its global name

- `modules/Simulator.lua:507` ``local f = _G[addonName .. "SimPanel"] ``
- `modules/Simulator.lua:510` ``f:HookScript("OnShow", refreshScalars) ``
- `modules/Simulator.lua:511` ``f:HookScript("OnHide", refreshScalars) ``
- `modules/Simulator.lua:477` ``panel = { ``
- `libs/LibKa0s/Sim.lua:664` ``-- `onShown` (minor 7) is a notification, not a hook point into the window: a function, or absent. ``

## E-32 — the waiting row

- `modules/StatisticsData.lua:177` ``local words = W and type(W.LOADING_STRINGS) == "table" and rawget(W.LOADING_STRINGS, "LOADING") or L["Loading..."] ``
- `modules/StatisticsData.lua:178` ``return { key = "c:" .. tostring(c.id) .. ":loading", categoryID = c.id, name = words, category = c.name, ``
- `modules/StatisticsData.lua:188` ``local e = loadingEntry(c) ``
- `libs/LibKa0s/WidgetsLoading.lua:74` ``function lib.LoadingState(parent, opts) ``

## E-33 — the store the hub does not name

`grep -c pre-release-checklist docs/ARCHITECTURE.md` prints 0, while `git ls-files docs/pre-release-checklist` lists files. The lists that should name it:

- `docs/ARCHITECTURE.md:292` ``Frozen and generated material is out of the map and named once per directory (documentation-§3): ``
- `docs/ARCHITECTURE.md:301` ``and `docs/investigations/`. Of these, `docs/audits/`, ``
- `docs/ARCHITECTURE.md:302` ```docs/reviews/`, `docs/revendor/`, `docs/test-sim/`, `docs/settings-rework/`, `docs/seed-research/`, `docs/trainer-probe/`, ``

## E-REG — the register, row by row

| Row | Trigger checked | Fired |
|---|---|---|
| localization-§4 | the locale stubs carry no header strings; no ID for a header | no |
| skinning-§1 | the library's `S.Tooltip` still returns at once on a frame with no backdrop | no |
| frame-layering-§1 | no rule for a secure overlay over a toplevel window | no |
| library-stack-§7 | `Core.ClassColor(unit, standIn)` still takes a unit, not a class file | no |
| standalone-windows, two rows | the waiver stands, and names this addon | no |
| launcher-§6 | the launcher still takes two extra entries; no rule on several primary windows | no |
| slash-commands-§8 | no rule on per-widget locks | no |
| events-frames-taint-§10 (SM-20) | `Camelot/CharacterFrame.lua` is identical at `wow-ui-source@e52e9b1` and at `forever`, `2b3f093`; no error is recorded | no |

## E-JUDGED — sites read and not filed

- `modules/Broker.lua:321` ``local icon = NS.Icon("chevron-up") ``
- `modules/Broker.lua:322` ``local mark = icon and ("|T%s:0|t"):format(icon) or "+" ``
- `modules/BrokerTooltip.lua:383` ``local icon = NS.Icon(folded and "chevron-right" or "chevron-down") ``
- `core/SkinSetup.lua:254` ``return ("|T%s:%d:%d|t"):format(path, size, size) ``
- `modules/Window.lua:658` ``tex:SetAtlas(spec.atlas) ``
- `modules/Window.lua:663` ``NS.CropIcon(tex, nil, spec.coords) ``
- `modules/Journal.lua:507` ``NS.Skin.Card(card) ``
- `modules/Journal.lua:533` ``card.value = text(card, "text.highlight", "GameFontNormalHuge") ``
- `modules/RowTooltip.lua:95` ``RT.SIZES = TBL and type(TBL.SIZES) == "table" and TBL.SIZES or { title = 2, heading = 1, body = 0, small = -1 } ``
- `modules/RowTooltip.lua:409` ``body = role("row", "token", "gtip.body"), value = role("row", "value", "gtip.value"), ``
