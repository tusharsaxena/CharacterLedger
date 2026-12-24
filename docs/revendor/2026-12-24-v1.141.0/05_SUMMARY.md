# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0, base from the CLAUDE.md provenance line; kit revision 81 unchanged. Moved:
  ForeverDB 10 -> 11 and new `ForeverDBSpots.lua` (SPOTS_MINOR 1), both Forever-only. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons:`, `LibKa0s sounds: none.` and `LibKa0s forever: no.` kept. The prune removed what
  the copy brought back (sounds: 362 files; forever: the 8 files the tag's `LibKa0sForever.xml` names, plus the XML).
  The TOC carries no `LibKa0sForever.xml` line, unchanged. Net payload change after the prunes: none. No README credit
  change, no dead stub mirror, no provenance split, no refresh file.
- **Delivered free (class A):** none.
- **Blockers:** none.
- **Adopted / declined:** none. ForeverDB (class C) is a settled decline (`tests/test_no_foreverdb.lua`); no issue
  filed.
- **Gate:** `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1438 passed / 0 failed / 1 skipped (1439), the same with
  `--jobs auto` (16 shards); `luacheck .` 0 warnings / 0 errors in 239 files; `pytest tools/seeds` 40 passed;
  `lua tests/perf.lua` exit 0; largest non-vendored file 1,493 lines (`modules/Journal.lua`). Test count unchanged, so
  `docs/test-cases.md` and the README badge stay in step.
