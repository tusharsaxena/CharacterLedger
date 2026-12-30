# 03 - Proposal: Ka0s Character Ledger, 2026-12-30

The panel keeps its nine sub-pages, its tabs and their order. Twelve rows are new, on Alerts, Journal, Trainers and Waypoints, and Layout. One tab, Broker > Feed, is arranged again. The rest is wording, and graying or hiding rows that do nothing at the moment. **No stored path moves**, so no value and no profile needs a migration.

## The target panel

`+` new, `~` reworded, newly grayed or newly hidden. Anything not named stays as it is.

| Page > tab | Sections and rows, in order |
|---|---|
| General, every tab | unchanged, the library's (~ what *Reset position* reaches, D-5) |
| Layout > All windows | Spacing and clicks: ~ Block spacing (px), ~ Open a row from. **+ Row tooltip:** + Show row tooltips, + Show click hints. Block order: the list |
| Layout > the six windows | the same rows, ~ defaults said; ~ Lock this block, Block scale, Block width (px) and Equipped and below cap only gray while the block is docked; ~ Window strata |
| Layout > Detached windows | the same rows; ~ Window opacity in percent; ~ Border style and Border thickness (px) gray when not read |
| Bars, five tabs | the same rows and sections; ~ the four category swatches, Stats and Rank tier colors show only in the color modes that read them; ~ Bar color; ~ the border rows gray when not read |
| Rows | the same lists; ~ tab *Other* reads *Other skills*; ~ the LDB tooltip eye |
| Broker > Feed | **What each feed shows:** ~ six feed texts, each with its custom box. Skill-up flash: ~ Flash duration (seconds, 0 = off) |
| Broker > Tooltip, Pins | the same rows, ~ defaults said |
| Alerts > Alerts | Rank and currency caps: ~ Rank cap alert, + Print rank cap alerts in chat, ~ Currency cap alert. Weapon skills: ~ three rows. Skill ups: ~ two rows. Sound: ~ Play a sound, ~ Play a sound on skill up, + Sound channel. **+ Toasts:** + Toast duration (seconds), + Skill-up toast duration (seconds), + Toast scale |
| Alerts > Muted weapons | the same sixteen rows, ~ grayed while the weapon alert is off |
| Journal > Journal | **+ Log and alts** (a heading): ~ the three rows. **+ Window:** + Journal scale, + Journal opacity, + Journal strata |
| Trainers and Waypoints > Trainers | Trainer popup: ~ Show all trainers, + Popup scale, + Maximum popup height (px), ~ Trainer name color and its companions |
| Trainers and Waypoints > Waypoints | the same rows, ~ defaults said on the host's three |

If a decision is not built, its rows drop out and nothing else moves. The headings on Journal exist only if D-2 is built.

### Counts after the change

Layout > All windows 3 sections (2, 2, the list). Broker > Feed 2 sections (12, 1), with the 12 only when all six feeds are Custom. Alerts > Alerts 5 sections (3, 3, 2, 3, 3). Journal 2 sections (3, 3). Trainers 1 section (6). All are within 12 rows and 6 sections. Bars stays over (D-8).

### Mockups

Alerts > Alerts, if D-1 is built:

```
Rank and currency caps
[ x Rank cap alert                  ] [ + x Print rank cap alerts in chat ]
[   Currency cap alert              ]
Sound
[   Play a sound                    ] [   Play a sound on skill up        ]
[ + Sound channel: Master         v ]
+ Toasts
[ + Toast duration (seconds)     8  ] [ + Skill-up toast duration (seconds)  4 ]
[ + Toast scale                  1  ]
```

At its ends, *Toast scale* 0.5 is a 210 px strip whose text is hard to read, and 2 is 840 px wide.

Journal, if D-2 is built:

```
+ Log and alts
[ Skill-ups to keep            500  ] [ Log shows: All time              v ]
[ Alts tab opens on: Primary      v ]
+ Window
[ + Journal scale                1  ] [ + Journal opacity             100% ]
[ + Journal strata: Medium        v ]
```

Layout > All windows, if D-4 is built:

```
Spacing and clicks
[ Block spacing (px)             0  ] [ Open a row from: Full row        v ]
+ Row tooltip
[ + x Show row tooltips             ] [ + x Show click hints               ]
```

Trainers, if D-3 is built:

```
Trainer popup
[   Show all trainers               ]
[ + Popup scale                  1  ] [ + Maximum popup height (px)   600  ]
[ Trainer name color                ] [   Use class color                  ]
[ x Use the skin's color            ]
```

