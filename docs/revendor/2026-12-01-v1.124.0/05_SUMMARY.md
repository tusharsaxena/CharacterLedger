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
- **Adopted / declined:** decided upfront by the owner's and the lead's rulings of 2026-12-01 (Ka0sAddonsCommonTasks
  `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`), not by an interview; see `02_CANDIDATES.md`,
  `03_DECISIONS.md` and `04_EXECUTION_PLAN.md`. Adopted: shownwhen-all and tooltipblock-fonts-width (`RV124A-CL`, the
  clear-win ruling) and header-mark-badge (`HB-CL`, the owner's Header mark badges ruling). Nothing declined; two
  surfaces dropped by discovery as no win (tooltip-placeor, snapnearest). No issue filed.
- **RV124A-CL:** the LDB tab's *Custom text* box takes `shownWhen = { all = { preset Custom, style Main window } }`
  (OptionsSwitch minor 2, feature-detected), retiring the options-ui-§16/§22 Documented deviation. Tooltips > Font size
  and the least width on the shared GameTooltip go through a LibKa0s-TooltipBlock-1.0 block (`NS.Chrome.TipBlock`,
  `TooltipFontSize`, `TipWidth`, `MarkTip`): role fonts in place of an explicit `SetFont`, each line's font object and
  the width put back on the clear (the Classic LDB tooltip's width was never reset), and `ensureHooks` replaced by the
  block's mark. New suite `tests/test_tooltip_fonts.lua` (8 cases); the two SetFont-mock cases of
  `tests/test_bars_sizes.lua` retired. Gate: 1197 passed / 0 failed / 1 skipped (1198); luacheck 0/0 in 212 files;
  seed tests 35 passed. Smoke SM-RV124A-CL-1..4 owed.
- **HB-CL:** the detached block's band and the merged window's band are LibKa0s `W.HeaderButtons` extras
  (WidgetsHeader 3, LibKa0s#114, feature-detected) built by `NS.Detached.BandMarks`: `texCoord` crops (`NS.Chrome.Crop`),
  `SetBadge` for the filter, `SetArt` for the chevron and sort swaps, `SetShownState` for the restore mark, `onLayout`
  for the skin's `S.Header`. `D.PlaceInward` and the standalone-windows *Title-bar controls* Documented deviation row are
  retired. New suite `tests/test_hb_bands.lua`. Smoke SM-HB-CL-1..5 owed.
- **Gates at the end of M2 (as measured by SD124-CL, 2026-12-02):** `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded)
  1205 passed / 0 failed / 1 skipped (1206); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 213 files; seed tests
  35 passed; the 1500-line cap holds.
- **Gates (RV124-CL, the re-vendor):** `KA0S_KIT_CLIENT=forever lua tests/run.lua` (bounded) 1191 passed / 0 failed / 1 skipped (1192);
  `ka0s-bounded luacheck .` 0 warnings / 0 errors in 211 files; seed tests 35 passed; the 1500-line cap holds
  (`test_layout_cap`).
