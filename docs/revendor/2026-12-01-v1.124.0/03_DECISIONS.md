# Decisions: LibKa0s v1.120.0 -> v1.124.0

Decided upfront, not by a per-candidate interview: the owner's rulings of 2026-12-01 and the lead's detail rulings in
Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md` (*Owner rulings*). No issue is filed for a
decline (owner rulings of 2026-11-06 and 2026-12-01); `plan-data/declined.tsv` lists no Character Ledger row.

| Candidate | Ruling | Decision | Item |
|---|---|---|---|
| shownwhen-all | Clear-win adoptions: the lead adopts every candidate both discovery passes rated `adopt` | adopted | RV124A-CL |
| tooltipblock-fonts-width | Clear-win adoptions (as above) | adopted | RV124A-CL |
| header-mark-badge | Header mark badges: **adopt** ItemSearch filter/sort/reset, LootHistory farm stopwatch, CharacterLedger band marks | adopted | HB-CL |
| tooltip-placeor | dropped by discovery (no win: the fallback chain stays, no growth need) | not offered | none |
| snapnearest | dropped by discovery (no `col` for merges; window drags) | not offered | none |

## Notes from implementing RV124A-CL

- **shownwhen-all.** Adopted as discovery described, with the `MODULES.OptionsSwitch >= 2` feature detect. Of the two
  choices discovery left for `hiddenUnder` (list the box, or drop its note), the note was reworded and the box is not
  listed: the Copy settings tooltip's "Copied even while ... Classic hides them" list already names it through *Bar
  text*, its preset picker's label, so the tooltip's words do not change. The Documented deviation row (options-ui-§16,
  options-ui-§22) is retired. SM-LOOK-14's recorded result is history and stays; SM-RV124A-CL-1 supersedes it.
- **tooltipblock-fonts-width.** Adopted with one role per surface, title or body, and side (`rowTitleLeft`,
  `rowBodyRight`, `ldbTitleLeft`, ...): a side may come in another font object (the skinned title line's right side is
  in the body face), and a role's object takes one face at a time. `MarkTip` / `onClear` replaces `ensureHooks`, and
  `block:MinWidth` replaces both `SetMinimumWidth` calls, so the Classic LDB tooltip's width is now reset. The optional
  `block:Hang` for the row tooltip's bar was **not** used: a hung region is hidden by the next frame's sweep, while the
  bar must go on the clear itself (FB-9), so `onClear` hides it. Without the major, no line is sized and the width is
  set plainly and reset by the tooltip's own hooks (`NS.Chrome`'s library-absent arm), as the repo degrades elsewhere.

## Notes from implementing HB-CL

- **Adopted** as the owner ruled: the detached band's dock, collapse, sort, filter and restore marks and the
  merged band's dock all and collapse all are `W.HeaderButtons` extras, built by `NS.Detached.BandMarks`
  with `texCoord` (`NS.Chrome.Crop`, the ink box out of `C.INK`, reversed for the attach marks), the
  restore mark `shown = false`, and `onLayout` handing the re-laid `hb.right` (the strip's own list, refilled
  in place) to the skin's `S.Header` again. `D.PlaceInward` and the bands' `NS.Chrome.HeaderMark` builds
  are retired, and the standalone-windows *Title-bar controls* Documented deviation row is removed.
- **Two paint paths, one look.** The window header's block headers, a merged section's sub-header and a
  row's fold are no HeaderButtons strip and keep `NS.Chrome.HeaderMark`. The shared painters
  (`B.PaintSort`, `B.PaintFilter`, `B.PaintRestore`, the chevron swaps) call `NS.Chrome.SetIcon`, `SetBadge`,
  `SetMarkShown` and `SetTip`, which take a library mark's arm (`SetArt`, `SetBadge`, `SetShownState`,
  `__tip`) and otherwise draw the host mark. Both read the same tokens and sizes: rest `icon.tint`, hot
  `text.link`, badge square in the same token (`icon.tint`, passed by name to both), 16 px, art 10 px in
  `win.bg`, unbadged art 12 px. `tests/test_hb_bands.lua` holds the main header's badged funnel and the
  band's to equal fills, tints and sizes, at rest and hot, and through a skin switch.
- **Feature detect.** `NS.Chrome.LibraryMarks(true)` takes the library strip only at
  `MODULES.WidgetsHeader >= 3`; with minor 2 winning LibStub, or no library, the band strip is this addon's
  fitted marks with the same state (`plainMarks`), as before.
- **One host touch on a library mark:** its art is snapped to the pixel grid (`NS.Chrome.Snap`, round 5's
  R5-5), which the library's art texture does not do and a band dropped anywhere needs. Texture, crop and
  size stay the library's.