Broker > Feed, if D-7 is built:

```
What each feed shows
[ Professions feed text           v ] [ Skills feed text                 v ]
[ Character Stats feed text       v ] [ Currencies feed text             v ]
[ Reputations feed text           v ] [ Statistics feed text             v ]
Skill-up flash
[ Flash duration (seconds, 0 = off) ]
```

## Decisions

### D-1 Alert toasts: how long, how big, chat and sound channel

`SETTINGS:gap:modules/Alerts.lua:toast`. Settles SC-1. **Recommended: build.**

| Field | |
|---|---|
| Element | an alert toast on screen, and its chat line; `modules/Alerts.lua:33`, `:42`, `:176`, `:510` |
| Kind and control | five rows: three sliders, a check box, a dropdown |
| Label and tooltip | *Toast duration (seconds)*: "How long a rank cap, weapon skill or currency cap toast lasts. Default: 8 seconds." *Skill-up toast duration (seconds)*: "How long a skill-up toast lasts. Default: 4 seconds. Needs Skill-up alert." *Toast scale*: "Scales every alert toast. Default: 1." *Print rank cap alerts in chat*: "Also print the alert and its trainer in chat. Default: on. Needs Rank cap alert." *Sound channel*: "The game's volume slider the sound follows. Default: Master. Needs Play a sound or Play a sound on skill up." |
| Default | 8, 4, 1, on, Master: today's values |
| Range and units | durations 1 to 30, step 1, seconds; scale 0.5 to 2, step 0.05; the channels are the library's three, Master, SFX and Dialog |
| Scope | profile |
| Placement | Alerts > Alerts: a new *Toasts* section last, the chat row under *Rank and currency caps*, the channel under *Sound* |
| Hot path | no: read once for each toast |
| Apply | live, from the next toast; the scale also on toasts already up |
| Stored key | new: `alerts.toastSeconds`, `alerts.skillUpSeconds`, `alerts.toastScale`, `alerts.capChat`, `alerts.soundChannel` |
| Test | the defaults show, scale, print and sound as today; the bounds hold on `/cl set`; each value reaches the toast descriptor; the chat line stops with the row off while the toast still shows |
| Smoke | set the toast scale to 1.5 in test mode: the three toasts grow. Set the skill-up time to 10 seconds and gain a point: it stays 10 seconds |
| Clients | WoW Forever |
| Follow-ups | test mode's toasts are sticky, so the two durations are seen only with a real skill-up or the simulator |

Which sound plays stays fixed (D-6): every Ka0s toast shares it.

### D-2 The Journal's scale, opacity and layer

`SETTINGS:gap:modules/Journal.lua:window`. Settles SC-2. **Recommended: build.**

| Field | |
|---|---|
| Element | the Journal window, `modules/Journal.lua:1288` |
| Kind and control | three rows: two sliders and a dropdown |
| Label and tooltip | *Journal scale*: "Scales the Journal window. Master scale does not reach it. Default: 1." *Journal opacity*: "Opacity of the Journal window. Master opacity does not reach it. Default: 100%." *Journal strata*: "Which layer the Journal draws in. A higher layer draws over a lower one. Default: Medium." |
| Default | 1, 100%, Medium: today's values |
| Range and units | scale 0.5 to 2, step 0.05; opacity 0 to 1 shown in percent, step 0.05; Background, Low, Medium, High |
| Scope | profile |
| Placement | Journal > Journal, a new *Window* section; the three rows there today go under *Log and alts* |
| Hot path | no |
| Apply | live |
| Stored key | new: `journal.scale`, `journal.alpha`, `journal.strata` |
| Test | the defaults draw as today; the bounds hold; a drag and a resize at another scale keep the top left corner where it is; the opacity goes through the fade's resting value |
| Smoke | set the scale to 1.3 with the Journal open: it grows in place. Drag and resize it, `/reload`, open it: same place and size |
| Clients | WoW Forever |
| Follow-ups | none |

The other way is to let *Master scale* and *Master opacity* reach the Journal. That would change the Journal at once for everyone who has moved either one, so it is not proposed (options-ui-§26).

### D-3 The trainer popup's scale and greatest height

`SETTINGS:gap:modules/TrainerPopup.lua:size`. Settles SC-3. **Recommended: build.**

