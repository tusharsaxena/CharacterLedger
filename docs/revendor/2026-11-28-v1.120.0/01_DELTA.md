Delta: LibKa0s v1.117.0 -> v1.120.0

Recorded for item V1 (decision D1) of `docs/superpowers/plans/2026-11-28-audit-review-remediation.md`, by
`/dev-copilot:wow-revendor-libka0s` Steps 0 to 5. The payload comes from the local tag:
`git -C ../LibKa0s archive v1.120.0 LibKa0s testkit tools | tar -x -C <scratch>/new/`. Written before the copy.

## Step 0 pre-flight

The roster walk (the spec's Step 0 block, run from this repo's root) printed `ok` on all 19 rows. This repo's row:

```
CharacterLedger  2026-11-26-v1.117.0  base v1.114.0  vendored-before v1.114.0@3a2ee25  ok
```

No base correction is owed.

## 3a Claimed version (the base)

- `grep -n '[Bb]undles' CLAUDE.md` printed `42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.117.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `61d5a5d` (R5-SM-03, the `ph:push-pin` prune), and its
  `CLAUDE.md` names v1.117.0. The two answers agree.
- `git log --format='%h %s' 61d5a5d..HEAD -- CLAUDE.md` printed `1fe01ec CL-01: rename ...`, which does not roll the line.
- The v1.117.0 extract against the copy: `diff -rq <scratch>/claimed/testkit tests/_kit` prints nothing;
  `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` prints only the undeclared icons and
  `Only in .../media/sounds: callout` (`LibKa0s sounds: none.`). The payload is v1.117.0's.
- Base **v1.117.0**. `git -C ../LibKa0s log --oneline v1.117.0..v1.120.0` is 26 commits (R4-LK-01 at v1.118.0,
  IS-B1..IS-B4 and IS-F1.1..IS-F1.8 at v1.119.0, L1..L6 at v1.120.0, three merges).
- `git -C ../LibKa0s diff --stat v1.117.0 v1.120.0 -- LibKa0s testkit`: 21 files, +5696 / -27.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.117.0 on every
file. The claim and the bytes agree.

## 3c Per-file minor delta

The 3c loop over `git -C ../LibKa0s show v1.120.0:LibKa0s/LibKa0s.xml`. Only the rows that moved or are new:

| File | Old | New |
|---|---|---|
| Media.lua | MINOR 13 | 14 |
| DebugLogDiagnostics.lua | DIAG_MINOR 12 | 13 |
| Sim.lua | MINOR 5 | 6 |
| Verdict.lua | (new) | MINOR 3 |
| VerdictConstants.lua | (new) | CONSTANTS_MINOR 1 |
| VerdictClassData.lua | (new) | CLASSDATA_MINOR 1 |
| VerdictTierTokens.lua | (new) | TIERTOKENS_MINOR 1 |
| VerdictEvaluate.lua | (new) | EVALUATE_MINOR 1 |
| VerdictReads.lua | (new) | READS_MINOR 1 |
| VerdictCollect.lua | (new) | COLLECT_MINOR 1 |
| VerdictFacts.lua | (new) | FACTS_MINOR 1 |
| VerdictScore.lua | (new) | SCORE_MINOR 1 |
| VerdictGear.lua | (new) | GEAR_MINOR 2 |
| VerdictSettings.lua | (new) | SETTINGS_MINOR 2 |

Every other file is at its v1.117.0 minor. No cross-major skew: the copy carries every file at one tag. No `NEEDS_*`
floor rises in the range.

## 3d Both diffs (before the copy)

`diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s`, undeclared-icon lines filtered:

```
Files .../DebugLogDiagnostics.lua and libs/LibKa0s/DebugLogDiagnostics.lua differ
Files .../LibKa0s.xml and libs/LibKa0s/LibKa0s.xml differ
Files .../Media.lua and libs/LibKa0s/Media.lua differ
Files .../Sim.lua and libs/LibKa0s/Sim.lua differ
Only in .../LibKa0s: Verdict.lua (and the ten Verdict secondaries)
Only in .../LibKa0s/media/sounds: callout
```

The byte diff prints the same 16 lines. `tests/_kit` content and bytes both list `README.md`, `framework.lua`,
`run-automated-tests.sh` and `vendor_sync.lua`. Every line is the tag's own delta: no fork, no line-ending drift, no
`Only in libs/LibKa0s` file. `media/icons/CREDITS.txt` (new at v1.118.0) and `dash.tga` show only as `Only in` the
extract, which is the declaration at work.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'`, outside `libs/` and `tests/`:
Launcher (`core/LauncherSetup.lua:8`), Media (`core/MediaSetup.lua:10`), Env (`core/EnvSetup.lua:4`), Core
(`core/CoreSetup.lua:12`, `core/SkinSetup.lua:89`), DebugLog (`core/DebugLogSetup.lua:8`), Bus (`core/Bus.lua:8`), Pool
(`core/PoolSetup.lua:5`), Skin (`core/SkinSetup.lua:9`, `modules/Diagnostics.lua:33`), Lifecycle
(`core/LifecycleSetup.lua:7`), Sim (`core/SimSetup.lua:9`, `modules/Preview.lua:33`, `modules/Simulator.lua:26`),
Widgets (`core/WidgetsSetup.lua:13`, `settings/BoxList.lua:41`), Perf (`core/PerfSetup.lua:8`), Tooltip
(`modules/Chrome.lua:209`, `:254`), WaypointArrow (`modules/WaypointArrow.lua:35`), Options
(`settings/OptionsSetup.lua:16`), Toast (`modules/Alerts.lua:26`), Schema (`settings/Schema.lua:182`), Slash
(`settings/Slash.lua:6`).

