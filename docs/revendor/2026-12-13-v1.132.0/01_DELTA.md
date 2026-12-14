Delta: LibKa0s v1.131.1 -> v1.132.0

# 01 Delta

Character Ledger, branch `feat/2026-12-13-issue-batch`, item RV-CL of the cross-repo issue batch
(Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`). The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with the run's overrides. Nobody is interviewed,
the executor decides adoption, and no GitHub issue is filed (declines are recorded here). The tag was read
only through `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools`. These reads were taken before
the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 43, `Bundles [LibKa0s](...) v1.131.1 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `8f2e9da`
  (`RV-1311: re-vendor LibKa0s v1.131.1`), and its `CLAUDE.md` names `v1.131.1`. The two agree.
- `diff -rq` of the v1.131.1 extract against `libs/LibKa0s` shows only `Only in <extract>/LibKa0s/media`
  lines (the undeclared icons, and `media/sounds`, which `LibKa0s sounds: none.` prunes). Against
  `tests/_kit` it prints nothing. The line and the bytes agree.
- New tag: `v1.132.0`. `git -C ../LibKa0s rev-parse v1.132.0^{commit}` gives
  `0c70eaf47139ce59d4ed36f63caaec8042ac532a`, the newest tag. It is **local only**
  (`git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing): the run's M1 tag, pushed at
  finalize. This is a first re-vendor of it, not a refresh.
- `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`: 10 commits (`173ca1e1` LK-138, `a5e713a3`
  LK-137, `b517dfd6` LK-136, `3f6c5604` LK-135, `8a432870` LK-FP, `534096c5` LK-TABS, `05ef2fc2` LK-EUI,
  `af5e44a2` LK-REV, `9371f3da` v1.132.0, `0c70eaf4` its release record).
- `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit tools`: 11 files.
  `LibKa0s/`: `LibKa0s.xml`, `OptionsComposeMaster.lua`, `OptionsTabs.lua`, `Perf.lua`, `Sim.lua`,
  `SkinEUI.lua`, `WidgetsFramePick.lua` (new), `WidgetsHeader.lua`. `testkit/`: `README.md`,
  `framework.lua`, `real_name.lua` (new). Nothing under `tools/`.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-10-v1.131.0`, states base
`v1.130.1`, and the provenance line at its re-vendor's parent (`c7067be^`) names `v1.130.1`. It reads
`ok`, so no base correction is owed.

## 3b and 3c, minors

The line and the minors agree at v1.131.1. The 3c loop over the tag's `LibKa0s.xml` prints seven files
whose minor moves, one of them new, and none removed:

| File | Old | New |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | `EUI_MINOR = 5` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | `HEADER_MINOR = 5` |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | `TABS_MINOR = 19` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | `MASTER_MINOR = 3` |
| `Perf.lua` | `MINOR = 18` | `MINOR = 19` |
| `Sim.lua` | `MINOR = 8` | `MINOR = 9` |

No cross-major skew. The tag's CHANGELOG says the same (LibKa0s `CHANGELOG.md:5` at v1.132.0): every
other file at its v1.131.1 minor, kit revision 75, no `NEEDS_*` floor rises.

## 3d, diffs

Before the copy the payload matched v1.131.1 (above), so the eleven files above are the whole content
delta. After the copy, `diff -r --strip-trailing-cr` of the extract against `libs/LibKa0s` and against
`tests/_kit` must both print nothing, before the prune (recorded in 05).

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v
/tests/` names 30 majors. Of the moved ones: `LibKa0s-Options-1.0` (24 sites; carries OptionsTabs and
OptionsComposeMaster), `LibKa0s-Widgets-1.0` (26; WidgetsHeader, WidgetsFramePick), `LibKa0s-Skin-1.0`
(39; SkinEUI), `LibKa0s-Perf-1.0` (4) and `LibKa0s-Sim-1.0` (6). Every moved major is consumed.

## 3f, kit revision

`Kit.VERSION = 74` here (`tests/_kit/framework.lua:20`), `75` at the tag (`testkit/framework.lua:20`).
Both payloads are copied whole in one commit, so the pairing rule holds by construction. Revision 75
brings `Kit.guardRealName`, `Kit.assertNoRealName` and `Kit.REAL_NAME` (`testkit/real_name.lua`).

## 3g, contract delta

Read for the consumed majors that moved.

- **Perf 19**: the record's `context` gains `client`; on Forever `character` is Compat's
  `CharacterKey()` and `realm` its `RealmKey()`, and `ContextLines` leads with a `client:` line. No host
  member is called differently. `grep -rnE 'who:|ContextLines|client:' tests --include='*.lua' | grep -v
  /_kit/` prints nothing, so no suite counts the context lines or matches the `who:` line. Class A.
- **Sim 9**: three lib-level members (`SAMPLE_YOU`, `SampleYou`, `SampleYouAs`); no session, panel or
  verb path reads them. No test stubs the Sim table by name. Class A (the members), B (adoption, 02).
- **WidgetsHeader 5**: `HeaderButtons` gains an opt-in `spec.minimize`; no window carries it until a host
  passes it (`modules/Chrome.lua:657`, `NS.Widgets.HeaderButtons(frame, full)`, passes none). `W.Fold` is
  new. No test stubs the Widgets table by name (`tests/test_hb_bands.lua:206` reads
  `Widgets.MODULES.WidgetsHeader >= 3`, still true).
- **WidgetsFramePick 1**: new members only. The harness loads the library through `LibKa0s.xml`
  (`tests/run.lua`), so the new file loads without a host edit.
- **OptionsTabs 19**: `muted` is a new opt-in tab field. No host spec passes it.
- **OptionsComposeMaster 3**: the `lockIsPreview` Lock frame tooltip sentence changes.
  `grep -rn 'lockIsPreview\|placeholder content' --include='*.lua' core modules settings tests` prints
  nothing: this addon composes no Lock frame row with `lockIsPreview`, and no suite or smoke row pins the
  sentence.
- **SkinEUI 5**: `S.Checkbox` hands EllesmereUI `borderInset` and `hover`. This addon is WoW Forever only
  and EllesmereUI is a Retail addon; nothing reaches it.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.

**Blockers: none.**

## 3h, unrecorded tags

The span walk (payload commits plus provenance rolls since the store's first bundle, against the
recorded bundles) prints one tag:

```
v1.131.1
```

It was vendored by `8f2e9da` (`RV-1311`, the v1.131.1 hotfix re-vendor of 2026-12-12), which kept no
bundle. The consolidated span bundle `../2026-12-13-v1.131.1-v1.131.1/` records it.

## 3i, the icon declaration

Kept as it stands at `CLAUDE.md:44`, the next non-blank line under the provenance line. The tag adds no
library-drawn icon a host owes unless it adopts something: the minimize mark's `minimise` and `expand`
art draws only for a host that passes `spec.minimize` (LibKa0s `CHANGELOG.md:32` at v1.132.0), and the
frame picker draws no catalog icon. `LibKa0s sounds: none.` at `CLAUDE.md:45` is kept too.

## 3j, tests assuming the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` prints nothing.
No blocker.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing.
