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
