# 02 Candidates: LibKa0s v1.137.0 -> v1.138.0

Sources: the tag's `CHANGELOG.md` v1.138.0 block ("What a consumer owes" / "To adopt" per section) and
the run's adoption matrix (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/04_EXECUTION_PLAN.md`,
M3, row CharacterLedger; `inputs/OWNER_DECISIONS.md` R10-R18).

## A. Delivered on the copy (no host change)

- The header title bounded against its controls, and the fold's mode word after it (SkinPaintTitle 1,
  WidgetsHeader 8, LibKa0s#140).
- The fold's mode word wears the title role under a skin owner (SkinEUI 6, LibKa0s#143).
- Kept tab bodies across rail, section, profile, skin and unit switches, and a first visit drawn above
  the fold, for pages already on `keep` (Options 43 and its files, LibKa0s#160).
- The diagnostics report fills a step a frame where `stepReports` is on (DebugLog 27, LibKa0s#154).

## B. Host change required

| # | Surface | Evidence | Files | Blast radius |
|---|---|---|---|---|
| B1 | Icon crop at 0.08: `Core.CropIcon` / `SetIcon` / `IconFloor`, `W.IconText`; the zoom default 7 rises | CHANGELOG v1.138.0 "The icon crop at 0.08"; spec §1.4 (`Broker.lua:322`, `BrokerTooltip.lua:384`) | `modules/Broker.lua`, `modules/BrokerTooltip.lua`, settings | replaces hand crops |
| B2 | Drop R8-CL1 `layTitle` (#140) | CHANGELOG "A header title bounded" | window/header module | deletes host code |
| B3 | Shared waypoint list + `ProviderRow` / `SetLine` / `MigrateProvider`; keep the native pin (#141) | CHANGELOG "Who shows a waypoint" | `modules/WaypointArrow.lua`, Compat, settings | replaces host adapter |
| B4 | TooltipBlock roles, `Rule` / `Band` (#142) | CHANGELOG "Several rules per tooltip" | `modules/RowTooltip.lua`, `modules/Chrome.lua` | replaces host pools/tables |
| B5 | `ReorderPool` for BoxList (#161) | CHANGELOG "A pooled reorder list" | BoxList site | replaces host list |
| B6 | `W.VirtualBand` for its Window (`W.BindRows` and `slots`) (#162) | CHANGELOG "A virtual band" | `modules/Window.lua` | replaces host layout |

## C. Whole-module adoption

| # | Major | Note |
|---|---|---|
| C1 | `LibKa0s-ForeverDB-1.0`, `LibKa0s-Recipes-1.0` | settled: the addon reads no ForeverDB (ISF-SM-01, `tests/test_no_foreverdb.lua`); `LibKa0s forever: no.` |
| C2 | Export (#159 stepped job), Feed, IconBrowser moves | not consumed; no premise moved |
