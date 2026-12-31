# 01 - Inventory: Ka0s Character Ledger, 2026-12-31

- **Addon:** Ka0s Character Ledger 2.2.0 (`CharacterLedger.toc`), branch `feat/2026-12-30-pre-release`, read at `dd9bc43`.
- **Vendored LibKa0s:** v1.151.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.153.1
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `2a41941`, equal to `origin/master`.
- **Clients:** WoW Forever only.
- **Follows:** `docs/settings/2026-12-30/`, whose inventory stands for everything not named here. That bundle's own sixteen items (`03337e3` to `959480a`) are recorded in its plan and are not reviewed again.
- **Requests:** none new.

## What changed since that inventory, other than its own items

| Commit | Files read again | What a player sees |
|---|---|---|
| `5dfa51c` LibKa0s v1.151.0 | libs/LibKa0s/OptionsSaveBox.lua, WidgetsSaveBox.lua, OptionsWidgets.lua; settings/OptionsSetup.lua | every text box on a settings page shows whether its text is saved, and saves on Enter or its Save button |
| `6ffbb68` SM-28 | core/CharacterLedger.lua, modules/Broker.lua | an open LDB tooltip closes when the addon is disabled |
| `017c3a5` SM-29 | modules/Blocks.lua, SubBlocks.lua, StatisticsData.lua | nothing |
| `d2ab83d` SM-31 | modules/Simulator.lua | nothing: the Sim mode box still follows the step panel |
| `1fdf13a` SM-30 | CharacterLedger.toc | nothing: comments |

## Settings rows

No commit above adds, removes, moves or renames a row, or changes a stored key. The save box draws on the nine text rows, all built by `NS.TemplateRows` (settings/OptionsSetup.lua:202):

| Page > tab > section | Rows | Drawn while |
|---|---|---|
| Broker > Feed > What each feed shows | the six *... custom text* rows, `broker.feeds.<family>.template` | the feed text above reads Custom |
| Bars > Main window, Detached windows, LDB tooltip > Content | *Custom text*, `bars.textTemplate`, `surfaces.detached.bars.textTemplate`, `surfaces.broker.bars.textTemplate` | Bar text reads Custom; on the LDB tab, in the Main window style too |

Text typed and not saved is held in memory by the library, for the profile it was typed on. The page's Defaults, a profile switch and the addon's stand-down each forget it (`tests/test_template_rows.lua`; `H.DropSaveDrafts`, core/CharacterLedger.lua).

## Elements

No new color, size, time, text or behavior of the addon's own. The Save button, its colors and the state edge are the library's.

## Baseline

| Check | WoW Forever |
|---|---|
| `lua tests/run.lua` | 1480 passed, 0 failed, 1 skipped, in one process and in four |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 241 files |
| `python3 -m pytest tools/seeds` | 40 passed |
| complexity suite | 0 functions over CCN 15 |
| `lua tests/perf.lua` | 63 budget checks, 1 over: `report_diagnostics` bytes, question `SM-34` |
