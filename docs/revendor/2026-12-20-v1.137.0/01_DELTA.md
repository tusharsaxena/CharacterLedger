Delta: LibKa0s v1.135.0 -> v1.137.0

# 01 Delta

Run: Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, item PL-RV-CharacterLedger (re-vendor
step of M4, `M4_REVENDOR_STEP.md`). Non-interactive: adoption is pre-decided as PL-R-CharacterLedger.

## Step 0: pre-flight (this addon)

Newest single-tag bundle `2026-12-16-v1.135.0`, line 1 `Delta: LibKa0s v1.134.0 -> v1.135.0`. The
re-vendor commit `dbf0774` (R8B-RV1); its parent's provenance line:

    git show dbf0774^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0

Verdict `ok`. No base correction owed.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).
    git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit
    -> dbf0774 R8B-RV1: re-vendor LibKa0s v1.135.0; standard reference at v2.134.0

The payload today against the library at v1.135.0 (`git archive v1.135.0 LibKa0s testkit`,
`diff -rq --strip-trailing-cr`): the only differences are the icons the declaration leaves out and
`media/sounds/callout` (the `LibKa0s sounds: none.` line). The payload matches the claimed tag.
Base **v1.135.0**. The new tag is the local `v1.137.0` (`19be9735`, not pushed; the M2b re-cut).

    git -C ../LibKa0s log --oneline v1.135.0..v1.137.0 | wc -l   -> 41

## 3b. Actual version

The vendored minors before the copy agree with v1.135.0 (the 3c `old:` column). No disagreement.

## 3c. Per-file minor delta (files whose minor moved or that are new)

Loop over `git show v1.137.0:LibKa0s/LibKa0s.xml`'s files, the `[A-Z_]*MINOR` grep on each side:

| File | v1.135.0 | v1.137.0 |
|---|---|---|
| Stepper.lua | (new) | 1 |
| ForeverDB.lua | 6 | 8 |
| ForeverDBCreatures.lua | (new) | 2 |
| ForeverDBLoad.lua | (new) | 1 |
| VerdictScore.lua | 1 | 3 |
| VerdictGear.lua | 2 | 4 |
| FeedPreview.lua | 3 | 4 |
| Skin.lua | 19 | 20 |
| Widgets.lua | 33 | 34 |
| WidgetsSearchBox.lua | (new) | 1 |
| WidgetsLoading.lua | (new) | 1 |
| WidgetsVirtualList.lua | (new) | 1 |
| DebugLog.lua | 25 | 26 |
| DebugLogDiagnostics.lua | 17 | 18 |
| DebugLogTiming.lua | (new) | 1 |
| Options.lua | 41 | 42 |
| OptionsTabbed.lua | 3 | 4 |
| OptionsScroll.lua | 13 | 14 |
| OptionsSkinPicker.lua | 14 | 15 |
| OptionsSkinPickerQueue.lua | 3 | 4 |
| OptionsMedia.lua | 5 | 6 |
| IconBrowserSources.lua | 1 | 2 |
| IconBrowser.lua | 5 | 6 |

No cross-major skew: the whole folder is copied.

## 3d. Diffs

After the copy, before the prune (`diff -r --strip-trailing-cr` and `diff -rq`, both payloads, against
the v1.137.0 extract): content empty, bytes empty. No `Only in libs/LibKa0s` line, so nothing removed
upstream survives.

## 3e. Consumption map (addon code: core, modules, settings, defaults, locales)

Bus, Core (3), DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool, Schema, Sim (3), Skin (3),
Slash, Toast, Tooltip (2), TooltipBlock (3), WaypointArrow, Widgets (2). Moved majors this addon
consumes: DebugLog, Options, Skin, Widgets. Not consumed: ForeverDB (removed by ISF-SM-01; the
`tests/test_no_foreverdb.lua` guard), Verdict, Feed, IconBrowser, Stepper (new).

## 3f. Kit revision

    grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua
    -> 78 (tag), 76 (before)

Both payloads move together in one commit (the kit-revision pairing rule).

## 3g. Contract delta

Under the majors this addon consumes:

- **Widgets: `W.SearchBox` debounces `onChange`** (WidgetsSearchBox 1). The addon builds no
  `W.SearchBox` (`grep -rn SearchBox core modules settings` is empty). Not a blocker here.
- **Skin: `Skin:Repaint` paints only shown frames** (Skin 20). No addon suite went red on it.
- **DebugLog 26 / DebugLogTiming 1**: the degraded stub must carry the new surface (`CancelReport`,
  `OpenTimer`, `TimingNote`, `TimingSection`, `Timings`, `WatchLongFrames`).
- **Options 42 / OptionsTabbed 4**: the degraded stub must carry `ViewSwitch` and `ForgetTabs`.
- **Kit 78**: `test_foreverdb_loads` joins `tests/run.lua`.
- **ForeverDBLoad 1**: the scheduler makes one frame at file load, registered for
  `PLAYER_ENTERING_WORLD` until it fires, in every addon carrying the payload, ForeverDB reader or not.

No `__Attach*` site in the addon (`grep -rn '__Attach' --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit .` is empty).

### Blockers (found at the gate after the copy, fixed in the re-vendor commit)

1. `tests/test_surface_parity.lua` "the DebugLog stub carries the whole live surface": six members
   missing. Fix: `core/DebugLogSetup.lua`'s library-absent stub gains them (no-ops; `CancelReport`
   answers 0, `OpenTimer` a timer whose `Done` does nothing, `Timings` `{}`).
2. Same suite, "the Options stub carries every helper": `ForgetTabs`, `ViewSwitch` missing. Fix:
   `settings/OptionsSetup.lua`'s stub gains them (`ViewSwitch` runs its function, `ForgetTabs` a no-op).
3. `tests/test_disabled.lua` "disabled 2-3": the survivor `frame|PLAYER_ENTERING_WORLD`, the ForeverDB
   scheduler's frame. Fix: `bringUp` fires `PLAYER_ENTERING_WORLD` at every frame still registered for
   it, as the client does once at login before any disable. The addon registers no frame for that
   event, so only library frames are reached. The ItemSearch precedent named the ForeverDB major;
   here the `test_no_foreverdb` guard forbids naming it in any addon file, so the fire is generic.

## 3h. Unrecorded vendored tags

The audit's walk plus provenance rolls since the store's horizon (2026-11-14), against the recorded
bundles: empty. No span bundle.

## 3i. Icon declaration

Kept unchanged, the next non-blank line under the provenance line (`CLAUDE.md:45`), 29 names. No
library-drawn name is new in this range: the search box's clear mark draws `close`, already declared,
and the addon builds no search box. The prune (`lua <extract>/tools/prune-icons.lua .`) removed the
undeclared icons and the 362 sound files again; net change to `media/` against the previous commit:
none.

## 3j. Tests assuming the whole icon folder

    grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
    -> tests/prose_waivers.lua:5 (a comment naming minimise.tga, a declared icon)

None.
