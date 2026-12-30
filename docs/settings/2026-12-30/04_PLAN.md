Status: awaiting rulings
Lenses: coverage, layout, words

# 04 - Plan: Ka0s Character Ledger, 2026-12-30

## Rulings

None yet. The sixteen questions are saved in `docs/pre-release-checklist/attempt.json` under the `settings` step, one for each decision in `03_PROPOSAL.md`.

| Decision | Question id | Recommended | Ruling |
|---|---|---|---|
| D-1 | `SETTINGS:gap:modules/Alerts.lua:toast` | build | |
| D-2 | `SETTINGS:gap:modules/Journal.lua:window` | build | |
| D-3 | `SETTINGS:gap:modules/TrainerPopup.lua:size` | build | |
| D-4 | `SETTINGS:gap:modules/RowTooltip.lua:shown` | build | |
| D-5 | `SETTINGS:gap:modules/Window.lua:reset-position` | build | |
| D-6 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed | |
| D-7 | `SETTINGS:move:Broker/Feed` | do it | |
| D-8 | `SETTINGS:move:Bars/sections` | keep | |
| D-9 | `SETTINGS:words:Layout/all-tabs` | fix | |
| D-10 | `SETTINGS:words:Bars/all-tabs` | fix | |
| D-11 | `SETTINGS:words:Rows/all-tabs` | fix | |
| D-12 | `SETTINGS:words:Broker/all-tabs` | fix | |
| D-13 | `SETTINGS:words:Alerts/all-tabs` | fix | |
| D-14 | `SETTINGS:words:Journal/Journal` | fix | |
| D-15 | `SETTINGS:words:Trainers and Waypoints/all-tabs` | fix | |
| D-16 | `SETTINGS:words:LibKa0s/WaypointArrow-settings` | report | |

## Final layout

Worked out from the answers, before any code.

## Claude's calls

- Wording is one question for each page, not each tab: the tabs of a page share their row builders, so one answer fits all of them.
- The fixed values are one question, because a yes changes one document and no code.
- The toast rows are one question, and so are the two trainer popup sizes: each set makes sense only together.
- The Journal and the trainer popup get a scale of their own. Letting *Master scale* reach them would change them for players who have already moved it.
- The bare-noun check boxes are a taste note, because the glossary's *Not* column does not list the form.
- The seven *Hide ...* labels over 40 characters are not findings: they are never drawn as a widget's label.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | | | | | open | |
| D-2 | SC-2 | | | | | open | |
| D-3 | SC-3 | | | | | open | |
| D-4 | SC-4 | | | | | open | |
| D-5 | SC-5 | | | | | open | |
| D-6 | SC-6 | | | | | open | |
| D-7 | SL-1 | | | | | open | |
| D-8 | SL-2, SL-3 | | | | | open | |
| D-9 | SR-1 to SR-6 | | | | | open | |
| D-10 | SR-7 to SR-14 | | | | | open | |
| D-11 | SR-15, SR-16 | | | | | open | |
| D-12 | SR-17 | | | | | open | |
| D-13 | SR-18 to SR-21 | | | | | open | |
| D-14 | SR-22 | | | | | open | |
| D-15 | SR-23, SR-24 | | | | | open | |
| D-16 | UP-1, UP-2 | | | | | open | |
