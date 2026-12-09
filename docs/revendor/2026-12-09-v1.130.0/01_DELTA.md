Delta: LibKa0s v1.129.0 -> v1.130.0

# 01 Delta

Character Ledger, branch `feat/2026-12-09-addon-polish`, the LibKa0s re-vendor of the cross-repo run
Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (P4 follow-up). The run is unattended: this is
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.13.1), and the run lead's rulings stand in for the
interview. Adopt every candidate `GAPS.md` names for Character Ledger in a consumer list, plus any
other candidate whose value clearly beats its cost. Decline the rest with a reason here, and file no
GitHub issue. The tag was read only through `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools`.
Written before the copy.

## Base and tag

- `grep -n '[Bb]undles' CLAUDE.md` before the copy: line 43, `Bundles [LibKa0s](...) v1.129.0 (MIT).`
- The last payload commit, `git log -1 --format=%H -- libs/LibKa0s tests/_kit`, is `4bc2b82`
  (RV-CharacterLedger, the v1.129.0 re-vendor), and its `CLAUDE.md` names `v1.129.0`. No `CLAUDE.md`
  commit since rolls the line (`git log --format='%h %s' 4bc2b82..HEAD -- CLAUDE.md`). The two agree.
- `diff -rq` of the v1.129.0 extract against `libs/LibKa0s` shows only `Only in <extract>/LibKa0s/media/`
  lines: the undeclared icons, and `media/sounds/callout`, which `LibKa0s sounds: none.` prunes whole.
  Against `tests/_kit` it shows nothing. The line and the bytes agree.
- New tag: `v1.130.0`. `git -C ../LibKa0s rev-parse v1.130.0^{commit}` gives
  `b59690cd5dcdf1deed01df0997fbddc4c52e5d52`. It is the newest tag (`git tag --sort=-v:refname | head -1`)
  and it is pushed (`git -C ../LibKa0s ls-remote --tags origin v1.130.0` answers `aef8b29`).
- `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`: 26 commits (LG-01 to LG-13 and the release).
- `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit`: 18 files, +506 / -82.

