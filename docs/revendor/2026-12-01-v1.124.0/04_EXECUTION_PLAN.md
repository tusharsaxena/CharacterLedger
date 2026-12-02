# Execution plan: LibKa0s v1.120.0 -> v1.124.0

The re-vendor landed in `RV124-CL` (payload, provenance line, prune, the kit 68 suite entry and the Options 39
parity names). The adoptions are the run's milestone M2, one sequential chain in this repo on
`feat/2026-12-01-revendor-libka0s-v1-124`, each item its own commit (`<ID>: <what>`), characterization tests first,
the gate green before each commit.

| Order | Item | Candidates | Effort | Smoke |
|---|---|---|---|---|
| 1 | RV124A-CL | shownwhen-all, tooltipblock-fonts-width | S | SM-RV124A-CL-1..4 |
| 2 | HB-CL | header-mark-badge (the detached band's and merged band's marks as `W.HeaderButtons` extras: badge, crop, shown state, `onLayout`) | M | SM-HB (added by the item) |

## RV124A-CL

1. Characterization: `tests/test_tooltip_fonts.lua` pins what the row tooltip and the Classic LDB tooltip draw (each
   line's size, the title 2 px larger, the least width) and what comes back on a hide and on a `SetOwner` clear (fonts,
   width, the bar). The L1 case in `tests/test_surface_options.lua` pinned the single clause.
2. New behaviour: the L1 case asserts the `all` form, the box hidden under Classic and shown under Main window plus
   Custom; the tooltip suite asserts no explicit font on a shared string, the string's own font object back, the
   Classic LDB width reset, and one font object per tooltip and side.
3. Implement: `settings/Bars.lua` `shownWhen` (feature-detected); `NS.Chrome.TipBlock` / `TooltipFontSize` / `TipWidth`
   / `MarkTip` over the block, `modules/RowTooltip.lua` and `modules/Broker*.lua` on them; `ensureHooks`, `widened`,
   `savedFonts` and `C.RestoreTooltipFonts` retired; the two SetFont-mock cases in `tests/test_bars_sizes.lua` retired.
4. Gate, docs (the deviation row, `settings-panel.md`, `module-map.md`, `test-cases.md`, the README badge), smoke checks.

## HB-CL

Per `00_PLAN.md` *Owner rulings* (Header mark badges) and discovery's change for `header-mark-badge`; recorded by its
own commit.
