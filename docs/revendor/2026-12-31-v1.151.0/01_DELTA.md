Delta: LibKa0s v1.150.0 -> v1.151.0

Taken by the pre-release chain, step `libka0s`, on `feat/2026-12-30-pre-release`. v1.151.0 is a local tag of `../LibKa0s`,
not pushed yet; the payload is `git archive v1.151.0`.

## Base

- `grep -n '[Bb]undles' CLAUDE.md` names v1.150.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `db4c618`, and `git show db4c618:CLAUDE.md` names v1.150.0 too.
- The newest bundle, `2026-12-30-v1.150.0`, states base v1.149.0, and `db4c618^` carried v1.149.0. No correction is owed.
- The vendored and recorded tag lists hold 37 tags each and match, so no span bundle is owed.

## Payload before the copy

`diff -rq` of `git archive v1.150.0` against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons and sounds and
the ten Forever files are missing here. Nothing had forked, in content or in bytes.

## Per-file minors

From the loop over `LibKa0s.xml`; every file not listed is at the same minor in both tags.

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `OptionsSaveBox.lua` | none | 1 |
| `WidgetsSaveBox.lua` | none | 1 |

## Test kit

Revision 84 in both tags; `diff -rq` of the two `testkit/` folders is empty.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0`, read by diffing `docs/api/Options/version-43...3.1.2-docs.md` with `version-44...3.1.2.1-docs.md`
(*What changed at this version: a text row is a save box*). `LibKa0s-Widgets-1.0` only gains members.

- **A `dialogControl = "EditBox"` row is a save box.** It stores on Enter, as before, or on its Save button, and unsaved
  text now outlives a refresh and a redraw. This addon has one such row shape, the *Custom text* box of `NS.TemplateRows`
  (`settings/OptionsSetup.lua:134`), on the Bars and Broker pages.
- **`d.get` answers a parent path with the table itself, quietly.** `NS.GetSetting` does (`settings/Schema.lua:217`,
  `libs/LibKa0s/Schema.lua:383`): no line is logged and the table is not copied.
- **`set` answers `true` or `false`.** The descriptor returns `NS.SetByPath` (`settings/OptionsSetup.lua:176`), which is
  `LibKa0s-Schema-1.0`'s `Set` and does.
- **`O.RestoreDefaults` and `O.RestoreAllDefaults` forget unsaved text themselves.** No host change.

## Blockers

One, with one right fix, made in the re-vendor commit: **a host calls `O.DropSaveDrafts()` when its profile is changed,
copied or reset** (the *Members* table of the new Options document). `reloadProfile` (`core/CharacterLedger.lua:180`) serves
all three callbacks. A copy or a reset keeps the same settings table, so unsaved text would otherwise come back over the
new values.

## Declarations

- **Icons:** kept. The save box draws `confirm`, which is declared. Each other declared name has a use in the addon, except
  `volume-high`, which the library draws (`libs/LibKa0s/OptionsMedia.lua:236`). No undeclared name was found.
- **Sounds:** `none.` kept.
- **Forever:** `no.` kept. No file calls a Forever member, and `tests/test_no_foreverdb.lua` holds that. The words found in
  `core/` and `defaults/` are comments. No TOC line names `LibKa0sForever.xml`.

## Suites that pin what moves

None pins a moved minor, and the harness reads its file list from `LibKa0s.xml`. `tests/test_surface_parity.lua` holds the
Options stub to the library's surface, so the stub gains the three new members.
