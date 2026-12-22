# 02 Candidates: LibKa0s v1.138.0 -> v1.139.0

Sources: the tag's `CHANGELOG.md` v1.139.0 block ("What a consumer owes" per section) and the run's spec
(Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/03_SPEC.md` §2.4; `inputs/OWNER_DECISIONS.md` C6).

## A. Delivered on the copy (no host change)

- A tooltip's role fonts survive another addon's `OnShow` re-font (EllesmereUI), on the row and chrome
  tooltips this addon draws through TooltipBlock (TooltipBlock 5, TooltipBlockRoles 2).
- The window's VirtualBand columns are never redrawn inside their own pass (WidgetsVirtualBand 2).

## B. Host change required

| # | Surface | Evidence | Files | Blast radius |
|---|---|---|---|---|
| B1 | Pooled reorder list with `kinds` (fixed headings), host widgets (`release`, `restyle`, `Attach`/`Park`), stepped first build; BoxList moves off `W.ReorderList` | CHANGELOG v1.139.0 "The pooled reorder list takes kinds, heights, headings..."; `03_SPEC.md` §2.4 | `settings/BoxList.lua` and its pages | replaces the host's list |
| B2 | `W.RowBox` / `ReleaseRowBox`: a row box for a list never reordered | CHANGELOG v1.139.0, WidgetsReorder 9 | BoxList's non-reordering lists | replaces host boxes; part of B1's migration |
| B3 | `O.KeepOwn` / `O.KeepDefer` for kept tab bodies holding host objects | CHANGELOG v1.139.0 "A kept tab body carries..." | settings pages with lists | additive |
| B4 | Export window `rows`, `chat`, `memory`, `available` | CHANGELOG v1.139.0 "The export window prints to chat..." | none (no export window) | additive |

## C. Whole-module adoption

| # | Major | Note |
|---|---|---|
| C1 | `LibKa0s-ForeverDB-1.0`, `LibKa0s-Recipes-1.0` | settled: the addon reads no ForeverDB (ISF-SM-01, `tests/test_no_foreverdb.lua`); `LibKa0s forever: no.` |
| C2 | Export (ExportWindow 4, ExportChat 1) | not consumed; no premise moved |
