Delta: LibKa0s v1.137.0 -> v1.138.0

# 01 Delta

Run: Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, item IR-RV-CharacterLedger (M3, the
re-vendor step). Non-interactive: the adoptions are pre-decided as IR-R-CharacterLedger (the bundle's
adoption matrix); no interview, no GitHub issue filed.

## Step 0: pre-flight (this addon)

Newest single-tag bundle `2026-12-20-v1.137.0`, line 1 `Delta: LibKa0s v1.135.0 -> v1.137.0`. The
re-vendor commit `d27a589` (PL-RV-CharacterLedger); its parent's provenance line:

    git show d27a589^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+[0-9]'
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0

Verdict `ok`. No base correction owed.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).
    git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit
    -> d27a589 PL-RV-CharacterLedger: re-vendor LibKa0s v1.137.0

The payload before the copy against the library at v1.137.0 (`git archive v1.137.0 LibKa0s testkit`,
`diff -rq` / `diff -rq --strip-trailing-cr`): the only differences are the icons the declaration leaves
out and `media/sounds/callout` (the `LibKa0s sounds: none.` line). The payload matches the claimed tag.
Base **v1.137.0**. The new tag is the local `v1.138.0` (not pushed).

    git -C ../LibKa0s log --oneline v1.137.0..v1.138.0 | wc -l          -> 22
    git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit  -> 42 files, +4992 / -1255

## 3b. Actual version

The vendored minors before the copy agree with v1.137.0 (the 3c `old:` column). No disagreement.

## 3c. Per-file minor delta (files whose minor moved or that are new)

Loop over the tag's `LibKa0s.xml` and `LibKa0sForever.xml` files, the `[A-Z_]*MINOR` grep on each side:

| File | v1.137.0 | v1.138.0 |
|---|---|---|
| CoreIcon.lua | (new) | 1 |
| TooltipBlock.lua | 3 | 4 |
| TooltipBlockRoles.lua | (new) | 1 |
| FeedModel.lua | 8 | 9 |
| FeedRow.lua | 8 | 9 |
| WaypointArrowProvider.lua | (new) | 1 |
| SkinPaintExtras.lua | 19 | 20 |
| SkinPaintTitle.lua | (new) | 1 |
| SkinPaintControls.lua | 21 | 22 |
| SkinEUI.lua | 5 | 6 |
| Widgets.lua | 34 | 35 |
| WidgetsReorder.lua | 7 | 8 |
| WidgetsAutocomplete.lua | 8 | 9 |
| WidgetsHeader.lua | 7 | 8 |
| WidgetsReorderPool.lua | (new) | 1 |
| WidgetsVirtualBand.lua | (new) | 1 |
| Export.lua | 1 | 2 |
| ExportWindow.lua | 2 | 3 |
| DebugLog.lua | 26 | 27 |
| DebugLogDiagnostics.lua | 18 | 19 |
| Options.lua | 42 | 43 |
| OptionsFlow.lua | 4 | 5 |
| OptionsIdSuggest.lua | 2 | 3 |
| OptionsIdList.lua | 9 | 10 |
| OptionsTabbed.lua | 4 | 5 |
| OptionsScroll.lua | 14 | 15 |
| OptionsNav.lua | 7 | 8 |
| OptionsIconChooser.lua | 2 | 3 |
| IconBrowserWindow.lua | 3 | 4 |
| ForeverDB.lua (Forever aggregate) | 8 | 10 |
| ForeverDBCreatures.lua (Forever aggregate) | 2 | 3 |
| ForeverDBLoad.lua (Forever aggregate) | 1 | 2 |
| Recipes.lua (Forever aggregate) | 2 | 3 |
| RecipesForever.lua (Forever aggregate) | 1 | 2 |

No cross-major skew: the whole folder is copied. The six Forever-aggregate files (and `GatherNodes.lua`,
whose minor sits on Recipes) are pruned by `LibKa0s forever: no.` (3i).

## 3d. Diffs

After the copy, before the prune (`diff -r --strip-trailing-cr` and `diff -rq`, both payloads, against
the v1.138.0 extract): content empty. No `Only in libs/LibKa0s` line, so nothing removed upstream survives.