| Field | |
|---|---|
| Element | the trainer popup, `modules/TrainerPopup.lua:49`, `:56` |
| Kind and control | two sliders |
| Label and tooltip | *Popup scale*: "Scales the trainer popup. Master scale does not reach it. Default: 1." *Maximum popup height (px)*: "The tallest the trainer popup grows; past it, the trainers scroll. Default: 600 px." |
| Default | 1 and 600, today's values |
| Range and units | 0.5 to 2, step 0.05; 200 to 1000 px, step 10 |
| Scope | profile |
| Placement | Trainers and Waypoints > Trainers > Trainer popup, after *Show all trainers* |
| Hot path | no |
| Apply | live, an open popup included |
| Stored key | new: `trainers.popupScale`, `trainers.popupMaxHeight` |
| Test | the defaults lay the popup out as today; the bounds hold; a low maximum scrolls |
| Smoke | tick *Show all trainers*, open a profession's trainers and lower the maximum: the list scrolls |
| Clients | WoW Forever |
| Follow-ups | none |

### D-4 What the row tooltip shows

`SETTINGS:gap:modules/RowTooltip.lua:shown`. Settles SC-4. **Recommended: build.**

| Field | |
|---|---|
| Element | the tooltip over a skill, stat, currency, reputation or statistic, `modules/RowTooltip.lua:692`, and its click hints, `:291` and `:303` |
| Kind and control | two check boxes |
| Label and tooltip | *Show row tooltips*: "Show a tooltip when you hover a row in any window, a detached block or the Journal. Default: on." *Show click hints*: "Show what a click, a shift-click and a right-click do at the foot of the tooltip. Default: on. Needs Show row tooltips." |
| Default | on, on: today's behavior |
| Range and units | none |
| Scope | profile |
| Placement | Layout > All windows, a new *Row tooltip* section, because it reaches all six windows |
| Hot path | hot (a tooltip fill). Both are read once into the tooltip's settings record when they change, and the hover reads the record. Every write, profile switch and reset already sends `LAYOUT_CHANGED`, which refreshes it |
| Apply | live, from the next hover |
| Stored key | new: `tooltips.row.show`, `tooltips.row.hints` |
| Test | the defaults draw today's lines; hints off drops only the hint lines and their divider; tooltips off opens nothing, and the click overlay on a row still works; a profile switch refreshes the record |
| Smoke | untick *Show click hints* and hover a profession: no click lines. Untick *Show row tooltips*: no tooltip, and a click still opens the profession |
| Clients | WoW Forever |
| Follow-ups | none |

### D-5 *Reset position* puts back the Journal and the toasts too

`SETTINGS:gap:modules/Window.lua:reset-position`. Settles SC-5. **Recommended: build.**

Today the button moves the six windows back and leaves the Journal and the alert toasts where they were dragged. The only other way back for them is *Reset all settings*. After the change the one button moves all of them, through `NS.Journal.ResetPosition` and the toast's own `ResetPosition`, both of which exist. It never touches a detached block, whose place is part of an arrangement the player made, or the waypoint arrow, which has its own button. No new row and no stored key. This changes what an existing button does, so it is asked for on its own. Test: both stored points clear and the frames move. Smoke: drag both, press it, see both return.

### D-6 Write down what stays fixed

`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Settles SC-6. **Recommended: fixed**, all 24 rows of the draft below, as a new `## Fixed by design` section at the end of `docs/settings-panel.md`. No code changes. Any row can be taken out and built instead.

### D-7 Broker > Feed: one section for the six feed texts

`SETTINGS:move:Broker/Feed`. Settles SL-1. **Recommended: do it.** Seven headings become two. Each text is then named for its feed (*Professions feed text*, *Professions custom text*), since the heading no longer says it. Paths, presets and Defaults stay the same.

### D-8 Keep the long Bars tabs and the weapon list

`SETTINGS:move:Bars/sections`. Settles SL-2 and SL-3. **Recommended: keep**, with these reasons recorded:

- A Bars tab is one surface's whole look. *Link to Main window* and *Copy settings from* act on the tab as one, and options-ui-§16 fixes the order of its parts. Splitting each into two would give nine or ten tabs, over the strip's eight, and part the switch from half of what it governs. D-10 also hides the swatches a color mode does not use.
- *Muted weapons* is a list of like rows, one check box for each weapon, which options-ui-§34 names as the case that may stay over.

The other choice is to split the look into two tabs for each surface, or to move it to a page of its own.

