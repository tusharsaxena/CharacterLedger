# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. No span bundle and no base correction. The tag is local to `../LibKa0s`.
- **Moved:** `Options.lua` 43 to 44, `OptionsWidgets.lua` 49 to 50; `OptionsSaveBox.lua` 1 and `WidgetsSaveBox.lua` 1 are
  new. The test kit stays at 84.
- **Delivered free:** the *Custom text* boxes on the Bars and Broker pages show whether their text is stored, and a redraw
  no longer wipes what is being typed.
- **Contract blockers:** one, `O.DropSaveDrafts()` on a profile change, copy and reset. Fixed in `reloadProfile`
  (`core/CharacterLedger.lua`), with a case in `tests/test_template_rows.lua` that was red without it.
- **Stub:** `SaveBox`, `SaveBoxState` and `DropSaveDrafts` join the Options stub (`tests/test_surface_parity.lua`).
- **Icons:** the line is kept, 29 declared. The prune kept 32 files and removed 5810, the undeclared icons.
- **Sounds:** `none.` kept, and 362 files removed.
- **Forever:** `no.` kept. Pruned: `LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
  `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `ForeverDBSources.lua`, `Recipes.lua`, `RecipesForever.lua` and
  `GatherNodes.lua`. No TOC line changed.
- **README credits:** unchanged. No dead stub mirror.
- **Adopted, declined, unreached:** none asked. There is no `04_EXECUTION_PLAN.md`, because there was nothing to plan.
- **Smoke:** SM-SAVE-1, new, its Result blank.
- **Gate at the first run:** one case red, and red before this re-vendor too: `test_sample_names.lua` reads the word
  "Mockups" in `docs/settings/2026-12-30/03_PROPOSAL.md:31` as a sample name. Every other case passed, the vendor-sync
  cases included.
