Delta: LibKa0s v1.124.0 -> v1.124.1

Recorded for item RV1241-CL of Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/00_PLAN.md`, by
`/dev-copilot:wow-revendor-libka0s` Steps 0 to 4 and 8, non-interactive. The release adds no surface, so Steps 5 to 7
have nothing to offer and the bundle carries `01_DELTA.md` and `05_SUMMARY.md` only. The payload comes from the pushed
tag (`git -C ../LibKa0s ls-remote --tags origin v1.124.1` prints `4b3d69b4`, commit `2189d2e0`):
`git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools | tar -x -C <scratch>/new/`. Written before the copy.

## Step 0 pre-flight

The spec's Step 0 block, for this repo:

```
CharacterLedger  2026-12-01-v1.124.0  base v1.120.0  vendored-before v1.120.0@bddbc8b  ok
```

No base correction is owed.

## 3a Claimed version (the base)

- `grep -n '[Bb]undles' CLAUDE.md` printed `43:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `bddbc8b` (RV124-CL), and its `CLAUDE.md` names v1.124.0.
  `git log --format='%h %s' bddbc8b..HEAD -- CLAUDE.md` prints nothing. The two answers agree.
- The v1.124.0 extract against the copy: `diff -rq <scratch>/claimed/testkit tests/_kit` prints nothing;
  `diff -rq <scratch>/claimed/LibKa0s libs/LibKa0s` prints only the undeclared icons and
  `Only in .../media/sounds: callout` (`LibKa0s sounds: none.`). The payload is v1.124.0's.
- Base **v1.124.0**. `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` is 6 commits (two of them the v1.124.0
  sync-docs merge, `a6e79c76` and `80dcfc93`, which touch no payload).
- `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1 -- LibKa0s testkit`: 8 files, +63 / -18, all under `LibKa0s/`.

## 3b Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` agrees with v1.124.0 on every
file. The claim and the bytes agree.

## 3c Per-file minor delta

The 3c loop over `git -C ../LibKa0s show v1.124.1:LibKa0s/LibKa0s.xml`. Only the rows that moved:

| File | Old | New |
|---|---|---|
| Feed.lua | MINOR 3 | 4 |
| FeedModel.lua | MODEL_MINOR 5 | 6 |
| FeedRow.lua | ROW_MINOR 4 | 5 |
| FeedRowFit.lua | FIT_MINOR 1 | 2 |
| FeedInput.lua | INPUT_MINOR 2 | 3 |
| FeedPreview.lua | PREVIEW_MINOR 1 | 2 |
| Callout.lua | MINOR 6 | 7 |
| WidgetsDragPlace.lua | PLACE_MINOR 1 | 2 |

Version keys: Widgets 31.4.7.18.3.8.8.7.3.2.2, Feed 4.6.5.2.3.2, Callout 7.1.1.6. Every other file is at its v1.124.0
minor. No file added or removed. No cross-major skew: the copy carries every file at one tag. No `NEEDS_*` floor rises
(CHANGELOG v1.124.1, *Versions in this block*).

## 3d Both diffs (before the copy)

- `diff -rq --strip-trailing-cr <scratch>/new/LibKa0s libs/LibKa0s`, undeclared icons left out: the 8 files above
  differ, plus `Only in <scratch>/new/LibKa0s/media/sounds: callout` (undeclared sound). Nothing is only in the addon,
  so no deletion inside `libs/` is owed.
- The byte diff lists the same 9 rows: no line-ending drift.
- `diff -rq --strip-trailing-cr <scratch>/new/testkit tests/_kit` and the byte diff both print nothing: the kit is
  unchanged.
- 1633 `Only in <scratch>/new/LibKa0s/media/icons` rows: the icons this addon does not declare (the declaration
  working, 3i).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`
names 28 majors, among them the three that moved: Callout (3 sites), Feed (5 sites) and Widgets (26 sites). No new
major arrived, so there is no whole-module candidate.

## 3f Kit revision

`grep -n 'Kit.VERSION' <scratch>/new/testkit/framework.lua tests/_kit/framework.lua`: both 68. The pairing rule
(LibKa0s v1.9.0 or newer takes kit revision 11 or newer in the same commit) holds by construction, since both payloads
are copied whole.

## 3g Contract delta

The moved majors this addon consumes are Widgets, Feed and Callout. Each change is a private `finite` reader that now
asks `issecretvalue` before comparing; CHANGELOG v1.124.1 says "No member changes" under both headings, and the
superseded API documents (`docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md`,
`docs/api/Feed/version-3.5.4.1.2.1-docs.md`, `docs/api/Callout/version-6.1.1.6-docs.md`) change only by their
`Superseded by` rows. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs
--exclude-dir=_kit` prints nothing. **Blockers: none.**

## 3h Unrecorded tags

The 3h walk lists 13 vendored tags and 13 recorded ones, before this run; `grep -vxF` prints nothing. No span bundle.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` prints line 44, the next non-blank line under the provenance line. It is kept
unchanged (27 names); `LibKa0s sounds: none.` is kept. The release adds no icon and draws no new library-drawn name.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` prints nothing. No blocker.
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing: no dead stub
mirror.

## Re-pins

No suite pins an exact minor or version key of Widgets/WidgetsDragPlace, Feed or Callout. Doc lines that state the
bundled version as current: `CLAUDE.md:43`, `docs/module-map.md:118`, `docs/testing.md:19`. The heading
`docs/smoke-tests.md:1657` names the v1.124.0 adoptions, a dated record, and stays.
