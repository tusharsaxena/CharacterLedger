Status: closed
Lenses: coverage, layout, words

# 04 - Plan: Ka0s Character Ledger, 2026-12-30

## Rulings

Ruled by the owner on 2026-12-31, all sixteen "yes, as recommended" (`docs/pre-release-checklist/attempt.json`, the `settings` step). One question for each decision in `03_PROPOSAL.md`.

| Decision | Question id | Recommended | Ruling |
|---|---|---|---|
| D-1 | `SETTINGS:gap:modules/Alerts.lua:toast` | build | yes: build |
| D-2 | `SETTINGS:gap:modules/Journal.lua:window` | build | yes: build |
| D-3 | `SETTINGS:gap:modules/TrainerPopup.lua:size` | build | yes: build |
| D-4 | `SETTINGS:gap:modules/RowTooltip.lua:shown` | build | yes: build |
| D-5 | `SETTINGS:gap:modules/Window.lua:reset-position` | build | yes: build |
| D-6 | `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` | fixed | yes: fixed |
| D-7 | `SETTINGS:move:Broker/Feed` | do it | yes: do it |
| D-8 | `SETTINGS:move:Bars/sections` | keep | yes: keep |
| D-9 | `SETTINGS:words:Layout/all-tabs` | fix | yes: fix |
| D-10 | `SETTINGS:words:Bars/all-tabs` | fix | yes: fix |
| D-11 | `SETTINGS:words:Rows/all-tabs` | fix | yes: fix |
| D-12 | `SETTINGS:words:Broker/all-tabs` | fix | yes: fix |
| D-13 | `SETTINGS:words:Alerts/all-tabs` | fix | yes: fix |
| D-14 | `SETTINGS:words:Journal/Journal` | fix | yes: fix |
| D-15 | `SETTINGS:words:Trainers and Waypoints/all-tabs` | fix | yes: fix |
| D-16 | `SETTINGS:words:LibKa0s/WaypointArrow-settings` | report | yes: report |

## Final layout

Worked out from the answers, before any code. Every decision was taken as recommended, so this is the target panel of `03_PROPOSAL.md` with nothing dropped. `+` new, `~` changed.

| Page > tab | Sections, in order | Rows new or changed |
|---|---|---|
| General > Master controls | unchanged | ~ *Reset position* also puts back the Journal and the alert toasts (D-5) |
| Layout > All windows | Spacing and clicks, + Row tooltip, Block order | + Show row tooltips, + Show click hints (D-4) |
| Layout > the six windows | unchanged, but *Other* reads *Other skills* | ~ words, and a docked block's rows gray (D-9, D-11) |
| Layout > Detached windows | unchanged | ~ Window opacity in percent, the border rows gray (D-9) |
| Bars, five tabs | unchanged: the long tabs stay (D-8) | ~ swatches by color mode, border rows gray (D-10) |
| Rows | unchanged; tab *Other* reads *Other skills* | ~ the LDB tooltip eye's words (D-11) |
| Broker > Feed | What each feed shows, Skill-up flash | ~ six feed texts named for their feed (D-7) |
| Broker > Tooltip, Pins | unchanged | ~ words (D-12) |
| Alerts > Alerts | Rank and currency caps, Weapon skills, Skill ups, Sound, + Toasts | + Print rank cap alerts in chat, + Sound channel, + Toast duration (seconds), + Skill-up toast duration (seconds), + Toast scale (D-1); ~ words and graying (D-13) |
| Alerts > Muted weapons | unchanged | ~ gray while the weapon alert is off (D-13) |
| Journal > Journal | + Log and alts, + Window | + Journal scale, + Journal opacity, + Journal strata (D-2); ~ words (D-14) |
| Trainers and Waypoints > Trainers | unchanged | + Popup scale, + Maximum popup height (px) (D-3); ~ words (D-15) |
| Trainers and Waypoints > Waypoints | unchanged | ~ words on the host's rows (D-15) |

`docs/settings-panel.md` gains `## Fixed by design` with the 24 rows (D-6). D-16 changes nothing here: the library findings were filed upstream.

### D-8, kept

- A Bars tab is one surface's whole look. *Link to Main window* and *Copy settings from* act on the tab as one, and options-ui-§16 fixes the order of its parts. Two tabs for each surface would be nine or ten tabs, over the strip's eight, and would part the switch from half of what it governs.
- *Muted weapons* is a list of like rows, one check box for each weapon, which options-ui-§34 names as the case that may stay over.

