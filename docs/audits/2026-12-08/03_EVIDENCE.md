# 03 — Evidence: Ka0s Character Ledger

Every `file:line` below was re-read at HEAD `80bf6c1` before it was written, and the quoted text is
what is there. Every count comes from a recorded command, with its scope stated.

Unless a block says otherwise:

- **Repo commands** run from the repo root.
- **Lua censuses** start from `git ls-files`.
- **Runtime claims** use the TOC-derived load list: 104 authored `.lua` files, built with the playbook's `loadlist()`.

## E-GATES — the four suites and the seed tests

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 213 files            (exit 0)
```

Scope: `.luacheckrc`'s `exclude_files` is `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`,
`_dev/` and `tests/_kit/`. `tests/` is in scope. That 0/0 is measured behind a top-level `ignore` (E-25).

```
$ KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
1205 passed, 0 failed, 1 skipped, 1206 total          (exit 0)
  SKIP  diagnostics contract: an addon that opts out lands the report and leaves logging off — this addon keeps the default …
```

```
$ python3 -m pytest -q -p no:cacheprovider tools/seeds
35 passed in 0.36s
```

## E-10 — complexity (sighted), measured verbatim

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
CharacterLedger 0.1.0 — automated tests — 20261208-013844
  complexity  pass  — 1 warnings (fun rate 0.00), 44987 NLOC / 6357 funcs, avg NLOC 6.6, avg CCN 2.5 (max 16), avg tokens 61.3 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261129-030054 measured 195598b, 49 commit(s) behind HEAD — its figures describe a tree this one is no longer
exit=0
```

