Delta: LibKa0s v1.120.0 -> v1.124.0

Recorded for item RV124-CL of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md` (milestone M1),
by `/dev-copilot:wow-revendor-libka0s` Steps 0 to 4. Steps 5 to 7 (candidates, interview, adoptions) are the run's
milestone M2, decided upfront by the owner. The payload comes from the local tag (`d77d4858`):
`git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools | tar -x -C <scratch>/new/`. Written before the copy.

## Step 0 pre-flight

The spec's Step 0 block, for this repo:

```
CharacterLedger  2026-11-28-v1.120.0  base v1.117.0  vendored-before v1.117.0@6bdd800  ok
```

No base correction is owed.

## 3a Claimed version (the base)

- `grep -n '[Bb]undles' CLAUDE.md` printed `43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.120.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `6bdd800`, and its `CLAUDE.md` names v1.120.0. The two
  answers agree.
- `git log --format='%h %s' 6bdd800..HEAD -- CLAUDE.md` printed `de2f795 AR-05: ...`, which does not roll the line.
- The v1.120.0 extract against the copy: `diff -rq <scratch>/claimed/testkit tests/_kit` prints nothing;
  `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` prints only the undeclared icons and
  `Only in .../media/sounds: callout` (`LibKa0s sounds: none.`). The payload is v1.120.0's.
- Base **v1.120.0**. `git -C ../LibKa0s log --oneline v1.120.0..v1.124.0` is 44 commits.
- `git -C ../LibKa0s diff --stat v1.120.0 v1.124.0 -- LibKa0s testkit`: 26 files, +6033 / -175.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.120.0 on every
file. The claim and the bytes agree.

## 3c Per-file minor delta

The 3c loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`. Only the rows that moved or are new:

| File | Old | New |
|---|---|---|
| CorePixel.lua | PIXEL_MINOR 1 | 2 |
| Tooltip.lua | MINOR 1 | 2 |
| TooltipBlock.lua | (new) | MINOR 1 |
| Feed.lua | (new) | MINOR 3 |
| FeedModel.lua | (new) | MODEL_MINOR 5 |
| FeedRow.lua | (new) | ROW_MINOR 4 |
| FeedRowFit.lua | (new) | FIT_MINOR 1 |
| FeedInput.lua | (new) | INPUT_MINOR 2 |
| FeedPreview.lua | (new) | PREVIEW_MINOR 1 |
| Widgets.lua | MINOR 30 | 31 |
| WidgetsDragHandle.lua | DRAG_MINOR 17 | 18 |
| WidgetsHeader.lua | HEADER_MINOR 2 | 3 |
| WidgetsDragPlace.lua | (new) | PLACE_MINOR 1 |
| DebugLogDiagnostics.lua | DIAG_MINOR 13 | 15 |
| Options.lua | MINOR 38 | 39 |
| OptionsTabs.lua | TABS_MINOR 17 | 18 |
| OptionsSwitch.lua | SWITCH_MINOR 1 | 2 |
| OptionsIconChooser.lua | (new) | CHOOSER_MINOR 1 |
| IconBrowser.lua | BROWSER_MINOR 2 | 3 |

Every other file is at its v1.120.0 minor. No cross-major skew: the copy carries every file at one tag. No `NEEDS_*`
floor rises in the range (CHANGELOG v1.123.0, *Re-vendor notes (REL-01)*).

## 3d Both diffs (before the copy)

- `diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s`, undeclared icons left out: 11 files differ
  (CorePixel, DebugLogDiagnostics, IconBrowser, LibKa0s.xml, Options, OptionsSwitch, OptionsTabs, Tooltip, Widgets,
  WidgetsDragHandle, WidgetsHeader), 9 are only in the tag (Feed, FeedInput, FeedModel, FeedPreview, FeedRow,
  FeedRowFit, OptionsIconChooser, TooltipBlock, WidgetsDragPlace), plus `media/sounds/callout` (undeclared sound).
  Nothing is only in the addon, so no deletion inside `libs/` is owed.
- The byte diff lists the same 21 rows: no line-ending drift.
- `diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit`: README.md, bindings_xml.lua, framework.lua and
  inventory.lua differ; `test_toc_paths.lua` and `toc_paths.lua` are only in the tag. The byte diff matches.
- 1633 `Only in <scratch>/new/LibKa0s/media/icons` rows: the icons this addon does not declare (the declaration
  working, 3i).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`:
