# 03 — Evidence: Ka0s Character Ledger

Every command below was run from the repo root at HEAD `d1662bd` (clean) on 2026-11-28. The output is pasted as printed. Each `file:line` was re-read before it was written here, and the cited text is quoted beside it. A count names its scope.

## E-STD — The standard resolved

```
curl -fsSL --connect-timeout 10 --max-time 30 --retry 3 --retry-delay 2 "$RAW/AUDIT.md" -o AUDIT.md          # 1807 lines
curl … "$RAW/standards/STANDARDS.md" -o STANDARDS.md                                                          # 106 lines
# Sections list → 32 URLs, fetched with xargs -P 8; none failed. Plus standards/ADDONS.md (137 lines).
head -1 STANDARDS.md   →  # Ka0s WoW Addon Standard (v2.122.0, 2026-11-28)
git -C ../WowAddonStandards rev-parse HEAD          →  b83f039c41ec2bf0a97e4974d0a08eb925d6ea58
git -C ../WowAddonStandards ls-remote origin refs/heads/master  →  1647801c32cddbd8585b358d243d977cda8590b2
```
The sibling is not current, so the network copy was used.

## E-GATES — Lint, suite, seed tests

```
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 208 files          (exit=0)

KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
1085 passed, 0 failed, 1 skipped, 1086 total       (exit=0)
  SKIP  diagnostics contract: an addon that opts out lands the report and leaves logging off — this addon keeps the default …

python3 -m pytest -q -p no:cacheprovider tools/seeds
26 passed in 0.25s
```
- `README.md:6`: `![Tests](https://img.shields.io/badge/Tests-1085%2F1085_passing-green)`
- `docs/test-cases.md:1486`: `| **Total** | **1085** |`
- `.luacheckrc:6`: `exclude_files = { "libs/", "docs/audits/", "docs/reviews/", "docs/revendor/", "_dev/", "tests/_kit/" }`
- `.luacheckrc:84`: `files["tests/"] = {`

## E-VEND — Vendored LibKa0s and the kit (SM checked, not filed)

```
git -C ../LibKa0s archive v1.117.0 LibKa0s testkit | tar -x -C $S/lk
diff -r $S/lk/LibKa0s libs/LibKa0s   → rc=1; 1633 lines, every one "Only in $S/lk/LibKa0s/media/icons…" except:
    Only in $S/lk/LibKa0s/media/sounds: callout
diff -r $S/lk/testkit tests/_kit     → rc=0, empty
find libs/LibKa0s/media/icons -type f  → 27 .tga + LICENSE-open-iconic.txt + phosphor/LICENSE-phosphor.txt
```
- `CLAUDE.md:42`: `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.117.0 (MIT).`
- `CLAUDE.md:43`: `LibKa0s icons: chevron-down, chevron-right, … unlock, volume-high.` (27 names, the same 27 files as above)
- `CLAUDE.md:44`: `LibKa0s sounds: none.`
- `grep -n 'Bundles \[LibKa0s\]' README.md` → no output. The inventory-heading grep → no output.
- `README.md:5`: `![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)` (bare)
- `tests/_kit/framework.lua:20`: `Kit.VERSION = 65`

## E-TOC — TOC and clients

- `CharacterLedger.toc:1-3`: `## Interface: 16001` / `## AllowLoadGameType: camelot` / `## ExcludeLoadGameType: standard`
- `:9`: `## SavedVariables: CharacterLedgerDB, CharacterLedgerPerfDB`
- `:15`: `# X-Curse-Project-ID: not published on CurseForge yet`
- `:30`: `libs\LibKa0s\LibKa0s.xml`
- `python3` TGA header of `media/logos/characterledger.logo.128.tga` → `type 2 w 128 h 128 bpp 32`
- `grep -rnE 'WOW_PROJECT_|GetBuildInfo|IsRetail|ClientKey\(\) *== *"retail"|clients *= *\{' core modules settings defaults locales` → one hit, `modules/Probe.lua:187: local version, build, date, interface = GetBuildInfo()`
- The playbook's ForeverDB grep (excluding `libs` and `tests`) → no output
- `defaults/TrainerEvidence_Forever.lua:8`: `-- (tools/seeds/forever_rulings.json). Our own record ids only: no ForeverDB row (GPL-3.0) is copied.`
- `docs/smoke-tests.md:30`: `- **SM-LOAD-2** On a **Retail** client, open the AddOns list.`