## 3e. Consumption map (addon code: core, modules, settings, defaults, locales)

    grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings defaults locales --include='*.lua'

Bus, Core (3), DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim (3), Skin (3),
Slash, Stepper, Toast, Tooltip (2), TooltipBlock (3), WaypointArrow, Widgets (2). Moved majors this addon
consumes: Core (CoreIcon), TooltipBlock, WaypointArrow, Skin, Widgets, DebugLog, Options. Not consumed:
ForeverDB and Recipes (the `tests/test_no_foreverdb.lua` guard), Feed, Export, IconBrowser.

## 3f. Kit revision

    grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua
    -> 81 (tag), 78 (before)

Both payloads move together in one commit (the kit-revision pairing rule). Kit 80 adds the
`LibKa0s forever:` declaration to `vendor_sync.lua`; kit 81 drains a stepped diagnostics report.

## 3g. Contract delta

Under the majors this addon consumes (the tag's CHANGELOG v1.138.0 "What a consumer owes" lines):

- **Core 22.3.1 (CoreIcon 1)**: `Core.CropIcon` / `SetIcon` / `IconFloor`; nothing owed at the copy.
- **Skin (SkinPaintTitle 1) and WidgetsHeader 8 (LibKa0s#140)**: a header title is bounded against its
  controls and the fold's mode word keeps its room after it. Nothing owed in code; the addon's own
  R8-CL1 `layTitle` stays until IR-R-CharacterLedger deletes it. Measured effect below (blocker 2).
- **TooltipBlock 4 / TooltipBlockRoles 1 (LibKa0s#142)**: additive; no stub of the major in the addon.
- **WaypointArrowProvider 1 (LibKa0s#141)**: additive; the addon's own adapter stays until adoption.
- **Options 43 / OptionsTabbed 5 (LibKa0s#160)**: the degraded stub must carry `KeepProbe`.
- **DebugLog 27 / DebugLogDiagnostics 19**: the addon keeps the default; no suite pins the minors.

No `__Attach*` site in the addon (`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit .` is empty).

### Blockers (found at the gate after the copy, fixed in the re-vendor commit)

1. `tests/test_surface_parity.lua` "the Options stub carries every helper the degraded build can
   reach": `KeepProbe` missing. Fix: `settings/OptionsSetup.lua`'s library-absent stub gains it (a no-op).
2. `tests/perf.lua`: three transition checks over their `bytes` ceiling (`blockCollapse` 123657/123600,
   `windowFold` 114733/114300, `treeFold` 176317/176100); API calls, rows and frames unchanged. Bisected
   in a scratch copy: with the v1.137.0 `WidgetsHeader.lua` swapped back the figures return to 123433,
   114285 and 176093, so the growth (+224, +448, +224 bytes a fold) is WidgetsHeader minor 8 keeping the
   mode word's room after the bounded title. Fix: the three ceilings in `tests/perf_budgets.lua` move to
   the new figures rounded up to the next 100 (123700, 114800, 176400), with the reason beside them.
3. `test_eol` and `test_client_globals` read every tracked file: red until the prune's deletions of the
   Forever files are staged (not a code change).

## 3h. Unrecorded vendored tags

The audit's walk plus provenance rolls since the store's horizon, against the recorded bundles: empty.
No span bundle.

## 3i. Declarations

- `LibKa0s icons:` kept unchanged (29 names, `CLAUDE.md:45`). No library-drawn name is new in this range
  for the surfaces the addon wires.
- `LibKa0s sounds: none.` kept.
- `LibKa0s forever: no.` written directly under the sounds line (new in v1.138.0, LibKa0s#153; the
  addon reads neither ForeverDB nor Recipes). The TOC lists only `libs\LibKa0s\LibKa0s.xml`, never
  `LibKa0sForever.xml`.

The prune (`lua <extract>/tools/prune-icons.lua <Addon>`): icons kept 32 files, removed 5810; sounds
kept 0, removed 362; forever removed 7 (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
`Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`). Net change to `media/`
against the previous commit: none.

## 3j. Tests assuming the whole icon folder

    grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
    -> tests/prose_waivers.lua:5 (a comment naming minimise.tga, a declared icon)

None.
