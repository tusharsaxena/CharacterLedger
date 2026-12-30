# 02 - Findings: Ka0s Character Ledger, 2026-12-30

Anti-patterns #141 and #145 to #147 bind this addon's existing rows only once this bundle's rulings are applied. Until then each finding is a review item, not a violation. #142 to #144 bind a row added since v2.138.0.

## Coverage now

66 elements and knobs on WoW Forever: 32 with a control, 33 with none, 1 that cannot apply. `docs/settings-panel.md` has no `## Fixed by design` section, so none of the 33 is recorded as a choice (options-ui-§27).

## Missing (SC)

No P1 item: nobody has asked for a setting, and there is no register row to reopen.

| Id | Priority | Element | Where | Today | Rule | Decision |
|---|---|---|---|---|---|---|
| SC-1 | P2 | How long a toast stays, how big it is, its chat line, its sound channel | modules/Alerts.lua:33, :42, :176, :510 | 8 and 4 seconds, scale 1, always, Master | options-ui-§25 | D-1 |
| SC-2 | P2 | The Journal's scale, opacity and layer | modules/Journal.lua:1288 | 1, 100%, Medium. *Master scale* and *Master opacity* do not reach it | options-ui-§25 | D-2 |
| SC-3 | P3 | The trainer popup's scale and greatest height | modules/TrainerPopup.lua:49, :56 | 1, 600 px. *Master scale* does not reach it | options-ui-§25 | D-3 |
| SC-4 | P2 | Whether the row tooltip opens, and the click hints at its foot | modules/RowTooltip.lua:291, :692 | always, always | options-ui-§25 | D-4 |
| SC-5 | P2 | *Reset position* leaves out the Journal and the toasts | modules/Window.lua:1191; settings/General.lua:70 | the six windows only. `NS.Journal.ResetPosition` exists and only the tests call it | options-ui-§15, §33 | D-5 |
| SC-6 | P3 | The 24 other values marked `—` | the register draft in `03_PROPOSAL.md` | fixed, with no reason written down | options-ui-§25, §27 | D-6 |

## Misplaced (SL)

| Id | Place | Finding | Rule | Decision |
|---|---|---|---|---|
| SL-1 | Broker > Feed | Seven sections, over the ceiling of six. Six of them hold a single row, *Feed text*, until its preset is *Custom* (settings/Broker.lua:63). | options-ui-§34, §7 | D-7 |
| SL-2 | Bars > Main window, Detached windows, Main window tooltip, LDB tooltip | Ten, ten, seven and ten sections, over the ceiling of six (settings/Bars.lua:310). | options-ui-§34 | D-8 |
| SL-3 | Alerts > Muted weapons | Sixteen rows in one section, over the ceiling of twelve (settings/Alerts.lua:62). | options-ui-§34 | D-8 |

The fixed tabs are in order, every dependent row can be found from its parent, and the 2026-12-09 rework's moves all stand.

## Badly worded (SR)

### Layout (D-9)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-1 | Every host row on the eight tabs | No "Default: ..." sentence. The composed rows have it. | options-ui-§32 |
| SR-2 | *Lock this block*, *Block scale*, *Block width (px)* (settings/Layout.lua:200), *Equipped and below cap only* | They act only on a detached block, yet stay live while *Dock in the window* is on. | options-ui-§21, §32 |
| SR-3 | Detached windows > *Border style*, *Border thickness (px)* (settings/Layout.lua:143) | Not read while *Use the skin's border* is on, or while *Show border* is off, yet live in both. | options-ui-§21, §32 |
| SR-4 | *Window opacity* (`layout.detached.alpha`, settings/Layout.lua:117) | Reads out as 1 or 0.85; an opacity reads out in percent. | options-ui-§33 |
| SR-5 | *Window strata* (settings/Layout.lua:87) | "This window's layer. The layer this frame draws in." says one thing twice. *Detached block strata* does the same. | options-ui-§33 |
| SR-6 | *Block spacing (px)* | "Space between two docked blocks" is not the glossary's "Gap between ..., in pixels." | options-ui-§33 |