## E-DIS — Disabled state (SM-02)

Census over the TOC load list. Scope: the 104 authored `.lua` files the TOC loads, with `libs/` excluded. No authored `.xml` is loaded.
```
loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent'   → 47 lines
loadlist | xargs grep -nE 'Unregister(All)?Events?|UnregisterMessage|…'                  → 25 lines
```
Every registering target is the addon object, the unit-event frame, or a bus target from `NS.NewBusTarget()`:
- `core/CharacterLedger.lua:84`: `NS.SafeRegisterEvent(addon, "PLAYER_REGEN_DISABLED", "OnEnterCombat", NS.rejectedEvents)`
- `core/CharacterLedger.lua:107`: `addon:UnregisterAllEvents()`; `:108` `NS.UnitEvents.StandDown()`; `:109` `addon:CancelAllTimers()`; `:110` `NS.BusStandDown()`
- `core/Bus.lua:47`: `function NS.NewBusTarget() return NS.busRecord:NewTarget() end`
- `modules/StatisticsData.lua:392`: `SD.watch = NS.NewBusTarget()   -- CRITERIA_UPDATE alone, registered and unregistered by SD:Watch`
- `core/LifecycleSetup.lua:64-65`: `NS.HOLD_DISABLED = lib.HOLD_DISABLED` / `NS.HOLD_PERF     = lib.HOLD_PERF`
- `core/PerfSetup.lua:41`: `lifecycle = NS.Lifecycle,`

The suite, step by step (`tests/test_disabled.lua`):
| Step | Line | Assertion |
|---|---|---|
| 1 | `:75`, `:80`, `:81` | `#R_on > 0`; `T_on > 0`; `count(F_on) >= 5` |
| 2–3 | `:87` red under; `:91` | `assertEqual(#regSet(), 0, "survivors:\n  " .. joined(regSet()))` |
| 4 | `:99` | `assertEqual(#M.__timers(), 0, …)` |
| 5 | `:112-114` | every `F_on` frame `assertFalse(f.__shown, …)` |
| 6 | `:133`, `:134` red under, `:148` | `PLAYER_REGEN_DISABLED` by name; `reached >= 1` per event |
| 7 | `:165`, `:184` | every `NS.COMMANDS` row; `{ "debug diagnostics", "diagnostics" }` |
| 8 | `:237`, `:245`, **`:264`**, **`:277`** | Left/Right click; bindings loop `ipairs({ NS.MainWindow.__toggleButton, NS.MainWindow.__journalButton })` (**two of seven**) |
| 9 | `:296` red under, `:299` | `assertEqual(joined(regSet()), joined(R_on))` |
| 10 | `:308` red under, `:311` | `T.assertLatchHoldOrder{ … }` |

- `modules/MainWindow.lua:70`: `W.__familyButtons[fid] = bindingButton(name, function() Windows.Toggle(fid) end)`. These are the five buttons step 8 never presses.
- `Bindings.xml` carries seven `<Binding name="CLICK CharacterLedgerToggle…:LeftButton" …/>` lines.

## E-SEAM — Write paths (SM-01 closed, SM-14)

