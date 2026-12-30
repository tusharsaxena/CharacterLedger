Delta: LibKa0s v1.149.0 -> v1.150.0

Taken by the pre-release chain, step `libka0s`, on `feat/2026-12-30-pre-release`.

## Base

- `grep -n '[Bb]undles' CLAUDE.md` names v1.149.0.
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` is `74f45d8`, and `git show 74f45d8:CLAUDE.md` names v1.149.0 too.
- The newest bundle, `2026-12-29-v1.149.0`, states base v1.148.0, and `74f45d8^` carried v1.148.0. No correction is owed.
- The vendored and recorded tag lists hold 36 tags each and match, so no span bundle is owed.

## Payload before the copy

`diff -rq` of `git archive v1.149.0` against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons and sounds and
the ten Forever files are missing here. Nothing had forked, in content or in bytes.

## Per-file minors

Every file `LibKa0s.xml` lists is at the same minor in both tags. `git diff --stat v1.149.0 v1.150.0 -- LibKa0s` names one
file.

| File | Old | New | Here |
|---|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 | Pruned under `forever: no` |

## Test kit

Revision 83 to 84. `degradation.lua` holds a ForeverDB stub's `RecipeTaught` to nil. This addon has no such stub. Both
payloads move in one commit.

## Contract changes under the majors this addon looks up

None. No major this addon looks up moved a minor.

## Blockers

None.

## Declarations

- **Icons:** kept. Each declared name has a use in the addon, except `volume-high`, which the library draws
  (`libs/LibKa0s/OptionsMedia.lua:236`). No undeclared name was found.
- **Sounds:** `none.` kept.
- **Forever:** `no.` kept. `core/`, `modules/` and `settings/` read no Forever member, and `tests/test_no_foreverdb.lua`
  holds that. No TOC line names `LibKa0sForever.xml`.

## Suites that pin what moves

None: no suite pins the kit revision or a moved minor.