### Bars (D-10)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-7 | Every host row on the five tabs, the *Use the skin's color* companions included | No "Default: ..." sentence. | options-ui-§32 |
| SR-8 | *Primary professions*, *Secondary professions*, *Weapon skills*, *Other skills*, *Stats* (settings/Bars.lua:213) | *Color mode* picks a mode, and these belong to *By category*. They stay on the page in the other modes, where nothing reads them. *Stats* is also read in *By skill-up chance* (modules/Rows.lua:214). | options-ui-§22 |
| SR-9 | *Rank tier colors* | Works only in *By category*, yet stays live in the other modes. | options-ui-§22 |
| SR-10 | *Bar color* (settings/Bars.lua:345) | "The fill color while Color mode is Flat." It also fills a capped currency's bar in every mode (modules/CurrencyData.lua:311, modules/AltsTrees.lua:44). | options-ui-§32, #146 |
| SR-11 | Icon border, seven rows and *Border color* | Live while *Show icons* is off. *Icon size (px)* and *Icon zoom (%)* gray. | options-ui-§21, §32 |
| SR-12 | Bar border and Icon border > *Border style*, *Border thickness (px)* | Live while *Show border* is off. | options-ui-§21, §32 |
| SR-13 | The seven category and bonus swatches | Live while *Use the skin's colors* is on, when none is read. | options-ui-§21, §32 |
| SR-14 | *Font size* on the two tooltip tabs | "Size of ..." is not the glossary's "Height of the text, in points." | options-ui-§33 |

### Rows (D-11)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-15 | Tab *Other*, and Layout > Skills > *Other* (modules/Blocks.lua:51) | A catch-all name. The block's own title on screen is *Other skills*. | options-ui-§31, #145 |
| SR-16 | The LDB tooltip eye (settings/Rows.lua:101) | "a skill out of the Character Ledger feed's, a stat out of the Character Ledger Stats feed's". There is no feed named Character Ledger since the feeds became one for each window. | options-ui-§32 |

### Broker (D-12)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-17 | Every row on Feed and Tooltip | No "Default: ..." sentence. | options-ui-§32 |

### Alerts (D-13)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-18 | Every row on both tabs | No "Default: ..." sentence. | options-ui-§32 |
| SR-19 | *Weapons that alert*, *Weapon skill gap (points)*, the sixteen *Mute* rows | Live while *Weapon skill alert* is off. They have the "Needs ..." tail and no `disabledIf`. | options-ui-§32 |
| SR-20 | *Skill-up alerts for*, *Play a sound on skill up* | Live while *Skill-up alert* is off. | options-ui-§32 |
| SR-21 | *Play a sound* | Live while all three of its alerts are off. | options-ui-§32 |

### Journal (D-14)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-22 | All three rows | No "Default: ..." sentence. | options-ui-§32 |

### Trainers and Waypoints (D-15)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-23 | *Show all trainers*, *Use the skin's color*, *Show waypoints with*, *Say where in chat*, *Show Character Ledger's arrow* | No "Default: ..." sentence. | options-ui-§32 |
| SR-24 | *Trainer name color* | "The trainer's name in the trainer popup." does not say it is a color. | options-ui-§33 |

General has no finding: its rows are the library's.

## Upstream items

| Id | Finding | Rule | Decision |
|---|---|---|---|
| UP-1 | The arrow's settings block in `LibKa0s-WaypointArrow-1.0` leaves *Arrow style* to *Lock the arrow* live while the host's arrow switch is off, and takes no parent to gray them by or to name in a "Needs ..." tail (`WaypointArrowSettings.lua:161`, `:423`). A `needs` and a `disabledIf` option on `SettingsRows` would do it. | options-ui-§32, §21 | D-16 |
| UP-2 | The same block's *Font flags* says "the Font outline setting on this addon's Skin tab" (`WaypointArrowSettings.lua:87`); the location is written "the General page > Skin". | options-ui-§21 | D-16 |

## Side findings

- The row tooltip's *low* and *far below* are fixed at 10 and 25 points and do not follow *Weapon skill gap (points)* (modules/RowTooltip.lua:189). It is in the register draft, since the words and the alert answer different questions.
- Two comments give an old place: modules/RowTooltip.lua:194 has *Explain stats and weapon skills* under Bars (it is on Layout > Character Stats), and modules/BarStyle.lua:156 has *Thresholds in the row tooltip* under Bars > Main window (it is on Bars > Main window tooltip).

## Taste notes

- Several check boxes are bare nouns: *Spark*, *Expiry timer*, *Thresholds in the window*, *Rank cap alert*. The glossary's forms are *Show ...* and *Enable ...*, but its *Not* column does not list a bare noun.
- *Block* as the one section name on Currencies, Reputations and Statistics. The 2026-12-09 rework chose it.

## For another part

Nothing: all three parts ran.

## Carried forward

- From `docs/settings-rework/2026-12-09/`: no open item. Its approved layout is taken as ruled and not asked again.
- The audit of 2026-12-30 (SM-28 to SM-33) has no settings-panel finding. Its SM-28 is the LDB feed's tooltip staying up at a disable, a defect and not a missing setting.
