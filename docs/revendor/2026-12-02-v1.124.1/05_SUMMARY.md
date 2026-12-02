# Summary: LibKa0s v1.124.0 -> v1.124.1

- **Tag:** v1.124.0 -> v1.124.1 (`2189d2e0`, pushed). Base from the `CLAUDE.md` provenance line, agreeing with the last
  payload commit `bddbc8b`. No base correction owed; no span bundle (vendored and recorded tag lists match, 13 each).
- **Per-file minors:** WidgetsDragPlace 1->2, Feed 3->4, FeedModel 5->6, FeedRow 4->5, FeedRowFit 1->2, FeedInput 2->3,
  FeedPreview 1->2, Callout 6->7 (Widgets key 31.4.7.18.3.8.8.7.3.2.2, Feed key 4.6.5.2.3.2, Callout key 7.1.1.6).
  Kit.VERSION stays 68. No file added or removed, no `NEEDS_*` floor rises, no cross-major skew.
- **Reached the addon for free (class A):** every private `finite` number reader in those files now asks
  `issecretvalue` before it compares, so a secret number reads as "does not read" instead of raising "attempt to
  compare ... a secret number value". This addon consumes Widgets, Feed and Callout, so the fix lands on the copy.
- **Contract blockers (3g):** none. No member changes (CHANGELOG v1.124.1); no `__Attach*` sites.
- **Candidates:** none. The release adds no surface, so `02_CANDIDATES.md`, `03_DECISIONS.md` and
  `04_EXECUTION_PLAN.md` are not written. Nothing adopted, nothing declined, no issue filed.
- **Icons:** `LibKa0s icons:` line kept unchanged (27 names); `LibKa0s sounds: none.` kept. The tag's prune removed the
  undeclared icons and every sound the whole-folder copy brought back. No provenance split, no README credit change, no
  dead stub mirror.
- **Re-pins:** no suite pins a moved minor or version key. Doc lines rolled to v1.124.1: `CLAUDE.md:43`,
  `docs/module-map.md:118`, `docs/testing.md:19`. Test totals unchanged, so `docs/test-cases.md` and the README badge
  stay.
- **Gates (RV1241-CL):** `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded) 1205 passed / 0 failed / 1 skipped (1206);
  `ka0s-bounded luacheck .` 0 warnings / 0 errors in 213 files; seed tests 35 passed; the 1500-line cap holds
  (`test_layout_cap`).
- **Smoke:** the owner's in-client checks are owed; none is marked passed here.
