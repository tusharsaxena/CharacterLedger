Delta: LibKa0s v1.133.0 -> v1.134.0

# 01 Delta

Character Ledger, branch `feat/2026-12-15-fade-fold-marker`, item FF-1 of Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/00_PLAN.md` (M2 rollout). The run is unattended: `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.30.0) with no owner interview; the run plan's calls C1-C8 decide adoption, and the adoption runs as FF-2
(the fade) and FF-3 (the fold's marker). The payload was taken only from the tag:
`git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools` into a private scratch extract (commit `a7d4b3a8`). The
tag is local only (`git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing): the M1 release, pushed at
the run's finalize. These reads were taken before the copy.

## Step 0 pre-flight

Newest single-tag bundle `2026-12-14-v1.133.0`, line 1 `Delta: LibKa0s v1.132.0 -> v1.133.0`. The commit that
rolled the line to v1.133.0 is `c7811dc`; `git show c7811dc^:CLAUDE.md` names v1.132.0. Result: `ok`, no base
correction owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 43, v1.133.0.
- `git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit`: `c7811dc` (`RV133-CL: re-vendor LibKa0s v1.133.0`),
  whose `CLAUDE.md` names v1.133.0. They agree.
- `diff -rq --strip-trailing-cr <v1.133.0 extract>/LibKa0s libs/LibKa0s` prints only `Only in <extract>/LibKa0s/media`
  lines (undeclared icons and the sounds `LibKa0s sounds: none.` prunes); the same diff for `testkit` against
  `tests/_kit` prints nothing. Line and bytes agree.
- `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`: 7 commits (`dae90103` LK-139 docs, `c0f12ea0` the issue-batch
  merge, `dad7f028` LK-FOLD, `0605e005` LK-FADE, `c3d7a6a8` LK-REV, `fda63234` v1.134.0, `c80e28ef` and `a7d4b3a8`
  the release gate and record). `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit tools`: 15 files,
  932 insertions, 44 deletions.

## 3b/3c Minors

The loop over the tag's `LibKa0s/LibKa0s.xml` prints eleven moved files:

| File | Old | New |
|---|---|---|
| `WaypointArrow.lua` | `MINOR = 4` | `MINOR = 5` |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 8` | `COPY_MINOR = 9` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 5` | `HEADER_MINOR = 6` |
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `ExportWindow.lua` | `WINDOW_MINOR = 1` | `WINDOW_MINOR = 2` |
| `DebugLog.lua` | `MINOR = 24` | `MINOR = 25` |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 8` | `APPEARANCE_MINOR = 9` |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 13` | `PICKER_MINOR = 14` |
| `IconBrowser.lua` | `BROWSER_MINOR = 4` | `BROWSER_MINOR = 5` |
| `PerfPanel.lua` | `PANEL_MINOR = 14` | `PANEL_MINOR = 15` |
| `SimPanelRender.lua` | `RENDER_MINOR = 7` | `RENDER_MINOR = 8` |

One file is added (`WidgetsFade.lua`), none removed, no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -rq` of the extract against
`libs/LibKa0s` and `tests/_kit` print nothing. After the prune only `Only in <extract>/LibKa0s/media/...` lines remain.

## 3e Consumption

Every moved major is consumed: Widgets (`core/WidgetsSetup.lua:13`, `settings/BoxList.lua:43`), Options
(`settings/OptionsSetup.lua:16`), DebugLog (`core/DebugLogSetup.lua:8`), Perf (`core/PerfSetup.lua:8`), Sim
(`core/SimSetup.lua:9`, `modules/Simulator.lua:29`), WaypointArrow (`modules/WaypointArrow.lua:35`). Export and
IconBrowser are reached through the library alone (the export modal, the skin picker).

## 3f Kit revision

`Kit.VERSION = 75` here (`tests/_kit/framework.lua:20`), 76 at the tag (`testkit/framework.lua:20`). Both payloads are
copied whole in one commit (the pairing rule). Revision 76 sets `LIBKA0S_FADE_MODE = "instant"` in `mock_base.lua`, so
every fade completes inside its call headless. `grep -rnE 'KIT_VERSION|MODULES' tests --include='*.lua' | grep -v /_kit/`
finds one pin, `tests/test_hb_bands.lua:203` (`MODULES.WidgetsHeader >= 3`), which 6 still satisfies.

## 3g Contract delta and blockers

- **Library windows now fade and answer a LOGICAL shown state** (DebugLog 25, PerfPanel 15, SimPanelRender 8,
  WaypointArrow 5): `D:IsShown()`, `IsPanelShown` and the arrow's `IsShown` are false from the start of a fade-out.
  Host reads: `modules/Simulator.lua:525` (`NS.IsSimMode` reads `NS.Sim:IsPanelShown()`), `modules/WaypointArrow.lua:232`
  (`WA.IsShown`), `modules/Diagnostics.lua:189`. Each reads the state to decide what the addon shows next (a strip, a
  diagnostics line); the logical answer is the right one there (a closing panel is no longer sim mode), and the kit's
  instant mode keeps every suite's end state. Not a blocker.
- **WidgetsHeader 6** adds `spec.marker` to `W.Fold`; a fold without it behaves as minor 5. `modules/WindowFold.lua`
  passes no marker until FF-3. Not a blocker.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
- No new library-drawn icon: the tag's `docs/releasing.md` table (*Library-drawn icons are the host's to declare*) is
  unchanged from v1.133.0.

**Blockers:** one, found by the gate after the copy: `tests/test_surface_parity.lua`'s Options case (the degraded
stub must carry every live instance member) goes red on the new `O.FadeRows`. Fixed in the FF-1 commit:
`settings/OptionsSetup.lua`'s library-absent stub answers `H.FadeRows` with no rows.

Baseline gate before the copy: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` 1338 passed, 0 failed,
1 skipped; `ka0s-bounded luacheck .` 0/0 in 229 files.

## 3h Span

v1.133.0 has its own bundle (`2026-12-14-v1.133.0`); nothing vendored is unrecorded. No span bundle owed.

## 3i Icon declaration

`CLAUDE.md:44`, directly under the provenance line, 29 names, unchanged (no new library-drawn name in this tag).
`LibKa0s sounds: none.` kept. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` prints nothing. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
