# Settings panel — Ka0s Character Ledger

The panel is LibKa0s-Options-1.0's, built from the schema (options-ui). Its category registers at
login; each page body builds on its first show. Nine sub-pages plus the landing page: General, Layout,
Bars, Rows, Broker, Alerts, Journal, Trainers and Waypoints, and Profiles. The settings rework of
2026-12-09 ([settings-rework/2026-12-09/](settings-rework/2026-12-09/)) retired the Skills and
Tooltips pages, giving Layout one tab per window; every row kept its schema path.

| Page | Tabs | Covers |
|---|---|---|
| Ka0s Character Ledger (landing) | none | The logo, the tagline and the slash command list |
| General | Master controls, Window, Skin, Keybindings | Master controls, the fade, the skin, the key bindings (one per family window and the Journal) |
| Layout | All windows, Professions, Skills, Character Stats, Currencies, Reputations, Statistics, Detached windows (one tab per window, the 2026-12-09 rework) | All windows: *Spacing and clicks* (Block spacing, which the LDB tooltip's Main window style reads too, and where a row opens from: Full row or Go icon only, round 8), *Row tooltip* (*Show row tooltips*, *Show click hints*), then *Block order*, dragged. Each window's tab (SMW-04): *Window* (its width, maximum height, shrink to fit, summary strip, column count, one or two, and strata, `windows.<family>.*`), then one subsection per block, headed by the block's short name (*Block* on a tree family's tab), each with show, dock, collapse, lock, sort (Sort rows by), scale, width (*Block width (px)*, 200 to 600, which the detached window's corner grip writes; a merged window's columns take the widest member's, FB-SM-04) and Show rows (its header's filter, round 7); the weapon block adds its compact filter (equipped and below cap only). Professions ends with *Gathering hints* (`skills.helperTooltip`, `skills.helperHint`, off by default) and Skills' Window with *Show unlearned skills* (`skills.showUnlearned`), moved off the retired Skills page; Character Stats' Window ends with *Explain stats and weapon skills* (`tooltips.row.explain`, on by default, GitHub issue #20). Detached windows: every detached window's scale, opacity, strata, background and border |
| Bars | Main window, Detached windows, Main window tooltip, LDB tooltip, Journal (GitHub issue #1: one tab per surface) | Each tab's subsections in this order (options-ui-§16 U-10b), each only where its surface draws it: Size, Fill, Content, Font, Background, Bar border, Colors, Marks, Icon, Icon border. Main window: the bar heights and fill direction; the composed fill, background, border and font blocks; the color mode and palette (one Colors subsection); what rows show, the bar text (a presets dropdown plus Custom) and position; Rank tier colors (each tier a darker shade of the category color, By category only; the trainer popup's rank headings take the same shades, GitHub issue #4), thresholds in the window (off by default), timer and spark (off by default); the rows' icons (show, size, zoom, and the composed border on the icon family with Use the row's color). Each other tab: *Link to Main window* (`surfaces.<s>.linked`, on) and its hint, then its own heights and its look at `surfaces.<s>.*`, dimmed while linked; the row tooltip's Size (heights, bar width and font size) and thresholds (on; round 6, R6-4), the LDB tooltip's Classic Size (heights, bar width and font size, hidden in the Main window style, where a note under the heading names Broker > Tooltip > Style and size) and the Journal's bar height sit on their tabs. No preview bar: the open window restyles live (owner feedback round 4) |
| Rows | Primary, Secondary, Weapons, Other skills, Base and Combat, Spell and Regen, Defense and Resists, Utility (one tab per block with rows, round 9) | Every catalog skill and stat once, each on its block's tab under the block's heading: a boxed row (icon, name) with two eyes, the main window's Hide (`skills.hidden.<key>`, `stats.hidden.<key>`) and the LDB tooltip's (`broker.tooltip.hiddenSkills.<key>`, `hiddenStats.<key>`); a Window / LDB tooltip caption line on top; each heading's two eyes show that group's hidden rows again (round 5, R5-11..R5-13) |
| Broker | Feed, Tooltip, Pins | The six feeds' text templates under *What each feed shows* (a presets dropdown plus Custom each; SMW-05) and the skill-up flash; the LDB tooltip's *Style and size* (Tooltip style, Apply skin to the tooltip in Classic, Width and Height in Main window, each style's rows hidden in the other, options-ui-§22), then each feed's section switches, one per block of its family (the three tree feeds' one each merged under *Currencies, reputations and statistics*); each feed's pins, up to five, reordered and unpinned (SMW-06, per character) |
| Alerts | Alerts, Muted weapons | Alerts, one subsection per subject (the 2026-12-09 rework): *Rank and currency caps* (the rank-cap alert, its chat line, `alerts.capChat`, the currency cap alert, `alerts.currencyCap`, off by default, SMW-09); *Weapon skills* (the weapon-gap alert, which weapons alert, the gap); *Skill ups* (the skill-up alert and which skills it reads, round 4); *Sound* (Play a sound, for the rank cap, weapon skill and currency cap toasts, Play a sound on skill up, and the *Sound channel* both follow, `alerts.soundChannel`); *Toasts* (Toast duration, Skill-up toast duration and Toast scale, `alerts.toastSeconds`, `.skillUpSeconds`, `.toastScale`; the settings review of 2026-12-30). A row under an alert is grayed while that alert is off. Muted weapons: one Mute row per weapon, each tooltip ending "Needs Weapon skill alert. (Alerts > Alerts)" |
| Journal | Journal | *Log and alts*: Skill-ups kept per character (reputation and currency changes share the ring, SMW-08/09), the Log tab's range (the window's own picker writes the same row), the Alts sub-tab on open (Statistics has none). *Window* (the settings review of 2026-12-30): *Journal scale*, *Journal opacity* and *Journal strata* (`journal.scale`, `.alpha`, `.strata`), the Journal's own, since Master scale and Master opacity never reach it; each write runs `NS.Journal.ApplyGeometry`, and the window grows in place |
| Trainers and Waypoints | Trainers, Waypoints (two tabs, FB-SM-06) | Trainers: one *Trainer popup* subsection, Show all trainers (`trainers.showAll`, `solo`, first; round 2 of GitHub issue #3: the trainer popup lists every rank's trainers, Artisan first, and marks the next rank's; the popup's own check box writes the same row), then *Popup scale* and *Maximum popup height (px)* (`trainers.popupScale`, `.popupMaxHeight`, live on an open popup; the settings review of 2026-12-30), then the trainer popup's Trainer name color with Use class color and Use the skin's color (on by default: the skin's accent). Waypoints: *Map pin and chat*, then *Arrow*, *Arrow text* and *Arrow position*. Show waypoints with (`waypoints.provider`, LibKa0s#141's shared list, the owner's R14; it replaced round 7's Waypoint method and R8-CL3's Arrow source at schemaVersion 23): Automatic, the default (TomTom's waypoint and arrow when the real TomTom is installed, AF-SM-TOMTOM, otherwise the map pin and Character Ledger's arrow), TomTom (the same, kept as the pick), Character Ledger's arrow (the map pin and this addon's arrow even with TomTom installed; TomTom is never called, and with no pin it prints to chat) or Chat only; the chat line (Say where in chat, `waypoints.announce`); the Arrow subgroup (*Waypoint arrow* until the 2026-12-09 rework): Show Character Ledger's arrow (on by default: a map pin comes with Character Ledger's own arrow and the game's arrow stays off; round 6, R6-11), then `LibKa0s-WaypointArrow-1.0`'s settings block (round 8, R8-5): Arrow style (Flat, Ridge, Raised, Faceted, On the ground; Raised by default), Use the skin's colors (on: the skin's accent far away, its good color near), Far color and Near color (grayed while the skin's colors are on; the distance fade kept) and Arrow scale (0.5 to 2); round 9 (R9-1): the library's Text block under Arrow text (Font, Font size, Font color, Use class color, Font flags, Font shadow, Use the skin's font, and from LibKa0s v1.108.0 Use the skin's color and Use the skin's shadow, both on by default, then Text position: Below, Above, Left, Right or Hidden; Show the trainer's name; Distance units: Yards or Compact) and its Position block under Arrow position (X offset and Y offset from the screen's center, Lock the arrow, and a Reset position button, the block's `afterSubgroup` hook); dragging the arrow moves the two sliders |
| Profiles | none | AceDB profiles: switch, copy, reset, delete |

Every page but General and Profiles is declared through `NS.RegisterSchemaPage(key, title, spec)`
(`settings/OptionsSetup.lua`): a canvas subcategory drawn by `H.RenderTabbedSchema`, its Defaults
button restoring the page; `spec.afterSubgroup` hands RenderRows' hooks through (round 9: Trainers
and Waypoints > Arrow position's Reset position button). Every display row's `onChange` is `NS.ApplyLook`, which sends one
`LAYOUT_CHANGED` per write (one per bulk reset, on the next frame), so the window, the detached
blocks and the Journal restyle at once. The block rows `layout.blocks.<id>.docked`
and `.collapsed` store through their `set` (`NS.Blocks.StoreDocked` / `StoreCollapsed`, which wait
out combat), and every other actor (the header, the detached frame's buttons, the drag list) writes
them through `NS.SetByPath`; the Hide rows (`skills.hidden.<key>`, `stats.hidden.<key>`,
`broker.tooltip.hiddenSkills.<key>`, `broker.tooltip.hiddenStats.<key>`, sets) read and write
through `get` / `set`, and an undrawn whole-set row per set (type `set`) lets the Rows page's
Defaults clear a key with no row of its own. Each page's Defaults restores its own rows only: the
Broker page's leaves the hidden rows hidden (and its pins, which are no schema rows), the Rows page's
shows every one again. Each Defaults tooltip lists what it resets.

The text templates (`bars.textTemplate`, each unlinked surface's own, and each feed's
`broker.feeds.<family>.template`) are two rows each, built by
`NS.TemplateRows` (`settings/OptionsSetup.lua`): a session-only presets dropdown
(`bars.textPreset`, `broker.feeds.<family>.preset`) whose last choice is *Custom*, and the stored
template itself as an EditBox (`dialogControl = "EditBox"`), drawn only while the dropdown reads
Custom (`shownWhen`). The dropdown reads the preset the stored string matches, else Custom; a
preset writes its template through `NS.SetByPath`; Custom writes nothing and shows the box, which
is LibKa0s's save box (OptionsSaveBox minor 1): it stores on Enter or its Save button, shows whether
its text is stored, and keeps unsaved text through a redraw until it is saved, taken back with Escape,
or a Defaults, a reset or a profile change forgets it (`O.DropSaveDrafts`). The stored value is the template string, so a string matching no preset reads as
Custom with its text in the box. No string row may be drawn without `values` or a `dialogControl`
(LibKa0s's empty-dropdown line; `tests/test_template_rows.lua` holds the whole schema to it).

What follows the skin: every composed block on the Bars page carries its `*FromSkin` companion,
default on (skinning-§6), and so does the palette (`bars.colors.fromSkin`, *Use the skin's colors*):
while it is on the category and bonus colors are the skin's owner tokens `cl.cat.*` and
`cl.bonus*`, which keep the mockup's colors apart under every skin. The window, block headers, tooltips, toasts, the Journal and the trainer
popup take their fonts, colors, textures and borders from the skin and the Skin tab's font,
texture and outline overrides; they have no per-element rows.

## Landing

Drawn by the library from `NS.LANDING` (`settings/General.lua`): logo `media/logos/characterledger.logo.tga`,
the TOC's `## Notes`, and one row per `NS.COMMANDS` entry. No tab strip (options-ui-§13).

## General

### Master controls

Composed by `H.MasterControls` with General visibility omitted (the window is opened by the player):

| Row | Schema path |
|---|---|
| Enable Character Ledger | `enabled` |
| Master scale | `scale` |
| Master opacity | `alpha` |
| Lock frame | `locked` |
| Debug console | `state.debugConsole` (session) |
| Minimap button | `global.minimap.shown` (inverts onto `global.minimap.hide`) |
| Test mode | `state.testMode` (session) |
| Sim mode | `state.sim` (session; composed from `NS.IsSimMode` / `NS.ToggleSim`) |
| Reset position | button: `NS.MainWindow.ResetPosition` (the six windows), `NS.Journal.ResetPosition` and the alert toasts' `ResetPosition` (the settings review of 2026-12-30); a detached block and the waypoint arrow stay |
| Reset all settings | button: the confirmation, then the profile reset; the press and the accept refuse in combat through `O.RefuseInCombat` (the `/cl resetall` popup keeps the slash verb's own rule) |

### Window

The library's three fade rows and its Tool window scale (`H.FadeRows{ base = "general", owner = addonName, toolScale = TOOL_SCALE }`, LibKa0s#98, #167 and #179;
WowAddonStandards v2.133.0, options-ui's Window tab), after Master controls and before Skin:

| Row | Schema path | Default |
|---|---|---|
| Fade windows and displays | `general.fade` | on |
| Fade-in duration (s) | `general.fadeIn` | 0.2 (0 to 1 in 0.05 steps; 0 shows at once) |
| Fade-out duration (s) | `general.fadeOut` | 0.2 (0 to 1 in 0.05 steps; 0 hides at once) |
| Tool window scale | `general.toolScale` | 1 (0.5 to 2 in 0.05 steps): the size of the debug console, copy, simulator, performance and skin picker windows, separate from Master scale |

The two duration sliders are disabled while the fade is off; Tool window scale never is. A write to it resizes the
open windows at once, each around its own center (the row's `onChange` is the library's). Its tooltip is the library's too, composed
from the windows `settings/General.lua`'s `TOOL_SCALE` names: "Scales this addon's debug console, copy, simulator, performance and
skin picker windows. Separate from Master scale." The library reads the three keys back through
`W.RegisterFade(addonName, ...)` (`NS.Fade.Register`, OnInitialize) at every show and hide, so a write or a
profile switch takes at once. The library-absent build draws no Window tab (its `H.FadeRows` stub answers no rows).

### Skin

The library's Appearance tab over `skin.source`, `skin.skin`, `skin.ignorePanel`, `skin.ignoreFonts`,
`skin.font`, `skin.texture` and `skin.outline`, written through `NS.WriteSkinChoice`.

### Keybindings

The library's Keybindings tab over `NS.BINDINGS`: Toggle Professions window, Toggle Skills window, Toggle
Character Stats window, Toggle Currencies window, Toggle Reputations window, Toggle Statistics window (SMW-04) and
Toggle journal. Keys stay the client's and are never stored in a profile (options-ui-§20).

The launcher's right-click menu lists Enabled, Locked, Test mode, Sim mode, Show window and Journal; Show window
is the Professions window (SMW-04; the other five have no row while the library takes two extras at most) and
shares its handler with `/cl professions` and its key binding (`/cl toggle` shows or hides every window, R5-SM-05), and Sim mode its handler (`NS.ToggleSim`)
with the Master-controls Sim mode box and the bare `/cl sim`.

## Layout

One tab per window (the 2026-12-09 rework; eight labels, the options-ui-§13 ceiling), declared in
strip order: **All windows** (*Spacing and clicks*, *Row tooltip*, then *Block order*), then Professions, Skills,
Character Stats, Currencies, Reputations and Statistics, each a *Window* subsection and one subsection
per block, then **Detached windows**. The block subsections take the block's short name
(`NS.BlockDefs[id].short`, the Rows page's tab words: Primary, Secondary, Weapons, Other skills, Base and Combat,
Spell and Regen, Defense and Resists, Utility), and a tree family's one block is *Block*, since its short
name is the tab's. *Other skills* is the one name the settings spell out (`NS.BlockWord`, the settings review of
2026-12-30): the Journal's sub-tab and a merged window's title keep *Other*. Professions ends with *Gathering hints* (*Gathering and fishing hints*,
`skills.helperTooltip`; *Hint under the row*, `skills.helperHint`), and the Skills tab's Window ends with
*Show unlearned skills* (`skills.showUnlearned`): the retired Skills page's three switches, paths kept.
The Character Stats tab's Window ends with *Explain stats and weapon skills* (`tooltips.row.explain`, on by
default, GitHub issue #20): what a stat's or weapon skill's value does in game, under its numbers in the row
tooltip (`modules/StatMeaning.lua`). It sits on Character Stats because most of what it explains is there; the
Skills window's weapon and Defense rows follow it too.

Each family window's *Window width* and *Window height* (`windows.<family>.width`, `.maxHeight`; schemaVersion 14
moved the one window's `layout.width` and `layout.maxHeight` to the Professions window's) are also what that
window's resize grip writes on its release (AF-SM-RESIZE), so the two sliders follow a drag; the
grip's bounds are their ranges. With *Shrink to fit the rows* on, the dragged height is the most the
window grows to, as Window height is.

Each window's Window subsection also has *Columns* (`windows.<family>.columns`, One column / Two columns: the docked blocks
fill two columns, each Window width wide, the shorter column first) and *Window strata*
(`windows.<family>.strata`). All windows > Spacing and clicks holds *Block spacing (px)* (`layout.blockGap`,
which the LDB tooltip's Main window style reads too) and *Open a row from*
(`layout.openFrom`, round 8, R8-1: *Full row*, the default, a left click anywhere on a main window,
detached or merged window row does what its go icon does, the crafting and character-panel rows'
secure overlay laid over the whole hovered row; *Go icon only*, the go icon alone, the rest of the
row linking on a shift-click and opening the row menu on a right-click; the row tooltip's click
hint says which). *Row tooltip* (the settings review of 2026-12-30) holds *Show row tooltips* and *Show click
hints* (`tooltips.row.show`, `.hints`, both on; the second needs the first): they reach every window, the detached
blocks and the Journal's Alts cells, never the LDB tooltip's Classic style. `modules/RowTooltip.lua` keeps both in a
record that each `LAYOUT_CHANGED` drops, so a hover reads no setting for them. With the tooltip off, a row still
lights and still opens on a click. *Detached block strata* (`layout.detachedStrata`) is on the Detached windows tab
(round 5, same path, nothing migrated). The two strata rows offer
Background, Low, Medium and High (`NS.Constants.LAYERS.STRATA_CHOICES`, frame-layering-§1) and
their tooltip is the library's `O.StrataTooltip`; the window's row applies through
`NS.MainWindow.ApplySettings`, the crafting overlays sit one strata above the host's on the sync that
follows, and the trainer popup opens one strata above the higher of the two.

The Detached windows tab (round 5, R5-7) styles every detached window at once, and a merged group's
window too (`NS.Detached.ApplyStyle(frame)`); every row's onChange is `NS.ApplyLook`, so the write's
`LAYOUT_CHANGED` re-renders each open one. Its subsections:

- *Window*: *Window scale* (`layout.detached.scale`, 0.5 to 2, multiplying each block's own *Block
  scale*), *Window opacity* (`layout.detached.alpha`, 0 to 1, the whole window) and *Detached block
  strata*. There is no *Title band* row: a detached or merged window always shows its band and marks (TB-CL,
  owner ruling D3; its On hover and Never are retired and schemaVersion 22 drops the stored value).
- *Background*: the composed color pair (`bgColor`, `useClassColorBg`, options-ui-§16's background
  rule) and *Use the skin's background* (`bgFromSkin`, on by default, skinning-§6). On, the skin's
  window fill (`S.Shell`); off, the swatch on a fill of the window's own, over the skin's and under
  the band. The composer's own swatch companion (`bgColorFromSkin`, LibKa0s v1.108.0)
  is left out (the *Background* group's `omit` in `settings/Layout.lua`), so one switch governs the fill.
- *Border*: the composed border block with its *Show border* toggle (`border`, `borderStyle`,
  `borderSize`, `borderColor`, `useClassColorBorder`) and *Use the skin's border* (`borderFromSkin`,
  on by default). On, the skin's window edge; off, the style, thickness and swatch on edges of the
  window's own (`NS.Chrome.PaintBorder`); Show border off draws neither. The composer's per-part
  companions (`borderStyleFromSkin`, `borderColorFromSkin`) are left out the same way
  (the *Border* group's `omit`).

A block's *Lock this block*, *Block scale*, *Block width (px)* and the weapon block's *Equipped and below cap
only* act on its detached window alone, so they gray while *Dock in the window* is on (`NS.GrayWhile`,
`settings/OptionsSetup.lua`); *Border style* and *Border thickness (px)* on Detached windows gray while the skin's
border, or none, is drawn.

The Block order list sits under All windows > Block order: the rows `layout.blocks.<id>.order` are
`skipRender` and declare the heading, and the page's `afterSubgroup["Block order"]` hook draws the note
and the list (until the 2026-12-09 rework it was a host tab of its own): one boxed row per block in `NS.Blocks.Ordered()` on `NS.OptionsList`
(`settings/BoxList.lua`, ConsumableMaster's Priority list look: a 28 px box, a 4 px gap, the `segment`
handle), dragged through LibKa0s-Widgets-1.0's pooled `ReorderPool` (options-ui-§18; FU-CL-BOX, the owner's
call C6: one list kept per page, its rows and their AceGUI widgets built once and bound again, heading lines as
its `fixed` rows; it stayed on `ReorderList` until LibKa0s v1.139.0 gave the pool kinds and host widgets); a drop calls
`NS.Blocks:Move(from, to)`, and the row's eye writes `layout.blocks.<id>.shown`. The Rows page's tabs,
one per block with rows, are host tabs keyed by their group the same way (see [Rows](#rows)). The note
above each list, and the one above the Broker page's Pins lists, is `H.TextRow(ctx, text, { gapBelow = true })`:
the library's row gap, `ROW_VSPACER` (8 px), under it (LibKa0s#127, OptionsWidgets minor 47), never a copied number. Each page's
pooled lists are parked off their holder before every render (`spec.beforeRender`), and by the holder's own
`OnRelease` where a tab-strip click clears the page without the renderer, so AceGUI never takes them back with
the page.

The Skills tab's Weapons subsection adds *Equipped and below cap only*
(`layout.blocks.weapon.belowCapOnly`): the detached block keeps the equipped weapons and the
learned skills below their cap, redrawn on the write's `LAYOUT_CHANGED`. Every block's subsection
has *Show rows* (`layout.blocks.<id>.filter`; the weapon block's, round 5, R5-10; every block's,
round 7, R7-1), the header's filter mark as a dropdown of the block's own set: Primary and Secondary
All, Below cap, At cap (needs training); Weapon Skills All, Learned, Equipped, Below cap; Other
skills All, Learned, Below cap; each stat section All, Non-zero. It narrows the main window, the
detached frame, a merged section and both LDB tooltip styles alike. The Journal's size
(`journal.size`, the resize grip) and every `point` are drag state with no row.

## Broker

The feed's right-click opens this page by its key (`NS.Broker.SETTINGS_PAGE = "broker"`, through
`NS.Helpers.OpenOptionsPanel`); with the library absent it opens the main settings panel.

- **Feed**: *What each feed shows*, one row per feed (SMW-05; one section since the settings review of 2026-12-30),
  *Professions feed text* and so on (`broker.feeds.<family>.template`, a presets
  dropdown plus Custom, whose box reads *Professions custom text*; schemaVersion 15 moved the one `broker.template` to the Professions feed's). Professions
  offers pinned skill and gains (its default), pinned skill, lowest profession and gains, last skill-up and gains,
  equipped weapon and Defense, pinned skill and crit, crit and speed; Skills pinned skill, equipped weapon and
  Defense, last skill-up and gains; Character Stats pinned stat, crit and speed; Currencies, Reputations and
  Statistics the pinned element. With nothing pinned a `{pinned}` feed reads its family's short name. Then
  *Skill-up flash* (`broker.flashSeconds`).
- **Tooltip**: first *Style and size* (moved off the retired Tooltips page in the 2026-12-09 rework, paths
  kept): *Tooltip style* (`tooltips.ldb.style`: *Main window*, a new profile's default, or *Classic*, round 6,
  R6-10), *Apply skin to the tooltip* (`broker.tooltip.skin`, Classic only), *Width (px)* (`tooltips.ldb.width`,
  420, counted as each window's *Window width (px)*; at the narrow end the title moves left of the gains text
  and truncates rather than draw over it) and *Height (px)* (`tooltips.ldb.height`, 560, the tallest it grows
  before it scrolls), both Main window only. Each style's rows are hidden, not dimmed, in the other
  (options-ui-§22), and every write closes the open LDB tooltip (`NS.ClosesLdb`). No *Open a row from* (SMW-07
  retired `tooltips.ldb.openFrom`: a tooltip's rows take no click, only a section's header acts, R5-SM-02).
  Then one subsection per feed, a switch per section, its family's blocks (`broker.tooltip.sections.<id>`: the
  skill blocks and the four stat blocks), and *Currencies, reputations and statistics*, the three tree feeds'
  one switch each under one heading; all on by default.
- **Pins** (SMW-06, `settings/BrokerPins.lua`): each feed's pins (`char.pins.<family>`, per character, up to
  five) in their order, each feed one flat drag list of its own (a handle on each pin, the drop moving it
  within its feed alone, `NS.Pins.Move`; options-ui-§18, the settings rework's SF-2) with an Unpin mark. A row is pinned from its menu in its window
  (*Pin to the <window> broker*, a toggle that never removes another pin); `{pinned}` joins a feed's pins with
  " · ", `{pinned1}` to `{pinned5}` show one each, and the tooltip lists them first.

The tooltip's Hide rows moved to the [Rows](#rows) page (round 5, R5-13), same paths.

## Rows

Owner feedback round 5 (R5-11..R5-13, `settings/Rows.lua`). One page in place of the Skills page's
Professions and Weapons tabs, the Stats page (its General tab drew nothing: its one row was the
undrawn whole-set row) and the Broker page's Tooltip skills and Tooltip stats tabs. Since round 9 it
has one tab per block, labeled with the block's short name (`NS.BlockDefs[id].short`, its full title as
the tooltip) in the default block order (`NS.BLOCKS`), each drawing only its block: one tab drawing
every skill and stat built some hundred widgets per render and lagged. Each tab is a host tab over `NS.OptionsList` (`settings/BoxList.lua`) begun with two action
columns 84 px wide (`actionWidth`) and the name at 0.62 of the row (`labelWidth`):

- an unboxed caption line (`NS.OptionsList.Header`) naming the columns, *Window* and *LDB tooltip*;
- the tab's block, a heading line with the block's window title and
  one eye per column: it shows every hidden row of that group in that column again, as one act
  (`SetMany`, one `LAYOUT_CHANGED`), dimmed when nothing there is hidden;
- per skill (by catalog category) or stat (by group), a boxed row: its icon, its name (dimmed while
  hidden from both) and two eyes, each writing its row through the seam: `skills.hidden.<key>` /
  `stats.hidden.<key>` (the window and the detached blocks) and `broker.tooltip.hiddenSkills.<key>` /
  `hiddenStats.<key>` (the LDB tooltip). Neither set reaches the other.

The page's Defaults restores both hidden sets (every per-key row and the four whole-set rows). The
row menu's Hide and a header's restore eye write the same rows; every write redraws the page
(shown: at once; hidden: on its next show), a bracketed batch (a heading's show-all, Defaults) once
on the next frame, so the eyes always stand as stored. A block reorder (Layout > All windows) moves
the window's blocks, not this page's tabs. Nothing moved path, so no schemaVersion step.

## Bars

The page is one tab per surface (GitHub issue #1, docs/superpowers/specs/2026-11-29-surface-looks-design.md):
Main window, Detached windows (merged windows follow them), Main window tooltip, LDB tooltip and
Journal. The five tabs it had before (Bar, Colors, Text, Marks, Icons) are subsections, in the
design's §4.1 order: Size, Fill, Content, Font, Background, Bar border, Colors (Color mode, then *Use
the skin's colors* and the palette), Marks, Icon and Icon border. One builder (`lookRows` in
`settings/Bars.lua`) emits a surface's look rows from its path prefixes and defaults, reusing the
library's composers; the applies matrix (design §4.4) leaves out what a surface does not draw.

- **Main window**: Size (`bars.height`, `bars.rowHeight`, which the detached windows and the LDB
  tooltip's Main window style use too), then main's look at the `bars.*` and `icons.*` paths of
  before.
- **Every other tab** opens with *Link to Main window* (`surfaces.<s>.linked`, on by default) and,
  while it is on, the hint "Linked to Main window. Untick Link to Main window above to give this
  tab its own look.", both unheaded. While linked the surface draws main's look and its mirror rows
  (`surfaces.<s>.bars.*`, `surfaces.<s>.icons.*`) are dimmed (`NS.GateOnLink`, over `NS.GrayWhile`, which keeps each row's
  own dims once unlinked); unticking lifts them in place and draws the surface from its own values,
  which start at the addon defaults (no seed). The tab's own rows are always read and never dimmed.
- **Detached windows**: no Size (it takes main's heights); the whole look, icons included.
- **Main window tooltip**: Size (`bars.tooltipHeight`, `bars.tooltipRowHeight`, then *Bar width (px)*
  `tooltips.row.barWidth` and *Font size* `tooltips.row.fontSize`, all moved from the retired Tooltips page); no Content, Font or icons (one bar, no text) and no Expiry timer; Marks ends with
  *Thresholds in the row tooltip* (`bars.markersTooltip`, moved from Main window, read whatever the
  switch says).
- **LDB tooltip**: Size (`bars.miniHeight`, `bars.brokerRowHeight`, *Bar width (px)* `tooltips.ldb.barWidth`
  and *Font size* `tooltips.ldb.fontSize`, all moved from the retired Tooltips page), shown under the
  Classic style only; under Main window the Size heading keeps one note, "These sizes apply in the Classic
  style. Tooltip style is on Broker > Tooltip > Style and size." *Thresholds in the LDB tooltip* (and
  *Thresholds in the detached windows* on that tab) name their own surface; the bar text, its position, Font, *Expiry timer*, Icon and Icon
  border are the Main window style's and hidden under Classic, where Content keeps one note naming them
  and Broker > Tooltip > Style and size (options-ui-§22, a selector on another page or tab; its list is
  built from what the tab hides). The *Custom text* box shows only while its
  preset reads Custom **and** the style is Main window (`shownWhen = { all = ... }`, OptionsSwitch
  minor 2, LibKa0s#125; ruling L1). Every write on the tab closes the open LDB tooltip (`NS.ClosesLdb`).
- **Journal**: Fill ends with *Bar height (px)* (`bars.journalHeight`, 3 to 16 as `miniHeight`) and
  *Spark*, its one mark; Colors has no bonus swatches; no Content, Font, Marks or icons.

A row that nothing reads does not sit live (the settings review of 2026-12-30, D-10). By *Color mode*
(options-ui-§22): the Primary, Secondary, Weapon and Other skills swatches and *Rank tier colors* show in *By category*
alone, *Stats* in *By skill-up chance* too, and the two bonus swatches always. By a check box (options-ui-§21): all
seven swatches gray while *Use the skin's colors* is on, a border's style and thickness while its *Show border* is
off, and the icon's size, zoom and whole border while *Show icons* is off. Each gray row says why. The host's own
rows say their defaults through `NS.SayDefaults`, the composed ones through the library.

Each tab but Main window ends with **Copy settings from** (options-ui-§21, ruling C1): *Source tab*
(`surfaces.<s>.copyFrom`, session-only: Bars > Main window and every other surface tab, never the
tab itself; it declares the heading) and *Copy settings…*, drawn by the page's `afterSubgroup` hook.
The button's tooltip is generated from the tab's own rows: the subsections it copies, what it does
not copy (*Link to Main window*, *Source tab* and the tab's own Size rows and thresholds), and on the
LDB tab what Classic hides but the copy still writes. The click asks first
(`CHARACTERLEDGER_COPY_SETTINGS`, "Copy settings from <source> onto <tab>? ..."); accepting copies
the source tab's own values (even while it is linked) onto every gated row of the tab that the source
tab also has, deep-copied, in one bulk run with one redraw. The switch, the heights and the pickers
are never written. The library refuses the click in combat, and the popup's accept refuses too,
through the library's `O.RefuseInCombat` (LibKa0s v1.130.0, options-ui-§2): its gray notice once per
combat, no line of the addon's. The picker and the button are never dimmed: a copy works while linked,
and nothing changes on screen until the tab is unlinked.

The page's Defaults covers every tab, each *Link to Main window*, the heights and the two tooltips'
bar widths and font sizes.

Bars > Main window > Fill opens with *Fill direction* (`bars.fillDirection`, Left to right /
Right to left): every bar on the Main window and on every tab linked to it anchors its fill (or its
tier segments), bonus, spark and markers from that edge.

Bars > Main window > Content opens with *Rows show* (`bars.rowDisplay`: Bar and value / Bar
only / Value only), one setting for skill rows and stat rows alike (Detached windows and LDB tooltip
have their own while unlinked). The window's rows and the
detached blocks' (both laid by `NS.Blocks.LayRows` through `NS.Rows`) and the broker tooltip's lines
honor it: Bar only drops the value text (an unlearned skill keeps its *Not learned*), Value only
draws the value in the bar's place, a skill's shaped by the bar text template. The row tooltip's
bar and the Journal's Alts mini bars are not rows and always draw. It replaced the old Stats page's
`stats.display` (schemaVersion 2, [schema.md](schema.md)).

The page has no preview bar (owner feedback round 4 removed the pinned Fishing 107 +25 / 150):
every write restyles the open window and detached blocks at once.

## Profiles

AceDBOptions drawn by AceConfigDialog into the page ([profiles.md](profiles.md)).

## Fixed by design

What the settings review of 2026-12-30 found a player might ask to change, and the owner ruled stays as it is
(docs/settings/2026-12-30/, D-6). A later review does not raise a row again until its *Re-open when* holds.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| What the summary strip says | modules/Window.lua:641 | level, race, class, session skill-ups, next rank | the line has room for one short sentence; the whole strip has its own switch | a player asks for another figure or to drop one | 2026-12-31, settings/2026-12-30 |
| Gap between two columns | modules/Window.lua:46 | 6 px | geometry inside a window | a player asks for more room between the columns | 2026-12-31, settings/2026-12-30 |
| Place of a window opened for the first time | modules/Window.lua:64 | 30 px down and right of the one before | used once, before the player drags it | the windows gain a saved arrangement | 2026-12-31, settings/2026-12-30 |
| Block header height | modules/Blocks.lua:92 | 24 px | geometry inside a window: it holds the 18 px marks | the header marks change size | 2026-12-31, settings/2026-12-30 |
| Width of the name column | modules/Rows.lua:36 | 118 px | geometry inside a window: the bar takes the rest | a translated name is cut short, or a player asks | 2026-12-31, settings/2026-12-30 |
| Opacity of an unlearned row | modules/Rows.lua:39 | 80% | it only tells an unlearned row from a learned one, and *Show unlearned skills* hides them all | a player finds the rows hard to read | 2026-12-31, settings/2026-12-30 |
| Steps of By progress and By skill-up chance | modules/Rows.lua:195 | 95, 60 and 30%; 95, 80 and 50% | the chance steps stand for the game's own colors, and the progress ones only shade the bar | the game changes its skill-up colors | 2026-12-31, settings/2026-12-30 |
| Distances at which windows merge and split | modules/GroupsSnap.lua:41 | 24 and 128 px | the pair works only while the second is well above the first | windows merge when a player did not mean it | 2026-12-31, settings/2026-12-30 |
| Session, next rank, trainer, specialization and cap lines | modules/RowTooltip.lua:141-192 | shown when known | they are the tooltip's purpose; without them only the name and the bar are left | a player asks to drop one | 2026-12-31, settings/2026-12-30 |
| When a weapon reads low or far below | modules/RowTooltip.lua:189 | more than 10, and 25 or more, points under the cap | a word beside the exact number, apart from the alert's own gap | a player expects it to follow *Weapon skill gap* | 2026-12-31, settings/2026-12-30 |
| Row tooltip's least width, columns and insets | modules/RowTooltip.lua:69, 444-447 | 310 px, 360 px with the table | geometry inside a tooltip | a translated line does not fit | 2026-12-31, settings/2026-12-30 |
| Most pins on one feed | modules/Pins.lua:27 | 5 | the owner's ruling; more than five do not fit a broker cell | a broker display offers wider cells | 2026-12-31, settings/2026-12-30 |
| LDB tooltip's padding, scroll bar and wheel step | modules/BrokerPanel.lua:45 | 10, 8 and 40 px | geometry inside a tooltip | the panel's layout changes | 2026-12-31, settings/2026-12-30 |
| Which sound a toast plays | modules/Alerts.lua:515 | the library's alert sound | each alert has its own switch, and the sound is shared by every Ka0s toast | a player asks for another sound | 2026-12-31, settings/2026-12-30 |
| How many toasts show at once, and how skill-ups share one | modules/Alerts.lua:38, 42 | 3; skill-ups 5 seconds apart or less | the shared toast is what stops a fast craft from filling the screen | a player asks for more at once | 2026-12-31, settings/2026-12-30 |
| What counts as an untrained weapon | modules/Alerts.lua:40 | 5 points or fewer | a value with no meaning beyond the choice *Skip untrained weapons* | the starting rank changes | 2026-12-31, settings/2026-12-30 |
| How often one alert repeats | modules/Alerts.lua:165-241 | once a session for each skill, cap or currency | a repeat on each skill-up would be noise | a player misses an alert and asks for a reminder | 2026-12-31, settings/2026-12-30 |
| Journal row height, columns and pace card | modules/Journal.lua:72-78 | 18 px, 32 px on Alts, five lines | geometry inside a window; the window itself resizes | the Journal gains a compact view | 2026-12-31, settings/2026-12-30 |
| Characters side by side, entries in a filter menu | modules/Journal.lua:89; modules/JournalFilters.lua:27 | 12 and 20 at most | the row is built for 12, and the menu does not scroll | the shared menu learns to scroll | 2026-12-31, settings/2026-12-30 |
| Trainer popup's width, card and heading heights | modules/TrainerPopup.lua:49-53 | 380, 54 and 18 px | geometry inside a window | a translated trainer line does not fit | 2026-12-31, settings/2026-12-30 |
| Where the trainer popup opens | modules/TrainerPopup.lua:373 | 60 px above the center, each time | a companion of the Skills window, open for a moment, and it can be dragged | a player asks for it to remember its place | 2026-12-31, settings/2026-12-30 |
| Waypoint arrow's distances | libs/LibKa0s/WaypointArrow.lua:157 | 5, 30 and 300 yards | shared by every Ka0s arrow; 5 yards is speaking distance | a player says the arrow clears too soon or too late | 2026-12-31, settings/2026-12-30 |
| Which categories start folded | modules/Tree.lua:30 | all of Statistics, no other window | an open Statistics category is read from the client only when opened, so opening all would be slow | the client gives the values at once | 2026-12-31, settings/2026-12-30 |
| Simulator's time between steps | modules/Simulator.lua:33 | 3 seconds | a demonstration tool with its own step panel, pause and step buttons | a second scenario needs another pace | 2026-12-31, settings/2026-12-30 |
