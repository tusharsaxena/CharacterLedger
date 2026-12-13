# 04 Execution plan

1. Copy both payloads whole from `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools`; run both diffs
   against the whole copy (content must be empty), roll `CLAUDE.md:43` to v1.132.0 and keep the icon and
   sound declarations, then run the tag's `tools/prune-icons.lua`.
2. Roll the two docs that name the vendored tag: `docs/testing.md:19` and `docs/module-map.md:119`.
3. B1: `tests/test_sample_names.lua` gains three `lk138` cases: a falsifiability case (live, under
   `T.guardRealName`, the summary line answers the sentinel, so the guard reaches `NS.Compat.PlayerName`),
   test mode's windows, journal and LDB tooltip under `T.assertNoRealName`, and a whole fishing trip under it.
4. The run's LibKa0s#135 rows for this addon (RV-CL step 5), in the same commit:
   - SR-SF-4: "&" to "and" in the three stat block short names and stats titles (enUS keys, `modules/Blocks.lua`),
     the suites and living docs that quote them. Saved paths key on block ids (`stats_base`, ...), never the label.
   - RM-SF-1: the trainer clause in `docs/scope.md:37-38`, the `settings/Trainers.lua:3` comment, and the same
     stale "the popup marks it" in `defaults/Trainers_Forever.lua:19`.
   - AT-SF-1: E4, E8 and E12 named with their cost reasons in `H.Timeline`'s doc block (`modules/Simulator.lua`).
   - RM-SF-2: already done (README `## Screenshots` at `README.md:28`; owner ruling: counts as done).
5. Regenerate `docs/test-cases.md`; move the README badge and `docs/testing.md:24` to the new count; add smoke
   rows SM-RV132-1..3.
6. Gate: `ka0s-bounded luacheck .` 0/0; `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` green,
   `tests/test_vendor_sync.lua` included; the seed tool's offline tests; the 1500-line cap.
7. One commit, subject `RV-CL: ...`.
