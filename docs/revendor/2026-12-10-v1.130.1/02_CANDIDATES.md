# 02 Candidates

Sources, read in the order Step 5 names them, over `v1.130.0..v1.130.1` (the base from 01):

- `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1`: `97540632` (the v1.130.0 merge), `67f4cb8f`
  (kit revision 74), `8fbfb952` (v1.130.1), `0fb3ee3e` (its release record).
- The `CHANGELOG.md` block `## v1.130.1 — 2026-12-10` (LibKa0s `CHANGELOG.md:13-29` at v1.130.1). Line 17:
  "every file at its v1.130.0 minor, and the test kit at revision **74**. No payload file changes, no
  major is new, and no `NEEDS_*` floor rises."
- `Since` markers in `docs/api/<Major>/`: none to read, because no major moved a minor (01, 3c). The one
  API document new in the range is `docs/api/testkit/version-74-docs.md`, whose `:19-21` says no public
  member moves.

## Class A: delivered on the copy

| Item | Evidence | What it does here |
|---|---|---|
| A1. The runner's perf suite reads rows wider than five columns (kit revision 74, KC-AT-1) | LibKa0s `CHANGELOG.md:21` at v1.130.1; `docs/api/testkit/version-74-docs.md:36-49` | Nothing visible. `tests/perf.lua:185-187` prints five columns, which revision 74 counts and tables byte for byte as revision 73 did (`version-74-docs.md:40,48-49`). The fix arrives only so the kit matches the tag and a future sixth column would be read. |

## Class B: host change required

None. The range adds no descriptor field, public surface, row type or seam.

## Class C: whole-module adoption

None new. No major is new in the range (`CHANGELOG.md:17`), and 3e's consumption map is the one
v1.130.0 recorded, so this range changes no premise behind an earlier decline.

## Blockers

None (01, 3g).

**Candidates offered: 0.**