Bus (`core/Bus.lua`), Core (`core/CoreSetup.lua`, `core/SkinSetup.lua`), DebugLog (`core/DebugLogSetup.lua`), Env,
Launcher, Lifecycle, Media, Perf, Pool, Sim (`core/SimSetup.lua`, `modules/Preview.lua`, `modules/Simulator.lua`),
Skin (`core/SkinSetup.lua`, `modules/Diagnostics.lua`, `settings/BoxList.lua`), Widgets (`core/WidgetsSetup.lua`,
`settings/BoxList.lua`), Toast (`modules/Alerts.lua`), Tooltip (`modules/Chrome.lua`, two sites), WaypointArrow,
Options (`settings/OptionsSetup.lua`), Schema and Slash. Unchanged from v1.120.0.

Majors whose minors moved and that this addon looks up: Core (CorePixel), Tooltip, Widgets (Widgets, DragHandle,
Header), DebugLog (Diagnostics) and Options (Options, Tabs, Switch). New majors with no lookup here: TooltipBlock and
Feed (unadopted; M2 decides). IconBrowser moved but has no host lookup.

## 3f Kit revision, and the pairing rule

`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: 68 (tag) against 67 (addon).
Both payloads are copied whole in one commit, which satisfies the pairing rule (kit 11 or newer with LibKa0s v1.9.0 or
newer) by construction.

## 3g Contract delta

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit` prints
nothing: the addon supplies no member through an `__Attach*` seam. The CHANGELOG entries for v1.121.0 to v1.124.0 under
each moved major consumed here (Tooltip 2, WidgetsHeader 3, WidgetsDragHandle 18, Widgets 31, CorePixel 2,
DebugLogDiagnostics 15, Options 39, OptionsTabs 18, OptionsSwitch 2) each end `Consumers: nothing owed`, and REL-01
states every change is additive. No new MUST under a surface this addon already calls, no moved host call site.

### Blockers (fixed in the re-vendor commit)

1. **Kit 68 suite inventory.** The kit adds `test_toc_paths.lua`, and `inventory.lua` fails until a consumer declares
   it. Fix: `{ name = "test_toc_paths", dir = "tests/_kit/" }` in `tests/run.lua`'s kit block.
2. **Options 39 instance members.** `Options.lua` (v1.124.0) runs `lib.__AttachIconChooser(O, d)` on every instance,
   adding `IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp` and `IconChooserIsStoodDown`.
   `tests/test_surface_parity.lua`'s Options case compares `NS.Helpers` (`lib:New(descriptor)`,
   `settings/OptionsSetup.lua:260`) with the degraded stub (`settings/OptionsSetup.lua:206-258`), so it fails until the
   five names are carried or ignored. No page file reaches them (live-renderer only), so they join that case's ignore
   list beside the other live-only members.
3. **Provenance line** `CLAUDE.md:43` rolls to v1.124.0 (`tests/test_vendor_sync.lua` checks the payload against the
   named tag). `docs/module-map.md:118` names the vendored base and rolls with it.

Checked, nothing owed: every `core\`, `modules\` and `settings\` path a comment of `CharacterLedger.toc` names
resolves to a tracked file, so `test_toc_paths` passes as is. No test pins a library minor or carries a majors table
(`tests/run.lua`, `tests/perf.lua` and `tests/test_loadorder.lua` read `LibKa0s.xml`, so the new files load
automatically). No test uses `Kit.keybindThroughTab`. Source: `inputs/discovery.json` of the run bundle, re-verified here.

## 3h Span bundle

The spec's 3h walk (horizon 2026-11-14): vendored `v1.99.0 v1.101.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0
v1.112.0 v1.113.0 v1.114.0 v1.117.0 v1.120.0`; recorded the same twelve. The unrecorded list is empty: no span
bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` is line 44, directly under the provenance line: 27 names (`chevron-down`,
`chevron-right`, `chevron-up`, `clear`, `close`, `confirm`, `copy`, `document`, `external-link`, `eye`,
`fullscreen-enter`, `fullscreen-exit`, `info`, `list`, `lock`, `move`, `ph:funnel`, `ph:push-pin`, `ph:sign-in`,
`ph:sort-descending`, `reset`, `segment`, `settings`, `sort-asc`, `sort-desc`, `unlock`, `volume-high`). Kept as
decided by the run: nothing in M1 draws a new icon, and `close`, which `OptionsIconChooser` draws, is already declared.
`LibKa0s sounds: none.` is kept. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for a name the host forgot to declare.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` prints nothing. Nothing owed.
