Delta: LibKa0s v1.130.0 -> v1.130.1

# 01 Delta

Character Ledger, branch `feat/2026-12-10-side-findings`, the LibKa0s re-vendor of the cross-repo
side-findings run (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/SIDE_FINDINGS.md`, KC-AT-1, fixed
upstream in the kit). The run is unattended: this is `/dev-copilot:wow-revendor-libka0s` (dev-copilot
2.13.1), and the run lead stands in for the owner at the interview. The tag was read only through
`git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools`. Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 43, `Bundles [LibKa0s](...) v1.130.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `7a7a909`
  (`LG: re-vendor LibKa0s v1.130.0 (kit revision 73)`), and its `CLAUDE.md` names `v1.130.0`. No
  `CLAUDE.md` commit since rolls the line (`git log --format='%h %s' 7a7a909..HEAD -- CLAUDE.md` prints
  nothing). The two agree.
- `diff -rq` of the v1.130.0 extract against `libs/LibKa0s` shows only `Only in <extract>/LibKa0s/media`
  lines (the undeclared icons, and `media/sounds/callout`, which `LibKa0s sounds: none.` prunes).
  Against `tests/_kit` it prints nothing. The line and the bytes agree.
- New tag: `v1.130.1`. `git -C ../LibKa0s rev-parse v1.130.1^{commit}` gives
  `0fb3ee3e35220c558afd061c5e8a4dbe7adccf51`. It is the newest tag (`git tag --sort=-v:refname | head -1`)
  and it is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.130.1` answers `871239e`).
- `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1`: 4 commits (`97540632` the v1.130.0 merge,
  `67f4cb8f` kit revision 74, `8fbfb952` v1.130.1, `0fb3ee3e` its release record).
- `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1`: 22 files. Under the two payloads only
  `testkit/README.md`, `testkit/framework.lua` and `testkit/run-automated-tests.sh` change; nothing under
  `LibKa0s/`.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-09-v1.130.0`, states base
`v1.129.0`, and the provenance line at its re-vendor's parent (`7a7a909^`) names `v1.129.0`. It reads
`ok`, so no base correction is owed.

## 3b and 3c, minors

The line and the minors agree at v1.130.0. The 3c loop over the tag's `LibKa0s.xml` (113 `.lua` files)
with `grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'` prints no file whose minor
differs between `libs/LibKa0s/` and v1.130.1. No file is new or removed, and there is no cross-major
skew. The tag's CHANGELOG states the same thing: "every file at its v1.130.0 minor, and the test kit at
revision **74**" (LibKa0s `CHANGELOG.md:17` at v1.130.1).

## 3d, both diffs

- `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s`, and the same without the flag: nothing
  but `Only in <extract>/LibKa0s/media/...` lines (undeclared icons and the pruned sounds). Content and
  bytes are clean.
- `diff -r --strip-trailing-cr <extract>/testkit tests/_kit`: `README.md` (the revision 74 paragraph),
  `framework.lua` (`Kit.VERSION = 74` against 73) and `run-automated-tests.sh` (the `PERF_ROW` predicate).
  `diff -rq` without the flag names the same three files. The kit is behind, not forked. The copy fixes it.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/`
finds 30 majors looked up (Bus, Callout, Charts, Compat, Core, DebugLog, Env, Export, Feed, ForeverDB,
IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Recipes, Role, Schema, Sim, Skin,
Slash, Toast, Tooltip, TooltipBlock, Verdict, WaypointArrow, Widgets). The list is the same as at
v1.130.0. No major moved, so the map feeds no candidate.

## 3f, kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 74 at the tag, 73 here.
The pairing rule (LibKa0s v1.9.0 or newer takes kit revision 11 or newer in the same commit) is met by
construction, since both payloads are copied whole in one commit. This re-vendor moves the kit and
nothing else. No addon suite pins `KIT_VERSION` (`grep -rn 'KIT_VERSION\|Kit.VERSION' tests --include='*.lua' | grep -v /_kit/`
prints nothing), so nothing re-pins.

## 3g, contract delta

No major moved a minor, so no API document under `docs/api/<Major>/` is read. The one document that
moved is the kit's: `docs/api/testkit/version-74-docs.md:19-21` says "No file is added or removed, no
kit suite is added, removed or renamed, and no public member moves. One file changes,
`run-automated-tests.sh`." Its table (`version-74-docs.md:38-43`) keeps a five-field row counted exactly
as revision 73 did, and `:48-49` says a five-column table renders byte for byte as before. Character
Ledger's `tests/perf.lua:185-187` prints five columns (`scenario iters ms/iter api/iter bytes/iter`), so
its perf count and its `RESULTS.md` table do not change. `grep -rln '__Attach' . --include='*.lua'`
outside `libs/` and `_kit/` finds nothing.

**Blockers: none.**

## 3h, span

The audit's listing, run before the copy (horizon `2026-11-14`): vendored tags v1.99.0 through v1.130.0
(16 tags), every one recorded by a bundle. `grep -vxF -f recorded.txt vendored.txt` prints nothing. No
span bundle is owed.

## 3i, icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md`: line 44, the next non-blank line under the provenance line,
followed by `LibKa0s sounds: none.` on line 45. The declaration is kept unchanged. The library payload
has not moved, so the set the prune keeps is the set shipped today (27 names, Open Iconic and four
`ph:`). No `gi:` icon ships, so the README credits do not move.

## 3j, tests assuming the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` prints nothing.
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
`README.md` carries no provenance line.

## Docs that name the vendored tag or the kit revision

`docs/testing.md:18-19` names "kit revision 73 ... vendored with LibKa0s v1.130.0", and
`docs/module-map.md:119` names `libs/` and `tests/_kit/` as "vendored from LibKa0s v1.130.0". Both roll to
v1.130.1 (and revision 74) in the re-vendor commit. Lines that date a feature "from LibKa0s v1.130.0" are
history and stay.
