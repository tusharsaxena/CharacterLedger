Delta: LibKa0s v1.141.0 -> v1.142.0

Written before the copy. Extract: `git -C ../LibKa0s archive v1.142.0 LibKa0s testkit tools | tar -x -C <scratch>/`
(tag `v1.142.0` is pushed: `git -C ../LibKa0s ls-remote --tags origin v1.142.0` prints `fbbd6953`).

## Pre-flight (Step 0, this addon)

Newest single-tag bundle `2026-12-24-v1.141.0` states base v1.140.1; the provenance line before its re-vendor
commit `8443070` named v1.140.1. **ok**, no base correction.

## 3a. Claimed version

- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).`
- Last commit touching `libs/LibKa0s tests/_kit` (`8443070`) leaves the same line. Agree. Base = **v1.141.0**.
- `git -C ../LibKa0s log --oneline v1.141.0..v1.142.0`: the `PIL-COV-LK` coverage report (`723da3cb`, `c5579668`),
  the `PIL-BLD-LK` builds (`592718af` call-out, `db0f4b4c` waypoint arrow, `25bbd0c8` toast, `9b62f339` feed,
  `256e544a` fixed-by-design register), `c92eb69c` release, `f238286e` review fixes, and release-record commits.
- `git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit`: `Callout.lua`, `CalloutSettings.lua`,
  `Feed.lua`, `FeedInput.lua`, `FeedModel.lua`, `Toast.lua`, `WaypointArrow.lua`, `WaypointArrowSettings.lua`
  (8 files, +177 / -26). No `testkit/` change, no new or removed file.

## 3b/3c. Minors

| File | old | new |
|---|---|---|
| `Callout.lua` | `LibKa0s-Callout-1.0`, 8 | 9 |
| `CalloutSettings.lua` | `MINOR = 7` | 8 |
| `WaypointArrow.lua` | `LibKa0s-WaypointArrow-1.0`, 5 | 6 |
| `WaypointArrowSettings.lua` | `MINOR = 3` | 4 |
| `Toast.lua` | `LibKa0s-Toast-1.0`, 5 | 6 |
| `Feed.lua` | `LibKa0s-Feed-1.0`, 5 | 6 |
| `FeedModel.lua` | `MINOR = 9` | 10 |
| `FeedInput.lua` | `MINOR = 3` | 4 |

Every other file at its v1.141.0 minor. No cross-major skew.

## 3d. Diffs (before the copy)

`diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` shows the eight files above as `differ`, plus only what
the declarations prune: the undeclared icons, `media/sounds/callout` (sounds: none) and the Forever-only files
(`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`,
`LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). `diff -rq --strip-trailing-cr <scratch>/testkit tests/_kit`
is empty. No fork.

## 3e. Consumption

Of the moved majors this addon looks up `LibKa0s-WaypointArrow-1.0` (`modules/WaypointArrow.lua:36`,
`modules/Waypoints.lua:49`, `settings/Trainers.lua:55`, `core/Database.lua:329`) and `LibKa0s-Toast-1.0`
(`modules/Alerts.lua:31`). It does not look up Callout or Feed (`B.Feed` in `modules/Broker*.lua` is the addon's own
broker feed, not the library major).

## 3f. Kit revision

`Kit.VERSION = 81` in both the tag and `tests/_kit/framework.lua`. Both payloads still move together (pairing rule).

## 3g. Contract delta

Read from the tag's `CHANGELOG.md` v1.142.0 block, *What a consumer owes*, for the two consumed majors:

- **WaypointArrow 6 / WaypointArrowSettings 4:** the `alpha` row appears for "a host building its `paths` from
  `SETTINGS`" (`libs/LibKa0s/WaypointArrowSettings.lua:54-55`, "for a host that names an `alpha` path"). This addon's
  `WA.PATHS` is a hand-written table (`modules/WaypointArrow.lua:45-65`) with no `alpha` key, so no row appears and
  `ConfigureFrom` reads no alpha; the arrow draws at the default 1, as before. Not a blocker.
- **Toast 6:** "nothing unless it adopts"; without `d.alpha` and `d.channel` a toast draws and sounds as at minor 5.
- No test pins a moved minor (`grep -rnE 'minor|MINOR' tests` hits only comments naming older minors).

**Blockers: one, found by the gate after the copy, not by this read.** Toast 6 adds the instance member `SetAlpha`
(CHANGELOG v1.142.0: "a degradation stub gains `SetAlpha`"), and the kit's parity test ("the Toast instance stub
carries a live instance's whole surface") went red: `SetAlpha is missing (live: function)`. The addon's library-absent
stub `A.ToastStub` (`modules/Alerts.lua:490`) gains a no-op `SetAlpha` in the re-vendor commit. This is stub parity,
not adoption: the addon still passes no `alpha` and calls no `SetAlpha`.

## 3h. Unrecorded vendored tags

The listing (horizon `2026-11-14`) prints nothing. No span bundle.

## 3i. Icons

`LibKa0s icons:` line at `CLAUDE.md:45`, directly under the provenance line. Kept as it stands; the range adds no
library-drawn name (the CHANGELOG block adds no icon).

## 3j. Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests` -> only a prose waiver comment (`tests/prose_waivers.lua:5`). None.

## 3k. Forever declaration

`LibKa0s forever: no.` (one line, `CLAUDE.md:47`). Code check unchanged from the v1.141.0 bundle: no ForeverDB,
Recipes or GatherNodes member read outside `libs/` (`tests/test_no_foreverdb.lua` gates it). `no` stands. TOC:
`CharacterLedger.toc` names `LibKa0s.xml` only, no `LibKa0sForever.xml` line; nothing to change. The tag's
`tools/prune-icons.lua` reads the forever line, so its run removes the listed files.
