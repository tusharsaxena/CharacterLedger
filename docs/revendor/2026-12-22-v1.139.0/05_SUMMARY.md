# 05 Summary: LibKa0s v1.138.0 -> v1.139.0

- **Tag:** v1.138.0 -> v1.139.0 (local tag, not pushed); base from the provenance line (`CLAUDE.md:44`),
  agreeing with the last payload commit `bd6c4ee`. Eight files moved or added (table in `01_DELTA.md`),
  one new payload file (`ExportChat.lua`), no new major; kit revision 81 unchanged.
- **Span bundle:** none owed. **Base correction:** none (Step 0 `ok`).
- **Delivered (class A):** tooltip role fonts kept under another addon's `OnShow` re-font; the window's
  VirtualBand never redrawn inside its own pass.
- **Blockers (fixed in the re-vendor commit):** the Options degraded stub gains `KeepOwn` and `KeepDefer`
  (surface parity); four `bytes` ceilings in `tests/perf_budgets.lua` re-pinned (`open_currencies`,
  `open_statistics`, `windowFold`, `treeFold`: +1392 / +1392 / +144 / +144 bytes, bisected to
  WidgetsVirtualBand minor 2 alone).
- **Declarations:** icons unchanged (29 names), sounds `none.`, forever `no.`; the prune removed the
  whole-folder extras again (5810 icons, 362 sounds, 7 Forever files), so `media/` is unchanged against
  the previous commit; the TOC does not list `LibKa0sForever.xml`. No README credit change; no provenance
  split; no dead stub mirror.
- **Adopted:** none in this commit; B1 and B2 are "adopt: this run" (FU-CL-BOX).
- **Declined:** none filed (no GitHub writes in this run); B3, B4 and C2 deferred, out of scope.
- **Gates after the copy and the fixes (KA0S_KIT_CLIENT=forever):** 1429 passed, 0 failed, 1 skipped
  (1430); luacheck 0 / 0 in 238 files; `tests/perf.lua` exit 0 (62 checks, 0 over). Before the fixes:
  1 failed (the parity case) and 4 perf checks over.
