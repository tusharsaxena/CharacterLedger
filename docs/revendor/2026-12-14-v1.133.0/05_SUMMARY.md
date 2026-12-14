# 05 Summary: LibKa0s v1.132.0 -> v1.133.0

- **Tag:** v1.132.0 -> v1.133.0 (local tag, commit `07813e50`); base from the provenance line (`CLAUDE.md:43`),
  agreeing with the last payload commit `4f7f3b9`. Minors: DebugLogWindow 5 -> 6; kit revision 75 unchanged.
- **Span bundle:** none owed. **Base correction:** none (Step 0 `ok`).
- **Delivered (class A):** the debug console's stock minimize mark and fold (LK-139, ruling D9). Smoke SM-RV133-1.
- **Blockers (fixed in the commit):** the console mark's `minimise` / `expand` art, now declared. No suite here pinned
  the console offsets, its title-bar order or `MODULES.DebugLogWindow`, so nothing needed re-pinning.
- **Icons:** 27 -> 29 names (`expand`, `minimise`, Open Iconic, already credited). The prune removed every
  undeclared icon and all 362 sound files. The catalog key's spelling is waived for `CLAUDE.md` in the new
  `tests/prose_waivers.lua`. No provenance split, no README change, no dead stub mirror.
- **Adopted:** nothing from this tag; the window adoption is MIN-CL.
- **Gates:** before the copy, Forever 1305 passed / 0 failed / 1 skipped, luacheck 0/0 in 226 files. After the copy
  and the fixes: see the RV133-CL commit message.