- `modules/Blocks.lua:163`: `--- The rows' own writes (settings/Layout.lua's `set`): every actor reaches them through NS.SetByPath`
- `modules/Interact.lua:199`: `if NS.FindSchemaRow(p) then return NS.SetByPath(p, true) end`
- `modules/Blocks.lua:406`: `if NS.FindSchemaRow(p) then NS.SetByPath(p, false) else rest[key], whole = nil, true end`
- `docs/schema.md:250`: `writers: `profile.windows.<family>.point`, owned by `modules/Window.lua` (each window's `savePoint` on drag`
- `docs/ARCHITECTURE.md:143-144`: `Named non-setting state (architecture-§5): `profile.window.point`, the main window's drop point, is` / `geometry only a drag sets. Its one owner is `modules/MainWindow.lua`; …`
- `core/Database.lua:178`: `profile.window = nil`
- `modules/Window.lua:201-202`: `-- The window's drag-only geometry: this module is its one writer (docs/ARCHITECTURE.md).` / `NS.db.profile.windows[fid].point = { … }`

## E-DOCS — Tier model, map, hub shape (SM-15, SM-16)

```
git ls-files 'docs/*.md' | grep -vE '^docs/(audits|reviews|revendor|automated-tests/[0-9]|perf-analysis/[0-9])'
  → 21 live docs + seed-research (9), superpowers (14), trainer-probe (5), all three frozen stores named in the map's prose
cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'          → 40   (compat-layer.md owed: present)
grep -oE '^\s*\{\s*"[a-z]+"' settings/Slash.lua | wc -l                             → 29   (slash-dispatch.md owed: present)
NS.MSG constants (MSG casing grep, unique)                                           → 13   (message-bus.md owed: present)
awk Known Limitations → Documentation map                                            → 8 lines (spilled; known-limitations.md 172 lines)
awk Taint Notes → Tooltip placement                                                  → 52 lines (taint.md Not applicable: correct)
wc -l docs/ARCHITECTURE.md                                                           → 580
git show 21b1936:docs/ARCHITECTURE.md | wc -l                                        → 281
awk section lengths: Settings Schema 165, Module Map 94, Event Subscriptions 47
```
- `docs/ARCHITECTURE.md:421`: `## Tooltip placement`. `:476`: `### Trainer data provenance (GitHub issue #3)`
- Register lines (`awk 'NR>=560 && NR<=578'`): `562` header, `563` rule, `564` row 1, **`565` blank**, `566`–`574` rows 2–10, **`575` blank**, `576` row 11, `577` blank, `578` `### Files over the 1500-line cap`.

## E-SYNC — The rename sweep (SM-13, SM-13a, SM-13b)

```
grep -n '<!--' docs/forever-quirks.md
10:<!-- BEGIN VENDORED: forever quirks catalog v2.117.0 (source: WowAddonStandards) -->
194:<!-- END VENDORED -->

git -C ../WowAddonStandards show v2.117.0:standards/standards/forever-quirks.md | tr -d '\r' > fq_117.txt
sed -n 11,193p docs/forever-quirks.md | tr -d '\r' > fq_vend.txt
diff fq_117.txt fq_vend.txt | grep '^[0-9]'  → 12c12 17c17 100c100 106c106 111c111 116c116 169c169 172c172 175c175   (9 lines, 18 diff lines)
diff fq_117.txt <fetched v2.122.0 forever-quirks.md> | grep -c '^[<>]'  → 0    (the catalog has not changed since the stamp)
git log --oneline -1 -- docs/forever-quirks.md  → 1fe01ec CL-01: rename Ka0s Skill Master to Ka0s Character Ledger (#8)
```
Sample of the diff: `< (SkillMaster `docs/superpowers/plans/2026-11-10-feedback-1.md`, *Owner decisions*).` / `> (CharacterLedger …)`
- `docs/forever-quirks.md:121`: `when secret while tainted by 'CharacterLedger'". The call fails outright; …` (inside the markers)

Dangling links (scope: `docs/*.md`, `README.md`, `CLAUDE.md`):
```
for p in $(grep -ohE 'docs/superpowers/[A-Za-z0-9/._-]+\.md' docs/*.md README.md CLAUDE.md | sort -u); do [ -f "$p" ] || echo "MISSING $p"; done
MISSING docs/superpowers/specs/2026-11-26-characterledger-windows-design.md
MISSING docs/superpowers/specs/2026-11-26-characterledger-windows-recon.md
```
Sites: `docs/ARCHITECTURE.md:11`, `docs/forever-quirks.md:295`, `:324`, `docs/smoke-tests.md:1086`. The real files are `docs/superpowers/specs/2026-11-26-skillmaster-windows-design.md` and `…-recon.md`.

