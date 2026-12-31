# 02 - Findings: Ka0s Character Ledger, 2026-12-31, second run

## Coverage now

66 elements and knobs on WoW Forever: 41 with a control, 24 on the fixed-by-design register, 1 that cannot apply, none uncovered.

## Missing (SC)

None. The simulator's new steps use its one step time, which is on the register.

## Misplaced (SL)

None. The tabs over a ceiling are the ones the owner ruled to keep (D-8).

## Badly worded (SR)

None. Checked on every drawn row: a tooltip, a default sentence, the order of the closing sentences, a "Needs ..." for a row its parent grays, a unit and a range on a number, 40 characters, the glossary's forms and the quoted places.

- The six labels over 40 characters are the *Hide ... in the LDB tooltip* names on the Rows page. The page draws them as eyes in a list, so the label is never drawn.
- A row grayed by *Link to Main window* has no closing sentence for it. The note under that box says it (settings/Bars.lua), as the inverse case in options-ui-§21 allows.
- options-ui-§36, new in this version: every text row is the plain box, and no settings page builds a save box. Met.

## Upstream items

None new. UP-1 and UP-2 of 2026-12-30 are filed on LibKa0s.

## Side findings

- *Show row tooltips* and *Show click hints* are read late when they are changed while the addon is off (modules/RowTooltip.lua:288). It is `SM-37` in `docs/audits/2026-12-31-3/02_DEVIATIONS.md`, already asked there, so it is not asked here.

## Taste notes

- *Other skills* on the Bars page says "Fill of the Other block's bars"; the block's title is *Other skills*. **Leave**: the label beside it has the full name.

## For another part

Nothing: all three parts ran.

## Carried forward

- N-1 of the last run is gone. "Press Enter to apply." left out a Save button the box no longer has.
- No decision is open. All sixteen of 2026-12-30 are ruled and applied.
