# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the tag's `CHANGELOG.md` v1.134.0 block (*What a
consumer owes*, both sections), `docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md`,
`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`, and the run's host brief
(Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## A. Delivered on the copy

- **The library's own windows fade** (DebugLog 25, WidgetsCopyWindow 9, ExportWindow 2, PerfPanel 15,
  SimPanelRender 8, WaypointArrow 5, IconBrowser 5 and OptionsSkinPicker 14 fade in only): the `/cl debug` console,
  the copy and export windows, the perf panel, the sim step panel and the waypoint arrow fade in and out with the
  library defaults (on, 0.2 s, 0.2 s) until the host registers its own setting (FF-2).

## B. Host change required

- **WidgetsFade 1 + OptionsAppearance 9** (LibKa0s#98): the General > Window tab (`O.FadeRows`), the config getter
  (`W.RegisterFade`), and the host's own windows and HUD displays routed through the fader. Owed by
  WowAddonStandards v2.133.0 (options-ui, standalone-windows; anti-pattern #134).
- **WidgetsHeader 6**: `W.Fold`'s `spec.marker` in place of the hand-built folded mode word in the family windows'
  and the Journal's title (`modules/Window.lua` `renderTitle`, `modules/Journal.lua` `syncStrip`). Owed by
  preview-mode's minimized bullet at v2.133.0.

## C. Whole-module adoption

None: no major is new.
