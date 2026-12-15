# 05 Summary: LibKa0s v1.133.0 -> v1.134.0

- **Tag:** v1.133.0 -> v1.134.0 (local tag, commit `a7d4b3a8`); base from the provenance line (`CLAUDE.md:43`),
  agreeing with the last payload commit `c7811dc`. Eleven minors moved, one file added (`WidgetsFade.lua`); kit
  revision 75 -> 76.
- **Span bundle:** none owed. **Base correction:** none (Step 0 `ok`).
- **Delivered (class A):** the library's own windows fade (SM-FF-1).
- **Blockers:** one, fixed in the FF-1 commit: the degraded Options stub gains `FadeRows` (surface parity). The library windows' logical `IsShown` answers were read at each host site (01, 3g).
- **Icons:** unchanged, 29 names; the prune removed every undeclared icon and all 362 sound files.
- **Adopted:** the fade (FF-2) and the fold's marker (FF-3), per the run plan.
- **Gates:** before the copy, Forever 1338 passed / 0 failed / 1 skipped, luacheck 0/0 in 229 files. After the copy:
  see the FF-1 commit message.