The `--no-bundle` run does not name the warned function. To identify it only (not as a figure), this
run rebuilt the runner's own sighted shadow in the scratchpad with `tests/_kit/lizard_sighted.lua
shadow` over the runner's own file list. It then ran the runner's fixed command with `-w`:

```
./tests/test_surface_options.lua:356: warning: (anonymous) has 30 NLOC, 16 CCN, 318 token, 0 PARAM, 32 length, 0 ND
```

- `tests/test_surface_options.lua:356`: `testBars("surface looks (b): each tab's mirror rows are main's look re-prefixed, less what it does not draw", function()`.
  The body is a loop of guard assertions (dense guarding), not tangled flow.
- `docs/automated-tests/RESULTS.md:81`: "Max CCN **15** across 5955 functions, **0** of them warned on; 3 file(s) in the 1000–1500 band".
- `RESULTS.md:101-103` lists Journal (1458), Window (1008) and test_round6 (1481).
- Newest manifest `docs/automated-tests/20261129-030054/manifest.json`: `"sha": "195598b…"`, `"release": null`, `"blindFiles": 0`, `"crashedFiles": 0`.
- `git log -- docs/automated-tests/RESULTS.md` shows three runs, none a release. No watch-list entry has carried *Accepted* across three release runs, so anti-pattern #53 does not fire.

Band census (scope: tracked authored Lua, `libs/` and `tests/_kit/` out, `tests/` in):

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | awk '$1>=1000'
   1008 modules/Window.lua
   1087 tests/test_surface_options.lua
   1219 tests/test_surface_looks.lua
   1458 modules/Journal.lua
   1487 tests/test_round6.lua
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l
213
```

`docs/ARCHITECTURE.md:310`: "Nothing is over the cap today (as measured on 2026-12-02). Five files sit in layout-§1's 1000–1500" — this agrees with the census.

## E-VENDOR — LibKa0s drift (tag from `CLAUDE.md:43`, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`)

```
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C <scratch>/lk
$ diff -r <scratch>/lk/LibKa0s libs/LibKa0s      -> 1634 lines: 1633 "Only in <scratch>/lk/LibKa0s/media/icons: …"
                                                   plus "Only in <scratch>/lk/LibKa0s/media/sounds: callout"
$ diff -r <scratch>/lk/testkit tests/_kit        -> (empty, exit 0)
```

- Nothing is `differ`, nothing is `Only in libs/…`, and there is no missing non-media file. That rules out #45 and #48.
- `find libs/LibKa0s/media/icons -type f` lists exactly the 27 declared `.tga` files (`CLAUDE.md:44`) plus `CREDITS.txt`, `LICENSE-open-iconic.txt` and `phosphor/LICENSE-phosphor.txt`.
- `libs/LibKa0s/media/sounds` is empty, and `CLAUDE.md:45` reads `LibKa0s sounds: none.`
- `grep -n 'Bundles \[LibKa0s\]' README.md` finds nothing. `README.md:5` reads `![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)`, which is bare.
- The library-drawn icons are all declared: `close`, `copy`, `clear` (debug console) and `info`.
- `tests/_kit/framework.lua:20` reads `Kit.VERSION = 68`.

## E-EOL — line endings

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'   -> 26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'        -> 36:*.sh text eol=lf / 37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'                           -> 20
$ diff <(tr -d '\r' < .gitattributes) <client-bound body from line-endings-§5, 84 lines>   -> identical
$ <the playbook's (e) loop over git ls-files -z>                             -> 0     (of 754 tracked files)
```

`tests/run.lua:392`: `{ name = "test_eol", dir = "tests/_kit/" },`.

## E-26 — packaging

The playbook's (a)/(b)/(c) block, run verbatim through `bash -s`:

```
(a)
NOT IGNORED — CLAUDE.md
NOT IGNORED — DEPENDENCIES.md
(b)
(c)
```

- `.pkgmeta:5-16` is the `ignore:` list: `.luacheckrc`, `.pkgmeta`, `.gitignore`, `.gitattributes`, `docs`, `tests`, `media/logos/*.png`, `media/logos/*.jpg`, `_dev`, `tools` and `"*.bak"`. Neither root doc is in it.
- `CharacterLedger.toc:15`: `# X-Curse-Project-ID: not published on CurseForge yet`.
- Generators: `git ls-files '*.py' '*.sh'` outside `libs/` and `tests/_kit/` gives `tools/seeds/seeds.py` and `tools/seeds/test_seeds.py`. Both are under `tools/`, which is ignored.

## E-25 — lint's top-level `ignore`

`.luacheckrc:7` reads `ignore = { "212/self", "212/event" }`. To count what it hides, the same config
was copied to the scratchpad without that line and run:

```
$ ka0s-bounded luacheck . --config <scratch>/luacheckrc.noignore --formatter plain
137 lines; 137 "unused argument 'self'"; 0 "unused argument 'event'"; 32 files
  shipped: 14 files, 90 warnings (e.g. modules/SessionLog.lua 16, modules/Blocks.lua 11)
  tests:   18 files, 47 warnings (e.g. tests/test_round6.lua 7, tests/test_round7.lua 6)
```

## E-20 — calls into Blizzard handlers (events-frames-taint-§10)

**Addon side (insecure code):**

- `modules/SecureOverlay.lua:199`: `NS.Interact.ShowSkillsTab(self.row.entry.key)`, inside `charPostClick`, the secure overlay's insecure `PostClick`.
- `modules/Interact.lua:47`: `if type(ToggleCharacter) == "function" then ToggleCharacter(tab, onlyShow) end`.
- `modules/Interact.lua:86`: `if not skillsTabShown() then toggleCharacter(I.SKILLS_TAB, true) end`, in `I.ShowSkillsTab`.
- `core/Compat.lua:160`: `if type(SkillFrame_SetSelection) == "function" and pcall(SkillFrame_SetSelection, i) then`.
- `core/Compat.lua:178`: `pcall(CF.SetRightPaneCollapsed, CF, false)`.
- `core/Compat.lua:182`: `pcall(ER.TriggerEvent, ER, "SkillsFrame.NewSkillLineSelected")`.
- **The plain fallback:**
  - `modules/SecureOverlay.lua:117`: `if charTarget(row) and microButton() then return "char" end` (no micro button means no overlay).
  - `modules/Interact.lua:95`: `if not skillsTabShown() then toggleCharacter(I.SKILLS_TAB) end` (`I.OpenSkills`).
  - `modules/Interact.lua:131`: `paperdoll = plainPanel(function() toggleCharacter(I.PAPERDOLL_TAB) end),`.
- **What the addon itself records:**
  - `docs/forever-quirks.md:511`: "**An addon that shows `CharacterFrame` taints its `OnShow`.** `ToggleCharacter("PaperDollFrame")` from" … the addon raised a secret-compare error.
  - `docs/ARCHITECTURE.md:194`: "which is still a tainted sub-frame switch (no secure route reaches that tab: its mode tabs are".
  - `docs/known-limitations.md:14-16`: "… run tainted: `SkillsFrame:OnShow` reads the skill list under the addon's taint. Unverified in game whether any of its reads come back secret."

**Callee side.** Gethe/wow-ui-source, branch `forever`, `git ls-remote` gives `e52e9b10ac9a55e7e3a7956f407da0872bf8a922`:

- `wow-ui-source@e52e9b1:Interface/AddOns/Blizzard_UIPanels_Game/Camelot/CharacterFrame.lua:3`: `function ToggleCharacter (tab, onlyShow)`.
  - `:17` `CharacterFrame:ShowSubFrame(tab);` (panel shown, sub-frame not).
  - `:24-25` `CharacterFrame:ShowSubFrame(tab);` / `ShowUIPanel(CharacterFrame);` (panel hidden).
- `…/CharacterFrame.lua:106-109`: `function CharacterFrameMixin:ShowSubFrame(frameName)` … `self.activeSubframe = frameName;`. **This writes a Blizzard frame field.**
- `…/CharacterFrame.lua:279-285`: `function CharacterFrameMixin:SetRightPaneCollapsed(collapsed)` … `self.rightPaneCollapsed = collapsed;` … `UpdateUIPanelPositions(self);`. **This writes a frame field and drives the UI-panel layout manager.**

A protected path reading these fields is not demonstrated here for the tab-switch branch. The
measured error on the show branch is the addon's own (`forever-quirks.md:511`).

## E-24 — stand-down survivors (slash-commands-§7)

Registration census over the load list (`loadlist | xargs grep -nE 'RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc|HookScript'`):

- **AceDB profile callbacks:** `core/CharacterLedger.lua:165`, `:169`, `:173`. Sanctioned (slash-commands-§7).
- `core/Compat.lua:180` is `local ER = EventRegistry`, a `TriggerEvent` call (E-20), not a registration.
- **`HookScript` on frames the addon owns:** `modules/Alerts.lua:382`, `Rows.lua:643`, `SecureOverlay.lua:248-250`, `:483-484`, `TrainerPopup.lua:316`, `:323`, `Window.lua:410`, `Simulator.lua:469-470` (the library's sim panel). These stand down with their frames.
- **`HookScript` on `GameTooltip`:** `modules/Chrome.lua:202-203` and `modules/Broker.lua:542`, `:548`. Their bodies act only on `current == tip` (the feed's own tooltip), which the stood-down addon never shows.
- **`HookScript` on Blizzard panels, ungated:**
  - `modules/RepData.lua:179-180`: `f:HookScript("OnHide", function()` / `if not model.complete then RD:Request(true) end`.
  - `modules/CurrencyData.lua:170-171`: `f:HookScript("OnHide", function()` / `if not model.complete then CD:Request(true) end`.
  - The timers those requests arm: `modules/RepData.lua:257` `timer = NS.addon:ScheduleTimer(flush, RD.DEBOUNCE)` and `modules/CurrencyData.lua:265` `timer = NS.addon:ScheduleTimer(flush, CD.DEBOUNCE)`.
  - The gate the event path has and the hooks do not: `modules/RepData.lua:273` `if NS.IsStoodDown() then return 0 end` (`modules/CurrencyData.lua:282`, the same).
  - The stand-down cancels timers once, at the edge: `core/CharacterLedger.lua:109` `addon:CancelAllTimers()`. A later hook fire re-arms.
  - Hooked frames pinned: `wow-ui-source@e52e9b1:Interface/AddOns/Blizzard_UIPanels_Game/Camelot/ReputationFrame.xml:197` `<Frame name="ReputationFrame" …` and `…/Blizzard_TokenUI/Camelot/Blizzard_TokenUI.xml:160` `<Frame name="TokenFrame" …`.
- **Timers:** `loadlist | xargs grep -nE 'C_Timer\.(After|NewTimer|NewTicker)'` finds nothing. Every timer is AceTimer.

**`tests/test_disabled.lua`, the ten steps:**

| Step | Evidence |
|---|---|
| 1 | `:74-81` (`assertTrue(#R_on > 0, …)`) |
| 2 | `disable()` goes through the seam |
| 3 | `:87` `-- red under: drop addon:UnregisterAllEvents() …` |
| 6 | `:134` red-under comment; `:147-148` `reached = reached + M.__fireUnconditional(target, event)` / `assertTrue(reached >= 1, …)` |
| 7 | `:155-210`: every `NS.COMMANDS` row, both diagnostics forms, the bare `/cl`, and the perf hold |
| 8 | `:243-305`: launcher Left/Right, all seven bindings from `bindingButtons()` (`:229-241`), disabled and under the perf hold |
| 9 | `:309-320` |
| 10 | `:328` red-under comment |

No case fires a `HookScript` body while disabled, which is SM-24's test gap.

## E-21 — the probe sheet

- `docs/forever-quirks.md:322`: `### The Forever API surface is assumed, not measured (open probe)`.
- `docs/forever-quirks.md:326`: "listed below as **assumed (1.12)** until the owner runs `/cl probe` in game and sends the JSON back."
- `docs/forever-quirks.md:371`: `| API | Assumed shape | Status | Used by |`. The table runs to `:409`, and most rows read "assumed".
- `docs/forever-quirks.md:82`, inside the vendored block: "**The probe sheet lives in `docs/forever-probes.md` while any probe is unanswered** (documentation-§3,".
- `ls docs/forever-probes.md` gives `No such file or directory`.
- `docs/ARCHITECTURE.md:251-264` (`### Conditional`) has no `forever-probes.md` row (SM-21a).

## E-23 — register row with a fired trigger

- `docs/ARCHITECTURE.md:298`: "| localization-§4 | Three things still match on a localized name, through the locale keys (`NS.L`): a skill line whose record carries no skill-line ID (the 1.12 positional list), …". The trigger cell reads "`/cl probe` shows whether Forever's struct carries a skill-line ID (then only the headers remain), …".
- `docs/forever-quirks.md:349`: "The skill list is `C_SkillInfo` only. None of the 1.12 globals exist."
- `docs/forever-quirks.md:351`: "(not `isExpanded`), `rank`, `maxRank`, `modifier`, `tempPoints`, `skillID`, `parentSkillLineID`,".
- `docs/known-limitations.md:53`: "client's record carries one; a positional (1.12-shaped) record has none, and its lines and the".

## E-REG — every register row (`docs/ARCHITECTURE.md:296-306`)

| Row (line) | Trigger evaluated against the tree | Evidence id resolves? | Verdict |
|---|---|---|---|
| localization-§4 (`:298`) | **fired** (E-23) | M6 review F-001 → `docs/reviews/2026-11-10/` exists | SM-23 |
| skinning-§1 (`:299`) | not fired. `libs/LibKa0s/SkinPaintExtras.lua:444-446`: "S.Tooltip(frame): a LIBRARY-OWNED tooltip frame, never GameTooltip. Its backdrop is recolored" | feedback round 2 (plans) | stands |
| frame-layering-§1 (`:300`) | not fired. frame-layering has no secure-overlay-over-toplevel rule (`grep -n -i 'overlay' standards/standards/frame-layering.md` hits only the chrome and OVERLAY rungs) | round 2 | stands |
| frame-layering-§6 (`:301`) | not fired. `libs/LibKa0s/WidgetsDropdown.lua:640` `f:SetFrameStrata("FULLSCREEN_DIALOG")`, with no strata option | round 6/7 | stands |
| library-stack-§7 (`:302`) | not fired. `libs/LibKa0s/Core.lua:464` `function lib.ClassColor(unit, standIn)`, still a unit | round 2 | stands |
| standalone-windows ×2 (`:303-304`) | not fired. `standards/standards/standalone-windows.md:55` lists "Ka0s Skill Master's detached and group windows (no close …)"; `modules/Detached.lua:201` `close = false, …` | `../Ka0sAddonsCommonTasks/docs/2026-11-19-ADOPTION_FEEDBACK/` exists | stands (SM-27 is an upstream naming note) |
| launcher-§6 (`:305`) | not fired | owner round 5 | stands |
| slash-commands-§8 (`:306`) | not fired. A MAY; the row records ratified semantics | owner round 9 | stands; not unmade by an audit |

**Issues:** `gh issue list --state all --limit 200 --json number,title,state,labels` returns 20.

- `state:will-not-do`: #5, #14, #15 and #16, all optional adoptions (bodies read: "Decision: never …").
- Open: #13 (README screenshots, SM-07), #12 and #20.
- No title carries a `[status]` prefix.
- There is no `docs/pending/`.

## E-22 — superpowers pairs since 2026-11-28

```
$ git log --diff-filter=A --since=2026-11-28 --format='%ad %h' --date=short --name-only -- docs/superpowers
2026-11-30 cf1df04  docs/superpowers/specs/2026-11-29-surface-looks-design.md
2026-11-29 833e537  docs/superpowers/plans/2026-11-29-open-issues.md
2026-11-28 42310f8  docs/superpowers/plans/2026-11-28-audit-review-remediation.md
```

`ls docs/superpowers/specs` has no `*-open-issues-design.md` and no `*-audit-review-remediation-design.md`.
`ls docs/superpowers/plans` has no `*-surface-looks.md`.

## E-04 — documentation-§6 sweeps

Scope: the 27 live `.md` files. That is `git ls-files '*.md'` minus `docs/{audits,reviews,revendor,superpowers,seed-research,trainer-probe}/`, `docs/{automated-tests,perf-analysis}/<run>/`, `tests/_kit/` and `libs/`.

```
$ xargs grep -noE '`?\b[A-Za-z0-9_./-]+\.(lua|py|sh|toc|xml|md|json):[0-9]+(-[0-9]+)?' < live | grep -v 'wow-ui-source\|docs/api\|tests/_kit/README'
DEPENDENCIES.md:32:`tools/seeds/seeds.py:1
docs/forever-quirks.md:382:Camelot/PaperDollFrame.lua:718         (Blizzard source, pinned to build 71139 — not in-repo)
docs/forever-quirks.md:384:Camelot/PaperDollFrameStats.lua:524-527 (same)
```

That leaves one in-repo citation. The undated-count grep over the live docs (number + files/modules/messages/…, excluding "as measured" or a date) gives one hit, `docs/validate-seeds.md:245` "16 of 294 rows". It is pinned "On v2026.11.24.46", so it is not a finding.

## E-OTHER — compliance spot evidence

- `core/CharacterLedger.lua:107-110`: `addon:UnregisterAllEvents()` / `NS.UnitEvents.StandDown()` / `addon:CancelAllTimers()` / `NS.BusStandDown()`.
- `settings/Slash.lua:56-57`: `{"probe", L["Report the client's skill and stat API as JSON, to send to the author"],` and `modules/Probe.lua:234` `NS.DebugLog:Report("Probe", "probe", function(out) out(json) end)`.
- `modules/SecureOverlay.lua:138`: `local CLICK = "/click CharacterMicroButton"`, the only `macrotext` content.
- `core/LauncherSetup.lua:48`: `label   = NS.Constants.BRAND,`. `:71-75` is the Journal's `extraEntries` row.
- Close-button grep outside `libs/` and `tests/`: `core/CoreSetup.lua:86` (the wrapper) and `modules/Chrome.lua:568` (a call to it).
- Strata literal and absolute level greps over `core modules settings`: no hits. `LSM30_|EllesmereUIDB|stockDefault|DevTools_Dump|ScrollUp-Up|Create("Keybinding")|SetBinding(|ANCHOR_CURSOR|onPreview`: no hits. `SettingsPanel|HideUIPanel|OpenToCategory`: no hits.
- Glyphs (decimal escapes over `core modules settings locales`): `\194\183` (·) 93, `\226\128\148` (—) 18, `\226\128\166` (…) 4, `\195\151` (×) 2. Raw non-ASCII: `·` ×4 in strings, plus `§` in comments only. All are in localization-§7's safe set.
- Bus: 13 constants in `core/Bus.lua:58-84`. `(Send|Register)Message("Ka0s_` outside `libs/` and `tests/_kit/` finds nothing.
- Compat: `cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` gives 40, matching `docs/ARCHITECTURE.md:261`.
- Documentation map: a script over `docs/ARCHITECTURE.md:237-292` gives 26 rows, no duplicates, 24 live `docs/**.md` files and 0 unregistered. The only rows naming missing files are the two *Not applicable* rows, `midnight-quirks.md` and `taint.md`.
- Vendored Forever block: `diff <(tr -d '\r' < sed -n '11,317p' docs/forever-quirks.md) standards/standards/forever-quirks.md` is identical. The BEGIN marker at `docs/forever-quirks.md:10` reads `forever quirks catalog v2.127.0`.
- `media/logos/characterledger.logo.128.tga` header: type 2, 128 × 128, 32 bpp.
- Re-vendor store: the playbook's two-listing compare gives vendored = recorded = 14 tags (v1.99.0 … v1.124.1). The unrecorded set is empty.
