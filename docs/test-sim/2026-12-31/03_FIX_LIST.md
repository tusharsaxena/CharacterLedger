# Test and sim mode re-look, 2026-12-31: the fix list

IDs are this bundle's. Its commit starts `TS4-<n>`, so it does not collide with earlier runs' subjects, and its smoke
rows go on from SM-TS-22. Every row applies to **Forever**, the one client.

## P1: wrong or unsafe

None.

## P2: a player-visible gap

| ID | Gap | Cells | Kind | Files | Test (red without the fix) | Smoke |
|---|---|---|---|---|---|---|
| TS-1 | **No level-up in the trip,** so a weapon never falls behind a raised cap while the player watches (E4; `SIM:2026-12-09:TS-17`). | E4 | step | `modules/Simulator.lua`, `locales/enUS_Windows.lua` | `testsim 12-31 TS-1`: Bows and Daggers toast, Guns does not, caps read 115, and a live level-10 character's cap is 50 before and after | SM-TS-23 |
| TS-2 | **No skill is trained in the trip** (E8; same origin). | E8 | step | same | `testsim 12-31 TS-2`: Fist Weapons goes from not learned to 1/115, with no Log row | SM-TS-24 |
| TS-3 | **No statistic changes in the trip** (E12; same origin). | E12 | step | same | `testsim 12-31 TS-3`: Total kills reads 1841 in the open window; shut, no handler runs | SM-TS-25 |

## P3: depth

| ID | Gap | Cells | Kind | Files | Test | Smoke |
|---|---|---|---|---|---|---|
| TS-4 | The new toast rows are pinned on hand-built toasts only, never on the sample's or the trip's. | N2, N3 | suite | `tests/test_testsim.lua` | `testsim 12-31 TS-4`. It passes at once, because the feature works; it was seen red with `A.Refresh` emptied | SET-2 and SET-3 already read it |

## Left for later, with the reason

| ID | Gap | Why it is left | What it would take |
|---|---|---|---|
| TS-5 | **P2. A session's Character Stats window draws the player's own stats,** not the sample's, beside a level-22 summary. Open since `docs/test-sim/2026-12-14/` as TS-9; its question keeps that id, `SIM:2026-12-14:TS-9`. | Not a data fix: `modules/StatData.lua` reads the client's stat functions directly, and a simulator may answer only what goes through `NS.Compat` (preview-mode). | Send its 20 other stat reads through `NS.Compat`, as the speed already goes, give the session the sample's stats, and turn back the 2026-12-14 rule that explains a session's stats as live. Medium, on a path that also runs in combat. |

## Trade-offs

- **Where the steps go.** After Cooking's cap and before the reputation, so SM-PRE-3, passed on "its last three steps",
  still reads true. The trip is 9 seconds longer.
- **The level-up does not use SkillData's own handler.** That handler remembers the event's level until the UI
  reloads. A simulated 23 would then raise a lower character's weapon caps after the stop. The step asks for the same
  two scans instead, and the session answers the new level.
- **The statistic is quiet unless its category shows.** That is how the live addon reads it (`CRITERIA_UPDATE` is
  heard only while something shows or pins a statistic), so the step does not open the window itself.
- **Three more rows in the step panel** put `simStart` and `simStop` over their budgets. Both ceilings are pinned
  again from measured figures, with the cause beside them.

## Side findings

None new.

## Upstream items

None.
