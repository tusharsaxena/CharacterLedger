# 04 Execution plan

No candidate was adopted (03), so Step 7 has no work. The plan is the re-vendor commit alone:

1. Copy both payloads whole from `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools`. Run both
   diffs against the whole copy (content must be empty), then run the tag's `tools/prune-icons.lua`
   against the kept `LibKa0s icons:` and `LibKa0s sounds: none.` declarations.
2. Roll `CLAUDE.md:43` to v1.130.1, and update the two docs that name the vendored tag or kit revision:
   `docs/testing.md:18-19` (revision 74, v1.130.1) and `docs/module-map.md:119` (v1.130.1).
3. Gate: `ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua`, bare and under
   `KA0S_KIT_CLIENT=forever`, green, `tests/test_vendor_sync.lua` included; the seed tool's offline
   tests; the 1500-line cap; the test count against `docs/test-cases.md` and the README badge.
4. One commit, subject starting `SF-RV: `, carrying the kit payload, the provenance line, the two doc
   lines and this bundle's 01-04. `05_SUMMARY.md` follows in its own commit, naming the re-vendor commit.

No characterization test is owed. No addon code moves, and the only payload that changes is the kit's
runner script, which `tests/run.lua` does not execute.