Step 0 pre-flight for this addon: the newest single-tag bundle, `2026-12-08-v1.129.0`, states base
`v1.124.1`, and the provenance line at its re-vendor's parent (`4bc2b82^`) names `v1.124.1`, so it is
ok and no base correction is owed. The roster-wide table, run from this repo, read `ok` for every
addon but PrettyChat, whose `2026-12-09-v1.130.0` bundle has no re-vendor commit naming v1.130.0 yet (a
run in flight in that repo, not this one's to correct).

## 3b and 3c, minors

The line and the minors agree at v1.129.0. These are the files whose minor moved, read from the tag's
`LibKa0s.xml` with `grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+'`. Every other file
is unchanged.

| File | v1.129.0 | v1.130.0 |
|---|---|---|
| Callout.lua | 7 | 8 |
| WaypointArrow.lua | 3 | 4 |
| Options.lua | 40 | 41 |
| OptionsWidgets.lua | 47 | 48 |
| OptionsFlow.lua | 3 | 4 |
| OptionsHeader.lua | 1 | 2 |
| OptionsCompose.lua | 21 | 22 |
| OptionsComposeMaster.lua | 1 | 2 |
| Sim.lua | 7 | 8 |
| SimPanel.lua | 12 | 13 |
| SimPanelRender.lua | 5 | 6 |

`Schema.lua` and `SimTimeline.lua` change in comments only, so their minors stay. No file goes
backwards, so there is no cross-major skew. No file is new and no major is new.

## 3d, diffs

Before the copy, the content diff (`diff -rq --strip-trailing-cr`) against the v1.130.0 extract shows
the eleven library files above plus `Schema.lua` and `SimTimeline.lua`, the kit's `README.md`,
`framework.lua`, `prose_lists.lua`, `prose_selftests.lua` and `secrets.lua`, and the undeclared icons
and sounds. Nothing is `Only in` the addon's `libs/LibKa0s` or `tests/_kit`, so no file is deleted.
`git check-attr eol` answers `crlf` for both payloads, and the byte diff reads the same thirteen
library files as the content diff.

## 3e, consumption

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs
--exclude-dir=tests` finds 26 lookups of 19 majors: Bus, Core, DebugLog, Env, Launcher, Lifecycle,
Media, Options, Perf, Pool, Schema, Sim (three: `core/SimSetup.lua`, `modules/Preview.lua`,
`modules/Simulator.lua`), Skin, Slash, Toast, Tooltip, TooltipBlock, WaypointArrow
(`modules/WaypointArrow.lua:35`) and Widgets. Callout has no lookup, so its minor 8 does not reach this
addon.

## 3f, kit

`Kit.VERSION` goes from 72 to 73 (`grep -n 'Kit.VERSION' testkit/framework.lua
tests/_kit/framework.lua`). Both payloads move together in one commit, which is the pairing rule
(kit revision 11 or newer with LibKa0s v1.9.0 or newer). No kit file is new, so `tests/run.lua` owes no
new kit suite.

## 3g, contract delta

The moved majors this addon consumes are Options (Options 41, Widgets 48, Flow 4, Header 2, Compose 22,
ComposeMaster 2), Sim (Sim 8, SimPanel 13, SimPanelRender 6) and WaypointArrow (4). The documents read:

- `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`, whose
  `Superseded by` row names
  `version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (the Options 41 document).
- `docs/api/Sim/version-7.3.12.5-docs.md` -> `version-8.3.13.6-docs.md`.
- `docs/api/WaypointArrow/version-3.3-docs.md` -> `version-4.3-docs.md`.
- `docs/api/testkit/version-72-docs.md` -> `version-73-docs.md`.

The tag's `CHANGELOG.md` v1.130.0 block says a consumer owes "nothing" or "nothing unless it adopts" for
every entry but three. Each sits under a surface whose signature did not move:

1. **OptionsComposeMaster minor 2: the composed Test mode row declares `default = false`** (Options 41
   document, lines 85-92; CHANGELOG lines 31-35). Character Ledger already writes that default onto the
   composed row from its binding table (`settings/General.lua:94-108`, the TS-1 patch) and its `set`
   takes a value (`set = function(v) if (v and true or false) ~= NS.IsTestMode() then
   NS.ToggleTestMode() end end`), so the reset behaves the same on the copy. Not a blocker; deleting the
   now-redundant patch is candidate C1 (02).
2. **OptionsFlow minor 4: a drawn row with no `subgroup` after a subsection is reported through
   `geterrorhandler`** (Options 41 document, lines 20-26; CHANGELOG lines 68-72). The kit's mocks define
   no `geterrorhandler`, so no existing suite can see the report. Checked before the copy, in a scratch
   copy of the repo carrying the v1.130.0 payload: a probe that loads the addon a second time on its own
   mocks with a recording handler, shows every settings page and selects each of its 32 tabs found no
   report. The same probe went red, naming the row and the heading, with one row planted on Alerts after
   the Weapon skills subsection, so it is falsifiable. It lands in the re-vendor commit as
   `tests/test_flow_report.lua`, so it keeps holding after the copy. A first cut that walked the tabs on
   the shared environment held about 24 MB of mock frames past the case and tripped the kit's leak gate
   (256 MB), which is why the probe loads its own instance and drops it.
3. **Options minor 41 publishes `O.RefuseInCombat`** (Options 41 document, lines 40-46). An additive
   member, but the addon's surface-parity case reads every live member against the library-absent stub
   (`tests/test_surface_parity.lua`, the kit's `assertSurfaceParity`). The dry run went red there:
   `LibKa0s-Options-1.0: the degraded stub diverges from the live surface in 1 place(s) — RefuseInCombat
   is missing (live: function)`.

`grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds no host-supplied seam.
`grep -rnE 'MODULES|KIT_VERSION|Kit\.VERSION|MINOR' tests --include='*.lua'` outside `_kit` finds one
floor, `tests/test_hb_bands.lua:206` (`Widgets.MODULES.WidgetsHeader >= 3`), on a file that does not
move, and comments. No suite pins an exact moved minor or kit 72. `tests/run.lua` reads `LIB_FILES`
from `LibKa0s.xml`. No Skin, Widgets or Toast file moves, so the Skin facade (`core/SkinSetup.lua`) owes
nothing; the WaypointArrow stub the parity case checks passed the dry run with `SampleStrip` absent,
because the addon builds no stub of the arrow instance.

### Blockers

One, resolved in the re-vendor commit:

- **B1, the Options stub lacks `RefuseInCombat`.** Fix: `settings/OptionsSetup.lua`'s load-completing
  stub gains `H.RefuseInCombat = function() return false end` (no library, no combat lock to refuse
  through). Evidence: the dry run's parity failure, quoted above; Options 41 document line 42.

The flow-report probe (item 2) also lands in that commit, as the check that the copy breaks no page.

## 3h, unrecorded tags

The listing, run before the copy, found these tags vendored since the horizon (2026-11-14): `v1.99.0
v1.101.0 v1.105.0 v1.106.0 v1.107.0 v1.108.0 v1.109.0 v1.112.0 v1.113.0 v1.114.0 v1.117.0 v1.120.0
v1.124.0 v1.124.1 v1.129.0`. The recorded list is the same. None is unrecorded, so no span bundle is
owed.

## 3i, icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` finds line 44, the next non-blank line under the provenance line.
It is kept as it stands, and so is `LibKa0s sounds: none.` on line 45. No candidate adopted in this run
draws a new catalog name: the arrow's strip takes no icon and the toast's tag is text.

## 3j, tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (outside `_kit`) finds nothing.
`grep -rn '__releaseChrome'` outside `libs/` and `_kit/` finds nothing. The README's `## Credits` names
Open Iconic and Phosphor, and the declaration still ships both sets and no `gi:` mark, so the credits
stay as they are.
