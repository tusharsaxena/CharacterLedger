Delta: LibKa0s v1.140.1 -> v1.141.0

Written before the copy. Extract: `git -C ../LibKa0s archive v1.141.0 LibKa0s testkit tools | tar -x -C <scratch>/`.

## Pre-flight (Step 0, this addon)

Newest single-tag bundle `2026-12-23-v1.140.1` states base v1.140.0; the provenance line before its re-vendor
commit `622f7c4` named v1.140.0. **ok**, no base correction.

## 3a. Claimed version

- `grep -n '[Bb]undles' CLAUDE.md` -> `44:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).`
- Last commit touching `libs/LibKa0s tests/_kit` leaves the same line (v1.140.1). Agree. Base = **v1.140.1**.
- `git -C ../LibKa0s log --oneline v1.140.1..v1.141.0`: `efb3c099` LK-TOY-1 (ForeverDB.IsToy, ForeverDBSpots
  peel), `e26471e9` LK-TOY-REL, `93ce128f` LK-TOY-REC (plus the v1.140.x merge commit `df4c0da9`).
- `git -C ../LibKa0s diff --stat v1.140.1 v1.141.0` payload lines: `LibKa0s/ForeverDB.lua`, `LibKa0s/ForeverDBSpots.lua`
  (new), `LibKa0s/LibKa0sForever.xml` (+1). No `testkit/` change.

## 3b/3c. Minors

The per-file loop over the tag's `LibKa0s.xml` shows **no** file whose minor moved. The two moved files load only
through `LibKa0sForever.xml`:

| File | old | new |
|---|---|---|
| `ForeverDB.lua` | `LibKa0s-ForeverDB-1.0`, 10 | 11 |
| `ForeverDBSpots.lua` | (new) | `SPOTS_MINOR = 1` |

No cross-major skew.

## 3d. Diffs (before the copy)

`diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s` shows only the undeclared icons, `media/sounds/callout`
(sounds: none) and the Forever-only files the last prune removed (`ForeverDB.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`,
`RecipesForever.lua`). `diff -rq --strip-trailing-cr <scratch>/testkit tests/_kit` is empty. No fork.

## 3e. Consumption

`LibStub("LibKa0s-<X>-1.0", true)` outside `libs/` and `tests/`: 30 majors, **not** ForeverDB (its only lookups are
inside the vendored `DebugLogDiagnostics.lua` and the kit). `tests/test_no_foreverdb.lua` gates that.

## 3f. Kit revision

`Kit.VERSION = 81` in both the tag and `tests/_kit/framework.lua`. Both payloads still move together (pairing rule).

## 3g. Contract delta

Moved majors (ForeverDB) intersected with consumed majors: empty. **Blockers: none.**

## 3h. Unrecorded vendored tags

The listing (horizon `2026-11-14`) prints nothing. No span bundle.

## 3i. Icons

`LibKa0s icons:` line at `CLAUDE.md:45`, directly under the provenance line. Kept as it stands; no new library-drawn
name in this range.

## 3j. Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests` -> only a prose waiver comment (`tests/prose_waivers.lua:5`). None.

## 3k. Forever declaration

`LibKa0s forever: no.` (one line). Code check: `ForeverDB|Recipes|GatherNodes` hits outside `libs/` are comments only
(seed provenance), no member read. `no` stands. TOC: `CharacterLedger.toc:30` names `LibKa0s.xml` only, no
`LibKa0sForever.xml` line; nothing to change. The tag's `tools/prune-icons.lua` reads the forever line, so its run
removes the listed files: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`,
`Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`.
