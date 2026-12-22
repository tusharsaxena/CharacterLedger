Delta: LibKa0s v1.138.0 -> v1.139.0

# 01 Delta

Run: Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, item FU-RV-CharacterLedger (M2, the
re-vendor step). Non-interactive: candidates are recorded from the run's spec (`03_SPEC.md` §2.4); no
interview, no GitHub issue filed.

## Step 0: pre-flight (this addon)

Newest single-tag bundle `2026-12-22-v1.138.0`, line 1 `Delta: LibKa0s v1.137.0 -> v1.138.0`. The
re-vendor commit `bd6c4ee` (IR-RV-CharacterLedger); its parent's provenance line:

    git show bd6c4ee^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+[0-9]'
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0

Verdict `ok`. No base correction owed.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).
    git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit
    -> bd6c4ee IR-RV-CharacterLedger: re-vendor LibKa0s v1.138.0   (its CLAUDE.md names v1.138.0)

The payload before the copy against the library at v1.138.0 (`git archive v1.138.0 LibKa0s testkit`,
`diff -rq`): the only differences are the icons the declaration leaves out, `media/sounds/callout`
(`LibKa0s sounds: none.`) and the seven Forever-aggregate files (`LibKa0s forever: no.`). The kit matches.
Base **v1.138.0**. The new tag is the local `v1.139.0` (`d4f23162`, not pushed).

    git -C ../LibKa0s log --oneline v1.138.0..v1.139.0 | wc -l            -> 10
    git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit    -> 9 files, +2153 / -186

## 3b. Actual version

The vendored minors before the copy agree with v1.138.0 (the 3c `old:` column). No disagreement.

## 3c. Per-file minor delta (files whose minor moved or that are new)

Loop over the tag's `LibKa0s.xml` files, the `[A-Z_]*MINOR` grep on each side:

| File | v1.138.0 | v1.139.0 |
|---|---|---|
| TooltipBlock.lua | 4 | 5 |
| TooltipBlockRoles.lua | 1 | 2 |
| WidgetsReorder.lua | 8 | 9 |
| WidgetsReorderPool.lua | 1 | 2 |
| WidgetsVirtualBand.lua | 1 | 2 |
| ExportWindow.lua | 3 | 4 |
| ExportChat.lua | (new) | 1 |
| OptionsTabbed.lua | 5 | 6 |

No cross-major skew: the whole folder is copied. The Forever aggregate (`LibKa0sForever.xml`) did not
move in this range.

## 3d. Diffs

After the copy, before the prune (`diff -r --strip-trailing-cr` and `diff -rq`, both payloads, against
the v1.139.0 extract): content empty, bytes empty. No `Only in libs/LibKa0s` line, so nothing removed
upstream survives.

## 3e. Consumption map (addon code)

    grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'

Moved majors this addon consumes: Widgets (the window's rows on `W.VirtualBand`, BoxList on
`W.ReorderList`), TooltipBlock (`modules/RowTooltip.lua:93`, `:569`; `modules/Chrome.lua:180`) and Options
(the kept-tab machinery through `RenderTabbedSchema`). Not consumed: Export (no lookup outside the
library's own files).

## 3f. Kit revision

    grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua
    -> 81 (tag), 81 (before)

The kit did not move in this range; both payloads still travel together in one commit.

## 3g. Contract delta

Under the majors this addon consumes (the tag's CHANGELOG v1.139.0 "What a consumer owes" lines):

- **TooltipBlock 5 / TooltipBlockRoles 2** (FU-LK-TIPFONT): a watched tooltip's `OnShow` puts the role
  fonts back after another addon's re-font. Nothing owed in code; no suite here pins the minors.
- **WidgetsVirtualBand 2** (FU-LK-VB): `Redraw` inside a pass answers nil and the band draws once after
  it. Nothing owed in code. Measured effect below (blocker 2).
- **WidgetsReorder 9 / WidgetsReorderPool 2** (FU-LK-POOL): opt-in options; a list passing none is
  minor 1's. Nothing owed.
- **OptionsTabbed 6** (FU-LK-KEEP): a degraded stub checked by `Kit.assertSurfaceParity` adds `KeepOwn`
  and `KeepDefer` (docs `version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md:39`).

No `__Attach*` site in the addon (`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit .` is empty).

### Blockers (found at the gate after the copy, fixed in the re-vendor commit)

1. `tests/test_surface_parity.lua` "the Options stub carries every helper the degraded build can
   reach": `KeepDefer` and `KeepOwn` missing. Fix: `settings/OptionsSetup.lua`'s library-absent stub gains
   both, with the live no-body shapes (`KeepOwn` answers false; `KeepDefer` answers a `part` that runs
   its function, a no-op `done` and `false`, as `OptionsTabbed.lua` does with no body recorded).
2. `tests/perf.lua`: four checks over their `bytes` ceiling (`open_currencies` 1027762/1027400,
   `open_statistics` 866794/865500, `windowFold` 118221/118100, `treeFold` 179517/179400); API calls,
   rows and frames unchanged. On a `git archive master` copy the figures are 1026370, 865402, 118077 and
   179373 (all within); with only the v1.139.0 `WidgetsVirtualBand.lua` copied into it they become exactly
   the four figures above. So the growth (+1392, +1392, +144, +144 bytes) is WidgetsVirtualBand minor 2's
   pass guard and queued work. Fix: the four ceilings in `tests/perf_budgets.lua` move to the new figures
   rounded up to the next 100 (1027800, 866800, 118300, 179600), with the reason beside them.

## 3h. Unrecorded vendored tags

The audit's walk plus provenance rolls since the store's horizon (2026-11-14), against the recorded
bundles: empty. No span bundle.

## 3i. Declarations

- `LibKa0s icons:` kept unchanged (29 names, `CLAUDE.md:45`). No library-drawn name is new in this range
  for the surfaces the addon wires.
- `LibKa0s sounds: none.` and `LibKa0s forever: no.` kept. The TOC lists only `libs\LibKa0s\LibKa0s.xml`.

The prune (`lua <extract>/tools/prune-icons.lua .`): icons kept 32 files, removed 5810; sounds kept 0,
removed 362; forever removed 7 (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
`GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). A second run removes
nothing. Net change to `media/` against the previous commit: none.

## 3j. Tests assuming the whole icon folder

    grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
    -> tests/prose_waivers.lua:5 (a comment naming minimise.tga, a declared icon)

None.