Leftover name. Scope: `git ls-files`, excluding `libs/`, `tests/_kit/` and the frozen stores `docs/{audits,reviews,revendor,superpowers,seed-research,trainer-probe,automated-tests/<run>}`:
```
… | xargs grep -nE 'SkillMaster|Skill Master|/skm\b|"skm"'
docs/automated-tests/README.md:1:# Automated tests — Ka0s Skill Master
docs/perf-analysis/README.md:1:# Perf analysis — Ka0s Skill Master
docs/perf-analysis/README.md:7:- `dump.json` — the JSON capture from the same run (`SkillMasterPerfDB`; …
```

## E-CITE — documentation-§6 sweeps (SM-04)

Scope: the documentation-§6 pathspec over tracked `*.md`. It excludes `docs/audits`, `docs/reviews`, `docs/automated-tests/*/`, `docs/perf-analysis/*/`, `docs/revendor/*/`, `docs/seed-research/*/`, `docs/superpowers`, `docs/investigations`, `docs/trainer-probe`, `libs` and `tests/_kit`.
```
… | xargs -0 grep -nE '§[0-9]+\.[0-9]'                                 → 8 hits, all "design §N.M" (the spec's own numbering), 0 on the standard
… | xargs -0 grep -noE '(core|modules|…)/[A-Za-z0-9_/]+\.lua:[0-9]+'   → 5   (ARCHITECTURE.md 3, settings-panel.md 2)
```
Each was re-read at its cited line:
- `modules/Detached.lua:162-163` → `note:SetText(text or "")` / `note:SetShown(text ~= nil)`. `BandMarks` is at `:190` (`function D.BandMarks(f, marks)`), called at `:248`.
- `modules/Detached.lua:218` → `NS.Skin.Text(f.title, "heading")`
- `modules/Groups.lua:645` → `NS.Chrome.SetIcon(f.dockAll, "external-link", "-", true)`. The BandMarks call is at `:664`.
- `settings/Layout.lua:120` → `return { path = path, page = PAGE, type = "bool", …}`. The `omit` is at `:131`.
- `settings/Layout.lua:133` → a localized tooltip string. The `omit` is at `:144`.
- `docs/ARCHITECTURE.md:303`: `Thirteen messages, each declared once in `core/Bus.lua` …` (undated)

## E-PERF — Buckets (SM-06)

- `core/PerfSetup.lua:31-38`: `buckets = { { key = "windowRender" }, … { key = "statisticsRead" }, }`
- `core/PerfSetup.lua:32`: `{ key = "windowRender" },   -- modules/MainWindow.lua Render, one pass over the window body`
- `modules/Window.lua:765`: `if t0 then Perf.Note("windowRender", debugprofilestop() - t0) end`
- `grep -n 'Perf' modules/RepData.lua modules/CurrencyData.lua` → no output. `modules/RepData.lua:183` `function RD:Read()`; `modules/CurrencyData.lua:172` `function CD:Read()`

## E-CX — Complexity (SM-10)

```
~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 15 warnings (fun rate 0.00), 40902 NLOC / 5777 funcs, avg NLOC 6.5, avg CCN 2.6 (max 25), avg tokens 60.5 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261110-063942 measured 21b1936, 278 commit(s) behind HEAD — its figures describe a tree this one is no longer
```
`--no-bundle` prints no function list. To read the list without writing into this repo, the same runner was run verbatim in a scratch clone of HEAD (`git clone` of this repo into the session scratchpad, `--suite complexity --label audit`). It reported the same summary, plus manifest `{'warnings': 15, 'maxCcn': 25, 'bandFiles': 3, 'overCapFiles': 0, 'blindFiles': 0, 'crashedFiles': 0}`. The warned functions (NLOC, CCN):

