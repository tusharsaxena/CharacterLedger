# Summary: LibKa0s v1.124.1 -> v1.129.0

- **Tag:** v1.124.1 -> v1.129.0 (`1e8cca11`, pushed; tag object `a47890cf`). Base from the `CLAUDE.md` provenance
  line, agreeing with the last payload commit `0d63947`. No base correction owed; no span bundle (vendored and
  recorded tag lists match, 14 each).
- **Per-file minors:** 47 files moved or arrived (01_DELTA.md 3c), among them Core 21 / CorePixel 3, Widgets 32 /
  WidgetsHeader 4 / WidgetsDragPlace 3, Options 40 / OptionsWidgets 47, Slash 24, Sim 7 / SimPanel 12, DebugLog 24,
  TooltipBlock 2, Skin 19, and six new files (Recipes, RecipesForever, GatherNodes, Export, ExportWindow,
  IconBrowserLease). Kit.VERSION 68 -> 72. No `NEEDS_*` floor rises, no file removed, no cross-major skew.
- **Reached the addon for free (class A):** TooltipBlock's one font read per refill, the LKA-7 receiver rename (colon
  calls unchanged), the secret-number readers, and kit 72's cheaper `M.__fire` and `Kit.flushNotes`.
- **Contract blockers (3g):** none. The parity suite's two new lib-level members were mirrored on the library-absent
  stubs in the re-vendor commit.
- **Icons:** `LibKa0s icons:` kept (27 names); `LibKa0s sounds: none.` kept. The tag's prune put `media/icons/` back to
  its 30 tracked files and removed `media/sounds/`. No provenance split, no README credit change, no dead stub mirror.
- **Adopted:** `cdb5998` ISS-LK127, `TextRow{gapBelow}` under the Block order, Rows and Broker > Pins notes (4 -> 8 px,
  smoke SM-RV129-CL-1); `9d45c93` CL-9, the WidgetsHeader and OptionsSwitch minor guards dropped and the hand-stubbed
  case replaced by a real library-absent load.
- **Declined:** fifteen, each a row in Ka0sAddonsCommonTasks
  `docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/CharacterLedger.md` (03_DECISIONS.md); no GitHub issue, by the
  owner's ruling for this run.
- **Skipped or unreached:** none.
- **Gates:** after `4bc2b82`, tests 1214 passed / 0 failed / 1 skipped (1215); after `cdb5998` and `9d45c93`, 1217
  passed / 0 failed / 1 skipped (1218). Each time `ka0s-bounded luacheck .` 0 warnings / 0 errors (215, then 216
  files), `KA0S_KIT_CLIENT=forever` and the bare run (pinned to Forever) agree, seed tests 35 passed, and the
  1500-line cap holds (`test_layout_cap`).
- **Smoke:** SM-RV129-CL-1 is owed in the client; no Result is filled here.
