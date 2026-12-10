# 04 Execution plan

No candidate was adopted (03), so Step 7 has no work. The plan is the re-vendor commit alone:

1. Copy both payloads whole from `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools`. Run both
   diffs against the whole copy (content must be empty), then run the tag's `tools/prune-icons.lua`
   against the kept `LibKa0s icons:` and `LibKa0s sounds: none.` declarations.
2. Roll `CLAUDE.md:43` to v1.131.0, and the two docs that name the vendored tag: `docs/testing.md:19` and
   `docs/module-map.md:119`.
3. Pin the run's skin picker ruling on the host side: `tests/test_skinsetup.lua` gains a case that opens
   the first-run picker on a profile with no stored skin, fires the close control, and asserts the worn
   and chosen skin is `Skin:DefaultSkin()` (WoW Forever) and the picker is marked seen. It is a
   characterization test: it passes under OptionsSkinPicker 12 as well, because this host's `get` already
   answers the default. Regenerate `docs/test-cases.md`, and move the README badge and
   `docs/testing.md:24` to the new count.
4. Gate: `ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` (Forever, pinned) green,
   `tests/test_vendor_sync.lua` included; the seed tool's offline tests; the 1500-line cap.
5. One commit, subject `PF-RV-CL: re-vendor LibKa0s v1.131.0`, carrying the payload, the provenance line,
   the doc lines, the test and this bundle.
