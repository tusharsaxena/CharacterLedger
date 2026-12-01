# Summary: LibKa0s v1.120.0 -> v1.124.0

- **Tag:** v1.120.0 -> v1.124.0 (`d77d4858`). Base from the `CLAUDE.md` provenance line, agreeing with the last payload
  commit `6bdd800`. No base correction owed; no span bundle (vendored and recorded tag lists match, 12 each).
- **Per-file minors:** CorePixel 1->2, Tooltip 1->2, Widgets 30->31, WidgetsDragHandle 17->18, WidgetsHeader 2->3,
  DebugLogDiagnostics 13->15, Options 38->39, OptionsTabs 17->18, OptionsSwitch 1->2, IconBrowser 2->3; new
  TooltipBlock (1), Feed (3) with FeedModel, FeedRow, FeedRowFit, FeedInput and FeedPreview, WidgetsDragPlace (1) and
  OptionsIconChooser (1). Kit.VERSION 67->68. No `NEEDS_*` floor rises; no cross-major skew.
- **Contract blockers (3g):** none. No `__Attach*` sites; every moved major's CHANGELOG entry says nothing owed.
- **Re-vendor blockers fixed in this commit:** the kit 68 suite entry `test_toc_paths` in `tests/run.lua`; the five
  Options 39 instance members (`IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp`,
  `IconChooserIsStoodDown`) added to the Options case's live-only ignore list in `tests/test_surface_parity.lua`; the
  provenance line, and `docs/module-map.md:118`, rolled to v1.124.0. TOC comment paths already resolve.
- **Icons:** `LibKa0s icons:` line kept unchanged (27 names); `LibKa0s sounds: none.` kept. The tag's prune kept 30
  icon files and removed the undeclared icons and every sound. No provenance split, no README credit change, no dead
  stub mirror.
- **Adopted / declined:** not decided here. Candidates and adoptions are the run's milestone M2, which the owner ruled
  upfront (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`). M2 adds `02_CANDIDATES.md`,
  `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this bundle.
- **Gates:** `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded) 1191 passed / 0 failed / 1 skipped (1192);
  `ka0s-bounded luacheck .` 0 warnings / 0 errors in 211 files; seed tests 35 passed; the 1500-line cap holds
  (`test_layout_cap`).
