Delta: LibKa0s v1.124.1 -> v1.129.0

Recorded for item RV-CharacterLedger of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6 (M6),
by `/dev-copilot:wow-revendor-libka0s` Steps 0 to 8, non-interactive: the sweep's plan pre-decides the mandated
adoptions (CL-9 and the #127 sites) and the run lead's standing rules decide the other candidates (adopt the clear
wins; every decline is a row in the sweep's `DECLINES.md`, never a GitHub issue, by the owner's ruling for this run).
The payload comes from the pushed tag (`git -C ../LibKa0s ls-remote --tags origin v1.129.0` prints `a47890cf`, commit
`1e8cca11`): `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools | tar -x -C <scratch>/new/`. Sections 3a to 3j
were written before the copy; *After the copy* was added once it had landed.

## Step 0 pre-flight

The spec's Step 0 block, for this repo:

```
CharacterLedger  2026-12-02-v1.124.1  base v1.124.0  vendored-before v1.124.0@0d63947  ok
```

No base correction is owed.

## 3a Claimed version (the base)

- `grep -n '[Bb]undles' CLAUDE.md` printed `43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `0d63947` (RV1241-CL), and its `CLAUDE.md` names v1.124.1.
  The two answers agree.
- The v1.124.1 extract against the copy: `diff -rq <scratch>/claimed/testkit tests/_kit` prints nothing;
  `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` prints only the undeclared icons and
  `Only in .../media/sounds: callout` (`LibKa0s sounds: none.`). The payload is v1.124.1's.
- Base **v1.124.1**. `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` is 69 commits, across v1.125.0, v1.126.0,
  v1.127.0, v1.128.0 and v1.129.0, none of which this addon vendored.
- `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit`: 56 files changed, +3727 / -610.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.124.1 on every
file. The claim and the bytes agree.

## 3c Per-file minor delta

The 3c loop over `git -C ../LibKa0s show v1.129.0:LibKa0s/LibKa0s.xml`. Only the rows that moved (an empty Old is a
file new in this range):

| File | Old | New |
|---|---|---|
| Core.lua | MINOR 20 | 21 |
| CorePixel.lua | PIXEL_MINOR 2 | 3 |
| TooltipBlock.lua | MINOR 1 | 2 |
| Lifecycle.lua | MINOR 3 | 4 |
| Bus.lua | MINOR 2 | 3 |
| Schema.lua | MINOR 3 | 4 |
| ForeverDB.lua | MINOR 4 | 6 |
| Recipes.lua | | MINOR 2 (new major `LibKa0s-Recipes-1.0`, v1.127.0) |
| RecipesForever.lua | | DATA_MINOR 1 |
| GatherNodes.lua | | GATHER_MINOR 1 |
| Verdict.lua | MINOR 3 | 4 |
| VerdictSettings.lua | SETTINGS_MINOR 2 | 3 |
| Toast.lua | MINOR 4 | 5 |
| Feed.lua | MINOR 4 | 5 |
| FeedModel.lua | MODEL_MINOR 6 | 8 |
| FeedRow.lua | ROW_MINOR 5 | 8 |
| FeedRowFit.lua | FIT_MINOR 2 | 3 |
| FeedPreview.lua | PREVIEW_MINOR 2 | 3 |
| CalloutSettings.lua | SETTINGS_MINOR 6 | 7 |
| Charts.lua | MINOR 3 | 4 |
| Skin.lua | MINOR 18 | 19 |
| SkinAce.lua | ACE_MINOR 9 | 10 |
| Widgets.lua | MINOR 31 | 32 |
| WidgetsDragHandle.lua | DRAG_MINOR 18 | 19 |
| WidgetsCopyWindow.lua | COPY_MINOR 7 | 8 |
| WidgetsHeader.lua | HEADER_MINOR 3 | 4 |
| WidgetsDragPlace.lua | PLACE_MINOR 2 | 3 |
| Export.lua | | MINOR 1 (new major `LibKa0s-Export-1.0`, v1.129.0) |
| ExportWindow.lua | | WINDOW_MINOR 1 |
| DebugLog.lua | MINOR 23 | 24 |
| DebugLogDiagnostics.lua | DIAG_MINOR 15 | 17 |
| DebugLogGates.lua | GATES_MINOR 1 | 2 |
| Slash.lua | MINOR 23 | 24 |
| Launcher.lua | MINOR 11 | 12 |
| Options.lua | MINOR 39 | 40 |
| OptionsWidgets.lua | WIDGETS_MINOR 46 | 47 |
| OptionsAppearance.lua | APPEARANCE_MINOR 7 | 8 |
| OptionsSkinPickerQueue.lua | QUEUE_MINOR 1 | 2 |
| OptionsMedia.lua | MEDIA_MINOR 4 | 5 |
| OptionsIconChooser.lua | CHOOSER_MINOR 1 | 2 |
| IconBrowser.lua | BROWSER_MINOR 3 | 4 |
| IconBrowserLease.lua | | LEASE_MINOR 1 (peeled out of IconBrowser.lua, #128) |
| Perf.lua | MINOR 16 | 17 |
| Sim.lua | MINOR 6 | 7 |
| SimPanel.lua | SIM_PANEL_MINOR 11 | 12 |
| SimPanelRender.lua | RENDER_MINOR 4 | 5 |

Every other file is at its v1.124.1 minor. No file removed. No cross-major skew: the copy carries every file at one
tag. No `NEEDS_*` floor rises in any block of the range (each block's *Versions in this block* line).

## 3d Both diffs (before the copy)

- `diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s`, undeclared icons left out: the 47 moved or new
  `.lua` files above (six of them `Only in <scratch>`), `LibKa0s.xml`, `media/fonts/FONTS.md`, and
  `Only in <scratch>/new/LibKa0s/media/sounds: callout` (undeclared sound). Nothing is only in the addon, so no
  deletion inside `libs/` is owed.
- The byte diff lists the same rows: no line-ending drift.
- `diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit`: `README.md`, `framework.lua`, `mock_base.lua`,
  `mock_foreverdb.lua`, `mock_paint.lua`, `mock_record.lua` differ; `flush_notes.lua` and `mock_recipes.lua` are new.
  The byte diff lists the same 8 rows.
- 1633 `Only in <scratch>/new/LibKa0s/media/icons` rows: the icons this addon does not declare (the declaration
  working, 3i).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, `libs/` and `tests/` left out, names
Bus, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim, Skin, Slash, Toast, Tooltip,
TooltipBlock, WaypointArrow and Widgets. Every major the addon names at all
(`grep -rhoE 'LibKa0s-[A-Za-z]+-1\.0' --include='*.lua' --exclude-dir=libs --exclude-dir=tests .`) adds Compat. The
moved majors this addon consumes: Core, Lifecycle, Bus, Schema, Skin, Widgets, DebugLog, Slash, Launcher, Options,
Perf, Sim, Toast and TooltipBlock. The moved majors it does not look up: Verdict, Charts, Feed, Callout, ForeverDB,
IconBrowser, and the two new majors Recipes and Export (whole-module candidates, Step 5).

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 72 and 68. The kit moves 68 ->
72 (revisions 69 and 70 with v1.127.0, 71 with v1.128.0, 72 with v1.129.0). The pairing rule (LibKa0s v1.9.0 or newer
takes kit revision 11 or newer in the same commit) holds by construction, since both payloads are copied whole.

## 3g Contract delta

Read for the moved majors this addon consumes, against the CHANGELOG blocks v1.125.0 to v1.129.0 and the M3 hand-off
(`Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP/plan-data/m3-handoff.md`):

- v1.125.0, v1.126.0 and v1.128.0 move Feed and WidgetsHeader with new options that default to the old rendering
  (`layout.countEdge`, `style.icon*`, `style.barAlpha`, `btn:SetTint`, `d.strata`, `style.glowThickness`,
  `style.glowIntensity`). Feed is not consumed; WidgetsHeader's tint is additive.
- v1.127.0 moves ForeverDB (Full-aware lookups) and adds Recipes. Neither is looked up here.
- v1.129.0: LKA-7 renames every unread receiver to `_` (`function lib.New(_, d)`), so a colon call lands exactly as
  before; the hand-off states no member, signature or floor moved. Every other entry adds an opt-in field or member
  (`place.width`, `Core.PixelStop`, `TextRow{gapBelow}`, `Section{gapAbove}`, function tooltips,
  `lib.CreateMediaPicker`, `O.SkinNoticeArm`, the Slash `isPerfHeld` descriptor field and `lib.PERF_HELD_LINE`, Sim
  `panel.onShown` and `panel.close`, DebugLog `unchangedSuffix`, `Skin.Escape`). LKA-21's `Available() -> false,
  "combat"` reaches only a ForeverDB caller; this addon has none.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints
  nothing.

**Blockers: none** in the 3g sense. New lib-level members on Options and Slash reach the library-absent stubs
checked by `tests/test_surface_parity.lua` (Kit.assertSurfaceParity); a stub that does not mirror a new member is a
gate failure the copy surfaces, fixed in Step 4's commit (*After the copy*).

## 3h Unrecorded tags

The 3h walk lists 14 vendored tags and 14 recorded ones, before this run; `grep -vxF` prints nothing. No span bundle.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` prints line 44, the next non-blank line under the provenance line. It is kept
unchanged (27 names, every one present at the tag); `LibKa0s sounds: none.` is kept. Nothing in this range draws a
new library-drawn name on a surface this addon wires.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` prints nothing. No blocker.
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing: no dead stub
mirror.

## After the copy

- `cp -r <scratch>/new/LibKa0s/. libs/LibKa0s/` and `cp -r <scratch>/new/testkit/. tests/_kit/`, then both
  `diff -rq --strip-trailing-cr` runs print nothing: the whole tag landed, before the prune.
- `CLAUDE.md:43` rolled to `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).`; the
  `LibKa0s icons:` line under it and `LibKa0s sounds: none.` are kept as they were.
- `lua <scratch>/new/tools/prune-icons.lua .` ended `prune-icons: .: sounds none; kept 0 file(s), removed 362`, having
  cut `media/icons/` back to the 27 declared names: `git ls-files libs/LibKa0s/media/icons` and the working tree both
  hold the same 30 files as before the copy (27 icons, `CREDITS.txt`, `LICENSE-open-iconic.txt` and the Phosphor
  folder's license), and `media/sounds/` is gone again. No set added or removed, so the README `## Credits` is
  unchanged.
- The first gate after the copy: luacheck 0/0 in 215 files; the suite 1212 passed, 2 failed, 1 skipped. Both
  failures are `tests/test_surface_parity.lua` reading a new member the library-absent stubs did not mirror:
  `SkinNoticeArm` (Options 40, LIB-PCS-25) on the Options stub and `PerfHeldLine` (Slash 24, LIB-ABT-6) on the Slash
  stub. Both are added to the stubs in this commit (`settings/OptionsSetup.lua`, `settings/Slash.lua`), answering
  what the library answers with no library: an armed notice whose `Ask` is `nil, "unavailable"`, and the
  collection's perf-hold line.
- Re-pins: no suite pins a moved minor, a version key or `Kit.VERSION`; the harness reads the library's file list
  out of `libs/LibKa0s/LibKa0s.xml` (`tests/run.lua`, `tests/perf.lua`), so the six new files load with no hand list
  to extend. Doc lines rolled: `docs/module-map.md:118` (v1.129.0) and `docs/testing.md:18-19` (kit revision 72,
  v1.129.0).
