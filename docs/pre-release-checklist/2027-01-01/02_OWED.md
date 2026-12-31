# CharacterLedger: owed before the release, 2027-01-01

## The owner, in game

- **An in-game capture** (B11), or a waiver with your reason. The handlers: `RT.ShowEntry` (modules/RowTooltip.lua:720), `parseBuffs`
  behind `UNIT_AURA` (modules/Bonuses.lua:189), `S:Scan` (modules/StatData.lua:300) and the window drag (modules/GroupsSnap.lua:281).
  With the Professions, Skills and Character Stats windows open, hover rows, drag a detached block and fight something; an arm of 30 to
  40 seconds is enough on Forever. Record it with `/dev-copilot:wow-perf-analysis`.
- **36 smoke rows** (B8), each run on WoW Forever:

| Check | At | State | Why it counts | What it looks at |
|---|---|---|---|---|
| SM-OFF-2 | docs/smoke-tests.md:702 | blank | new since tag | the feed tooltip closes on disable |
| SM-OFF-3 | docs/smoke-tests.md:706 | blank | new since tag | a pinned statistic after disable and enable |
| SM-OFF-4 | docs/smoke-tests.md:711 | blank | new since tag | the row tooltip follows its switch across disable and enable |
| SM-TEST-12 | docs/smoke-tests.md:723 | no-result-line | id line changed since tag | the Alts tab in test mode; the row has no Result line, so add one under it |
| SM-FEED-4 | docs/smoke-tests.md:1181 | blank | id line changed since tag | Broker > Feed: one text row per feed |
| SM-FADE-13 | docs/smoke-tests.md:2019 | blank | new since tag | the Tool window scale tooltip names five windows |
| SM-FIG-1 | docs/smoke-tests.md:2560 | blank | new since tag | the Journal's two side cards |
| SET-1 | docs/smoke-tests.md:2572 | blank | new since tag | the six feed texts and their Custom boxes |
| SET-2 | docs/smoke-tests.md:2577 | blank | new since tag | toast scale and duration |
| SET-3 | docs/smoke-tests.md:2583 | blank | new since tag | cap line in chat, sound channel |
| SET-4 | docs/smoke-tests.md:2588 | blank | new since tag | graying on the Alerts page |
| SET-5 | docs/smoke-tests.md:2593 | blank | new since tag | Journal scale, opacity, strata |
| SET-6 | docs/smoke-tests.md:2600 | blank | new since tag | trainer popup scale and height |
| SET-7 | docs/smoke-tests.md:2607 | blank | new since tag | row tooltip and click hint switches |
| SET-8 | docs/smoke-tests.md:2613 | blank | new since tag | graying on the Layout page |
| SET-9 | docs/smoke-tests.md:2619 | blank | new since tag | what Reset position moves |
| SET-10 | docs/smoke-tests.md:2624 | blank | new since tag | the Other skills tab |
| SET-11 | docs/smoke-tests.md:2628 | blank | new since tag | defaults in the Broker tooltips |
| SET-12 | docs/smoke-tests.md:2631 | blank | new since tag | graying on the Bars page |
| SM-TS-23 | docs/smoke-tests.md:2644 | blank | new since tag | the trip's level-up |
| SM-TS-24 | docs/smoke-tests.md:2650 | blank | new since tag | the weapon skill it trains |
| SM-TS-25 | docs/smoke-tests.md:2654 | blank | new since tag | the statistic it counts |
| SM-TS-26 | docs/smoke-tests.md:2664 | blank | new since tag | the sample Rogue's Poisons and Lockpicking |
| SM-SEED1231-1 | docs/smoke-tests.md:2675 | blank | new since tag | five trainers' trades |
| SM-SEED1231-2 | docs/smoke-tests.md:2681 | blank | new since tag | Miriaan Mistblade is not listed |
| SM-SEED1231-3 | docs/smoke-tests.md:2685 | blank | new since tag | the Poisons row |
| SM-SEED1231-4 | docs/smoke-tests.md:2690 | blank | new since tag | one Riding row |
| SM-SEED1231-5 | docs/smoke-tests.md:2693 | blank | new since tag | Undercity's district names |
| SM-SEED1231-6 | docs/smoke-tests.md:2697 | blank | new since tag | Kagil and Zor'la in Durotar |
| SM-DBG-1 | docs/smoke-tests.md:2708 | blank | new since tag | skill-up lines |
| SM-DBG-2 | docs/smoke-tests.md:2712 | blank | new since tag | reputation lines |
| SM-DBG-3 | docs/smoke-tests.md:2717 | blank | new since tag | crafting mark clicks |
| SM-DBG-4 | docs/smoke-tests.md:2722 | blank | new since tag | window and Journal lines |
| SM-DBG-5 | docs/smoke-tests.md:2727 | blank | new since tag | alts, log, pins and alert reasons |
| SM-DBG-6 | docs/smoke-tests.md:2732 | blank | new since tag | waypoint and hidden stat lines |
| SM-DBG-7 | docs/smoke-tests.md:2737 | blank | new since tag | the lists section of the report |

## The owner, a decision

- **B11**: waive the capture for this release, if you would rather not take one. The change is small (01_CHECKLIST.md, B11).
- **The version**: confirm 2.3.0 and its notes (03_VERSION.md).

The attempt file has no open question: 97 answers are applied and one is `leave` (SIM:2026-12-14:TS-9).

### Warnings to read

- W1: 225 older smoke checks.
- W3: the settings pages and the Skills window changed after the screenshots.
- W5: a newer ForeverDB tag exists for the same game build.

## A command

- B13: `/dev-copilot:sync-docs`, then commit: docs/smoke-tests.md:2744, defaults/Trainers_Forever.lua:20 and
  tests/test_surface_looks.lua:1068. The two code comments need your yes. They touch files outside docs/, so the battery has to run
  again after them: `/dev-copilot:wow-automated-tests release=2.3.0 commit`.
- W3, optional: `/dev-copilot:wow-screenshot-showcase`.
- W5, optional: `/dev-copilot:wow-validate-seeds CharacterLedger forever`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this check reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
