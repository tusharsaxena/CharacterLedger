Delta: LibKa0s v1.132.0 -> v1.133.0

# 01 Delta

Character Ledger, branch `feat/2026-12-13-issue-batch`, item RV133-CL of Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`. The run is unattended: `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.30.0) with no owner interview; the run lead decides adoption, and the window adoption is the separate
MIN-CL item. The payload was taken only from the tag: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools`
into a private scratch extract (commit `07813e50`). The tag is local only (`git -C ../LibKa0s ls-remote --tags origin
v1.133.0` prints nothing): the M6 release, pushed at the run's finalize. These reads were taken before the copy.

## Step 0 pre-flight

Newest single-tag bundle `2026-12-13-v1.132.0`, line 1 `Delta: LibKa0s v1.131.1 -> v1.132.0`. The commit that
rolled the line to v1.132.0 is `4f7f3b9`; `git show 4f7f3b9^:CLAUDE.md` names v1.131.1. Result: `ok`, no base
correction owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 43, v1.132.0.
- `git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit`: `4f7f3b9` (`RV-CL: re-vendor LibKa0s v1.132.0; ...`),
  whose `CLAUDE.md` names v1.132.0. They agree.
- `diff -rq --strip-trailing-cr <v1.132.0 extract>/LibKa0s libs/LibKa0s` prints only `Only in <extract>/LibKa0s/media`
  lines (undeclared icons and the sounds `LibKa0s sounds: none.` prunes); the same diff for `testkit` against
  `tests/_kit` prints nothing. Line and bytes agree.
- `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`: 4 commits, all LK-139 (`183b1cdf` characterization,
  `cd765532` the console fold, `39231f1e` v1.133.0, `07813e50` the release record).
  `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit tools`: 1 file, `LibKa0s/DebugLogWindow.lua`.

## 3b/3c Minors

The loop over the tag's `LibKa0s/LibKa0s.xml` prints one moved file:

| File | Old | New |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR = 5` | `WINDOW_MINOR = 6` |

Every other file at its v1.132.0 minor; no file added or removed, no major new, no `NEEDS_*` floor rises, no
cross-major skew.

## 3d Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` and `diff -rq` of the extract against
`libs/LibKa0s` and `tests/_kit` print nothing. After the prune only `Only in <extract>/LibKa0s/media/...` lines remain.

## 3e Consumption

The moved major, `LibKa0s-DebugLog-1.0`, is consumed: `core/DebugLogSetup.lua:8` (the `/cl debug` console).

## 3f Kit revision

`Kit.VERSION = 75` on both sides (`tests/_kit/framework.lua:20`, `testkit/framework.lua:20`). Both payloads are
copied whole in one commit regardless (the pairing rule).

## 3g Contract delta and blockers

- **DebugLogWindow 6** (LK-139, `docs/api/DebugLog/version-24.17.2.6-docs.md`): the console's title bar passes
  `HeaderButtons` the stock `spec.minimize`, so it reads Copy | Clear | minimize | settings | close, and one `W.Fold`
  folds it to its title bar, session-only. The tag's *What a consumer owes*: nothing to adopt; re-pin
  `titleBarOffsets`, the console's title-bar order or minimum width, or `MODULES.DebugLogWindow`, where a suite pins
  them. `grep -rnE 'titleBarOffsets|WINDOW_MINOR|DebugLogWindow' tests --include='*.lua' | grep -v /_kit/` prints
  nothing: no suite here pins any of them.
- The mark draws its `minimise` / `expand` faces from the host's copy (`WidgetsHeader.lua`, `buildMinimize` and
  `setMinimized`, with the console's owner). The tag's *Library-drawn icons are the host's to declare* table does not
  list them yet, but a host that wires the console draws them as it draws `copy` and `clear`; undeclared, the
  prune would leave the mark blank. Fixed in the re-vendor commit: both names added to the declaration (3i).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.

**Blockers:** the two undeclared icons, fixed in the re-vendor commit. The prose gate (localization-§5) then flags
`minimis` in `CLAUDE.md` (the catalog key `minimise`); waived per file and per word in the new
`tests/prose_waivers.lua`, with the reason.

Baseline gate before the copy: `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` 1305 passed, 0 failed,
1 skipped; `ka0s-bounded luacheck .` 0/0 in 226 files.

## 3h Span

v1.131.1 has its span bundle and v1.132.0 its own; nothing vendored is unrecorded. No span bundle owed.

## 3i Icon declaration

`CLAUDE.md:44`, directly under the provenance line. 27 names plus `expand` and `minimise`, 29 names: the debug
console's mark (3g) and, from MIN-CL, the windows' marks. Both are Open Iconic (the tag's
`media/icons/CREDITS.txt` names only `dash.tga` otherwise), so the README's Open Iconic credit already covers them.
`LibKa0s sounds: none.` kept. The prune printed `kept 0 file(s), removed 362` for sounds, and `git status` shows only
`expand.tga` and `minimise.tga` added under `libs/LibKa0s/media/icons/`. Hand lists have drifted before; the owner's
in-client smoke (SM-RV133-1) is the backstop.

## 3j Whole-icon-folder tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` prints nothing. No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
