# 05 Summary

**LibKa0s v1.130.0 -> v1.130.1**. The base comes from `CLAUDE.md`'s provenance line and matches the last
payload commit, `7a7a909`. The kit moves from revision 73 to 74. Re-vendored in `016ed72` from the pushed
tag (`0fb3ee3`). The run was unattended, and the run lead decided for the owner (03).

## Minors

None moved. All 113 files in the tag's `LibKa0s.xml` carry their v1.130.0 minor. No file is new or
removed, there is no cross-major skew, and `libs/LibKa0s/` is byte-for-byte what it was. The kit's
`run-automated-tests.sh`, `framework.lua` (`Kit.VERSION` 74) and `README.md` are the only payload
changes.

## Span bundle and base correction

None. 3h found every vendored tag recorded, and Step 0 read `ok` for this addon.

## Delivered on the copy (class A)

A1: the runner's perf suite counts and tables scenario rows wider than five columns (kit revision 74,
KC-AT-1). `tests/perf.lua` prints five columns, which render exactly as before.

## Contract blocker

None. No major moved, and the kit document says no public member moves (`version-74-docs.md:19-21`).

## Icons, credits, stubs

`LibKa0s icons:` (27 names) and `LibKa0s sounds: none.` were kept unchanged. The prune kept 30 files and
removed 5812 copied-in icon files (202 Open Iconic, 1430 Phosphor, 4180 Game-icons). It also removed
362 sound files. None of those files were tracked, so the shipped set is the same as before. There was
no provenance split, no README credit change (no `gi:` icon ships) and no dead stub mirror.

## Adopted, declined, unreached

Nothing adopted, nothing declined, so no issue was filed, and nothing was left unreached. 02 offered no
candidate.

## Gates

Before `016ed72`: `ka0s-bounded luacheck .` gave 0 warnings / 0 errors in 218 files (`.luacheckrc`
excludes `libs/` and `tests/_kit/`; this run changes no addon Lua).
`ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` each gave
1258 passed, 0 failed, 1 skipped, and `tests/test_vendor_sync.lua`'s three cases passed.
`python3 -m pytest -q -p no:cacheprovider tools/seeds` gave 35 passed. The test count did not change
(1258, matching `docs/test-cases.md` and the README badge). No file outside `libs/` and `tests/_kit/` is
over 1500 lines.