Of the moved majors, Media, DebugLog and Sim are consumed. `LibKa0s-Verdict-1.0` has no lookup: an unadopted module
(Step 5, class C).

## 3f Kit revision and the pairing rule

`grep -n 'Kit.VERSION'`: extract `testkit/framework.lua:20` = 67, `tests/_kit/framework.lua:20` = 65. Revision 66
(`run-automated-tests.sh` in a git worktree) and 67 (`vendor_sync.lua` skips a tag the sibling cannot resolve). The
pairing rule (LibKa0s v1.9.0+ takes kit revision 11+ in the same commit) is satisfied by construction: both payloads
are copied whole in one commit.

## 3g Contract delta

Majors read: Media, DebugLog, Sim (moved per 3c, consumed per 3e). Commands:
`diff <(git show v1.117.0:docs/api/<M>/version-<old>-docs.md) <(git show v1.120.0:docs/api/<M>/version-<new>-docs.md)`.

- **Media 13.1 -> 14.1**: `ICONS` gains `dash` (Since 14), additive; "no signature moves and no name moves". Owed only
  by a suite counting the Open Iconic names (225) or pinning `Media 13`. `grep -rnE 'MINOR|MODULES|...' tests` over this
  repo's own suites finds no such pin.
- **DebugLog 23.12.1.5 -> 23.13.1.5**: "No member change"; the report's `LibKa0s running:` line lists Verdict when the
  major runs. Owed only by a suite pinning `DebugLogDiagnostics 12`: none here.
- **Sim 5.3.11.4 -> 6.3.11.4**: `Sim:Cover(seam, tbl, opts)` (Since 6), lib-level. `seam:Keys()` and
  `seam:Unwrapped()` gain "a covered table's included (since 6)", a widening that only applies once `Cover` is called;
  this addon never calls it. "What a consumer owes at its re-vendor: nothing ... the reference stub keeps its four
  members; a host that stubs the library table by name adds `Cover`." `core/SimSetup.lua:21-29` stubs the seam (four
  members), not the library table, so nothing moves.
- Kit 66 / 67: "A suite that pins `KIT_VERSION` ... re-pins it"; `grep -rn KIT_VERSION tests --exclude-dir=_kit` finds
  none. `tests/test_vendor_sync.lua:7` calls `VendorSync.register` bare, with no pre-tag shim.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing: the addon
  hands no member across an `__Attach*` seam.

### Blockers

None.

## 3h Tags vendored and never recorded

The spec's 3h walk (horizon 2026-11-14): vendored `v1.99.0 v1.101.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0
v1.112.0 v1.113.0 v1.114.0 v1.117.0`; recorded the same eleven. `grep -vxF` prints nothing, so no span bundle.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 43, the next non-blank line after the provenance line (42), which ends
its sentence. **Kept unchanged**:

```
LibKa0s icons: chevron-down, chevron-right, chevron-up, clear, close, confirm, copy, document, external-link, eye, fullscreen-enter, fullscreen-exit, info, list, lock, move, ph:funnel, ph:push-pin, ph:sign-in, ph:sort-descending, reset, segment, settings, sort-asc, sort-desc, unlock, volume-high.
```

- Every name exists at the tag (each `media/icons/<name>.tga`, or `media/icons/phosphor/<name>.tga` for `ph:`,
  checked present in the extract).
- The tag's `docs/releasing.md:667-692` (*Library-drawn icons are the host's to declare*) did not change in the range
  (`git diff v1.117.0 v1.120.0 -- docs/releasing.md` touches only the minor list, the Consumers rows and the re-vendor
  notes). The list-host set `chevron-down, chevron-up, close, confirm, info, move, reset, settings, volume-high` and the
  debug console's `copy, clear` are all declared. The addon builds no icon browser, so `search` is not owed. `dash` is
  new and nothing here draws it (Step 5, class B).
- `media/icons/CREDITS.txt` rides with any unprefixed icon (`tools/prune-icons.lua`, v1.118.0 note), so it ships.
- Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`);
  the owner's in-client smoke is the backstop, since a pruned icon resolves to a path and draws blank.
- `LibKa0s sounds: none.` (CLAUDE.md:44) is kept; the prune removes `media/sounds/callout`.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` prints nothing. No blocker.

## Plan for Step 4

Copy both folders whole; both diffs before the prune; provenance v1.117.0 -> v1.120.0 at CLAUDE.md:42; icon and sound
lines kept; prune with `<scratch>/tools/prune-icons.lua`. README credits unchanged (Open Iconic and Phosphor still
ship; `dash`, the library's own MIT art, does not). `grep -rn '__releaseChrome'` outside `libs/` and `_kit/` prints
nothing, so there is no dead stub mirror. No README provenance line exists to remove.