| Function | CCN | Kind |
|---|---|---|
| `Compat.TradeSkillLink@327-358@core/Compat.lua` | 25 | guarding (`type(...) ~= "function"` chain) plus two loops |
| `M.Merge@120-160@modules/Groups.lua` | 21 | real control flow (12 `if`/`for`, 8 `and`/`or`) |
| `SO.MouseFoci@361-377@modules/SecureOverlay.lua` | 21 | defaulting (`x and x:Get() or …`), a debug report |
| `D.Refresh@535-565@modules/Detached.lua` | 19 | — |
| `bindCell@949-965@modules/Journal.lua` | 19 | — |
| `postClick@179-197@modules/SecureOverlay.lua` | 18 | — |
| `C.TooltipFontSize@155-172@modules/Chrome.lua` | 18 | — |
| `M.Normalize@181-211@modules/Groups.lua` | 18 | — |
| `groups@131-146@modules/Diagnostics.lua` | 17 | — |
| `lines@301-322@modules/RepData.lua`, `C.SetIcon@319-350@modules/Chrome.lua`, `G.Render@803-842@modules/Groups.lua` | 16 | — |
| three test closures (`tests/test_round7.lua:576`, `tests/test_journal.lua:108`, `tests/test_round6.lua:250`) | 16 | test code |

- `docs/automated-tests/RESULTS.md:78`: `Current as of [`20261110-063942`](20261110-063942/) — … Max CCN **15** across 2141`
- Band files (layout-§1 census): `tests/test_round6.lua` 1471, `modules/Journal.lua` 1445, `modules/Window.lua` 1004
- `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | tail -1` → `51685 total` (208 files)

## E-EOL — Line endings

```
test -f .gitattributes → present
grep -n '^\* text=auto eol=\(crlf\|lf\)$' .gitattributes → 26:* text=auto eol=crlf
grep -nE '^\*\.(sh|py) text eol=lf$' .gitattributes   → 36:*.sh text eol=lf / 37:*.py text eol=lf
grep -c ' binary$' .gitattributes                     → 20
diff <(head -84 .gitattributes | tr -d '\r') <line-endings-§5 client-bound body, 84 lines> → BODY_IDENTICAL; tail 0 lines
(e) the agent-spec working-tree count (git ls-files -z, NUL-safe)                           → 0
tests/run.lua:315: { name = "test_eol", dir = "tests/_kit/" },
```

## E-PKG — Packaging

```
(a)/(b)/(c) of AUDIT.md's packaging check  →  UNACCOUNTED — .git   (only)
```
`.pkgmeta` ignores `.luacheckrc .pkgmeta .gitignore .gitattributes docs tests media/logos/*.png media/logos/*.jpg _dev tools "*.bak"`.

## E-REVENDOR — Re-vendor store

```
horizon=2026-11-14
vendored: v1.99.0 v1.101.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0 v1.112.0 v1.113.0 v1.114.0 v1.117.0
recorded: (the same eleven)
unrecorded: (none)
```

## E-REG — Register and issue store (SM-16, SM-17)