### D-9 to D-15 Words, one decision for each page

Each is **recommended: fix**. The pattern is one: "Default: ..." follows what the row does and "Needs <row>." comes last. A row that does nothing is grayed, or hidden where a dropdown picks another kind. No label change touches a stored value.

| Decision | Id | Findings | What changes, beyond the default sentences |
|---|---|---|---|
| D-9 | `SETTINGS:words:Layout/all-tabs` | SR-1 to SR-6 | A docked block's lock, scale and width gray, with "Not read while Dock in the window is on." So a player detaches the block first and sets them after. *Window opacity* reads in percent. *Window strata* takes the glossary's sentence, then the library's list of layers |
| D-10 | `SETTINGS:words:Bars/all-tabs` | SR-7 to SR-14 | The four category swatches and *Rank tier colors* show only in *By category*, *Stats* also in *By skill-up chance*. The bonus swatches always show. *Bar color* reads "The color the bar is drawn in while Color mode is Flat, and a capped currency's bar in every mode." |
| D-11 | `SETTINGS:words:Rows/all-tabs` | SR-15, SR-16 | The tab and Layout's section read *Other skills*, in the settings only: the Journal and a merged window keep the short name. The eye reads "Leave this row out of its feed's LDB tooltip. The tooltip's row menu's Hide sets it too." |
| D-12 | `SETTINGS:words:Broker/all-tabs` | SR-17 | nothing else |
| D-13 | `SETTINGS:words:Alerts/all-tabs` | SR-18 to SR-21 | The rows under an alert gray while it is off |
| D-14 | `SETTINGS:words:Journal/Journal` | SR-22 | nothing else |
| D-15 | `SETTINGS:words:Trainers and Waypoints/all-tabs` | SR-23, SR-24 | *Trainer name color* reads "The color the trainer's name is drawn in, in the trainer popup." |

### D-16 Two items for LibKa0s

`SETTINGS:words:LibKa0s/WaypointArrow-settings`. Settles UP-1 and UP-2. **Recommended: yes**, report them on `LibKa0s`. Nothing changes in this addon until the library ships the fix and the addon takes it in a re-vendor.

## The standards check

| Rule | Result |
|---|---|
| options-ui-§5, §3 landing page and Profiles | untouched |
| options-ui-§15, #68 Master controls | the set and order are untouched; D-5 widens one act |
| options-ui-§20, #98 Keybindings | untouched |
| options-ui-§13, #69 tab strip | no tab added; Layout and Rows stay at eight |
| options-ui-§7, #71 headings | D-7 folds six one-row sections; every new section holds two rows or more. *Skill-up flash* stays a one-row section, because its label does not say what flashes |
| options-ui-§4 page count | unchanged |
| options-ui-§21, §32, §33 words | every new row uses the glossary's form, says its default, and ends with its tails |
| options-ui-§22 hidden sections | D-10 closes the one open case |
| options-ui-§26 defaults | every new default is today's value |
| options-ui-§29 hot paths | D-4 alone, with its record |
| options-ui-§17, §18, #75 color companions and lists | untouched |
| options-ui-§34 density | met after D-7, but for the two cases D-8 records |
| skinning-§3, preview-mode, launcher-§6 | untouched |
| savedvariables-§1 | additive keys only, no schema step |

Nothing proposed is a deviation.

## Trade-offs

- **Twelve new rows on pages with room, not on Bars.** Bars is the crowded page and gets none.
- **What each Defaults button resets.** The new rows are cheap ones on pages with cheap ones. The Journal's Defaults still keeps the log. The Alerts, Journal, Layout and Trainers Defaults tooltips name the new rows.
- **Gray or hide.** A row under a check box grays. A row under a dropdown hides (options-ui-§22).
- **Graying a docked block's width** costs a player who sets it before detaching. The other choice is to leave it live with the sentence alone.
- **Hot paths.** `tests/perf.lua` has no hover scenario; D-4 adds one.
- **Test churn.** `tests/test_settings_rework.lua`, `tests/test_options.lua` and `tests/test_surface_options.lua` pin rows, sections and counts and move with D-1 to D-4, D-7 and D-10.
- **Smoke records.** Signed-off rows keep their sign-off, with new paths. The row that describes Broker > Feed is rewritten and owes a new one.