## Claude's calls

- Wording is one question for each page, not each tab: the tabs of a page share their row builders, so one answer fits all of them.
- The fixed values are one question, because a yes changes one document and no code.
- The toast rows are one question, and so are the two trainer popup sizes: each set makes sense only together.
- The Journal and the trainer popup get a scale of their own. Letting *Master scale* reach them would change them for players who have already moved it.
- The bare-noun check boxes are a taste note, because the glossary's *Not* column does not list the form.
- Broker > Feed's pickers stay full width: a preset names its text and its tokens, and half a row cuts it short. The mockup drew them two abreast.
- The default sentences are stamped for the library to add (`defaultAfter`), never typed, so a changed default cannot leave a sentence behind.
- A strata row's tooltip is one sentence of its own and then the library's whole text, which frame-layering-§1 asks for. The library's first sentence repeats the point ("The layer this frame draws in."), so SR-5 is met for the host's words alone.
- "Not read while ..." stands before the default and "Needs ..." after it, as options-ui-§32 orders them. Its first build under D-9 had the docked rows the other way; `efce60c` put that right.
- The Layout page's byte and widget ceilings and the new `rowTooltip` scenario in `tests/perf_budgets.lua` were pinned from the measured figures: one heading and two check boxes. The `report_diagnostics` ceiling was over before this step and is question `SM-34`, so it was left.
- The seven *Hide ...* labels over 40 characters are not findings: they are never drawn as a widget's label.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | yes | modules/Alerts.lua, settings/Alerts.lua, defaults/Profile.lua | test_settings_review.lua, test_options.lua | SET-2, SET-3 | done | 03337e3 |
| D-2 | SC-2 | yes | modules/JournalLook.lua, modules/Journal.lua, settings/Journal.lua, settings/OptionsSetup.lua, defaults/Profile.lua | test_settings_review.lua, test_options.lua | SET-5 | done | d989fc6 |
| D-3 | SC-3 | yes | modules/TrainerPopup.lua, settings/Trainers.lua, defaults/Profile.lua | test_settings_review.lua, test_round5_followups.lua, test_round6.lua | SET-6 | done | e0afc57 |
| D-4 | SC-4 | yes | modules/RowTooltip.lua, settings/Layout.lua, defaults/Profile.lua | test_settings_review.lua, perf_budgets.lua (rowTooltip) | SET-7 | done | ea9d59e |
| D-5 | SC-5 | yes | settings/General.lua | test_settings_review.lua | SET-9 | done | 9373bfc |
| D-6 | SC-6 | yes | docs/settings-panel.md | none: docs | none | done | 959480a |
| D-7 | SL-1 | yes | settings/Broker.lua, settings/OptionsSetup.lua | tests/test_settings_review.lua, test_settings_rework.lua, test_template_rows.lua | SET-1 | done | 07ff13b |
| D-8 | SL-2, SL-3 | yes, keep | none | none | none | done | 8a497ed |
| D-9 | SR-1 to SR-6 | yes | settings/Layout.lua, settings/OptionsSetup.lua, settings/Bars.lua | test_settings_review.lua, test_settings_rework.lua | SET-8 | done | ea9d59e, efce60c |
| D-10 | SR-7 to SR-14 | yes | settings/Bars.lua, settings/Layout.lua, settings/OptionsSetup.lua | test_settings_review.lua, test_surface_options.lua | SET-12 | done | efce60c |
| D-11 | SR-15, SR-16 | yes | settings/OptionsSetup.lua, settings/Rows.lua, settings/Layout.lua | test_settings_review.lua, test_settings_rework.lua, test_round5_followups.lua | SET-10 | done | 5936f68 |
| D-12 | SR-17 | yes | settings/Broker.lua | test_settings_review.lua | SET-11 | done | e455ed2 |
| D-13 | SR-18 to SR-21 | yes | settings/Alerts.lua, settings/OptionsSetup.lua | test_settings_review.lua | SET-4 | done | 03337e3 |
| D-14 | SR-22 | yes | settings/Journal.lua | test_settings_review.lua | SET-5 | done | d989fc6 |
| D-15 | SR-23, SR-24 | yes | settings/Trainers.lua | test_settings_review.lua | SET-6 | done | e0afc57 |
| D-16 | UP-1, UP-2 | yes, report | none | none | none | done, filed upstream | d130d5d |
