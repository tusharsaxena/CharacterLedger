# 02 - Findings: Ka0s Character Ledger, 2026-12-31, third run

## Coverage now

66 elements and knobs on WoW Forever: 41 with a control, 24 on the fixed-by-design register, 1 that cannot apply, none uncovered.

## Missing (SC)

None. The new Poisons row has both of its *Hide* boxes, as every other skill has.

## Misplaced (SL)

None. Poisons sits with Other skills, after Lockpicking, in the order the window draws them.

## Badly worded (SR)

None. The two new rows have the words of the other skills' rows.

- *Show unlearned skills* still says what it does: Poisons, like Lockpicking, is listed only once it is learned.
- *Skill-up alerts for* still says what it does: Poisons falls under *Weapons and Other only*.

## Upstream items

None new. UP-1 and UP-2 of 2026-12-30 are filed on LibKa0s.

## Side findings

- The last run's one, `SM-37`, is fixed in `17bde84`.
- Some line numbers in the register's *Where* column have moved by a few lines since the debug trace went in: modules/Window.lua:641 is now 669, modules/Alerts.lua:515 is now 538, and modules/Alerts.lua:165-241 now starts at 183. The values are right. Left for the documentation step.

## Taste notes

- *Other skills* on the Bars page says "Fill of the Other block's bars". **Leave**, as before.

## For another part

Nothing: all three parts ran.

## Carried forward

No decision is open. All sixteen of 2026-12-30 are ruled and applied.
