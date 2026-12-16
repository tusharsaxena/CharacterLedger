Delta: LibKa0s v1.134.0 -> v1.135.0

# 01 Delta

Character Ledger, branch `feat/2026-12-16-owner-feedback-r8b`, item R8B-RV1 of Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (round 8b). The run is unattended: `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.31.2) with no owner interview; the run's grip brief (`plan-data/grip-brief.md`) decides adoption,
and the adoption runs as R8B-GRIP. The payload was taken only from the tag:
`git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools` into a private scratch extract (commit `9a7e646f`). The
tag is local only (the R8B-LK2 release, pushed at the run's finalize). These reads were taken before the copy.

## Step 0 pre-flight

Newest single-tag bundle `2026-12-15-v1.134.0`, line 1 `Delta: LibKa0s v1.133.0 -> v1.134.0`. The commit that
rolled the line to v1.134.0 is `7a60d1d`; its parent's `CLAUDE.md` names v1.133.0. Result: `ok`, no base
correction owed.

## 3a Base

- `CLAUDE.md:43` before the copy: v1.134.0.
- `git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit`: `7a60d1d` (`FF-1: re-vendor LibKa0s v1.134.0; ...`),
  whose `CLAUDE.md` names v1.134.0. They agree.
- `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`: 4 commits (`a4124ae9` the fade merge, `c6f27cd2` R8B-LK1,
  `07386942` and `ec4c6d03` R8B-LK2, the release and its record). `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0
  -- LibKa0s testkit tools`: 4 files, 103 insertions, 41 deletions.

## 3b/3c Minors

| File | Old | New |
|---|---|---|
| `Core.lua` | `MINOR = 21` | `MINOR = 22` |
| `Widgets.lua` | `MINOR = 32` | `MINOR = 33` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 6` | `HEADER_MINOR = 7` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 3` | `MASTER_MINOR = 4` |

No file added or removed, no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` of the extract against `libs/LibKa0s` and
`tests/_kit` prints nothing. After the prune only `Only in <extract>/LibKa0s/media/...` lines remain.

## 3e Consumption

Every moved major is consumed: Core (`core/CoreSetup.lua:12`, `NS.MakeResizable` at :91, called only by
`modules/Chrome.lua` `C.MakeResizable`), Widgets and WidgetsHeader (`core/WidgetsSetup.lua`, `W.Fold` in
`modules/WindowFold.lua`; `W.Footer` through `modules/Chrome.lua` `C.Footer`, with `opts.grip`, never
`opts.resize`), Options (`settings/OptionsSetup.lua`, `H.MasterControls` in `settings/General.lua`: the Lock frame
row).

## 3f Kit revision

`Kit.VERSION = 76` before and at the tag: the kit did not move. `grep -rnE 'KIT_VERSION|MODULES' tests
--include='*.lua' | grep -v /_kit/` finds one pin, `tests/test_hb_bands.lua:203` (`MODULES.WidgetsHeader >= 3`),
which 7 satisfies. No suite pins Core 21, Widgets 32, WidgetsHeader 6, OptionsComposeMaster 3 or the old
*Lock frame* sentence ("Stop the frame being dragged."): nothing to re-pin.

## 3g Contract delta and blockers

- **Core 22** (`MakeResizable`'s `isLocked`, `grip:Sync()`, `grip:IsLocked()`, `SyncResizeGrips`): nothing changes
  for a grip built without `isLocked`; this addon passes none until R8B-GRIP. Not a blocker.
- **WidgetsHeader 7**: `W.Fold` writes `grip.__folded`; with a host `gripShown` (`modules/WindowFold.lua` always
  passes one today) behaviour is minor 6's. Not a blocker.
- **Widgets 33**: `Footer`'s inset follows `foot.grip` (an `opts.resize` grip) only; `C.Footer` passes `grip = true`
  and builds no grip, so the inset is unchanged. Not a blocker.
- **OptionsComposeMaster 4**: the plain *Lock frame* tooltip reads "Stop the frame being dragged or resized."
  (General > Master controls). Smoke SM-RV135-1.
- **CoreSetup stub**: the library-absent fallback in `core/CoreSetup.lua` stubs `NS.*` functions, never the Core
  library table, and no suite answers `Kit.assertSurfaceParity` for Core: no `SyncResizeGrips` stub owed.
- No new library-drawn icon (the tag's `docs/releasing.md` table is unchanged).

**Blockers:** none. Baseline gate before the copy: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`
1373 passed, 0 failed, 1 skipped.

## 3h Span

v1.134.0 has its own bundle (`2026-12-15-v1.134.0`); nothing vendored is unrecorded. No span bundle owed.

## 3i Icon declaration

`CLAUDE.md:44`, directly under the provenance line, 29 names, unchanged. `LibKa0s sounds: none.` kept. Hand lists
have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's
in-client smoke is the backstop.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` prints nothing. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
