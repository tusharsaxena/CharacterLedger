# Execution plan: LibKa0s v1.124.1 -> v1.129.0

One commit per item, each behind the gate (`ka0s-bounded luacheck .` 0/0; `KA0S_KIT_CLIENT=forever ka0s-bounded lua
tests/run.lua` green, the bare run pinned to Forever by `tests/client_pin.lua`; the seed tool's tests; the 1500-line
cap).

## RV-CharacterLedger: the re-vendor (`4bc2b82`)

Both payloads, the provenance line, the kept icon declaration and the prune, the two library-absent stub members
(`SkinNoticeArm`, `PerfHeldLine`) the parity suite asked for, and the doc version lines. Proof: `test_vendor_sync`
and `test_surface_parity` green.

## B1, ISS-LK127: `TextRow{gapBelow}` (`cdb5998`)

- Files: `settings/Layout.lua`, `settings/Rows.lua`, `settings/BrokerPins.lua`; `tests/test_note_gaps.lua` (new,
  declared in `tests/run.lua`).
- Characterization first: per page, the child after the note is a library spacer (`H.__isSpacer`) of height
  `H.ROW_VSPACER`, the child after it is not a second spacer, and `Kit.flushNotes(ctx.scroll)` is empty. Seen red on
  all three pages (expected 8, got 4) before the change.
- Docs: `docs/settings-panel.md`, smoke SM-RV129-CL-1 (Result blank), the case list and the badge (1214 -> 1217).

## B2, CL-9: the minor guards (`9d45c93`)

- Files: `modules/Chrome.lua` (`C.LibraryMarks()`, the `stateMarks` field gone), `modules/Detached.lua`,
  `settings/Bars.lua` (`hasAllForm` gone, the `all` form always), `tests/test_hb_bands.lua`, `docs/module-map.md`.
- Characterization first: a real library-absent load through `tests/degraded_env.lua` builds the band from this
  addon's marks (glyph fallback, hidden restore mark, the strip order); green before and after. Then the case that set
  `Widgets.MODULES.WidgetsHeader = 2` by hand was removed. No player-visible change, so no smoke row.
