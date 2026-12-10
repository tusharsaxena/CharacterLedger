Delta: LibKa0s v1.130.1 -> v1.131.0

# 01 Delta

Character Ledger, branch `feat/2026-12-10-perf-findings`, item PF-RV-CL of the cross-repo perf findings
run (Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`). The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.14.0) with the run's overrides. Nobody can be
interviewed, so nothing is adopted beyond what the run needs (PF-LK-01, -02 and -04), and no GitHub issue
is filed. The tag was read only through `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools`. These
reads were taken before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 43, `Bundles [LibKa0s](...) v1.130.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `016ed72`, and its
  `CLAUDE.md` names `v1.130.1`. The two agree.
- `diff -rq` of the v1.130.1 extract against `libs/LibKa0s` shows only `Only in <extract>/LibKa0s/media`
  lines (the undeclared icons, and `media/sounds`, which `LibKa0s sounds: none.` prunes). Against
  `tests/_kit` it prints nothing. The line and the bytes agree.
- New tag: `v1.131.0`. `git -C ../LibKa0s rev-parse v1.131.0^{commit}` gives
  `503b26c71605c4b6091bd4e7222ab83dd21630ee`. It is the newest tag (`git tag --sort=-v:refname | head -1`).
  It is **local only**: `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing. It is the
  run's M1 tag and is pushed at finalize, so this is a first re-vendor of it, not a refresh.
- `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0`: 8 commits (`86dfe54f` the v1.130.1 merge,
  `247cee3e` PF-LK-01, `075790de` PF-LK-02, `75db4188` PF-LK-04, `889da520` and `7b1687f1` their review
  fixes, `034cfdcb` v1.131.0, `1eb4f011` its release record).
- `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit tools`: 4 files, all under
  `LibKa0s/` (`OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`).
  Nothing under `testkit/` or `tools/`.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-10-v1.130.1`, states base
`v1.130.0`, and the provenance line at its re-vendor's parent (`016ed72^`) names `v1.130.0`. It reads
`ok`, so no base correction is owed. (The pre-flight was run for this addon only; the other roster addons
are their own PF-RV items in this run.)

## 3b and 3c, minors

The line and the minors agree at v1.130.1. The 3c loop over the tag's `LibKa0s.xml` prints four files
whose minor moves, and no file that is new or removed:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `MINOR = 2` | `MINOR = 3` |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | `PICKER_MINOR = 13` |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | `QUEUE_MINOR = 3` |
| `Perf.lua` | `MINOR = 17` | `MINOR = 18` |

No cross-major skew. The tag's CHANGELOG says the same (LibKa0s `CHANGELOG.md:17` at v1.131.0): every
other file at its v1.130.1 minor, kit revision 74, no `NEEDS_*` floor rises.

## 3d, diffs

Before the copy the payload matched v1.130.1 (above), and v1.130.1 and v1.131.0 differ only in those four
files, so those four were the whole content delta. After the copy, `diff -r --strip-trailing-cr` of the
extract against `libs/LibKa0s` and against `tests/_kit` both print nothing, before the prune.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v
/tests/` names all four moved majors as consumed: `LibKa0s-Perf-1.0` (4 sites),
`LibKa0s-TooltipBlock-1.0` (1, `modules/Chrome.lua:179`), and `LibKa0s-Options-1.0` (24), whose instance
carries the skin picker (`core/SkinSetup.lua:180-188`, `O.SkinPicker(pickerSpec())`).

## 3f, kit revision

`Kit.VERSION = 74` on both sides (`tests/_kit/framework.lua:20`, the tag's `testkit/framework.lua:20`).
The kit does not move. Both payloads are still copied whole, so the pairing rule holds by construction.

## 3g, contract delta

Read for the three consumed majors that moved.

- **Perf 18**: `P.FormatReport` prints `(no bucket fired)` under an empty bucket table. No member moves,
  and nothing the host supplies is called differently. Class A.
- **TooltipBlock 3**: `Guard` passes `perf.Note` a third argument, `perfParent`. Character Ledger's block,
  `TB.NewBlock({ name = addonName, owner = addonName, onClear = cleared })` at `modules/Chrome.lua:193`,
  passes no `perf`, so `Guard` never brackets and the change does not reach it. The new `NewBlock` check
  refuses only a non-string `perfParent`, and this spec passes none. No blocker.
- **OptionsSkinPicker 13 / OptionsSkinPickerQueue 3**: on a close with no choice, `settleNow` calls the
  host's `spec.get`, and calls `spec.set` only when `get` answers no skin. Character Ledger's `get` is
  `NS.SkinChoice` (`core/SkinSetup.lua:118-120`), which answers `stored(SKIN_PATH) or NS.DEFAULT_SKIN`,
  and `NS.DEFAULT_SKIN` is `Skin:DefaultSkin()` (`core/SkinSetup.lua:20`). So `get` always answers a
  skin, and the settle never writes. The host's `set` (`NS.WriteSkinChoice`) takes `(source, skin)`,
  the shape the settle passes, so even a write would be correct. `NS.HideSkinPicker` closes through
  `O.HideSkinPicker`, which the library marks `quiet` and does not settle, so a stand-down or profile
  switch writes nothing. No blocker.

**Blockers: none.**

## 3h, unrecorded tags

The span walk (payload commits plus provenance rolls since the store's first bundle, against the
recorded bundles) prints nothing. No span bundle is owed.

## 3i, the icon declaration

Kept as it stands at `CLAUDE.md:44`, the next non-blank line under the provenance line. The tag adds no
library-drawn icon a host owes (LibKa0s `CHANGELOG.md:23,29,36` at v1.131.0: "nothing in code"), so the
line does not move. `LibKa0s sounds: none.` at `CLAUDE.md:45` is kept too.

## 3j, tests assuming the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` prints nothing.
No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