## Fixed-by-design draft

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| What the summary strip says | modules/Window.lua:643 | level, race, class, session skill-ups, next rank | the line has room for one short sentence; the whole strip has its own switch | a player asks for another figure or to drop one | pending |
| Gap between two columns | modules/Window.lua:46 | 6 px | geometry inside a window | a player asks for more room between the columns | pending |
| Place of a window opened for the first time | modules/Window.lua:64 | 30 px down and right of the one before | used once, before the player drags it | the windows gain a saved arrangement | pending |
| Block header height | modules/Blocks.lua:92 | 24 px | geometry inside a window: it holds the 18 px marks | the header marks change size | pending |
| Width of the name column | modules/Rows.lua:36 | 118 px | geometry inside a window: the bar takes the rest | a translated name is cut short, or a player asks | pending |
| Opacity of an unlearned row | modules/Rows.lua:39 | 80% | it only tells an unlearned row from a learned one, and *Show unlearned skills* hides them all | a player finds the rows hard to read | pending |
| Steps of By progress and By skill-up chance | modules/Rows.lua:195 | 95, 60 and 30%; 95, 80 and 50% | the chance steps stand for the game's own colors, and the progress ones only shade the bar | the game changes its skill-up colors | pending |
| Distances at which windows merge and split | modules/GroupsSnap.lua:41 | 24 and 128 px | the pair works only while the second is well above the first | windows merge when a player did not mean it | pending |
| Session, next rank, trainer, specialization and cap lines | modules/RowTooltip.lua:141-192 | shown when known | they are the tooltip's purpose; without them only the name and the bar are left | a player asks to drop one | pending |
| When a weapon reads low or far below | modules/RowTooltip.lua:189 | more than 10, and 25 or more, points under the cap | a word beside the exact number, apart from the alert's own gap | a player expects it to follow *Weapon skill gap* | pending |
| Row tooltip's least width, columns and insets | modules/RowTooltip.lua:69, 426-433 | 310 px, 360 px with the table | geometry inside a tooltip | a translated line does not fit | pending |
| Most pins on one feed | modules/Pins.lua:27 | 5 | the owner's ruling; more than five do not fit a broker cell | a broker display offers wider cells | pending |
| LDB tooltip's padding, scroll bar and wheel step | modules/BrokerPanel.lua:45 | 10, 8 and 40 px | geometry inside a tooltip | the panel's layout changes | pending |
| Which sound a toast plays | modules/Alerts.lua:516 | the library's alert sound | each alert has its own switch, and the sound is shared by every Ka0s toast | a player asks for another sound | pending |
| How many toasts show at once, and how skill-ups share one | modules/Alerts.lua:38, 43 | 3; skill-ups 5 seconds apart or less | the shared toast is what stops a fast craft from filling the screen | a player asks for more at once | pending |
| What counts as an untrained weapon | modules/Alerts.lua:40 | 5 points or fewer | a value with no meaning beyond the choice *Skip untrained weapons* | the starting rank changes | pending |
| How often one alert repeats | modules/Alerts.lua:166-240 | once a session for each skill, cap or currency | a repeat on each skill-up would be noise | a player misses an alert and asks for a reminder | pending |
| Journal row height, columns and pace card | modules/Journal.lua:72-79 | 18 px, 32 px on Alts, five lines | geometry inside a window; the window itself resizes | the Journal gains a compact view | pending |
| Characters side by side, entries in a filter menu | modules/Journal.lua:89; modules/JournalFilters.lua:27 | 12 and 20 at most | the row is built for 12, and the menu does not scroll | the shared menu learns to scroll | pending |
| Trainer popup's width, card and heading heights | modules/TrainerPopup.lua:49-54 | 380, 54 and 18 px | geometry inside a window | a translated trainer line does not fit | pending |
| Where the trainer popup opens | modules/TrainerPopup.lua:365 | 60 px above the center, each time | a companion of the Skills window, open for a moment, and it can be dragged | a player asks for it to remember its place | pending |
| Waypoint arrow's distances | libs/LibKa0s/WaypointArrow.lua:157 | 5, 30 and 300 yards | shared by every Ka0s arrow; 5 yards is speaking distance | a player says the arrow clears too soon or too late | pending |
| Which categories start folded | modules/Tree.lua:30 | all of Statistics, no other window | an open Statistics category is read from the client only when opened, so opening all would be slow | the client gives the values at once | pending |
| Simulator's time between steps | modules/Simulator.lua:32 | 3 seconds | a demonstration tool with its own step panel, pause and step buttons | a second scenario needs another pace | pending |
