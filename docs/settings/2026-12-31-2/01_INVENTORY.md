# 01 - Inventory: Ka0s Character Ledger, 2026-12-31, second run

- **Addon:** Ka0s Character Ledger 2.2.0 (`CharacterLedger.toc`), branch `feat/2026-12-30-pre-release`, read at `d30ee0d`.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.154.0
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `e0d5927`, equal to `origin/master`.
- **Clients:** WoW Forever only.
- **Follows:** `docs/settings/2026-12-31/` and, for the tables, `docs/settings/2026-12-30/`.
- **Why again:** code changed after the last run, and the standard's options-ui gained §36, so the whole panel was read again.
- **How it was read:** every row out of the live schema (`NS.Schema`) of a headless load, with its tooltip as the hover draws it. The same dump was taken of `f8819dd`, the last run's commit. The greps for looks, sizes, timers and thresholds ran on this tree, on `f8819dd` and on `3036f8a`, the 2026-12-30 run's commit.
- **Requests:** no open issue on GitHub, and no comment in the CurseForge journal.

## What changed since the last run

| Commit | Read again | What a player sees |
|---|---|---|
| `ceed221` SB-SET, LibKa0s v1.152.0 | core/CharacterLedger.lua, settings/OptionsSetup.lua | the nine *Custom text* boxes are the game's plain ones again, and store on Enter or Okay |
| `894562d` TS4 | modules/Simulator.lua, locales/enUS_Windows.lua | three more simulator steps: a level-up, a trained weapon, a statistic |
| `e3718d6` SM-35 | modules/StatisticsData.lua, core/CharacterLedger.lua | nothing while the addon is on |
| `58b5081` DEAD | settings/Layout.lua, settings/Schema.lua, core/Compat.lua, five files in modules/ | nothing: nine names nothing used |

## Settings rows

The two dumps are the same, line for line: 631 rows, 607 of them drawn. No label, tooltip, default, range, condition, page, tab or section moved.

The 2026-12-30 table lists 619. The other twelve are the ones the owner ruled in, all where that bundle's *Final layout* puts them:

| Page > tab > section | Rows | From |
|---|---|---|
| Layout > All windows > Row tooltip | *Show row tooltips*, *Show click hints* | D-4 |
| Alerts > Alerts > Rank and currency caps | *Print rank cap alerts in chat* | D-1 |
| Alerts > Alerts > Sound | *Sound channel* | D-1 |
| Alerts > Alerts > Toasts | *Toast duration (seconds)*, *Skill-up toast duration (seconds)*, *Toast scale* | D-1 |
| Journal > Journal > Window | *Journal scale*, *Journal opacity*, *Journal strata* | D-2 |
| Trainers and Waypoints > Trainers > Trainer popup | *Popup scale*, *Maximum popup height (px)* | D-3 |

## Density (options-ui-§34)

| Page > tab | Sections | Result |
|---|---|---|
| Bars > Main window, Detached windows, Main window tooltip, LDB tooltip | 10, 10, 7, 10 | over 6, kept by the owner's ruling (D-8, 2026-12-31) |
| Alerts > Muted weapons | 1, of 16 rows | over 12, kept by the same ruling |
| Trainers and Waypoints > Waypoints > Arrow text; Broker > Feed > What each feed shows | 12 rows each | at the ceiling |
| Every other tab | 6 or fewer, 9 rows at most in a section | met |

*Copy settings from*, which holds a button, is not counted, as in the 2026-12-30 table. The Rows tabs are host lists.

## Elements and knobs

The 2026-12-30 table's 66 elements stand. The greps find no new look, size, timing or threshold since the last run. The one new comparison asks how long a timer has left.

| Mark | 2026-12-30 | Now |
|---|---|---|
| A row, a token, a library field or a slash option | 32 | 41 |
| Fixed by design (`docs/settings-panel.md`) | 0 | 24 |
| No control and no record | 33 | 0 |
| Cannot apply | 1 | 1 |

Each of the 24 register rows was read against the code. The values are as written, and no *Re-open when* has come true.

## Baseline

| Check | WoW Forever |
|---|---|
| `lua tests/run.lua` | 1486 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 241 files |
| `python3 -m pytest tools/seeds` | 40 passed |
| `lua tests/perf.lua` | 63 budget checks, 0 over |
