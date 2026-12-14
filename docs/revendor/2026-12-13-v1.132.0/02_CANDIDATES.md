# 02 Candidates

Sources, read in the order Step 5 names them, over `v1.131.1..v1.132.0` (the base from 01):

- `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`: the ten commits listed in 01.
- The `CHANGELOG.md` block `## v1.132.0 — 2026-12-13` (LibKa0s `CHANGELOG.md:1-62` at v1.132.0), each section
  ending in a "What a consumer owes" line (`:11`, `:18`, `:26`, `:32`, `:38`, `:44`, `:50`).
- `Since` markers in the new documents: `docs/api/Sim/version-9.3.13.7-docs.md` (`SAMPLE_YOU`, `SampleYou`,
  `SampleYouAs`), `docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md` (`spec.minimize`, `Fold`, the
  frame-pick members), the Options document for key `41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2`
  (`muted`), `docs/api/Perf/version-19.1.1.14-docs.md` (`context.client`) and `docs/api/testkit/version-75-docs.md`
  (`guardRealName`, `assertNoRealName`, `REAL_NAME`).

## Class A: delivered on the copy

| Item | Evidence | What it does here |
|---|---|---|
| A1. A perf capture names its client, and on Forever the whole player (LK-136, Perf 19) | `CHANGELOG.md:24-26` | `/cl perf` captures record `client = "forever"`; the report opens with `client:    WoW Forever (<interface>)` and its `who:` line carries the two-word name and the ruleset realm. Smoke SM-RV132-3. |
| A2. The Lock frame preview sentence (LK-135, OptionsComposeMaster 3) | `CHANGELOG.md:36-38` | Nothing here: this addon composes no `lockIsPreview` row (01, 3g). |
| A3. EllesmereUI checkbox inset (LK-EUI, SkinEUI 5) | `CHANGELOG.md:48-50` | Nothing here: a Forever-only addon, and EllesmereUI is Retail. |
| A4. Kit revision 75's real-name check (LK-138) | `CHANGELOG.md:16` | The suite can now prove test and sim never draw the player's name; adopted as tests, see B1. |

## Class B: host change required

| Item | Evidence | Files | Recommendation | Blast radius |
|---|---|---|---|---|
| B1. The sample "you" and the real-name check (LK-138, Sim 9 + kit 75) | `CHANGELOG.md:15-18`; the item spec RV-CL step 4 | `tests/test_sample_names.lua` | **Adopt the check; no swap.** The roster grep (`UnitName("player")`, `UnitFullName`, `GetRealmName`, `GetNormalizedRealmName`, `CharacterKey`, `RealmKey`) finds one name read outside `libs/` and `tests/_kit/`: `Compat.PlayerName()` (`core/Compat.lua:388-391`), read live by `NS.Preview.Character()` (`modules/Preview.lua:316-317`). Test mode draws the fixture's sample character instead (`P.Character()` returns `data.character`, `modules/Preview.lua:310-313`, named from `Sim.Sample("forever")` row 1 by `P.SampleCharacter`, `:70-79`), and the simulator's world takes that name too (`H.NewWorld`, `modules/Simulator.lua:47-49`, answering `PlayerName` from `w.name`, `:152-156`). Nothing in test or sim draws the player, so there is nothing to swap for `SampleYouAs`. The test-mode character is a fixed Dwarf Hunter whose skills, weapons and stats are built for that class, so giving it the player's real class would break the fixture; it is a sample person, not a stand-in for "you". Three cases wrap test mode and a whole sim trip in `T.assertNoRealName`, with a falsifiability case proving the guard reaches this addon's live read. | Additive (tests only) |
| B2. A stock minimize mark and `W.Fold` (LK-137, WidgetsHeader 5) | `CHANGELOG.md:30-32` | `modules/Chrome.lua` (title marks), every window | **Decline (not now).** The run's plan names Multi Meters as the adopter and files the standard rule and per-addon HUD rollout as separate follow-up issues; this addon's windows already collapse through their own band marks. | Replaces host chrome |
| B3. The frame picker (LK-FP, WidgetsFramePick 1) | `CHANGELOG.md:42-44` | none | **Decline (never, for now).** Nothing in this addon anchors to another frame by name. | Additive |
| B4. A muted tab (LK-TABS, OptionsTabs 19) | `CHANGELOG.md:9-11` | `settings/*.lua` | **Decline (not now).** No settings page has a tab for a section that a switch turns off as a whole. | Additive |

## Class C: whole-module adoption

None new. No major is new in the range (`CHANGELOG.md:5`), every moved major is already consumed (01, 3e).

## Blockers

None (01, 3g).

**Candidates offered: 4 (B1-B4).**
