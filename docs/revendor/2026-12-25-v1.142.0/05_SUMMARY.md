# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0, base from the CLAUDE.md provenance line; kit revision 81 unchanged. Moved: Callout
  8 -> 9, CalloutSettings 7 -> 8, WaypointArrow 5 -> 6, WaypointArrowSettings 3 -> 4, Toast 5 -> 6, Feed 5 -> 6,
  FeedModel 9 -> 10, FeedInput 3 -> 4. No cross-major skew, no span bundle, no base correction.
- **Declarations:** `LibKa0s icons:`, `LibKa0s sounds: none.` and `LibKa0s forever: no.` kept. The prune removed what
  the copy brought back (the undeclared icons; sounds: 362 files; forever: the 7 Forever-only files plus
  `LibKa0sForever.xml`). The TOC carries no `LibKa0sForever.xml` line, unchanged. Net payload change after the
  prunes: the eight moved files. No README credit change (Open Iconic and Phosphor still ship), no dead stub mirror,
  no provenance split, no refresh file.
- **Delivered free (class A):** none visible; the consumed majors draw as before until a host names the new settings.
- **Blockers:** one. Toast 6's new `SetAlpha` made the kit's stub parity test red; `A.ToastStub`
  (`modules/Alerts.lua`) gains a no-op `SetAlpha` in the re-vendor commit.
- **Adopted / declined:** none adopted (payload-only run). Deferred to the next settings coverage pass: Arrow opacity
  (WaypointArrow 6 `alpha`) and toast opacity and sound channel (Toast 6 `alpha`, `channel`). No issue filed.
- **Gate:** `lua tests/run.lua` 1438 passed / 0 failed / 1 skipped (1439), the same with `KA0S_KIT_CLIENT=forever`;
  `luacheck .` 0 warnings / 0 errors in 239 files; `lua tests/perf.lua` exit 0. Test count unchanged, so
  `docs/test-cases.md` and the README badge stay in step.