Register rows (`docs/ARCHITECTURE.md:564-576`). Each trigger was evaluated against HEAD and the vendored `v1.117.0`:
| Line | Rule cell | Trigger evaluated |
|---|---|---|
| 564 | localization-§4 | not fired (no skill-line ID shown; locale stubs still unfilled) |
| 566 | `skinning (LibKa0s S.Tooltip)`, **not `filename-§N`** | not verified fired |
| 567 | options-ui-§16 | **rule changed**: skinning-§9 (v2.116.0) "The opt-out is an override … taken only by … an override the owner named, and the host cites that ruling beside the call"; `defaults/Profile.lua:171-175` `-- Off by default, unlike every other companion (feedback round 2, the owner's ruling): … borderStyleFromSkin = false,` |
| 568 | frame-layering-§1 | not fired |
| 569 | frame-layering-§6 | not fired: `lib.ContextMenu` (`libs/LibKa0s/WidgetsDropdown.lua`) takes `owner`, `panel` and `cursor`, but no strata |
| 570 | `library-stack (LibKa0s Core.ClassColor)`, **not `filename-§N`** | not fired: `libs/LibKa0s/Core.lua:464` `function lib.ClassColor(unit, standIn)` takes a unit token, not a class file |
| 571 | standalone-windows (*Title-bar controls*) | **evidence id unresolved**. The row says "Not yet filed as a LibKa0s issue …", and `gh issue list -R tusharsaxena/LibKa0s --state all --limit 200` holds no HeaderButtons / extras / badge issue (the only title matches are #81 Launcher extra entries, #49) |
| 572, 573 | standalone-windows (*Which marks a window owes*) | not fired; named in the v2.115.0 waiver list |
| 574 | launcher-§6 | not fired |
| 576 | slash-commands-§8 | not fired (a MAY's semantics; not filed) |

```
gh issue list --state all --limit 200 --json number,title,state,labels,url
12 OPEN  [enhancement, severity:low, state:untriaged]  Profession specializations on Forever …
11 CLOSED [… state:done]      10 CLOSED [… state:done]      9 CLOSED [enhancement, state:triaged, severity:low]  Trainer popup cards: hover wash …
8 CLOSED [… state:done]       7 CLOSED [… state:done]       6 CLOSED [… state:done]
5 CLOSED [severity:low, state:will-not-do]  Adopt LibKa0s-Callout-1.0 (center-screen call-out)
4 OPEN  [enhancement]   3 CLOSED [enhancement, state:done]   2 CLOSED [enhancement, state:done]   1 OPEN [enhancement]
ls docs/pending → No such file or directory
```
- library-stack-§7 (fetched, `library-stack.md:126`): "**`Callout`, from `LibKa0s v1.96.0`, is adopted on each addon's own schedule, and this standard requires it of none**". #5 therefore owes no row.

## E-ROSTER — SM-18

- Fetched `ADDONS.md:37`: `| Ka0s Skill Master | `../../SkillMaster/` | https://github.com/tusharsaxena/SkillMaster | Forever | Enabled · Locked · Test mode · Sim mode · Show window (the skills window) · Journal | test | next to Test mode |`
- `core/LauncherSetup.lua:63`: `toggleWindow   = function() NS.MainWindow.Toggle() end,`
- `gh repo view --json nameWithOwner` → `tusharsaxena/CharacterLedger`

## E-MISC — The other mechanical greps (all scoped to `core modules settings`, plus `locales` where noted; `libs/` and `tests/` excluded)

```
(Send|Register)Message\("Ka0s_                 → none outside core/Bus.lua
MakeCloseButton(                               → ./core/CoreSetup.lua:86 (the wrapper), ./modules/Chrome.lua:456 (its call)
SetFrameStrata("  /  SetFrameLevel\([0-9]       → none / none
SettingsPanel|HideUIPanel|ToggleGameMenu|OpenToCategory → none
EllesmereUIDB|stockDefault|LSM30_              → none
ScrollUp-Up|ScrollDown-Up (settings/)          → none
Create("Keybinding")|SetBinding(|SaveBindings  → none
ANCHOR_CURSOR|GetCursorPosition                → modules/GroupsSnap.lua:116 (a drag, not a tooltip)
DevTools_Dump                                  → none
"diagnostics" in settings/*.lua core/*.lua     → settings/Slash.lua:74 (one row), core/DebugLogSetup.lua:74 (the stub)
"(diag|dump|dx)"                               → none
non-ASCII outside comments (with locales)      → 11 lines; only `·` (U+00B7)
\\[12][0-9]{2} byte escapes                     → \194\183 (·), \226\128\148 (—), \195\151 (×); all in localization-§7's safe set
hooksecurefunc|HookScript                      → 21 lines: 18 HookScript calls + 3 guard lines; no hooksecurefunc
```
