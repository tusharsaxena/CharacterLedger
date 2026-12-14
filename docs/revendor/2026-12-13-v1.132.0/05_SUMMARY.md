# 05 Summary

- **Tag:** LibKa0s v1.131.1 -> v1.132.0 (local tag `0c70eaf`, not yet on origin; pushed at the run's finalize).
  The base is the provenance line's tag, confirmed by the last payload commit `8f2e9da` and a clean payload
  diff against v1.131.1.
- **Minors:** SkinEUI 4 -> 5, WidgetsHeader 4 -> 5, WidgetsFramePick new at 1, OptionsTabs 18 -> 19,
  OptionsComposeMaster 2 -> 3, Perf 18 -> 19, Sim 8 -> 9; kit revision 74 -> 75. No cross-major skew.
- **Copy:** `diff -r --strip-trailing-cr` and `diff -rq` of the extract against `libs/LibKa0s` and
  `tests/_kit` both empty before the prune.
- **Span bundle:** `../2026-12-13-v1.131.1-v1.131.1/` (one tag, v1.131.1, vendored by `8f2e9da` with no bundle).
  **Base correction:** none owed (Step 0 reads `ok`).
- **Delivered on the copy (class A):** the perf capture's `client:` line and Forever identity; the Lock frame
  sentence and the EllesmereUI checkbox keys, neither of which reaches this addon.
- **Contract blockers:** none. No suite pinned a moved minor, the kit revision, a Perf context line count or
  the Lock frame sentence, and the harness loads the library through `LibKa0s.xml`, so the new file needed
  no host edit.
- **Icons:** `LibKa0s icons:` kept unchanged (27 names); `LibKa0s sounds: none.` kept. The prune removed the
  undeclared icons the whole-folder copy brought in and all 362 sound files. No provenance split, no README
  credit change, no dead stub mirror.
- **Adopted:** B1, LibKa0s#138's real-name check, as three `lk138` cases in `tests/test_sample_names.lua`. No
  `SampleYouAs` swap: nothing in test or sim draws the player's name (02).
- **Declined:** B2 minimize mark and `W.Fold` (not now), B3 frame picker (will-not-do for now), B4 muted tab
  (not now). Not filed: this run makes no GitHub writes, so they are handed to the run lead (03).
- **LibKa0s#135 rows** for this addon, in the same commit: SR-SF-4 done, RM-SF-1 done, AT-SF-1 done in code
  (its `state:triaged` issue for the release ANALYSIS is handed to the run lead), RM-SF-2 already done.
- **Unreached:** nothing.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 219 files; `KA0S_KIT_CLIENT=forever
  ka0s-bounded lua tests/run.lua` 1278 passed, 0 failed, 1 skipped (1279); the seed tool's offline tests 35
  passed. The commit is the one whose subject starts `RV-CL: `.
