# Test and sim mode re-look, 2026-12-31, second run: the fix list

IDs are this bundle's. Its commit starts `TS5-<n>`, and its smoke row goes on from SM-TS-25. Forever, the one client.

## P1: wrong or unsafe

None.

## P2: a player-visible gap

| ID | Gap | Cells | Kind | Files | Test (red without the fix) | Smoke |
|---|---|---|---|---|---|---|
| TS-1 | **No sample character is a Rogue,** so test mode's Alts tab never lists Poisons, new in this release, or Lockpicking, and never shows a rank beside other classes' dashes. | P2 | data | `defaults/Preview_Forever.lua`, `modules/Preview.lua`, `locales/enUS.lua` | `testsim 12-31b TS-1`: Other lists Defense, Lockpicking, Poisons and Riding; the Rogue reads 96/140 and 120/140, the Hunter a dash | SM-TS-26 |

## P3: depth

None.

## Left for later, with the reason

| ID | Gap | Why it is left |
|---|---|---|
| TS-2 | **P2. A session's Character Stats window draws the player's own stats,** open since `docs/test-sim/2026-12-14/`. Its question keeps that id, `SIM:2026-12-14:TS-9`. | The owner answered `leave` for this release. Nothing about it has changed: `docs/test-sim/2026-12-31/03_FIX_LIST.md`, TS-5, still says what it would take. It is not asked again. |

## Trade-offs

- **A fifth character, not a held state.** Five columns fit the Journal's smallest size (six do), so the Rogue needs no
  `/cl test` word of its own.
- **The person comes from the library's crowd.** Its five named people hold no Rogue. The crowd is seeded, so it is the
  same person every time, and the case goes red if a library release changes that person's class.
- **The Skills window still cannot show a Poisons row in test mode.** That takes a Rogue as the sample character
  itself. The row is drawn by the same code as Defense's, so a second main character is not worth it.
- **SM-TEST-12 lists the characters by name,** so it now names the Rogue. It had no result recorded.

## Side findings

None new.

## Upstream items

None.
