# Smoke tests — Ka0s Character Ledger

In-game checks on **WoW Forever** (client 1.60.1). The owner runs them; an agent never marks one
passed (clients-§6, testing). Each check names what to do and what you should see. Every check
runs on WoW Forever, the one client this addon ships on, except SM-LOAD-2 and SM-FDB-6, the
not-listed-on-Retail checks (clients-§9).

## Design §9 coverage

The design's in-game checklist (`docs/superpowers/specs/2026-11-10-skill-master-design.md` §9) and
the checks below that cover each item:

| Design §9 item | Checks |
|---|---|
| The probe | SM-PROBE-1, SM-PROBE-2, SM-PROBE-3, SM-PROBE-4 |
| Each category | SM-DISP-1, SM-TEST-1, SM-FB2-4 |
| The lure timer | SM-DISP-2, SM-SIM-1, SM-FB2-1 |
| Click targets in and out of combat | SM-DISP-5, SM-DISP-6, SM-DISP-8, SM-DISP-56, SM-AR-6, SM-AR-7, SM-CS-CL-1, SM-CS-CL-2 |
| Rows page (round 9) | SM-DISP-59 |
| Trainer data (the offline probe, GitHub issue #3) | SM-TPROBE-1, SM-TPROBE-2, SM-TPROBE-3, SM-TPROBE-4, SM-TPROBE-5, SM-TPROBE-6, SM-TPROBE-7, SM-TPROBE-8, SM-TPROBE-9, SM-TPROBE-10, SM-TPROBE-11, SM-TPROBE-12, SM-TPROBE-13, SM-TPROBE-14, SM-TPROBE-15, SM-TPROBE-16 |
| Trainer data (seed validation with ForeverDB, 2026-11-25 and 2026-12-31) | SM-SEEDFDB-1, SM-SEEDFDB-2, SM-SEED1231-1, SM-SEED1231-2, SM-SEED1231-5, SM-SEED1231-6 |
| Waypoints (TomTom by name, AF-SM-TOMTOM) | SM-DISP-7, SM-OPT-5, SM-SEAM-2, SM-DISP-47, SM-DISP-57, SM-DISP-58, SM-DISP-60, SM-DISP-61, SM-DISP-62, SM-DISP-63, SM-DISP-64, SM-DISP-65, SM-R8CL-4, SM-R8CL-5, SM-R8CL-6 |
| Each skin | SM-SKIN-1, SM-SKIN-2, SM-SKIN-3, SM-SKIN-4, SM-SKIN-5, SM-SKIN-6, SM-SKIN-7, SM-SKIN-8, SM-FB2-3 |
| Detach and dock | SM-DISP-3, SM-DISP-11, SM-OPT-3, SM-AR-8 |
| Feeds in a broker display | SM-LDB-2, SM-SEAM-1, SM-SEAM-4, SM-DISP-18, SM-DISP-39, SM-DISP-40 |

## Load

- **SM-LOAD-1** Log in on Forever. The AddOns list shows Ka0s Character Ledger with its logo; no Lua error.
- **SM-LOAD-2** On a **Retail** client, open the AddOns list. Ka0s Character Ledger is **not listed**
  (the `ExcludeLoadGameType: standard` gate, clients-§9). This also settles the open evolution the
  standard recorded for the Forever load gate.
- **SM-LOAD-3** On a fresh profile the skin picker opens once, previewing in test mode; it defaults to
  WoW Forever. Apply or close it; it does not open again on that profile.

## Window

- **SM-WIN-1** `/cl toggle` opens the window titled Character Ledger; Escape and the close button hide it.
- **SM-WIN-2** Drag it, `/reload`: it reopens where it was dropped. `/cl lock`: it no longer drags.
- **SM-WIN-3** `/cl test`: an amber band reads "Test mode: everything shown is sample data." Enter
  combat: the band disappears and test mode is off.
- **SM-WIN-4** Bind keys under Options → Keybindings → Ka0s Character Ledger: *Toggle skills window* toggles
  the window and *Toggle journal* toggles the Journal. `/cl disable`: each press refuses on one line.
- **SM-WIN-5** (round 6, R6-3) Hide one weapon row so the Weapon Skills header shows every mark
  (eye, filter funnel, sort, pop-out): all four read the same size and sit on one line, none higher,
  lower or smaller than the others. Pop the block out and merge it with another detached block: the
  band's marks and the sub-header's marks read the same. Set the sort to Value, highest first and
  Progress: the sort mark keeps the size.
- **SM-WIN-6** (new, AF-SM-RESIZE) With the window unlocked, its bottom-right corner shows the resize
  grip, clear of the legend. Drag it wider and taller: the corner follows the cursor (the window does
  not leap or grow about its center), the rows stretch with the width as you drag, and on release the
  blocks redraw once. Open Layout › Window: Window width and Window height show the new size. `/reload`
  and reopen: the window comes back at that size, where you left it. Try two columns too: both columns
  share the new width.
- **SM-WIN-7** (new, AF-SM-RESIZE) Drag the grip as small and as large as it goes: it stops at Window
  width's and Window height's limits (never off the screen), and the window still draws cleanly at both.
- **SM-WIN-8** (new, AF-SM-RESIZE) `/cl lock`: the grip disappears and the window neither drags nor
  resizes. `/cl unlock`: the grip is back. The title bar's lock mark and the launcher's Locked entry do
  the same. Hover the minimap or broker button for the LDB tooltip: it has no grip and keeps its size.
- **SM-WIN-9** (new, AF-SM-RESIZE review fix) Drag the grip to an odd size and release, then open
  Layout › Window: Window width and Window height read whole tens (the sliders' step). Nudge either
  slider one step: the window moves by that one step only, with no jump first.
- **SM-WIN-10** (new, AF-SM-RESIZE review fix) Set Master scale (General › Master controls) to 1.5 or
  more and drag the grip as large as it goes: the window never grows wider or taller than the
  visible screen. Set Master scale back to 1: the grip can again reach Window width's and
  Window height's limits.

## Display (M3)

- **SM-DISP-1** Open the window: Primary, Secondary, Weapon and Other blocks, then the stat blocks,
  every one expanded on a new profile (round 6, R6-8). Bars fill rank / max; profession bars show ticks at 75 / 150 / 225.
- **SM-DISP-2** Put on a fishing lure: the Fishing bar gains a teal segment, the text reads
  `rank +N / max`, a timer counts down beside it and the segment goes when the lure runs out. A
  Dwarf's Guns shows a blue (permanent) +5 segment that stops at the bar's end.
- **SM-DISP-3** Click a block header: it collapses; `/reload`: still collapsed. Click the header's
  detach control: the block leaves the window into its own frame; drag it, `/reload`, it stays put;
  its dock control puts it back in its old place.
- **SM-DISP-4** Hover a row: the tooltip shows the numbers, the bar, the bonuses (a lure with its
  time left), the next rank and trainer, a weapon's cap gap, Skinning's mob level, the gathering
  nodes and, for Fishing, the zone's need. Hover a stat: its markers (on its bar and as lines) and scale.
  Where it opens is SM-TIP-1 (AD-92-SM: beside the window, no longer off the row's top-right corner).
- **SM-DISP-5** Click Leatherworking (or any craft, Cooking, First Aid, Mining's Smelting): its
  window opens. Click Skinning or Fishing: its own window (Camping) opens. Click a weapon, Defense or
  Riding: Character → Skills, with that skill selected (`/cl debug` logs `[Click] Skills tab for <key>:
  line <n>, selected by <call>`). Click a stat:
  the paper doll. Shift-click a row with the chat box open: `[Guns 105 +5 / 110]` is inserted.
  Right-click: the row menu (pin, waypoint, trainers, hide).
- **SM-DISP-6** In combat, click a crafting row: nothing opens and one line says why; no "action
  blocked" error. Detach a block in combat: it moves only when combat ends. Escape the window in
  combat: no error, and no invisible button is left where the rows were after combat.
- **SM-DISP-7** An unlearned weapon row reads `Not learned · <trainer>, <city> · 10s`. A click on
  the row (its action mark included) opens the trainer popup: the faction's weapon masters, with no
  unverified warning since the trainer probe confirmed them (amended, GitHub issue #3). Set
  waypoint (a map pin and Character Ledger's arrow), and Print to chat.
- **SM-DISP-8** Open the window and the Journal over it, then click the window: it comes to the
  front and a crafting row still opens its profession (the overlay was re-leveled above the rows).
  Drag the window by its title: no invisible button is left at the old place, and at the drop
  clicking Leatherworking opens it.
- **SM-DISP-9** Detach the Weapon block: the equipped weapon (a Dwarf Hunter's Guns) reads
  `> Guns` in gold. With `layout.blocks.weapon.belowCapOnly` on, only the equipped weapon and the
  skills below their cap show; swap weapons and the marker follows. With `skills.helperHint` on, the
  Skinning, Mining, Herbalism and Fishing rows carry one muted hint line under the bar.
- **SM-DISP-10** (FB-14) Every row draws an in-game icon in a thin border of its color, never two
  letters: each profession its own spell icon, each weapon line, Defense, Lockpicking, Riding and
  each stat a fitting classic icon; an unlearned row's icon is gray; an alert toast draws the same
  icon. A line Character Ledger does not know shows the question mark. Note any icon that draws blank
  or green: its catalog name is unverified (`defaults/SkillCatalog_Forever.lua`, `defaults/Stats_Forever.lua`).
- **SM-DISP-11** (FB-15) A docked block's header shows the detach mark (a box, its arrow out of the
  top right); a detached frame's dock control is the same mark turned round (the arrow into the
  bottom left). Both tint on hover.
- **SM-DISP-12** (FB-16, round 2; AD-86-SM moved it inward of the settings mark) At the top right,
  just left of the settings mark: one control. While any block is open it is Collapse all (inward arrows); click it and every block in
  the window folds, and it turns into Expand all (outward arrows). `/reload` keeps it; a detached
  block keeps its own state. Only the lock stands left of the title. At the narrowest Window width
  (320) the title stays centered, and the scroll bar sits inside the window's border.
- **SM-DISP-14** (round 3) Every skill row (crafting, gathering, weapon, Other, not learned) carries
  the same action mark (an arrow into a box) at the right end, in one column with the block headers'
  detach marks, the bar ending the same few pixels before it; stat rows carry none. Clicking a
  crafting row's mark (or anywhere on the row) opens the
  profession out of combat (`/cl debug` logs `[Click] crafting overlay ... cast ...`), and in combat
  says why it cannot. Fishing's lure timer sits inside its bar's right end. Detach a block: its title sits
  in the middle of the band, and the first and last rows have a little room above and below.
- **SM-DISP-15** (round 2) Bars > Main window > Marks: tick Rank tier colors. Every profession bar draws to 300
  (Leatherworking 121/150 fills two fifths): Apprentice to 75 in the category's own color, each tier
  after it a shade darker; the text still reads the real cap. A weapon bar is unchanged. Bars > Main window >
  Colors > Color mode By progress: the tiers go and the bars fill to their caps again.
- **SM-DISP-16** (round 2) Right-click Cooking > Pin to the broker feed with a `{pinned}` feed text:
  the feed shows Cooking at once.
- **SM-DISP-17** (round 2) Hover the broker feed: each section sits under the window's block title
  (Primary Professions, Weapon Skills, ...) on a header band, every other row is striped, every
  skill name is white (an unlearned one muted), the bars a little thicker and the lines a little
  taller than before, in the window's bar colors. Then hover an item: its tooltip has no band or
  stripe left on it.
- **SM-DISP-18** (round 2) Hover the broker feed, then move down its rows: the row under the pointer
  takes the window's hover color, over its stripe and under its text, and loses it as the pointer
  moves on. Click a stat row: the character panel opens; a weapon row: Skills; an unlearned row: the
  trainer popup; a crafting row: the main window, scrolled to it.
- **SM-DISP-19** (round 2) The Weapon Skills header shows no cap line beside its title. Every block
  header's detach mark is the title's color, and lights up under the pointer. Point at a row's
  action mark: it lights up the same way, and goes back when the pointer moves off it.
- **SM-DISP-20** (round 2) Out of combat, click a crafting row (Leatherworking, Cooking, First Aid)
  once: its profession window opens on the first click. Open a bag over a crafting row and click the
  bag there: the bag takes the click, and no profession opens.
- **SM-DISP-21** (round 3; its menu, round 6) Each block header has a sort mark left of its detach
  mark. Click it on Weapon Skills: a menu like the filter mark's opens under "Sort rows by" with
  Default order ticked. Pick Value, highest first (Guns 120 on top, the not-learned rows still last),
  then lowest first, then Progress to max, then the default order: each pick reorders the rows and
  the mark's tip names the order. Layout > Skills > Weapons > Sort
  rows by shows the same choice; a detached block's band carries the mark too; the LDB tooltip lists
  Weapon Skills in the same order.
- **SM-DISP-34** (round 6, R6-5) Pop Weapon Skills out and merge it with another detached block: the
  band's sort mark and each sub-header's sort mark open the same menu, the current order ticked; a
  pick there reorders the main window's block too. Click the mark again with the menu open: it closes.
- **SM-DISP-36** (round 6, R6-4) On a new profile, Melee Hit's bar in the main window carries no
  threshold mark and the footer legend shows no "threshold" entry; hover the row: the tooltip's bar
  carries the marks and lists them. Bars > Main window > Marks > Thresholds in the window on: the marks
  show on the window's, a detached block's and a merged window's bars (Bars > Detached windows linked,
  the default) and the legend gains "threshold". Bars > Main window tooltip > Marks > Thresholds in the
  row tooltip off: the tooltip's bar and lines lose them. An old profile that had
  Threshold markers off has both new switches off after the update.
- **SM-DISP-35** (round 6, R6-8) Create a new profile (Profiles > New) and switch to it: every block,
  Spell and Defense included, is expanded in the window and in the LDB tooltip. Switch back to an
  existing profile: a block you had collapsed there (by a click) stays collapsed. Load a profile from
  before round 6 that never touched Spell or Defense: both stay collapsed after the update.
- **SM-DISP-22** (round 3) Collapse every block: the window keeps its height and its rows area goes
  empty. Layout > Shrink to fit the rows on: the window shrinks to its headers. The lock mark stands
  at the top right with the journal, settings, Expand / Collapse all and close marks; nothing left of
  the title.
- **SM-DISP-23** (round 3) The Defense / Lockpicking / Riding block reads Other skills in the
  window, the LDB tooltip, and on the Rows, Bars and Broker pages.
- **SM-DISP-24** (round 5, R5-5) Detach the Weapon block and drag it about the screen: every row's
  action mark (the arrow into a bracket) draws as crisp as the main window's wherever the frame is
  dropped, the bracket's right stroke as bright as its left, nothing cut at the right edge. Bars > Main
  window > Size > Row height (px) 21: the marks still sit centered in their rows, crisp.
- **SM-DISP-25** (round 5, R5-7) Detach two blocks, then Layout > Detached windows. Window scale 1.5:
  both grow at once, a block with its own Block scale 0.8 to 1.2. Window opacity 0.5: both fade, rows
  and band included. Background: turn off Use the skin's background and pick a red swatch: both
  windows fill red, the title band still drawn over it; back on, the skin's fill. Border: turn off Use
  the skin's border, thickness 3, a yellow swatch: a 3 px yellow edge on both; Show border off: no
  edge. Title band On hover: the band, title and marks vanish, the rows stay where they were; point at
  a window: its band returns and the window drags by it; point away: gone. Never: no band, the rows
  move up, a thin strip at the top still drags the window. Detached block strata sits on this tab.
  `/cl skin` to another skin: every pick above survives the repaint.
- **SM-DISP-26** (round 5, R5-6: the merged window) Detach
  Primary Professions and Secondary Professions and drag Secondary onto Primary's bottom edge: one window
  titled `Primary · Secondary`, each section under its own sub-header (chevron, title, sort mark, split mark); the band's two marks collapse / expand both
  sections and dock both. Right-click a sub-header: Split from the group, Unmerge all, Dock in the main
  window, Dock all in the main window; on the band the two section rows are grayed. The split mark
  pops the section out beside the window, and the window left with one section is a plain detached
  window again. Drag the band: the window moves and comes back there after `/reload`; Lock frame on:
  it stays. Hover a crafting profession's mark in the merged window and click: the profession opens.
  In combat a split waits and runs when combat ends. Layout > Detached windows: opacity and border
  reach the merged window too.
- **SM-DISP-27** (round 5, R5-6b: drag to merge) Detach Primary, Secondary and Weapons, apart. Drag
  Secondary until its left edge is near Primary's right edge, overlapping it vertically: a green strip
  lights Primary's right side; move it away: the strip goes. Release on the strip: one window of two
  columns, `Primary · Secondary`, Primary where it stood. Drag Weapons under the merged window's
  second column: the strip lights only that column's bottom; release: Weapons stacks under Secondary.
  Drag Weapons near the top of the first column instead: it stacks above Primary, and Primary's rows
  stay where they stood (the window grows upward by the Weapons section only). Drag the merged
  window by its band onto another detached window's side: it merges whole. A release with no strip is
  a plain move. Lock frame on (or one section's own Lock): nothing drags. In combat, release on a
  strip: the window moves, and merges once combat ends; drop two different windows on two strips in
  the same combat: both merges happen when it ends. `/reload`: the merged layout comes back.
- **SM-DISP-28** (round 5, R5-6b: drag out) In a merged window of three sections, drag a section's
  sub-header: a ghost of it follows the pointer, edged green; release close by (inside about 128
  units): nothing changes. Drag it further: the edge turns red; release: the section is its own
  detached window where the ghost was, the other two still merged. Drag the last but one out the same
  way: the window left with one section is a plain detached window. Drag a section out past the leeway
  and onto another detached window's side (the green strip lights): release merges it there. Lock
  frame on: the sub-header does not drag. In combat the split waits for the end of combat.
- **SM-DISP-29** (round 5, R5-10: the weapon filter) The Weapon Skills header has a funnel mark left
  of its sort mark (every header has one since round 7, SM-DISP-51); its tooltip reads `Showing: All. Click to filter.` Click it:
  a menu under the mark, Show, then All (ticked), Learned, Equipped, Below cap. Learned: the
  not-learned weapons leave. Equipped: only the main hand, off hand and ranged weapons' skills stay,
  and the funnel wears the filled badge (SM-DISP-55); swap the main-hand weapon for another type: the block follows
  at once. Unequip the main hand with Equipped on and no Unarmed row: the header stays, with
  `No rows match this filter.` under it. Below cap: only learned skills under their cap. Click the
  mark again with the menu open: it closes. Detach the block: the band carries the funnel; merge it
  with another detached block: its sub-header carries it (the other section's its own). Layout >
  Skills > Weapons > Show rows shows the same choice. `/reload` and a profile switch: the
  filter is the profile's. Every other block has its own funnel since round 7 (SM-DISP-51).
- **SM-DISP-30** (round 5, R5-14: the trainer popup's wrap) Open the trainer popup on an unlearned
  weapon (Fist Weapons, Staves): a weapon master's `Also teaches:` line wraps onto a second line
  inside its card instead of being cut off, the card is taller by that line and the window by every
  such card; the buttons stay below the last card. Hover a card: a tooltip with the
  trainer's name, place and the whole `Also teaches` list (beside the popup since AD-92-SM: SM-TIP-4).
- **SM-DISP-31** (round 5, R5-15: the trainer distance) In Stormwind, open the trainer popup on an
  unlearned weapon: each weapon master in a city on your continent shows `N yd` under its cost, the
  nearest first; one on the other continent, or without coordinates, shows none and comes last.
  Walk towards another trainer with the popup open: within about a second the yards change and the
  cards reorder; the trainer you selected stays selected. Compare one card's yards with Character Ledger's
  arrow (roughly equal: a straight line). Enter an instance (or a battleground) with the popup open: no
  distances, no error.
- **SM-DISP-39** (round 6, R6-10) On a new profile, hover the broker feed: the tooltip looks like the
  main window, as wide as it, in the skin's shell with the title band (Character Ledger · Professions and Skills since round 7, the session's
  gains at the right): the window's block headers (chevron and title; no sort or filter mark since
  round 8, SM-DISP-54), its rows (icon, name, the bar with its text inside it, the action mark at the
  right end), at the window's row height and fonts, the footer hints under them. Collapse Weapon
  Skills in the window, hover again: its header shows the right chevron and no rows. Set the weapon
  filter to Learned and the sort to Value, highest first: the tooltip follows both. Click a header,
  or its chevron: nothing happens. Left-click a weapon row: Skills opens; right-click it:
  the row menu draws whole, over the tooltip, and the tooltip stays while the menu is open. Broker
  > Tooltip > Style and size: Height 200, hover: the body scrolls with the wheel and its scroll bar. Tooltip
  style Classic: today's lines and mini bars, and the row menu over them is whole too. An existing
  profile from before this build opens on Classic.
- **SM-DISP-40** (round 6, R6-9) In a broker display add the second feed, Character Ledger Stats: it reads
  `Stats`. Hover it: its tooltip lists the stat blocks (Base and Combat, Spell and Regen, Defense and
  Resists, Utility) in the chosen Tooltip style, and the Character Ledger feed's tooltip lists skills
  only. Right-click Ranged Crit (in the window or the stats tooltip) > Pin to the broker feed: the
  feed reads `Ranged Crit 9.1%` (your value) at once; log on an alt: its feed reads `Stats`; pin again
  to unpin. Left-click the stats feed: the window toggles; right-click: the Broker page. Broker >
  Tooltip > Stats feed sections: turn Utility off: the stats tooltip leaves it out. Rows: a stat's
  LDB tooltip eye leaves it out of the stats feed's tooltip.
- **SM-DISP-41** (round 6, review) On a new profile run `/cl test`, hover the Character Ledger feed and
  right-click the amber strip at the top of its tooltip: the End test menu draws whole, over the
  tooltip, and the tooltip stays while it is open; click End test: test mode ends. A profile from
  before this build that never changed a setting opens the feed tooltip on Classic.
- **SM-DISP-42** (round 6, review) Open the trainer popup on a weapon master with the map pin
  available: hover Set waypoint: its label takes the skin's hover color, as Print to chat's does.
- **SM-DISP-43** (round 6, R6-11) Open the trainer popup on an unlearned weapon,
  pick a weapon master in your city and click Set waypoint: the map pin is set, the game's own arrow
  does not show, and Character Ledger's arrow (Raised by default, round 8) shows above the screen's center with the yards
  under it in the skin's body font. Turn on the spot: the arrow turns to keep pointing at the
  trainer (turn left and it turns right). Face the trainer: it points straight up. Far away (300 yd
  or more) it is the skin's accent; walk in: it shades into the skin's green by 30 yd. Within about
  5 yd it goes, the map pin clears and chat says `You have arrived: <trainer>`.
- **SM-DISP-44** (round 6, R6-11; round 9) With the arrow up: hover it: the tooltip names the trainer and the
  place with `Right-click for options. Drag to move the arrow.` (beside the arrow since AD-92-SM: SM-TIP-5) Drag it elsewhere, `/reload`
  and set a waypoint again: it shows where you left it. Right-click it and pick Clear waypoint:
  it goes and the map pin clears. Set it again and click elsewhere on the world map to place your own
  pin: the arrow goes. Set it again and pick another trainer's Set waypoint: the arrow points at the
  new one. Enter an instance (or ride to another continent): the art goes and the trainer's name
  shows alone, dimmed. Enter combat: it stays.
- **SM-DISP-45** (round 6, R6-11) Trainers and Waypoints > Waypoints > Arrow: Arrow scale 1.5: the arrow grows at once.
  Untick Show Character Ledger's arrow with it up: it goes and the game's own arrow points at the pin;
  set a waypoint again: the game's arrow, no Character Ledger arrow. Tick it again.
- **SM-DISP-46** (the R6-11 review) A waypoint set and Character Ledger's arrow up. Press
  Alt+Z twice: the arrow comes back and still turns as you turn and counts the yards down (walk in:
  `You have arrived` still prints). Make a second profile with Show Character Ledger's arrow off and
  switch to it with the arrow up: it goes and the game's own arrow points at the pin. Switch back,
  set the waypoint, then switch to a profile whose arrow is at scale 2 and dragged elsewhere: the
  arrow takes that scale and place at once.
- **SM-DISP-47** (round 7, R7-7; amended, AF-SM-TOMTOM: the real TomTom is SM-DISP-64) With an
  addon that answers TomTom's API but is not TomTom itself (the owner's round-7 case) loaded: Set
  waypoint on a weapon master gives the map pin and Character Ledger's arrow, never TomTom's; `/cl test` shows the sample arrow too. Untick Show Character Ledger's
  arrow and set it again: the map pin with the game's own arrow. Trainers and Waypoints > Waypoint
  method offers Map pin and Chat only, no TomTom entry. A profile that had TomTom first or Map pin
  stored reads Map pin after the upgrade.
- **SM-DISP-48** (round 7, R7-3) Expand Stats · Base and Combat in the main window, a detached frame, a
  merged window and the Character Ledger Stats feed's tooltip (both styles): no `vs highest primary` (or
  any other muted text) beside any block title; the header holds the chevron, the title and its marks
  only. Hover a stat row: its tooltip has the muted `Bar scale: ...` line under its name (amended for CL-TIP,
  2026-12-15).
- **SM-DISP-49** (round 7, R7-5) Hover the Character Ledger feed, then the Character Ledger Stats feed, in each
  Tooltip style: the titles read `Character Ledger · Professions and Skills` and `Character Ledger · Stats`
  (a middle dot). The broker display still shows both feeds where you had placed them (their names
  are unchanged) and their texts as before. In the Main window style, set Broker > Tooltip > Style and
  size > Width (px) to 300 and hover each feed: the title never draws over the `+N this session` text at the
  top right (it moves to the left edge and truncates with an ellipsis if it must); back at 600 it is
  centered again (the round 7 review).
- **SM-DISP-50** (round 7, R7-4) Tooltip style Main window, the default Height: hover either feed
  when everything fits: the scroll bar is drawn at the right, disabled (one dim thumb the whole
  height; dragging does nothing), and no empty gutter shows. Set Broker > Tooltip > Style and size > Height to
  200 and hover: the thumb is its normal size and color and drags the body. Switch skins: both looks
  follow the skin.
- **SM-DISP-51** (round 7, R7-1: a filter on every block) Every block header in the main window
  carries the funnel left of its sort mark, in the title's color, its marks one size on one line.
  Primary Professions' funnel: Show, then All (ticked), Below cap, At cap (needs training). Below
  cap: only learned professions under their rank's cap. At cap: only learned professions at their
  rank's cap with a higher rank to train (a profession at Artisan's top cap leaves); the funnel wears
  the filled badge (SM-DISP-55). Unlearned professions show under All only. Secondary Professions the same. Other
  skills: All, Learned, Below cap. Each stat section: All, Non-zero; Non-zero leaves out every row
  reading `0` or `0.0%` (Armor `0 (0.0%)` too); a section left with nothing keeps its header and
  `No rows match this filter.` Detach a stat block: its band carries the funnel; merge two detached
  blocks: both sub-headers carry it. Layout > each window's tab > each block > Show rows offers the same set.
  Hover each feed in both Tooltip styles: the sections follow their filters (the Main window style's
  headers carry no funnel since round 8, SM-DISP-54). `/reload` and a profile switch: each filter is
  the profile's.
- **SM-DISP-52** (round 7, R7-6: open from the go icon) Tooltip style Main window, the LDB
  tooltip's Open a row from set to Go icon only (retired by SMW-07, SM-TIP-5) (Full row is the default since round 8: SM-DISP-56
  covers it). Hover the Skill
  Master feed: the footer reads `Rows: click the go icon to open, shift-click to link, right-click for
  the menu`. Click a row's name or bar: nothing opens. Hover a crafting row (Tailoring): the row
  washes, its row tooltip shows beside it and the go icon lights under the pointer; click the go
  icon: the profession window opens (the cast, as the main window's). A weapon row's go icon opens
  Character > Skills on its line, a stat row's (Character Ledger Stats) the paper doll, with no Lua error.
  Shift-click a row: its link goes into chat; right-click a row and its go icon: the row menu, above
  the tooltip. Scroll a long tooltip (Height 200) and click a go icon: the row under the pointer
  opens. Move off the tooltip so it hides, then click where a go icon was: nothing happens. In
  combat: hover a crafting row and click its go icon: one chat line says profession windows open out
  of combat, nothing opens, no error; after combat it opens again. Set Open a row from to Full row:
  a click anywhere on a row opens what its go icon opens (SM-DISP-56) and the footer reads `Rows:
  click to open, shift-click to link, right-click for the menu`. Tooltip style Classic: the setting
  is dimmed and a row opens from anywhere on it.
- **SM-DISP-53** (round 8, R8-3: header mark colors) Detach Weapon Skills: the band's dock, collapse,
  sort and filter marks (and the eye while it hides rows) rest in the title's color, as the main
  window header's marks do, and turn the skin's hot color under the pointer. Merge two detached
  blocks: the band's dock-all and collapse-all marks the same; each section sub-header's chevron,
  funnel, sort and split marks look as the main window header's chevron, funnel, sort and detach.
  Switch skins: every mark follows the new skin's title color.
- **SM-DISP-54** (round 8, R8-4: the LDB tooltip's headers) Tooltip style Main window: hover either
  feed: each block header shows its chevron and title only, no sort mark and no funnel, on All and
  with a filter narrowing the rows. Set Weapon Skills' filter to Below cap and its sort to Value,
  highest first, in the main window, then hover again: the tooltip's weapon rows follow both. The
  main window's headers, detached bands and merged sub-headers keep their sort and filter marks.
  Tooltip style Classic: the section titles carry no marks, as before, and follow the same sort and
  filter.
- **SM-DISP-55** (round 8, R8-2: the filter badge) In the main window set Weapon Skills' filter to
  Learned: its funnel now sits on a solid square in the title's color, the funnel drawn dark on it
  (the window's background), the square no wider than the marks beside it and on their line; the
  other headers' funnels on All stay plain. Hover the badge: the square turns the skin's hot color
  with the funnel still readable on it, and the tooltip names the filter; move off: the title's color
  again. Set it back to All: the plain funnel at its usual size. Detach the block, and merge two
  detached blocks with a filter on one: the band's and the sub-header's funnels wear the same badge.
  Switch skins with a filter on: the square follows the new title color and the funnel the new
  background. `/reload`: the badge is still there.
- **SM-DISP-56** (round 8, R8-1: open a row from) A fresh profile: Layout > All windows > Open a row from
  reads Full row (the LDB tooltip's own Open a row from retired with SMW-07). In the main window click a
  crafting row's name, its icon and its bar (Tailoring, Cooking): the profession window opens each
  time, out of combat, with no "action blocked" or Lua error (`/cl debug on` logs one
  `[Click] crafting overlay ... cast ...` line a click and no "no armed crafting overlay" line). Click a weapon row's name: Character > Skills
  opens on its line; a stat row's: the paper doll, with no PlayerFrame secret-compare error. Hover a
  row: its tooltip's last line starts `Click:` (`Arrow:` in Go icon only). Shift-click a crafting row
  with the chat box open: its link goes in and its window does not open; right-click it: the row
  menu. Drag the window by its title: it moves, and the rows still open after the drop. In combat
  click a crafting row: one chat line says why, nothing opens; after combat the hovered row opens
  again. Detach Weapon Skills and merge two detached blocks: their rows open from anywhere on them
  too. Set Open a row from to Go icon only: a click on a row's name or bar opens nothing, its go icon
  opens it, shift-click and right-click still work on the whole row; the detached and merged rows
  follow. Hover the Character Ledger feed (Main window style): a click anywhere on a row opens what its
  go icon opens (a crafting row its window, not the main window), and the footer names the
  shift-click link; set its Open a row from to Go icon only and SM-DISP-52 holds.
- **SM-DISP-57** (round 8, R8-5: the arrow's five looks) A fresh profile: Trainers and Waypoints >
  Waypoints > Arrow reads Show Character Ledger's arrow, Arrow style Raised, Use the skin's colors ticked
  (Far color and Near color grayed), Arrow scale 1. Set a weapon master's waypoint and pick each
  Arrow style in turn, the arrow up: Flat (one even color, a dark edge), Ridge (a lit spine down the
  middle), Raised (lit from the top left, a soft shadow down and to the right that stays there as you
  turn), Faceted (four flat-shaded planes), On the ground (tilted flat, as if lying on the ground
  ahead of you). Each changes at once, no `/reload`. In every look turn on the spot: the arrow points
  at the trainer (turn left, it turns right) and On the ground steps round smoothly with no jump and no
  frame drawn sideways. Arrow scale 0.5 and 2 in each look: the art stays crisp, Raised's shadow
  scales with it, the yards stay under it. No Lua error, and no look draws as a blank or a green box
  (a texture that failed to load).
- **SM-DISP-58** (round 8, R8-5: the arrow's colors) The arrow up far away (300 yd or more): the
  skin's accent; walk in: it shades into the skin's good color by 30 yd. Switch skins: it follows.
  Untick Use the skin's colors: Far color and Near color light up; set Far to red and Near to blue:
  far away it is red, it shades through purple as you walk in, blue by 30 yd. Tick it again: the
  skin's colors are back. Make a second profile with On the ground and switch to it, the arrow up:
  it lies on the ground at once; switch back: Raised. `/cl test`: the sample arrow draws in the chosen
  look.
- **SM-DISP-59** (round 9: the Rows page's tabs) Open Settings > Rows: a tab strip reads Primary,
  Secondary, Weapons, (Other, when a catalog skill is uncategorized,) Base and Combat, Spell and Regen,
  Defense and Resists and Utility, each hovered tab naming its block in full. The first tab shows only
  the primary professions; switching tabs and clicking eyes is quick, with no hitch. Hide Axes on the
  Weapons tab: the window drops it at once and its eye dims; the heading's eye shows it again.
- **SM-DISP-60** (round 9, R9-1/R9-3: the arrow's text) Set a weapon master's waypoint: the arrow
  is about a quarter larger than before at Arrow scale 1, the yards under it in the skin's font,
  white. Trainers and Waypoints > Arrow text: untick Use the skin's font and pick another Font: the
  yards change face at once; Font size 20, Font color red, Use class color (your class color), Font
  flags Thick outline, Font shadow off: each applies at once. Text position Above, Left, Right:
  the yards move round the arrow and the arrow itself stays put; Hidden: the arrow alone. Tick Show
  the trainer's name: the trainer's name sits under the yards. Distance units Compact, with the
  trainer 1000 yd or more away (another zone of the continent): `4.2k yd`-style. Switch skins with
  Use the skin's font on: the face follows the skin.
- **SM-DISP-61** (round 9, R9-1: the arrow's position) Trainers and Waypoints > Arrow position:
  X offset 300: the arrow moves right at once; Y offset 0: it sits at the screen's center. Drag the
  arrow: both sliders follow when you drop it. Arrow scale 2: it grows where it is. Click Reset
  position: it goes back above the center and the sliders read 0 and 200. Tick Lock the arrow: it no
  longer drags, and its tooltip drops the drag hint; `/cl lock` and `/cl unlock` do not change
  whether it drags. Untick it.
- **SM-DISP-62** (round 9, R9-2: the arrow's menu) Right-click the arrow: a menu at the pointer, in
  the skin, reads Clear waypoint, Share in chat, Show on map, Show trainers, Lock the arrow, Reset
  position, Arrow settings..., Hide arrow. Share in chat: the chat box opens with a ` /way <zone>
  xx.x, yy.y <trainer>` line and sends nothing until you press Enter. Show on map: the world map
  opens on the trainer's zone (in combat the item is grayed, its tooltip saying why). Show trainers:
  Character Ledger's trainer popup opens on the skill whose Set waypoint you clicked. Lock the arrow:
  it stops dragging and the next right-click reads Unlock the arrow. Reset position: back above the
  center. Arrow settings...: the settings panel opens on Trainers and Waypoints (in combat the item is
  grayed, its tooltip saying why). Hide arrow: the arrow
  goes and the game's own arrow points to the pin; Show Character Ledger's arrow is unticked there.
  Tick it again. Click elsewhere: an open menu closes; walk into the trainer with it open: it closes.
- **SM-DISP-63** (round 9, R9-2: the sample's menu) A waypoint set, then `/cl test`: the sample
  arrow shows over it. Right-click it: Share in chat, Show on map and Show trainers are grayed.
  Clear waypoint: the sample goes, the real arrow is back and
  the map pin stays. `/cl test` again to end test mode: the real arrow stays.
- **SM-DISP-64** (new, AF-SM-TOMTOM, owner img-19) With **TomTom** installed and enabled, open the
  trainer popup on an unlearned weapon (Bows) and press Set waypoint: TomTom's waypoint appears (on
  the world map, the minimap and with TomTom's own arrow), titled with the trainer's name; Skill
  Master's arrow does not show, and chat says `Waypoint set (TomTom): <trainer>: <city> ...`. Hover
  the TomTom waypoint: it names the trainer. A cap toast's click does the same. (A map pin left by
  a Set made before TomTom was enabled is not cleared; known-limitations.md.)
- **SM-DISP-65** (new, AF-SM-TOMTOM) Disable TomTom and `/reload`: Set waypoint is the map pin with
  Character Ledger's arrow again, and chat says `Map pin set: ...`. With TomTom enabled, Waypoint method
  Chat only: Set waypoint is grayed and Print to chat prints the directions.
- **SM-DISP-37** (round 6, R6-6) Open the trainer popup on an unlearned weapon: the primary button
  reads `Set waypoint` (no `(map pin)` or `(chat)`), no `Waypoint order:` line sits under the buttons and the window ends a pad below them.
  Open it on Fishing's next rank (profession trainers carry no coordinates): `Set waypoint` is grayed
  in the skin's disabled look and does nothing; hover it: `No map coordinates for this trainer yet;
  Print to chat gives directions.` Print to chat prints them. Trainers and Waypoints > Waypoint method
  Chat only: the button is disabled on a weapon master too, its tooltip naming the setting. The reason
  opens centered above the button (AD-92-SM: SM-TIP-4).
- **SM-DISP-38** (round 6, R6-7) An Alliance character with Fishing at 150 / 150: open its trainer
  popup. The intro reads `Trainers for your faction (Alliance) who train Fishing to Expert (225) or
  higher:`; under an `Expert (225)` heading Old Man Heming, under `Artisan (300)` Nat Pagle. With
  Blacksmithing at 75 / 75: the Journeyman and Expert blacksmiths under `Journeyman (150)`, nearest
  first (walk about: within a second they reorder inside the heading, never across it), no
  `Expert (225)` heading, Brikk Keencraft under `Artisan (300)`. When a list passes the 600-unit
  cap (most likely Blacksmithing or Leatherworking at 75 / 75 on a faction with many recorded
  trainers): the window stops growing, a thin skin scroll bar shows at its right edge, the wheel and
  the bar scroll the cards, the buttons stay put below. Every card's `Also teaches` line still wraps.
- **SM-DISP-32** (R5-followups review) Open the trainer popup, press Alt+Z twice (the UI hides and
  comes back): walk towards another trainer; within about a second the yards change and the cards
  reorder, as before the Alt+Z.
- **SM-DISP-33** (R5-followups review) Detach (or hide on Layout > All windows > Block order) every block but Weapon
  Skills, set its filter to Equipped and unequip the main hand: the window shows the Weapon Skills
  header and `No rows match this filter.`, and no `No skills to show yet.` over them.
- **SM-BRK-1** (round 3) With nothing pinned (a fresh character, or right-click a pinned row > Pin to
  the broker feed again to unpin), the feed reads `Professions and Skills`. Right-click a row in the
  LDB tooltip: the row menu (pin, waypoint, trainers, Hide in this tooltip); Hide removes it from the
  tooltip only. The bars end a short gap before the value column.
- **SM-ALR-1** (round 3) Level up with Unarmed at 4 points: no weapon toast (Alerts > Weapons that
  alert: Skip untrained weapons, the default). Equipped weapons only: only the worn weapons toast.
  Mute Bows on Alerts > Muted weapons: Bows never toasts.
- **SM-OPT-15** (round 2) Bars > Main window > Icon: Icon size (px) 24 (capped at the row's height),
  Icon zoom (%) 20 (the art fills the well); Bars > Main window > Icon border: Border thickness (px) 2;
  untick Use the row's color and Use the skin's color and
  pick a swatch: every icon takes it. Untick Show icons: the names move left into the icons' place.
- **SM-OPT-22** (round 7, R7-2) Make a new profile: Bars > Main window > Icon border > Use the row's color is unticked and
  the icons are edged in the skin's icon border. A profile from before this build still has it ticked
  (its icons edged in their rows' colors) unless you had unticked it.
- **SM-OPT-14** (round 2; the Rows page since round 5) Rows: one boxed row per skill, its
  icon and name, the eyes on the right; click the Window eye: the row dims and the skill leaves the window,
  click again to bring it back. Layout > All windows > Block order: the same boxes, a three-line handle on the
  left to drag, an eye that hides or shows the block.
- **SM-DISP-13** (FB-17) The summary line opens with the class icon, then the character's name in
  its class color, then `· Lv N · Race Class`. Note which icon source drew (the `classicon-<class>`
  atlas, or the class sheet), or none.
## Data bars (AD-80-SM, LibKa0s#80)

Every data bar is LibKa0s-Widgets-1.0's `Bar` now, styled from the Bars page by `NS.BarStyle`.

- **SM-BAR-1** (new) Open the window with a lure on and a racial bonus: every skill and stat bar
  looks as it did before: the fill in its category color, the bonus segment past it teal for the
  lure (temp) and blue for the racial (permanent), the `107 +25 / 150` text and the lure's timer
  inside the bar's far end. The same on a detached block, the row tooltip's bar, the Journal's Alts
  mini bars and the LDB tooltip's mini bars. The window's legend swatches match the bonus colors.
- **SM-BAR-2** (new, the one visible change) Bars > Main window > Bar border > Show border on,
  Border thickness (px) 1: each bar's edge is
  one physical pixel, crisp at any UI scale (it was one UI unit, which a fractional scale blurred
  or doubled); thickness 3 draws three pixels.
- **SM-BAR-3** (new) With the window open, switch the skin (`/cl skin`, Apply): every bar repaints
  in the new skin at once, no `/reload`. Bars > Main window > Marks > Rank tier colors on (Colors > Color
  mode By category): a
  profession bar splits into a shade per rank tier entered, on a scale to 300.

## Tooltip placement (AD-92-SM, LibKa0s#92)

Every tooltip Character Ledger places itself opens where its element sits, never at the pointer and never
off a corner of the control (standalone-windows, *Tooltip placement*; launcher-§7). The gap is 2 px.
In each check, the tooltip's words are what they were before this change.

- **SM-TIP-1** (a row is a body element) Open the main window near the screen's left: hover a row: its
  tooltip opens right of the window, 2 px off its right edge, its top level with the row's top, and
  covers no row. Drag the window to the screen's right edge and hover again: the tooltip opens left of
  the window instead. Hover rows further down the list: each tooltip's top follows its row, never the
  pointer. A row near the bottom of the screen: the tooltip slides up only as far as it must to stay
  on screen. The row tooltip's bar still sits under its numbers line.
- **SM-TIP-2** (detached and merged windows) Detach a block and hover one of its rows: the tooltip opens
  beside the detached frame (right, or left at the screen's right edge), never over its rows. Merge two
  detached blocks and hover a row in either section: the tooltip opens outside the whole merged window,
  not between its sections.
- **SM-TIP-3** (the Journal) Open the Journal on Alts and hover a character's column header: the
  tooltip (name, level, realm, last seen) opens beside the Journal, its top level with the header,
  no longer under the header over the skill rows.
- **SM-TIP-4** (the trainer popup) Open the trainer popup on an unlearned weapon and hover a card: its
  tooltip opens beside the popup, level with the card, the cards under it uncovered. Open it on
  Fishing's next rank and hover the disabled Set waypoint: the reason opens centered above the button,
  2 px off it (below it only when the popup sits at the very top of the screen).
- **SM-TIP-5** (the waypoint arrow) With the arrow up, hover it: its tooltip opens beside the arrow
  (right of it, or left of it when the arrow is near the screen's right edge), its top level with the
  arrow's, never at the pointer. Drag the arrow elsewhere and hover again: it follows the arrow.
- **SM-TIP-6** (the broker feed, launcher-§7) On a broker display (Titan Panel or the like) at the top of
  the screen, hover the Character Ledger feed in each Tooltip style (Main window, Classic): the tooltip
  hangs 2 px under the feed's cell; with the cell in the screen's right third its right edge lines up
  with the cell's right edge (it extends left), in the left third its left edge with the cell's, in the
  middle third it is centered. A display at the bottom of the screen opens it 2 px above the cell. The
  row tooltips inside the Main window style's panel open beside the panel (SM-TIP-1's rule).
- **SM-TIP-7** (the title-bar marks, unchanged) Hover any title-bar or block-header mark: its one-line
  tooltip still opens centered above the mark, as smoke round 1 ruled.

## Journal

- **SM-JRN-1** `/cl journal` opens "Character Ledger · Journal" with Log and Alts tabs; Escape and
  the close mark close it (and any open range menu with it); drag it, `/reload`, and it opens where
  it was dropped.
- **SM-JRN-4** (FB-33) With the Journal where it first opens (centered), grab the bottom-right grip
  and drag slowly: the grip's corner stays under the pointer, the top-left corner stays put, and the
  window never leaps or grows faster than the pointer moves; it never gets smaller than it opened.
  Release: more log rows show, and on Alts more characters across once it is wide enough. `/reload`:
  it opens at the dragged size and place. Lock the window (`/cl lock`): the grip does nothing.
- **SM-JRN-2** (FB-32) Gain a skill point: a row appears at the top of Log with the date, the time,
  the skill, `old -> new` and the zone, every column inside its own width (a long skill or zone name
  ends in an ellipsis, nothing overlaps), and the summary card counts it. A second gain of the same
  skill gives it an ETA. With no ETA yet, the card's gray note wraps inside the card. Clear log
  empties the list; New session sets the count back to +0.
- **SM-JRN-5** (FB-32) The range dropdown above the summary card offers Current session, Last 1 day,
  Last 3 days, Last 7 days, Last 30 days and All time, in the addon's skin, All time on a new profile
  (round 4). Pick Last 7 days on a character with older skill-ups: the list and the summary card
  (titled "Skill-ups · Last 7 days", "Average: N a day over 7 days") both widen to them. `/reload`: the pick is kept, and the Journal settings page's *Log shows*
  row reads it; change it there and the open Journal follows.
- **SM-JRN-3** (FB-33) Log in a second character, then back: Alts shows both as columns, this
  character first, each name on two lines inside its column (the given name over the surname, in
  the class color); hovering a name shows its level, race, class, realm, faction and when it was
  last seen. The sub-tabs are the main window's blocks: Primary, Secondary, Weapons, Other, Base and
  Combat, Spell and Regen, Defense and Resists, Utility, all on one line; each lists every row its block
  does, a mini bar per value and a dash where a character has none (every stat of a character not
  logged in since this update is a dash until it logs in). Right-click the other character's name,
  confirm, and it is gone.
- **SM-JRN-6** (round 4) The Zone column shows a whole city name ("Stormwind City") without an
  ellipsis. With more skill-ups than fit, a thin scroll bar stands right of the Log table; drag it and
  the table scrolls; with few, it is gone. On Alts > Weapons with two characters, a scroll bar does
  the same, and every weapon either character can train is listed, "Unlearned" where a character
  has not learned it (a dash only where its class cannot train it). Other lists Riding.
- **SM-JRN-7** (round 5, R5-4) The Log table's header (DATE, TIME, SKILL, CHANGE, ZONE, uppercase)
  and the Alts table's header (the block's title and the character names) each stand on a band in
  the block headers' color with a thin rule under it, plainly not a row; the rows keep their stripes.
  `/cl skin` to another skin: both bands follow it.
- **SM-JRN-8** (round 5, R5-2) The Journal's title bar carries a padlock left of its close mark, its
  tooltip "Lock or unlock the window". Click it: it closes, the main window's padlock closes too, and
  neither the Journal nor the main window drags or resizes. `/cl unlock`: both padlocks open. With
  the Journal open, switch to a profile whose window is unlocked: the Journal's padlock opens.

## Integration (M3 + M4)

- **SM-SEAM-1** Collapse the Primary block and scroll the window to the top. Hover the Character Ledger feed and
  click Leatherworking in its tooltip: the window opens, Primary expands and the body scrolls to
  the row. Click an unlearned weapon in the feed tooltip's Weapon section: the trainer popup opens on that skill.
- **SM-SEAM-2** The broker tooltip's and the Journal's mini bars match the window's bar colors;
  switch skins and reopen both: they follow. Click the cap toast: a map pin and Character Ledger's arrow.
- **SM-SEAM-3** Click the main window's journal mark: the Journal opens; again: it closes.
- **SM-SEAM-4** Hover a feed, then move straight onto another addon's tooltip owner (a bag item):
  the other tooltip stays up (the feed's leave check hides only its own). The feed tooltip's footer
  reads `Click label: toggle window · Right-click label: options · Rows: click to open, shift-click to link, right-click for the menu`;
  right-click the feed opens the settings on the Broker page (the main page until it exists).

## Launcher and settings

- **SM-LDB-1** (amended, AD-81-SM) The minimap button shows the logo. Left-click opens the settings;
  right-click shows Enabled, Locked, Test mode, Sim mode, Show window, Journal, then Open settings
  and Open skin selector. Hovering shows the status tooltip.
- **SM-LDB-3** (new, AD-81-SM) Right-click the minimap button with the Journal closed: *Journal* is
  unticked; click it: the Journal opens and the menu closes. Right-click again: *Journal* is ticked;
  click it: the Journal closes. The same from a broker display's Character Ledger feed. `/cl disable`,
  then right-click: *Journal (enable the addon first)* is grayed and does nothing.
- **SM-LDB-2** In a broker display (Titan Panel, ChocolateBar or Bazooka), add the one Character Ledger
  feed ("Character Ledger"; no All, Professions or Weapons feed is offered; the stats have their own
  feed, SM-DISP-40): it shows its
  template's text. Gain a skill point: the feed reads `^ <skill> <new>` for five seconds, with the
  up chevron. Hover it (Broker > Tooltip > Tooltip style Classic): the tooltip lists Primary, Secondary, Weapon and Other with mini bars, no
  Stats; it wears the skin (backdrop, border, fonts). Broker > Tooltip: turn Weapon
  off, hover again: weapons do not show. Rows: Cooking's LDB tooltip eye; the tooltip leaves it
  out and the main window still shows it. Turn *Apply skin to the tooltip* off: the plain tooltip;
  hover a unit or item afterwards, its GameTooltip is the game's own look.
- **SM-CFG-1** Settings → AddOns → Ka0s Character Ledger: the landing page lists the slash commands; General
  has Master controls, Skin and Keybindings tabs; Profiles works.
- **SM-CFG-2** Uncheck Minimap button: the button hides, and Reset all settings does not bring it back.

## Settings pages (T5.1)

- **SM-OPT-16** (round 4) Bars > Main window tooltip > Size: Bar width 300 and Font size 16: hover a row,
  the tooltip's bar is wider and its lines larger; hover a bag item: its tooltip is the game's normal
  size. Bars > LDB tooltip > Size (Classic style): Bar width 250 widens the feed's tooltip; Font size 10 shrinks its text.
- **SM-OPT-18** (round 5, R5-11..R5-13) The sidebar lists Skills, Rows, Broker; no Stats page. Skills
  has one tab, General, with its three switches. Rows: a Window / LDB tooltip caption line over two
  eye columns, then the window's block headings in its block order (Primary Professions, Secondary
  Professions, Weapon Skills, Other skills, the four stat groups), each skill or stat a boxed row with its
  icon, name and two eyes, the eyes aligned under the captions at any panel width; the names never
  wrap past the eyes. Broker shows Feed and Tooltip only.
- **SM-OPT-19** (round 5, R5-13) Rows: Axes's Window eye hides it from the window and a detached
  Weapon block, the LDB tooltip still lists it; its LDB tooltip eye then hides it there too and the
  row dims. Hide Bows and Guns from the window; the Weapon Skills heading's Window eye brings both
  back at once (one repaint), leaving Axes's tooltip hide. With the Rows page closed, hide Fishing
  from its row menu and reopen Rows: Fishing's Window eye reads dimmed.
- **SM-OPT-21** (R5-followups review) With Rows open and the main window visible, right-click Axes
  in the window > Hide this row: Axes's Window eye dims at once and the Weapon Skills heading's
  Window eye lights; click it: Axes comes back. `/cl set skills.hidden.bows true` with the page open:
  the same. Drag Weapon Skills to the top on Layout > All windows > Block order, go back to Rows: Weapon Skills
  is the first heading.
- **SM-OPT-20** (round 5, R5-13) Hide a skill and a stat in both columns, then Layout > Defaults and
  Broker > Defaults: they stay hidden. Rows > Defaults: everything shows again in the window and the
  tooltip. The Broker and Rows Defaults buttons' tooltips say which.
- **SM-OPT-17** (round 4) Hide two weapon rows from their row menu: an eye mark shows in the Weapon
  Skills header (and on the block's band when detached), its tip "2 hidden rows"; click it: both rows
  come back and the mark goes. A hidden Secondary row stays hidden.
- **SM-ALR-2** (round 4) Gain a skill point: a green "SKILL UP" toast names the skill, its numbers
  and "(+1)", with this session's points, the points to cap and an ETA, for about 4 seconds. Two skill
  points on different skills within 5 s share one toast ("Skill up · 2 skills"). A weapon 25 or more
  behind toasts red "WEAPON SKILL GAP" with "(-N)". Alerts > Skill-up alerts for: Professions only
  stops the weapon skill-ups; Play a sound on skill up plays the sound on skill-ups alone.
- **SM-ALR-3** (round 6, R6-1) `/cl test`: the weapon-gap and skill-up toasts wear the cap toast's
  look (the skin's background, border and text, the same icon size, no red or green wash or edge).
  Only the small label ("WEAPON SKILL GAP", "SKILL UP") and the numbers keep red and green, the
  delta in brackets: "Daggers 74 / 110 (-36)", "Bows 81 / 110 (+1)". Switch skins: all three follow.
- **SM-OPT-1** Open Bars: no preview bar sits above the tabs (round 4). Drag Bars > Main window > Size >
  Bar height (px) and change Bars > Main window > Colors > Color mode to Flat with Use the skin's color off: the open window restyles at once.
- **SM-OPT-2** Bars > Main window > Bar border: turn Use the skin's border off, pick a non-Solid style
  and a thickness of 3: every bar's edge changes. Bars > Main window > Font: turn Use the skin's font
  off, pick a font.
- **SM-OPT-3** Layout > All windows > Block order: drag Weapon Skills to the top; the window reorders. Layout >
  Skills > Weapons: turn off Dock in the window for one block, it pops out; turn it back on in combat and it
  docks after combat.
- **SM-OPT-4** Hide a skill from its row menu, then open Rows: its Window eye is dimmed; click it
  and the row comes back.
- **SM-OPT-5** Trainers and Waypoints: Waypoint method Chat only, click an unlearned row's Go: only
  the chat line, no map pin and no arrow. No "(unverified)" shows (the owner, 2026-11-25: the Mark unverified trainers row is gone).
- **SM-OPT-6** A fresh profile: no bar draws a border under any skin, Azeroth, High Contrast and
  WoW Midnight included (Show border and Use the skin's border are both off by default). Tick Use
  the skin's border under High Contrast: its edge draws. Set Bars > Main window tooltip > Size > Bar height (px) to 12, hover a Defense or Other row, then hover the
  broker feed without the row tooltip closing first: no purple bar or blob over the feed's tooltip.
- **SM-OPT-7** Open the trainer popup: each trainer's name is in the skin's accent, apart from the
  place line. Trainers and Waypoints > Trainer popup: turn Use the skin's color off and pick a color:
  the open popup's names take it; tick Use class color: the class's color, at the swatch's opacity.
- **SM-OPT-23** Each page's Defaults button restores the page; the window repaints once.
- **SM-OPT-24** (M5 integration) Right-click a broker feed: the Broker settings page opens, not
  the landing page. Layout > Professions > Gathering hints: tick Hint under the row and the Skinning, Mining, Herbalism and
  Fishing rows gain their hint line at once; untick Gathering and fishing hints and the tooltips lose
  their helper lines while the row hint stays. Detach Weapon Skills, then Layout > Skills > Weapons
  skills > Equipped and below cap only: the detached frame drops the capped, unequipped weapons.

## Settings closing M5

- **SM-OPT-8** Bars > Main window > Fill > Fill direction: Right to left. Every bar (the window, a
  detached block, a row tooltip, the Journal's Alts and a broker tooltip, every Bars tab linked, the
  default) fills from its right edge, the bonus
  segment running on to its left and the spark at the fill's left end; tier ticks and markers sit
  mirrored. Left to right puts them back.
- **SM-OPT-9** Layout > Professions > Window > Columns: Two columns. The window doubles in width and the docked
  blocks fill two columns side by side; detach and dock a block and the columns re-balance. Back to
  One column: one column, the old width.
- **SM-OPT-10** Layout > Professions > Window > Window strata: Low. Open a bag or the character frame over the
  window: it covers the window. High: the window draws over them. With High set, click an unlearned
  row's Go: the trainer popup still opens over the window. With the window at Low, click
  Leatherworking: it still opens (the crafting overlay sits one strata over the window's). Detached block
  strata does the same for a detached block.
- **SM-OPT-11** Bars > Main window > Colors: with Use the skin's colors on (the default) the bars show the
  mockup's category colors; turn it off and change the Weapon skills swatch: the weapon bars take it.
- **SM-OPT-12** During a simulation (`/cl sim`, start the trip), right-click a row: Pin to the
  broker feed is grayed out and does nothing. With test mode on, the feed starts `Fishing 107+25/150`
  and a `{equippedWeapon}` template reads `Guns 105+5/110`, whatever your own pin and weapon.
- **SM-OPT-13** Set *Tooltip style* (Broker > Tooltip) to Classic, then Bars > LDB tooltip > Size: set Bar
  height (px) to 12 and Row height (px) to 24, then hover the broker feed: its bars are 12 px and its skill and stat lines spaced 24 px apart, the
  title, section and footer lines unchanged; hover a skill row's tooltip in the main window, then
  any item: no line is stretched. Set Bars > Main window tooltip > Size > Row height (px) to 30 and hover a skill row:
  the bar's line grows and the bar stays centered in it. Pop a block out: its bars and rows are the
  main window's Bar height and Row height (there is no Detached bar height).

## Disabled

- **SM-OFF-1** `/cl disable`: the window hides, `/cl toggle` answers one disabled line, the key
  binding does nothing, the right-click menu grays all but Enabled. `/cl enable` restores it.
- **SM-OFF-2** (SM-28, 2026-12-31) In a broker display, hover a Character Ledger feed and leave the pointer
  on its tooltip. Type `/cl disable`: the tooltip closes at once. `/cl enable`, set Broker → Tooltip → Tooltip style
  to Classic and repeat: it closes again. **Fail:** the tooltip stays on screen after `/cl disable`.
  Result: pass (the owner's word, 2027-01-01)
- **SM-OFF-3** (SM-35, 2026-12-31) Pin a statistic you can move (Total kills: right-click its row in `/cl statistics`,
  Pin), close the window and `/reload`; leave the Statistics window closed from here on. Kill a mob and type
  `/cl disable` within a second of the kill, then `/cl enable`: within about a second the feed's pinned text shows the
  new count. Kill another mob: it moves again. **Fail:** the text keeps the old count until `/reload`.
  Result: pass (the owner's word, 2027-01-01)
- **SM-OFF-4** (SM-37, 2026-12-31) Hover a profession in its window: its tooltip shows. Type `/cl disable`, untick
  Settings > Layout > All windows > *Show row tooltips*, type `/cl enable`, open the window and hover the same row: no
  tooltip. Tick it again while disabled and enable: the tooltip is back. **Fail:** the tooltip does not follow the box.
  Result: pass (the owner's word, 2027-01-01)

## Test mode and the simulator

- **SM-TEST-1** (amended, AD-87-SM) `/cl test`: the window, a detached block, the broker feed and the
  Journal all show Samplehunter Mockstride, the level-22 Dwarf Hunter (Leatherworking 146/150, Fishing
  107 +25 with a lure timer near 4:12, Guns 105/110, no bonus (TS-9), Fist Weapons, Polearms, Thrown and Riding
  unlearned), the summary reads "Samplehunter Mockstride · Lv 22 · Dwarf Hunter" behind the Hunter
  icon and the strip says the data is sample data. `/cl test` again: your own character everywhere.
- **SM-TEST-12** (amended, TS5-1) `/cl test`, then the Journal's Alts tab: the columns are Samplehunter
  Mockstride (this character, first), then Mockcopper Samplecoin (Rogue), Mockflame Samplewick (Mage), Mockshield Sampleforge
  (Warrior) and Sampleblade Mockvale (Paladin). Every name starts `Sample` or `Mock`; hovering a
  name's header shows `Realm: Samplerealm` or `Realm: Mockrealm`, never a real realm. Result: pass (the owner's word, 2027-01-01)
- **SM-TEST-2** (round 5, R5-1) With the main window and the Journal closed, `/cl test`: both open,
  and three toasts stack: the Leatherworking 150 / 150 cap toast (its next rank and trainer), a weapon-gap
  toast for Daggers (red numbers) and a skill-up toast for Bows (green numbers). They stay up (no countdown) and drag as one
  stack. Each toast's title starts with an amber TEST tag ("TEST · Leatherworking 150 / 150 ..."), and no strip
  sits on the stack (TS-5, amended at LibKa0s v1.130.0: a toast carries the tag, not a strip). With Alerts > Currency at cap on, a fourth
  toast joins them: Tarnished Undermine Real 165 / 165 (TS-21). `/cl test` again: the toasts go and both windows close. Open the Journal first, then
  `/cl test` twice: the Journal stays open. Enter combat in test mode: the toasts go with it.
- **SM-TEST-3** (round 6, R6-2; amended TS-18) Open the Journal, then `/cl test`: the amber strip "Test mode:
  everything shown is sample data." shows under the Journal's title, the tabs and the log below it, and
  nothing overlaps. Hover the LDB feed: the same line sits under the tooltip's title. `/cl test`
  again: the strip and the line go and the Journal's tabs move back up. Right-click the Journal's
  strip: End test ends test mode.
- **SM-TEST-6** (AD-88-SM, the docked strip) `/cl test` with the main window and the Journal open, and
  hover the LDB feed (Broker > Tooltip > Tooltip style: Main window). In each of the three, the amber strip
  spans the full width directly under the title bar. It touches the bar's bottom edge with no gap,
  and the bar's title and marks stay visible. The summary line, the Journal's tabs and the tooltip's
  first block header sit just under the strip and none of them is covered. `/cl test` again: the
  strip goes and everything moves back up under the title bar. Repeat once under a second skin (for
  example WoW Midnight): the strip still sits under the bar.
- **SM-TEST-7** (AD-89-SM, the footer) Open the main window: the bonus legend (temp bonus,
  permanent bonus and, with thresholds on, threshold) sits on a 24 px footer along the window's
  bottom edge. The footer has a thin hairline across its top and no darker band of its own (the
  window's background shows through), the legend text is in the muted color, and the last row
  scrolls clear above the hairline. Switch skins: the hairline takes the new skin's divider color.
  Open the Journal on its Alts tab: the hint line ("Snapshots update on login, logout and every
  skill change...") sits on the same 24 px footer along the window's bottom edge, with the hairline
  over it and the text clear of the resize grip. On the Log tab the footer and its hairline are gone,
  and the log's rows reach as far down as before. Drag the grip: it still resizes the window.
- **SM-TEST-8** (AD-86-SM, the main window's title marks) Open the main window. At the top right,
  left to right: the lock, the journal mark, Expand / Collapse all, the settings gear, then the close
  X in the corner, evenly spaced (6 px apart, the X 6 px from the edge), all the same size and gray at
  rest. Hover each: its tooltip opens above it ("Lock or unlock the window", "Open the journal",
  "Collapse all blocks", "Open the settings panel", "Close") and the mark lights in the skin's link
  color, the X in red. Click the gear: the Character Ledger settings open. The lock, the journal mark and
  Expand / Collapse all still do what they did. Repeat under a second skin (for example WoW Midnight).
- **SM-TEST-9** (AD-86-SM, the Journal's title marks) Open the Journal: at the top right, the lock,
  the settings gear, then the close X in the corner, at the same spacing as the main window's. Hover
  the gear: "Open the settings panel" above it, the gear in the link color. Click it: the settings
  open. The lock still locks and unlocks both windows, and the X closes the Journal.
- **SM-TEST-10** (AD-86-SM, the trainer popup's title marks) Open the trainer popup (click an
  unlearned weapon row): its title bar carries the settings gear left of the close X. Click the gear:
  the popup closes and the Character Ledger settings open on top, not under it. The X still closes it.
- **SM-TEST-11** (AD-86-SM, the detached and merged bands) Detach a block: its band carries a settings
  gear in the top right corner, the dock, collapse, sort and filter marks to its left as before (the
  eye left of them when rows are hidden), evenly spaced at the main window's pitch (6 px between
  marks; the band's marks sit a little further apart than before the adoption, so the strip is a
  touch wider). Click the gear: the settings open. Merge two
  detached blocks: the merged window's band shows the gear in the corner, then dock all and collapse
  all. With Layout > Detached windows > Title band "On hover", the gear hides and shows with the rest
  of the band; with "Never", it is gone with the band.
- **SM-TEST-4** (round 6, R6-11) `/cl test`: Character Ledger's waypoint arrow shows,
  pointing up and to the left at a sample weapon master with `240 yd` under it, an amber strip on its top
  edge (TS-5); no map pin is set.
  Drag it where you want it. `/cl test` again: it goes (a waypoint you had set before test mode comes
  back). Enter combat in test mode: it goes with the rest.
- **SM-TEST-5** (the R6-11 review) Set a trainer waypoint (the arrow points at it),
  then `/cl test`, right-click the sample arrow and pick Clear waypoint: the sample goes and the arrow points at the real
  trainer again, the map pin kept. `/cl test` again: the real arrow stays.
- **SM-SIM-1** Tick General → Master controls → Sim mode: the step panel opens beside the window and
  the box stays ticked. The panel has no close mark (TS-6). Start the fishing trip: every 3 s a step plays;
  a skill-up flashes the broker and adds a Journal line, the lure puts a teal segment on Fishing, the mount
  moves Run Speed to 160%, and the Cooking step brings the Cooking 150 / 150 cap toast, its title starting
  with a SIM tag, and its chat line (TS-15; the tag from LibKa0s v1.130.0). The window shows the cyan simulation strip, and so do the Journal (its tabs under the strip,
  TS-3) and the feed's Main window style tooltip under its title (TS-4).
- **SM-SIM-2** Untick Sim mode (or the launcher's Sim mode entry, or `/cl sim stop`): the session
  ends, your own skills, Journal log and broker gains are back, and `/reload` shows nothing of the
  session was saved. Entering combat or `/cl disable` ends a session too; test mode refuses while one
  runs and the simulator refuses in test mode, combat, an instance or a group.
- **SM-SIM-3** With test mode on, `/cl diagnostics`: the state line reads `testMode=true`, the model
  section `preview source=on` and the sim section `preview data=true`; during a simulation the state
  line reads `simMode=true` and the sim section names the scenario and its step.


## Probe

- **SM-PROBE-1** (amended, AD-79-SM) `/cl probe`: the debug console opens, if it was hidden, with a
  `/cl probe` header line and the JSON report under it, `skillLines` holding every skill (a collapsed
  header in the Skills tab is collapsed again afterwards). No copy window opens. Press the console's
  Copy and send the text to the author; it settles the assumed rows in `docs/forever-quirks.md`.
- **SM-PROBE-2** (new, AD-79-SM) With debug logging off (`/cl debug off`) and the console closed,
  `/cl probe`: chat shows exactly one line, `probe: 2 lines written to the debug console. Use Copy to
  share it.`, and the report is in the console all the same. `/cl list` still prints in chat.
- **SM-PROBE-3** (new, SMW-01) In the character panel, collapse one Reputation header (for example
  Other) and one Currency header, then close the panel. `/cl probe`: the JSON holds `factions`, `currencies`
  and `statistics`. `factions.rows` lists up to 60 factions, the collapsed header's factions among them, and
  `factions.byIDCollapsed` names that header; `currencies.rows` lists every currency; `statistics.categories`
  lists the categories (Character, Wealth, ...) with up to 3 rows each. Open the character panel: the headers
  you collapsed are still collapsed. Copy the report and send it to the author; it settles
  `docs/forever-quirks.md`'s "Reputations, currencies and Statistics" rows.
  Result:
- **SM-PROBE-4** (new, SMW-01) With the Reputation tab shown, `/cl probe`: no Lua error, the panel's headers do
  not move, and `factions.skipped` reads `panel shown`.
  Result:

## Trainer data (the offline probe, GitHub issue #3)

The probe confirmed 136 of 137 trainer records offline (`docs/trainer-probe/2026-11-23-r2/report.md`,
its *In-game spot checks* list). These checks are the spots no offline source settles. Record what
you see on each Result line; none is passed until you say so.

- **SM-TPROBE-1** (Alliance) In Stormwind, open the trainer popup for Swords (unlearned) or a weapon
  skill Woo Ping teaches, Set waypoint on Woo Ping: the pin and the arrow lead to him in the Trade
  District (63.9, 69.1 on Forever's Stormwind map), not to the Era spot. Then do the same for two
  Stormwind profession trainers (for example Tel'Athir in the Mage Quarter, Gelman Stonehand in the
  Dwarven District): each pin stands on the NPC.
  Result: PASSED (owner, 2026-11-23).
- **SM-TPROBE-2** (Horde) In Mulgore, at Bloodhoof Village: Set waypoint on
  Kar Stormsinger (riding): the pin stands on him (46.8, 62.0, a projected Mulgore point). In
  Orgrimmar's Valley of Honor, Sayoc and Hanashi have their own pins a step apart, and Makaru is the
  Mining trainer listed (no Gorina). In Undercity, Journeyman Alchemy lists Doctor Martin Felben.
  Result: PASSED (owner, 2026-11-23).
- **SM-TPROBE-3** (either faction) At one Journeyman trainer (for example Tel'Athir, Alchemy) and one
  Artisan trainer (for example Georgio Bolero, Tailoring), open the trainer window with the skill at
  the rank's gate: the Journeyman trainer offers Journeyman (150) and the Artisan trainer Artisan
  (300). The CMaNGOS 1.12 dump has each one rank lower; Character Ledger keeps the titles.
  Result: PASSED (owner, 2026-11-23).
  Superseded (owner's ruling, 2026-11-23: "trust the source not my smoke test"; the owner checked
  Wowhead for Fimble Finespindle and Drakk Stonehand): a Journeyman-titled trainer trains Apprentice,
  an Expert-titled one Journeyman, an Artisan-titled one Expert, and a craft's Master trains Artisan.
  The data follows the source; SM-TPROBE-8 is the in-game check of the new ranks.
- **SM-TPROBE-4** (the books comment) Learn Cooking to 150 and open its trainer popup: Shandrina
  (Alliance) or Wulan (Horde) reads "Sells Expert Cookbook" on her card's second line, and Print to
  chat ends "· Sells Expert Cookbook". Hover the Cooking row: the tooltip's Trainer line says it too.
  The vendor sells the book. Fishing at 150: Old Man Heming "Sells Expert Fishing - The Bass and You",
  Nat Pagle "Quest: Nat Pagle, Angler Extreme". First Aid at 150: Deneb Walker or Balai Lok'Wein
  "Sells Expert First Aid - Under Wraps", and at 225 the Trauma Surgeon "Quest: Triage".
  Result: PASSED (owner, 2026-11-23).
- **SM-TPROBE-5** Open the Enchanting popup at 225 (Artisan): Annora (Uldaman) is the one card with
  the unverified mark and the warning "Not confirmed on WoW Forever yet (marked until checked)";
  Set waypoint is disabled (no coordinates), Print to chat gives Uldaman, Badlands. Any other
  popup with only confirmed trainers shows no warning.
  Result: PASSED (owner, 2026-11-24).
  Amended (the owner's feedback, 2026-11-24): Annora's point is now Uldaman's back entrance in the
  eastern Badlands (65.3, 42.6), so Set waypoint works on her card; she keeps the unverified mark and
  the warning. SM-TPROBE-13 is the re-check.
  Superseded (the owner, 2026-11-25): no trainer is shown as unverified; the mark, the warning and
  the Mark unverified trainers row are gone.
- **SM-TPROBE-6** (Horde) Bena Winterhoof (Thunder Bluff, Middle Rise) trains Alchemy to Expert
  (225), and Sayoc (Orgrimmar) teaches Staves: the two records the 1.12 dump disagrees with.
  Result: Superseded (owner's ruling, 2026-11-24: "trust the dump"): Bena Winterhoof trains Alchemy
  to Apprentice only, and Sayoc teaches no Staves. SM-TPROBE-14 is the check of the data as it now is.

### Round 2 (the owner's feedback, 2026-11-23)

- **SM-TPROBE-7** Cooking at 225/225: the popup's Artisan (300) heading reads "No trainer teaches
  Artisan Cooking. Artisan Cooking is learned from a quest: Clamlette Surprise, given by Dirge
  Quikcleave, Gadgetzan, Tanaris.", Dirge's card under it (Set waypoint leads to him), then "Trainers
  who teach Cooking" with your side's cooking trainers. First Aid at 225: the same for Triage (Doctor
  Gustaf VanHowzen, Theramore Isle, or Doctor Gregory Victor, Hammerfall); Fishing at 225: Nat Pagle,
  Angler Extreme. Cooking at 150: Expert Cooking "is learned from a book: Expert Cookbook".
  Result: PASSED (owner, 2026-11-24). Superseded the same day (the owner's feedback): the
  "Trainers who teach X" group under a quest or book rank is gone; SM-TPROBE-12 is the check.
- **SM-TPROBE-8** Leatherworking at 155/225 (the owner's case): Train: Leatherworking (Artisan) lists
  Drakk Stonehand, Aerie Peak, The Hinterlands (Alliance) or Hahrana Ironhide, Camp Mojache, Feralas
  (Horde), not Telonis or Una. Go to the Master and train Artisan (level 35, skill 200). Any other
  craft at 200+: its Master (Alchemy Kylanna Windwhisper or Rogvar, Blacksmithing Brikk Keencraft,
  Enchanting Annora, Engineering Buzzek Bracketswing, Tailoring Timothy Worthington or Daryl Stack)
  trains Artisan, and a capital's "Artisan"-titled trainer (Georgio Bolero, Una) offers Expert only.
  This re-checks SM-TPROBE-3's Artisan half, which every source contradicts. (Amended after the
  owner's ruling, 2026-11-23: at Expert, Leatherworking 125+, the trainer is Telonis or Una, and a
  capital's Expert-titled trainer, Fimble Finespindle or Simon Tanner, offers Journeyman only.)
  Result: PASSED (owner, 2026-11-24).
- **SM-TPROBE-9** At an Expert-titled capital trainer (for example Lilyssia Nightbreeze, Alchemy, or
  Simon Tanner, Leatherworking) with the skill at 125+, level 20+: does the trainer offer Expert (225),
  or only Journeyman (150)? The 1.12 dump and Method.gg say Journeyman; the data keeps Expert.
  Result: Superseded before it ran (owner's ruling, 2026-11-23, "trust the source not my smoke test";
  Wowhead's Fimble Finespindle): an Expert-titled trainer trains Journeyman, and the data now says so.
- **SM-TPROBE-10** Open a profession's trainer popup: a "Show all trainers" check box sits under the
  intro, skinned, with a tooltip. Tick it: every rank's trainers, Artisan (300) first, then Expert,
  Journeyman, Apprentice, each trainer once; the trainers of your next rank carry "Your next rank" in
  the skin's good color, and their card's tooltip names the rank. Switch skins: the mark stays
  legible. Untick it: back to the next rank only. Close and reopen, and `/reload`: the box keeps its
  state, and Settings > Trainers and Waypoints shows the same Show all trainers row. A weapon skill's
  popup has no check box.
  Result: PASSED (owner, 2026-11-24).
- **SM-TPROBE-11** (the Forever-only trainers) Spot-check a few, each marked unverified: on Zephras
  Isle, Nyassa Swiftdraught (Alchemy) and Halavuul Cragwind (Mining), listed for both factions; in
  Riverglades, Grungle (Mining) and Melbin Powderfuse (does he train Engineering, and to what rank?);
  one Junior trainer per faction (Alliance: Kelsey Fargo, Northshire, Elwynn Forest; Horde: Walter
  Mason, Tirisfal Glades): each pin stands on the NPC and the trainer window offers Apprentice.
  In Alterac Mountains: is it Linzy Blackbolt or Patricia Egan (one point in the data) who stands there?
  Result: PASSED (owner, 2026-11-24).

### Round 3 (the owner's feedback, 2026-11-24)

- **SM-TPROBE-12** First Aid at 225/225 with Show all trainers unticked: Train: First Aid (Artisan)
  lists Doctor Gustaf VanHowzen (Alliance) or Doctor Gregory Victor (Horde) under Artisan (300), with
  the Triage note, and no one else: no "Trainers who teach First Aid" group, and no unverified warning.
  Cooking at 225: Dirge Quikcleave alone. Fishing at 225: Nat Pagle alone. Fishing or Cooking at 150:
  the Expert book vendor and the Artisan quest giver, nobody below them. Tick Show all trainers: every
  trainer of the skill is back, each rank under its heading.
  Result: PASSED (owner, 2026-11-25).
- **SM-TPROBE-13** Enchanting at 225: Annora's card carries no unverified mark or warning (the owner,
  2026-11-25), and Set waypoint is enabled: the pin and arrow lead to Uldaman's back entrance in the eastern Badlands
  (65.3, 42.6). Print to chat gives Uldaman, Badlands (65.3, 42.6).
  Result: PASSED (owner, 2026-11-25: "assume all the SM checks pass").
- **SM-TPROBE-14** (Horde) Staves' popup lists Hanashi (Orgrimmar) and Ansekhwa (Thunder Bluff), not
  Sayoc; Sayoc still lists for Axes, Bows, Daggers, Fist Weapons and Thrown. Bena Winterhoof is under
  Apprentice in Alchemy's Show all trainers list.
  Result: PASSED (owner, 2026-11-25: "assume all the SM checks pass").

### Rank colors (GitHub issue #4, 2026-11-29)

- **SM-TPROBE-15** Fishing or Cooking at 150 with Show all trainers ticked, Bars > Main window > Marks >
  Rank tier colors unticked (the popup follows Bars > Main window whatever the other tabs say): every rank heading (Artisan (300), Expert (225), Journeyman (150), Apprentice (75))
  is in the skin's heading color. Tick Rank tier colors (Color mode By category): with the popup open,
  Apprentice takes the secondary professions' bar color and each heading below it a shade darker,
  each matching that tier's segment on the Fishing bar; only the heading text changes, not the cards.
  Change the Secondary Professions palette color (Use the skin's colors off): the headings follow at
  once. Switch skins: they follow the new skin's category color. Color mode By progress, or untick
  Rank tier colors: the headings are back on the heading color. Every heading stays legible.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").

### Book and quest prices (GitHub issue #4, 2026-11-29)

- **SM-TPROBE-16** Fishing at 150 / 150: in the trainer popup, Old Man Heming's card reads "Sells Expert
  Fishing - The Bass and You (1g, requires level 20 and Fishing 125)" and Nat Pagle's "Quest: Nat Pagle,
  Angler Extreme (requires level 35 and Fishing 225)". Cooking at 150 / 150: Shandrina or Wulan sells the
  Expert Cookbook "(1g, requires Cooking 125)"; with Show all trainers ticked, Dirge Quikcleave's line reads
  "Quest: Clamlette Surprise (requires level 35 and Cooking 225)". First Aid at 150 / 150: Deneb Walker or
  Balai Lok'Wein sells Expert First Aid - Under Wraps "(1g, requires First Aid 125)", and the Triage giver's
  line reads "(requires level 35 and First Aid 225)". If you buy a book, the price you pay matches (a
  reputation discount may lower it; note it if so). The row tooltip and Print to chat still name the book
  or quest without the price.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").

### Seed validation with ForeverDB (2026-11-25)

The 2026-11-25 seed run (`docs/seed-research/2026-11-25-forever/ANALYSIS.md`) checked every trainer
against ForeverDB. It changed one shipped row, a judgment call the owner may reverse here.

- **SM-SEEDFDB-1** (the one data change) Angelique Butler, First Aid Trainer in Alterac Mountains, is
  now Alliance, not Neutral. On an Alliance character with First Aid below 150, open the First Aid
  trainer popup with Show all trainers ticked: Angelique Butler is listed (Alterac Mountains). On a
  Horde character, the same popup does not list her. If you can reach her, she is friendly to
  Alliance and hostile or unfriendly to Horde.
  Result: PASSED (owner, 2026-11-25): accepted as built; the change is kept (her row stays Alliance).
- **SM-SEEDFDB-2** (needs owner review, no data changed) ForeverDB's trainer table disagrees with its
  own NPC titles on five Forever-only trainers. Talk to each and note what it trains: on Zephras Isle,
  Aedi Thriceforged (shipped Mining), Eaysaa Brightgust (Alchemy), Nasalanna Windsinger (Skinning) and
  Messana Crestwind (Leatherworking); in Durotar, Norzsh (Blacksmithing). Also check whether Durotar
  has Junior Skinning, Mining and Herbalism trainers (ForeverDB hints at Kagil, Norzsh and Zor'la).
  Result: PASSED (owner, 2026-11-25): accepted as built.

### ForeverDB in the addon (SF-SM-02, LibKa0s#105; retired by ISF-SM-01)

Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`, item SF-SM-02: the optional ForeverDB
addon read through `LibKa0s-ForeverDB-1.0` (`modules/ForeverDBSources.lua`, Trainers > Use ForeverDB).
These rows passed and are kept as the record. The feature was removed on 2026-11-25 (ISF-SM-01, below):
only Drop Watcher reads ForeverDB now, so SM-FDB-1..5 no longer describe the addon.

- **SM-FDB-1** (with ForeverDB) On Forever with ForeverDB installed and enabled, log in and run
  `/dump C_AddOns.IsAddOnLoaded("ForeverDB")`: `false`, unless another addon you run loads it. Then
  `/cl diagnostics`: the report's identity section has a `ForeverDB: present=yes loaded=no`
  line with ForeverDB's version. No Lua error.
  Result: PASSED (owner, 2026-11-25).
- **SM-FDB-2** (with ForeverDB) A character whose Fishing, Cooking or First Aid is at 150/150 (the next
  rank, Expert, comes from a book). Hover that skill's row: under the Trainer line come the book's
  name with "ForeverDB" beside it, "Sold by" naming sellers of your faction only (three at most, then
  "+N more"), "Drops from" with up to three creatures and their chances ("rate unknown" where
  ForeverDB has none), and "World drop" when ForeverDB has a level for it. `/dump
  C_AddOns.IsAddOnLoaded("ForeverDB")` now answers `true` (the tooltip loaded it). Hover a skill whose
  next rank a trainer trains: no source lines.
  Result: PASSED (owner, 2026-11-25).
- **SM-FDB-3** (with ForeverDB) Open the same skill's trainer popup and hover the book seller's card
  (for Fishing, Old Man Heming): the card's tooltip ends with the same source lines as SM-FDB-2. Every
  other card is unchanged, and no card's tooltip says "Map position from ForeverDB": every shipped
  trainer has its own position, which ForeverDB never overrides.
  Result: PASSED (owner, 2026-11-25).
- **SM-FDB-4** (with ForeverDB) Settings > Character Ledger > Trainers and Waypoints > Trainers: hover Use
  ForeverDB, on by default: its tooltip starts "Needs the ForeverDB addon". Untick it and hover the
  SM-FDB-2 row again: no source lines. Tick it again: they are back.
  Result: PASSED (owner, 2026-11-25).
- **SM-FDB-5** (without ForeverDB) Disable ForeverDB in the AddOns list and `/reload`. Hover the
  SM-FDB-2 row: the tooltip is as it was before this change (the Trainer line, then the helper and the
  click hint), with no Lua error. The trainer popup and its cards are unchanged. The Use ForeverDB row
  is still on the Trainers tab, and `/cl diagnostics` reports `ForeverDB: present=yes loaded=no`.
  Result: PASSED (owner, 2026-11-25).
- **SM-FDB-6** (Retail) Character Ledger is Forever-only: on Retail it is not in the AddOns list (the TOC's
  load-gating pair), so there is nothing of it to load or check. Confirm it is absent from Retail's list
  with ForeverDB's presence making no difference.
  Result: PASSED (owner, 2026-11-25).

### Character Ledger stops reading ForeverDB (ISF-SM-01, 2026-11-25)

Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_FEEDBACK/`, item ISF-SM-01 (spec §8): only Drop
Watcher reads ForeverDB. `modules/ForeverDBSources.lua`, the Use ForeverDB row and `## OptionalDeps:
ForeverDB` are gone; a book rank's sources and a trainer's position come from Character Ledger's own data.

- **ISF-SM-01-1** On Forever with ForeverDB installed and enabled (and Drop Watcher disabled, so
  nothing else asks for it), log in and `/reload`. `/dump C_AddOns.IsAddOnLoaded("ForeverDB")`:
  `false`, and stays `false` after the steps below. Hover the row of a skill at 150/150 whose next rank
  comes from a book (Fishing, Cooking or First Aid): the Trainer line names the book's seller, then the
  helper and the click hint, with no "Sold by", "Drops from" or "World drop" lines. Open that skill's
  trainer popup and hover the seller's card: no ForeverDB lines. Settings > Character Ledger > Trainers and
  Waypoints > Trainers has no Use ForeverDB row. No Lua error.
  Result: not run.

## Skins and diagnostics

- **SM-SKIN-1** `/cl skin`: pick Ka0s Default, Apply. The window and the debug console change look.
- **SM-SKIN-2** `/cl skin` once per shipped skin (every entry of the picker, WoW Forever included),
  Apply each: the window, a detached block, the Journal, the trainer popup, an alert toast and the
  broker tooltip all restyle, and every character on them draws (no empty boxes in the legend, the
  block headers' fallback marks, the Journal's `old -> new` or the stat tooltip's marker lines). The
  category colors stay told apart (Primary blue, Secondary green, Weapon orange, Other violet) and
  the lure's teal and the racial's blue bonus segments keep their own colors.
- **SM-SKIN-3** (LibKa0s v1.108.0, SD-RV-SM) `/cl skin`: Apply a skin with a glossy bar look (Glass).
  Every data bar (the window's rows, a detached block, the row tooltip's bar, the broker tooltip's
  mini bars, the Journal's mini bars) shows the skin's gloss over its fill; back on Ka0s Default the
  gloss goes. Bars > Main window > Bar border > Show border off still draws no bar border under every skin.
  Result: PASSED (owner, 2026-11-24).
- **SM-SKIN-4** (SD-RV-SM) Settings > Layout > Detached windows: the Background block shows one Use
  the skin's background and the Border block one Use the skin's border, with no extra Use the skin's
  color rows, and each still switches the detached windows between the skin's look and the swatches.
  Result: PASSED (owner, 2026-11-24).
- **SM-SKIN-5** (SD-SK-SM.2, SM.3) Turn test mode on (the arrow shows on its sample trainer), then
  `/cl skin` and Apply another skin: the arrow's distance text takes the new skin's HUD text color
  and shadow at once, with no reload or reopen. Trainers and Waypoints > Arrow text shows Use the
  skin's color and Use the skin's shadow, both ticked; untick Use the skin's color and the text
  takes the Font color swatch.
  Result: PASSED (owner, 2026-11-24).
- **SM-SKIN-6** (U-7) Under Obsidian (or another skin whose window accent is not gold), hover a
  main window row, a trainer popup card, a Journal Alts column header and the waypoint arrow: each
  tooltip's title is the tooltip gold, its lines the tooltip's light gray and its hints dim gray,
  all legible on the dark game tooltip; a row tooltip's good, warning and bonus colors keep their
  meaning hues.
  Result: PASSED (owner, 2026-11-24).
- **SM-SKIN-7** (U-31, CharacterLedger#9) Open the trainer popup and move the pointer over each card: the
  card under the pointer takes the skin's hover wash and loses it when the pointer leaves; the
  selected card shows the hover while under the pointer and is selected again after. Switch skins
  with the popup open and hover again: the wash is the new skin's. The Journal's rows take no hover.
  Result: PASSED (owner, 2026-11-24).
- **SM-SKIN-8** (SD-SK-SM.1) Settings > Skin: clear Ignore settings panel. On the Rows page the eye
  marks take the skin's icon tint, and a dimmed eye is dimmed, not white. Tick Ignore settings panel
  again: the eyes are the client's white, a dimmed one still dimmed. Open another settings page that
  uses icons: none of them is left tinted or dimmed.
  Result: PASSED (owner, 2026-11-24).
- **SM-DIAG-1** `/cl diagnostics`: the report appears in the debug console with the ten sections
  (identity, settings, state, skin, model, probe, bonuses, layout, sim, rejected).

## Feedback batch (2026-11-24)

Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`, items FB-SM-01 to FB-SM-06.

- **SM-FB-1** (FB-SM-01, S4) Log in on Forever after the LibKa0s v1.112.0 re-vendor: no Lua error.
  The main window, the Journal, a detached block's band and a merged window's band still carry the
  gear, and it opens the settings. A detached or merged window's title band is not an unlock strip:
  right-clicking it does nothing new.
  Result:
- **SM-FB-2** (FB-SM-03, T) Click a row's Go icon to open the trainer popup: its title bar carries
  the close alone, no gear. The close and Escape still close it, and it still closes with the main
  window.
  Result:
- **SM-FB-3** (FB-SM-02, P) Bars > Main window > Fill with Colors > Color mode Flat, then tick Use class color on the Bar
  color, Background color, Border color and Font color blocks while each Use the skin's color stays
  ticked: the bars' fill, background, border and text draw your class color (green on a hunter).
  Untick Use class color: the skin's colors come back. Do the same on Layout > Detached windows
  (Background, Border), Bars > Main window > Icon border (Border color, with Use the row's color off) and Trainers and
  Waypoints > Trainers > Trainer name color: each draws the class color while the skin's is ticked.
  Result:
- **SM-FB-4** (FB-SM-06, S3; rewritten by the settings rework of 2026-12-09, owes a new sign-off) Open
  Settings > Character Ledger > Trainers and Waypoints: two tabs. Trainers: one Trainer popup subsection,
  Show all trainers alone on its line, then Trainer name color with Use class color beside it, then Use
  the skin's color. Waypoints: a Map pin and chat subsection (Waypoint method, Say where in chat), then the
  Arrow, Arrow text and Arrow position subsections, the last with Reset position. No row sits without a heading. Defaults resets the rows on both tabs. The arrow's right-click
  Arrow settings... still opens this page.
  Result: pass (owner-marked 2026-12-10)
- **SM-FB-5** (FB-SM-05, S2) With TomTom installed and Show Character Ledger's arrow off, `/cl test`:
  Character Ledger's sample arrow shows, labeled "Sample: Character Ledger's arrow is off" (with the arrow on
  and TomTom loaded: "Sample: TomTom's arrow points to real waypoints"). No TomTom waypoint appears.
  Untick or tick Show Character Ledger's arrow during test mode: the sample stays. `/cl test` again: it
  goes.
  Result:
- **SM-FB-6** (FB-SM-04, S1) Detach a block. Its window shows a corner resize grip: drag it wider
  and narrower. The rows follow the width, the height stays the rows' height, and the window does
  not jump. Layout > the block's window tab > the block's Block width (px) slider shows the new width (a multiple of 10).
  `/reload`: the width and the place are kept. Tick Lock this block, or `/cl lock`: the grip hides
  and a drag on the corner does nothing; unlock: it is back. Merge two detached blocks of different
  widths: the merged window's columns are the wider one's width.
  Result:

### Round 2 (the owner's smoke feedback, 2026-11-24)

Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, item FB2-SM-01.

- **SM-FB2-1** (FB2-SM-01, D2) Log in on Forever after the LibKa0s v1.113.0 re-vendor: no Lua error.
  With the step panel closed, `/cl sim start fishingTrip`: the session runs and the step panel opens.
  `/cl sim stop`, close the panel, then `/cl sim`: the panel opens and nothing
  starts. Click the panel's Start row: the session runs with the panel still shown. Untick and re-tick
  Sim mode (the panel has no close mark, TS-6), then `/cl sim restart`: a fresh session runs and the panel
  opens again.
  Result: pass (owner-marked 2026-12-10)
- **SM-FB2-2** (FB2-SM-01, D2) With the step panel closed, tick General > Master controls > Sim mode,
  and separately pick the launcher menu's Sim mode entry: each opens the step panel.
  Result:
- **SM-FB2-3** (FB2-SM-01, D3) Settings > Character Ledger > General > Skin: Azeroth. Open the Journal's
  Log tab and its range picker: the selected range reads gold, the other ranges parchment text.
  Click a block header's sort mark: the current order's row reads gold beside its tick. Back to Ka0s
  Default and Obsidian: the selected rows read gold too, not Obsidian's blue accent. On Forever,
  under the default WoW Forever skin, repeat both menus: the selected rows read gold, not its tan
  accent. In every skin the selected row reads gold and its text differs from the others.
  Result:
- **SM-FB2-4** (FB2-SM-01, D1) `/cl test`: the window and the Journal's Alts tab show the same names
  as SM-TEST-1 and SM-TEST-12 (Samplehunter Mockstride first, then the Mage, Warrior and Paladin),
  every name starting `Sample` or `Mock`. `/cl sim start fishingTrip`: the simulated character is
  Samplehunter Mockstride too.
  Result:

## Six windows (SMW-04, 2026-11-26)

`docs/superpowers/specs/2026-11-26-skillmaster-windows-design.md`. Record what you see on each Result line;
none is passed until you say so.

- **SM-WIN-1** (new, SMW-04) After the upgrade, `/cl toggle`: the window titled "Character Ledger · Professions"
  opens where your old Character Ledger window stood, at its old width, columns and strata, and holds Primary
  Professions and Secondary Professions only.
  Result:
- **SM-WIN-2** (new, SMW-04) `/cl skills`, `/cl stats`, `/cl currencies`, `/cl reputations`, `/cl statistics`:
  each opens its own window ("Character Ledger · Skills" with Weapon Skills and Other skills, "Character Ledger ·
  Character Stats" with the four stat blocks, the other three with "Nothing to show yet."), stacked down and
  to the right of the Professions window the first time. A second verb hides that window alone; `/cl hide`
  hides them all; Escape closes the one in front.
  Result:
- **SM-WIN-3** (new, SMW-04) Drag the Skills window somewhere, `/reload`: it comes back there, and the
  Professions window stays where it was. General > Reset position puts every window back.
  Result:
- **SM-WIN-4** (new, SMW-04) Options > Keybindings > Ka0s Character Ledger lists seven rows: Toggle Professions
  window, Toggle Skills window, Toggle Character Stats window, Toggle Currencies window, Toggle Reputations
  window, Toggle Statistics window, Toggle journal. A key you had on the old "Toggle skills window" row is now
  on Toggle Professions window. Bind one to the Skills row: it toggles the Skills window alone.
  Result:
- **SM-WIN-5** (new, SMW-04; rewritten by the settings rework of 2026-12-09, owes a new sign-off) Layout:
  one tab per window (Professions, Skills, Character Stats, Currencies, Reputations, Statistics), each
  opening on a Window subsection. On the Character Stats tab change the window's width and strata: only that
  window changes. Each window's corner grip writes its own Window width and Window height.
  Result: pass (owner-marked 2026-12-10)

## Six brokers (SMW-05, 2026-11-26)

- **SM-FEED-1** (new, SMW-05) In your broker display (Titan Panel, ChocolateBar, ...), the "Character Ledger" and
  "Character Ledger Stats" cells you had are still in their places; the second is labeled "Character Ledger Character
  Stats". The display offers four new feeds: Character Ledger Skills, Character Ledger Currencies, Character Ledger
  Reputations and Character Ledger Statistics.
  Result:
- **SM-FEED-2** (new, SMW-05) With nothing pinned, each feed reads its window's short name (Professions,
  Skills, Character Stats, ...). Pin a weapon skill from a row's menu: the Skills feed shows it and the
  Professions feed does not. Gain a weapon skill point: the Skills feed flashes, Professions does not.
  Result:
- **SM-FEED-3** (new, SMW-05) Hover each feed: its tooltip's title is its window's ("Character Ledger ·
  Professions" with Primary and Secondary only, "Character Ledger · Skills" with Weapon and Other, "Character Ledger ·
  Character Stats" with the four stat blocks, the other three "Nothing to show yet."). Left-click each feed:
  its own window toggles. Right-click: the Broker settings page opens.
  Result:
- **SM-FEED-4** (new, SMW-05) Settings > Broker > Feed: under *What each feed shows* one row per feed, from
  *Professions feed text* to *Statistics feed text*, each with its own presets and Custom box; your old feed
  text is now the Professions feed's. Tooltip: each feed's section
  switches under its own name.
  Result: pass (the owner's word, 2027-01-01)

## Pins per broker (SMW-06, GitHub issue #11, 2026-11-26)

- **SM-PIN-1** (new, SMW-06) After the upgrade, a skill you had pinned is still on its feed: a profession on
  the Character Ledger (Professions) feed, a weapon skill on Character Ledger Skills; a stat you had pinned on Skill
  Master Character Stats.
  Result:
- **SM-PIN-2** (new, SMW-06) Right-click Cooking in the Professions window: the menu reads "Pin to the
  Professions broker" with a tick box. Tick it, then pin Fishing the same way: the Character Ledger feed shows
  both, joined by " · ", and Cooking stays pinned. Right-click Cooking again: its tick is on; click it and only
  Cooking goes.
  Result:
- **SM-PIN-3** (new, SMW-06) Pin five rows to one broker: a sixth row's "Pin to the ... broker" is grayed and
  its tooltip says five are pinned. Another window's rows can still pin to their own broker.
  Result:
- **SM-PIN-4** (new, SMW-06) Hover a feed with pins, in both Tooltip styles (Broker > Tooltip > Tooltip style): a
  "Pinned" section comes first, its rows in pin order, then the feed's own sections.
  Result:
- **SM-PIN-5** (new, SMW-06; amended SF-2) Settings > Broker > Pins: each broker's pins in order, each with a
  drag handle and an unpin mark (no move up or move down marks); a broker with none says "Nothing pinned.".
  Drag one pin to the top of its broker, and drag another past its broker's last pin: it stops at that
  broker's end and no other broker's pins change. Unpin one: the feed text and its tooltip follow at once. Custom feed text `{pinned2}` shows the second pin alone.
  Result: pass (owner-marked 2026-12-10)
- **SM-PIN-6** (new, SMW-06; amended TS-14) `/cl test`: the Professions feed shows the sample's three pins,
  Fishing, Leatherworking and Skinning, in that order, and a row's Pin is grayed; end test mode: your own pins are back, unchanged.
  Result: pass (owner-marked 2026-12-10)

## The LDB tooltip: only the fold acts (SMW-07, 2026-11-26)

- **SM-TIP-1** (new, SMW-07) Hover the Character Ledger feed (Broker > Tooltip > Tooltip style: Main window). Click the
  chevron on Secondary Professions: the section folds in the tooltip, which stays up where it was; click it again: it
  opens. The Professions window's Secondary Professions block did not fold, and folding it in the window leaves the
  tooltip's section open.
  Result:
- **SM-TIP-2** (new, SMW-07) Set Broker > Tooltip > Height low enough that the tooltip scrolls, scroll down a little,
  then fold and unfold a section: the body stays where you scrolled it (no jump to the top).
  Result:
- **SM-TIP-3** (new, SMW-07) In the tooltip, left-click, shift-click and right-click a row, and click its go
  icon, a crafting row's included: nothing opens, nothing is linked, no menu shows. Hovering a row still
  highlights it and shows its row tooltip, with no click hint. Clicking the header's title does nothing; only
  the chevron folds.
  Result:
- **SM-TIP-4** (new, SMW-07) Broker > Tooltip > Tooltip style: Classic. Each section header now starts with a chevron;
  clicking it folds and unfolds that section in place. Rows still wash on hover and take no click.
  Result:
- **SM-TIP-5** (new, SMW-07) Broker > Tooltip > Style and size has no "Open a row from" row; the footer reads
  "Click label: toggle window · Right-click label: options · Click a chevron to fold". The feed's own left
  click still toggles its window and its right click opens Broker settings. In test mode the tooltip's test
  strip takes no click.
  Result:

## Reputations (SMW-08, GitHub issue #6, 2026-11-26)

- **SM-REP-1** (new, SMW-08) `/cl probe` first; then `/cl reputations`: the Reputations window lists your
  factions as the character panel's Reputation tab groups them (Alliance or Horde, Steamwheedle Cartel under it
  with its own bar, Other, Inactive when you have one), each faction a bar "Honored 3,672 / 12,000" in the
  standing's color; an Exalted faction is a full bar reading "Exalted".
  Result:
- **SM-REP-2** (new, SMW-08) Collapse Steamwheedle Cartel and Other in the character panel's Reputation tab,
  close the panel, `/reload`: the window still lists their factions, and the Reputation tab is still collapsed
  as you left it.
  Result:
- **SM-REP-3** (new, SMW-08) Click a header's chevron (or the header row) in the window: it folds there, and
  the Reputation tab's own headers do not move. `/reload`: the fold is kept. Expand / Collapse all in the title
  bar folds and opens every header, the block left open (SMW-REV).
  Result:
- **SM-REP-4** (new, SMW-08) Gain reputation (kill a faction's mob, or turn in a quest): the bar moves within a
  moment, the Journal's Log shows one line for that faction with "+N", growing with each later gain this
  session, and the row's tooltip says "This session +N". The skill-up counts do not change.
  Result:
- **SM-REP-5** (new, SMW-08) Right-click a faction: "Pin to the Reputations broker"; the Character Ledger
  Reputations feed then reads "Stormwind Honored 3,672 / 12,000" (your faction's). Hover the feed in both
  tooltip styles: the Pinned section, then the tree; a header's chevron folds it in the tooltip only.
  Result:
- **SM-REP-6** (new, SMW-08) With the character panel's Reputation tab open, and again in combat, gain
  reputation: nothing in the panel moves or flickers, and the window still updates.
  Result:
- **SM-REP-7** (new, SMW-08) The Journal's Alts tab has a Reputations sub-tab: each character's standing per
  faction (log in on an alt first to record it).
  Result:

## Currencies (SMW-09, GitHub issue #7, 2026-11-26)

- **SM-CUR-1** (new, SMW-09) `/cl currencies`: the Currencies window lists your currencies under the Currency tab's
  own headers, each with its icon; a currency with a cap is a bar "1,200 / 75,000", one without a cap a plain
  amount. Gold is not in the list. A character with no currencies sees "No currencies to show yet.".
  Result:
- **SM-CUR-2** (new, SMW-09) Collapse a header in the character panel's Currency tab, close the panel, `/reload`:
  the window still lists that header's currencies, and the Currency tab is still collapsed as you left it.
  Fold a header in the window: the Currency tab does not change.
  Result:
- **SM-CUR-3** (new, SMW-09) Hover a capped currency: its amount, its cap, "This week 800 / 10,000" where it has a
  weekly cap, and its description.
  Result:
- **SM-CUR-4** (new, SMW-09) Earn a currency (or spend one): its row moves at once; the Journal's Log shows one
  line for it with "+N" (or "-N") for this session, and the skill-up counts do not change. Do it with the
  Currency tab open, and again in combat: nothing in the panel moves.
  Result:
- **SM-CUR-5** (new, SMW-09) Right-click a currency: "Pin to the Currencies broker"; the Character Ledger Currencies
  feed reads its name and amount; its tooltip (both styles) lists the Pinned section, then the tree.
  Result:
- **SM-CUR-6** (new, SMW-09) Settings > Alerts > Currency cap alert is off; turn it on, and bring a capped
  currency to its cap: one toast, in the warning color, with the currency's icon. It does not toast again this
  session.
  Result:
- **SM-CUR-7** (new, SMW-09) The Journal's Alts tab has a Currencies sub-tab with each character's amounts.
  Result:

## Statistics (SMW-10, 2026-11-26)

- **SM-STAT-1** (new, SMW-10) `/cl statistics`: the Statistics window lists the character panel's Statistics tab's
  categories (Character, Combat, ...), every one folded. Open Character: its rows first ("Times camped 58",
  "Talent tree respecs --"), then its own folded sub-categories (Wealth, Consumables). Open Wealth: its rows under
  it, one level deeper. Fold Character: Wealth goes with it; open Character again: Wealth is still open.
  Result:
- **SM-STAT-2** (new, SMW-10) Compare a few values with the Statistics tab itself: the same numbers, "--" where the
  tab shows "--"; note what Total gold acquired shows (a number or money text).
  Result:
- **SM-STAT-3** (new, SMW-10) With the window open on an unfolded category, do something it counts (camp, post an
  auction, kill something): the value moves within about a second. Close the window: `/cl debug` shows no
  Statistics read while it is closed and nothing is pinned.
  Result:
- **SM-STAT-4** (new, SMW-10) Right-click a statistic: "Pin to the Statistics broker"; the Character Ledger Statistics
  feed reads "Times camped 58". Close the window and change that statistic: the feed text follows. `/reload`:
  the feed shows it again at once. A category's menu has no pin.
  Result:
- **SM-STAT-5** (new, SMW-10) Hover the Character Ledger Statistics feed (both tooltip styles): the categories, folded;
  click a category's chevron: it opens in the tooltip only, the window's folds do not change.
  Result:
- **SM-STAT-6** (new, SMW-10) The Journal's Alts tab has no Statistics sub-tab. The window's title says
  "Character Ledger · Statistics", and nothing in it says "stats".
  Result:

## Test mode and the simulator: the tree families (SMW-11, 2026-11-26)

- **SM-PRE-1** (new, SMW-11; amended TS-7, TS-8) `/cl test`: the Reputations window shows Bloodsail Buccaneers
  and Darkmoon Faire with no header, then the sample's standings under Alliance and Steamwheedle Cartel
  (Stormwind "Honored 3,672 / 12,000"); the Currencies window Honor Points "1,200 / 25,000", Darkmoon Prize
  Ticket "12" and Tarnished Undermine Real "165 / 165"; the Statistics window Character, Combat, Kills and
  Deaths, folded, and
  Character opens on "Times camped 58". Folding there and turning test mode off leaves your own folds as they were.
  Result: pass (owner-marked 2026-12-10)
- **SM-PRE-2** (new, SMW-11) In test mode the Reputations, Currencies and Statistics feeds read the sample's pins
  ("Stormwind Honored 3,672 / 12,000", "Honor Points 1,200 / 25,000", "Times camped 58"); your own pins come back
  when test mode ends. The Journal's Alts tab shows the sample's standings and currencies.
  Result: pass (owner-marked 2026-12-10)
- **SM-PRE-3** (new, SMW-11; amended TS-17) `/cl sim`, run the fishing trip to its end: its last three steps raise
  Stormwind by 8,500 (it crosses into Revered, its bar starting again), Honor Points by 150 and Tarnished
  Undermine Real by 15 to its 165 cap, the windows and feeds follow, and the Journal's Log gains a line for each. Stop: your
  own reputations, currencies and Statistics are back, and the saved Log has no simulated line.
  Result: pass (owner-marked 2026-12-10)

## The six windows, end to end (SMW-12, 2026-11-26)

- **SM-SMW-1** (new, SMW-12) Open all six windows (`/cl professions`, `skills`, `stats`, `currencies`,
  `reputations`, `statistics`) and play for a while: no Lua error, and `/cl diagnostics` lists no rejected event
  (`UPDATE_FACTION`, `CURRENCY_DISPLAY_UPDATE`, `CRITERIA_UPDATE` among the accepted).
  Result:
- **SM-SMW-2** (new, SMW-12) `/cl help` lists the six window verbs; the README's Usage and FAQ match what you see
  (Character Stats are the paper doll's numbers, Statistics the Statistics tab's counters; no gold row).
  Result:

## Review fixes (SMW-REV, 2026-11-26)

- **SM-REV-1** (new, SMW-REV) Collapse Other in the character panel's Reputation tab, leave the panel on that tab
  and close it, then `/reload`: the Reputations window lists Other's factions at once, without opening the panel
  on another tab first, and the Reputation tab is still collapsed as you left it. Do the same on the Currency tab
  for the Currencies window.
  Result:
- **SM-REV-2** (new, SMW-REV) Collapse Other in the Reputation tab and close the panel. In combat, gain
  reputation with a faction you have not met yet: the Reputations window keeps every faction under Other while
  you fight, and the new faction joins the list as combat ends. Likewise earn a currency new to you in combat
  with a Currency tab header collapsed: the Currencies window keeps that header's currencies.
  Result:
- **SM-REV-3** (new, SMW-REV) Open the Statistics window on an unfolded category, close it, do something that
  category counts (camp, kill something), and open the window again: the new value shows at once. Hover the
  Statistics feed with a category unfolded in its tooltip, leave, change that statistic, hover again: the tooltip
  shows the new value.
  Result:
- **SM-REV-4** (new, SMW-REV) Tooltip style Classic. Hover the Character Ledger Statistics feed, open Character in the
  tooltip, then click Wealth's chevron (one level in): Wealth unfolds. On the Reputations feed, click Steamwheedle
  Cartel's chevron (under Alliance or Horde): it folds and unfolds. A click on the chevron where it is drawn acts,
  at every depth.
  Result:
- **SM-REV-5** (new, SMW-REV) In the Statistics window, with every category folded, the title bar's control reads
  "Expand all headers": click it, and every category and sub-category opens with its values. It then reads
  "Collapse all headers": click it, and every category folds, the categories still listed. The Reputations and
  Currencies windows do the same with their headers; the Professions, Skills and Character Stats windows still
  collapse and expand their blocks ("Collapse all blocks").
  Result:
- **SM-REV-6** (new, SMW-REV) `/cl stats`: the Character Ledger · Character Stats window's four blocks read Base and
  Combat, Spell and Regen, Defense and Resists and Utility, with no "Stats ·" in front; so do the Character Stats
  feed's tooltip sections in both styles. Detach one: the detached frame reads "Stats · Base and Combat" as before.
  Result: pass (owner-marked 2026-12-16)

## Owner feedback round 5 (R5-SM, 2026-11-26)

- **SM-R5-1** (new, R5-SM-01) Hover a fold chevron in each window (a block header's in Professions, a category's
  in Statistics, a header's in Reputations) and in the LDB tooltip (a section's chevron, a tree header's): no hint
  tooltip appears ("Fold this section in the tooltip", "Unfold", "Collapse this block" are gone). The other header
  marks (detach, sort, filter) still show theirs.
  Result:
- **SM-R5-2** (new, R5-SM-02) In the Professions window, click a block header's title or the empty band right of
  it: the block collapses, and a second click opens it. In the Statistics window, click a category's name (not
  its chevron): it unfolds; click a sub-category's name one level in: it unfolds too. Do the same in the LDB
  tooltip, Tooltip style Main window (a section header's band, a Statistics category's row) and Classic (anywhere
  on a header line, a nested one included): each folds and unfolds in the tooltip alone, the window untouched.
  The footer reads "Click a header to fold".
  Result:
- **SM-R5-3** (new, R5-SM-03) Pin two professions and a stat (row menu, Pin to the ... broker), and a reputation:
  each pinned row shows a small pin mark at the right end of its name column, in its window and in its feed's
  LDB tooltip (both its Pinned section and its own section). The marks stand in one column whatever the names'
  lengths, a long name stops short of the mark, and the bars do not move. Switch Broker > Tooltip > Tooltip style to
  Classic and hover the feed again: each pinned line shows the mark just left of its mini bar (R5-REV). Unpin
  one: its mark goes at once.
  Result:
- **SM-R5-4** (new, R5-SM-04) Put the six Character Ledger feeds on your display bar (Titan Panel or the like): each
  draws its own icon (Professions an anvil and hammer, Skills a sword, Character Stats the Strength icon,
  Currencies a pile of coins, Reputations a guild tabard, Statistics a note), none a green or blank square and
  none the Ka0s logo. The addon's own control broker (Ka0s Character Ledger) and the minimap button keep the logo.
  Result:
- **SM-R5-5** (new, R5-SM-05) With every window closed, `/cl toggle`: all six windows open (Professions where the
  old window stood, each other where you last dropped it). `/cl toggle` again: all six close. Open one window
  (`/cl statistics`) and `/cl toggle`: it closes and nothing else opens. `/cl professions` opens and closes the
  Professions window alone; so do the minimap button's Show window and its key binding (Options → Keybindings →
  Ka0s Character Ledger → Toggle Professions window). `/cl help` lists `toggle` as "Show or hide every Character Ledger
  window".
  Result:
- **SM-R5-6** (new, R5-SM-06) With Leatherworking, Skinning, Cooking, First Aid and Fishing learned, open the
  Professions and Skills windows and hover the Character Ledger feed in both tooltip styles: each profession is listed
  once (the client lists each twice, a parent and a child line), and none shows up again under Other.
  Result:
- **SM-R5-7** (new, R5-SM-07) `/cl toggle` to open all six windows, then play for a while: gain reputation and a
  currency, skill up, fight, level if you can, unfold categories in the Statistics and Reputations windows, and
  hover every feed in both tooltip styles. No Lua error, and `/cl diagnostics` lists no rejected event. `/cl toggle`
  closes all six.
  Result:

## Owner feedback round 5, addendum A1 (R5-SM-08..12, 2026-11-26)

- **SM-R5-8** (new, R5-SM-08) Detach Primary Professions (its header's detach mark) and Reputations, then drag
  Reputations onto the bottom edge of Primary until they join into one "Primary · Reputations" window. A resize
  grip shows in its bottom-right corner: drag it wider and narrower; the window follows, the height stays the
  rows', and on release it keeps the new width (`/reload`: still that width). Drag Reputations onto Primary's right
  edge instead (two columns): the grip widens both columns together. `/cl lock`: the grip hides; `/cl unlock`: it
  is back. Right-click the band, Unmerge all: each window has its own grip again at its own old width.
  Result:
- **SM-R5-9** (new, R5-SM-09) `/cl reputations`: each header (Alliance, Steamwheedle Cartel, Other) shows the detach
  mark at its right end. Click Alliance's: a window titled "Alliance" opens with Darnassus, Gnomeregan Exiles,
  Ironforge and Stormwind, and the Reputations window no longer lists Alliance or those four. Drag it somewhere,
  collapse it with its chevron, resize it with its grip, then `/reload`: it comes back where you left it, collapsed
  and at that width. Drag it onto a detached Primary Professions window's edge: they join ("Primary · Alliance").
  Click its dock mark (or the joined window's Dock all): Alliance is back in the Reputations window in its place.
  `/cl statistics`: open Character and detach Wealth (a nested category): a "Wealth" window shows its statistics
  even with Character folded again in the Statistics window; detach Character too and its window lists its own
  rows, Consumables, Reputation and Gear but not Wealth. `/cl currencies`: detach Player vs. Player: Honor Points
  moves to its own window. Hover each feed: its tooltip still shows the whole tree and no detach mark. With
  Alliance and Player vs. Player still detached, log in an alt on the same profile that lacks one (a Horde
  character, or one with no Honor Points): no empty "Alliance" or "Player vs. Player" window shows; back on the
  first character, both windows are where you left them.
  Result:
- **SM-R5-10** (new, R5-SM-10) `/reload`, then `/cl journal`, Log tab: no reputation or currency row appears for the
  login itself. Kill a few mobs that give reputation, and earn or spend a currency (Honor Points, a Merchant's
  Favor): each kill's reputation is its own row (the faction's name in the Name column, "+5" or the like in
  Change), each currency change its own row, a spend reading negative ("-20"). When a standing changes (say
  Friendly to Honored), that row reads "+25, Honored". Skill-ups still log beside them, newest first. Keep the
  Journal open while you kill: each row appears as it happens, without closing and reopening the Journal.
  Result:
- **SM-R5-11** (new, R5-SM-11) `/cl journal`, Log tab: the headers read DATE, TIME, NAME, CHANGE, ZONE. Hover one: a
  tooltip says "No filter" and "Click to filter this column." Click NAME: a menu offers Everything, Skill-ups,
  Reputations, Currencies and a submenu per kind of the names in the range; pick Reputations: only faction rows
  remain, the NAME header turns the accent color with a small funnel beside it, the summary card reads
  "Reputation · All time · filtered" with the net change (signed), and a Clear filters button appears under New
  session. Click ZONE and pick a zone: both filters apply together. Try DATE (Today, Yesterday, a listed day), TIME
  (Morning and the like) and CHANGE (Gains, Losses, Standing changes). Click Clear filters: every row is back, the
  headers return to their color and the button goes. `/reload`: the Log opens unfiltered.
  Result:
- **SM-R5-12** (new, R5-SM-12) The rest of the Journal: with nothing logged (Clear log, then accept), the Log reads
  "Nothing logged yet."; pick Current session after an older row exists: "Nothing logged in this range." Clear log
  asks "Clear this character's Journal log? Every skill-up, reputation and currency row is removed." Filter NAME to
  Reputations: the ETA to cap card reads "The filter leaves no skill-ups to time." Alts tab, Reputations and
  Currencies sub-tabs on a character with none recorded: "No character has a reputation (currency) recorded yet."; the
  footer reads "Snapshots update on login, logout and every skill, reputation or currency change." Settings →
  Journal: *Skill-ups to keep* says the Log keeps as many reputation and currency changes besides, and *Log shows*
  names skill-ups, reputation and currency changes. `/cl test` (test mode): the Log shows Honor Points +34, an
  Ironforge row "+25, Revered", a Darkmoon Prize Ticket spend "-8" and a Stormwind gain among the sample skill-ups.
  `/cl diagnostics`: the model line counts skill-ups, reputation and currency rows apart.
  Result:
- **SM-R6-1** (new, R6-SM-01) `/cl show`: the Professions window's second group header reads "Secondary
  Professions" over Cooking, First Aid and Fishing (no "Secondary Skills" anywhere Character Ledger draws its own label).
  Detach it: the window is titled "Secondary Professions". Hover the Professions LDB feed: its second section reads
  "Secondary Professions". Settings, Broker, Tooltip: the switch reads "Secondary professions"; Bars > Main window > Colors: the swatch
  reads "Secondary professions". Settings, General, Keybindings: hover Toggle Professions window: "primary and
  secondary professions". The Journal's Alts sub-tab still reads "Secondary", and the Statistics window's Skills
  category still lists the game's own "Secondary Skills" statistics. Every saved layout (detached, merged, folded,
  sorted, filtered) of the group is as it was before the update.
  Result:
- **SM-R6-2** (new, R6-SM-02) `/cl journal`, Log tab: the headers read DATE, TIME, TYPE, NAME, CHANGE, ZONE. Each row's
  TYPE reads Skill-up, Reputation or Currency; a row that moved a standing ("+250, Honored") reads Reputation. Drag the
  resize grip as narrow as it goes: the window stops at its new minimum (wider than before), and at it no column cuts
  its text: a long faction ("Wintersaber Trainers", "Hydraxian Waterlords") in NAME, "+250, Honored" in CHANGE, a
  long zone ("Hillsbrad Foothills") in ZONE, and the side column's cards (range, summary, ETA to cap, New session)
  stand clear of the table. A Journal you had sized wider than that minimum before the update comes back at its
  size; one you had left at the old 720 opens at the new minimum. Click TYPE: Any type, Skill-up, Reputation,
  Currency; pick Reputation: only faction rows, the TYPE header in the accent with its funnel, the summary card
  "Reputation · All time · filtered". Click NAME: Any name and that type's names, flat; pick one: the TYPE filter
  stays. Pick TYPE Skill-up: the faction name filter drops. TYPE Any type, then NAME: a submenu per type present
  ("One of the Skill-ups" and the like); pick a currency: only its rows, TYPE unfiltered, the summary counting the
  currency. Clear filters drops both. `/cl test`: the sample Log's rows each show their type. Alts tab: the
  character columns keep their width, one more character showing at the minimum width.
  Result:
- **SM-R6-3** (new, R6-SM-03) `/cl journal`, Log tab (`/cl test` gives a mix): each TYPE reads in its own color,
  Skill-up a sky blue, Reputation an orchid (violet), Currency a teal; all three easy to read on the dark window and
  easy to tell apart, none of them the red, orange, yellow or green of a reputation standing. DATE, TIME and ZONE stay
  in the muted gray. Click TYPE: Skill-up, Reputation and Currency each in its column's color, Any type in the menu's
  plain text; the picked one turns the menu's gold while ticked. Switch the skin (Settings → General → Skin): the
  three colors stay the same and stay apart.
  Result:
- **SM-R6-4** (new, R6-SM-04) Log in an alt or two first, then `/cl journal`, Alts tab. Primary: hover another
  character's learned profession (Leatherworking 155/225): the tooltip is the Professions window's for that row, its
  name with the rank and max on its right and "Primary skill" muted under it, the bar, the next rank ("Artisan at
  225 · Lv 35" or similar) and that character's trainer (their faction's), with no Bonuses line, no This session or
  "To ..." lines and no Click, Shift-click or Right-click hint lines. Leave it: the tooltip goes. Hover a cell
  reading "-" (the old "Unlearned", now a muted dash) and a dash where the class cannot train it: no tooltip.
  Weapons: "Their cap (Lv N)" with that character's level (amended for CL-TIP, 2026-12-15). Secondary and Other the same as Primary. Base and Combat, Spell and Regen, Defense and
  Resists, Utility: the stat's name and value with its bar, no hint. Currencies: Amount and, for a capped one, Cap with
  its bar. Reputations: Standing, Progress and the bar in the standing's color, no This session line. Your current
  character's column shows the same kind of tooltip from its snapshot. Each tooltip stands beside the Journal.
  Result: pass (owner-marked 2026-12-16)

- **SM-R7-1** (new, R7-SM-02) After `/reload`, open your broker display's list of feeds (Titan Panel's or
  ChocolateBar's menu): the Professions feed reads **Character Ledger Professions**, with the blacksmithing icon, beside
  Character Ledger Skills, Stats, Currencies, Reputations and Statistics; no plain "Character Ledger" feed is left. A cell you
  had placed for the old "Character Ledger" feed is gone: add Character Ledger Professions where you want it, and its text,
  tooltip and pins are the same as before. Result:

## The data tables, validated from the sources (GitHub issue #10, 2026-11-27)

- **SM-10-1** (new) On a **Human, Dwarf, Orc or Troll**, hover a weapon skill vanilla gave a racial +5 (a Human's Swords, a
  Dwarf's Guns): the tooltip's Bonuses show no "Racial" line; if the skill shows a modifier at all, it comes from gear or
  an "Other" line. `/cl test` (the sample Dwarf Hunter): Guns shows 105/110 with no bonus segment. Result: PASS (owner-waived 2026-11-27: "i dont have a way to smoke test, so just assume it passes")
- **SM-10-2** (new) On a **Rogue**, the Skills window's Weapon block lists **Axes** (unlearned until trained); on a
  **Druid** level 20 or more, **Polearms**. Result: PASS (owner-waived 2026-11-27: "i dont have a way to smoke test, so just assume it passes")
- **SM-10-3** (new) Below level 40 with no Riding, hover the Riding row: the trainer line ends **100g** (was 90g); the
  trainer popup's Riding cost reads 100g. Result: PASS (owner-waived 2026-11-27: "i dont have a way to smoke test, so just assume it passes")
- **SM-10-4** (new) Open the Fishing helper (hover Fishing) in **Stormwind, Ironforge, Darnassus, Orgrimmar, Thunder Bluff
  or Undercity**: the zone needs **75** skill to land every cast (was 25). Result: PASS (owner-waived 2026-11-27: "i dont have a way to smoke test, so just assume it passes")
- **SM-10-5** (new) Character Stats, Defense and Resists: each resistance equals the number the character sheet shows for it
  (with a resistance item or buff on, so it is not 0). Base and Combat: Melee and Ranged Hit, and Spell and Regen's Spell Hit,
  match the sheet's hit tooltips; Spell Hit's "vs raid boss" marker sits at **17%**. Result: PASS (owner-waived 2026-11-27: "i dont have a way to smoke test, so just assume it passes")

## Audit and review fixes (AR, 2026-11-28)

- **SM-AR-1** (new, F-001) Note a currency you can change quickly (loot one, or buy or sell for a token currency).
  `/cl currencies` and note its amount. `/cl disable` (every window closes), change that currency in game, then
  `/cl enable` and `/cl currencies`: within about half a second the row and the Currencies feed text show the
  **new** amount, with no Lua error. Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-2** (new, F-001) Pin a statistic you can move (e.g. Total kills under Combat: right-click its row in the
  Statistics window, Pin). With `/cl statistics` open, note the pinned feed text. `/cl disable`, then `/cl enable`,
  and leave the window closed. Kill one mob: within about a second the Statistics feed's pinned text moves, with no
  loading screen in between. Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-3** (new, F-001) Perf hold: `/cl perf`, start a capture, then finish it. Repeat the SM-AR-1 currency
  check (change the currency while the capture holds, then `/cl currencies` after it ends): the amount is **current**
  after the capture ends, with no Lua error and no loading screen needed. Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-4** (new, F-002) Perf capture nesting, three captures, one parent each (the report names only the
  first two parents a bucket was seen in, so one mixed capture cannot show all three). Every capture: `/cl perf`,
  start it, do the step, finish it, read the report's nesting lines; no Lua error.
  (a) Open the Statistics window and unfold a category: the line reads `statisticsRead observed inside
  windowRender` (not "not observed").
  (b) Detach the Statistics block (or open a merged window holding it) and unfold a category there: the line reads
  `statisticsRead declares itself within windowRender but was observed inside detachedRender`.
  (c) With every Statistics window closed, hover the Statistics feed and unfold a category in its tooltip: the line
  reads `statisticsRead declares itself within windowRender but was observed at top level`.
  During any one of them, also change a reputation (kill a mob of a faction) and a currency: the report lists
  `repRead` and `currencyRead` with calls above 0 (SM-06). Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-5** (new, F-002, SM-06) Record one in-game perf capture as a frozen `docs/perf-analysis/<YYYYMMDD-HHMMSS>/`
  bundle with `/dev-copilot:wow-perf-analysis` (the addon's first; it is the evidence for P1 and P2). Two arms, no
  `/reload` between them: the clean arm first (`/cl perf`, start, open the Statistics window with two categories
  unfolded and one Statistics block detached, unfold a category in each, change a reputation and a currency, stand
  still 3 s, finish), then the suspend arm (the same steps with the addon suspended). Copy the report and the dump out
  of the client and hand both to the command. Expected: the descriptor lists `statisticsRead` with
  `within = windowRender`; no nesting line names a parent the code never opens; `repRead` and `currencyRead` show
  calls above 0; no Lua error. Read the bucket figures, not the frame-time delta. Result: PASS (owner, 2026-11-29: "smoke tests pass"); no capture report or dump was supplied, so no docs/perf-analysis bundle is recorded
- **SM-AR-6** (new, F-003, SM-10: the overlay clicks after the `postClick`, `SO.MouseFoci` and
  `Compat.TradeSkillLink` refactors) The Professions window open on a character with a crafting profession (e.g.
  Tailoring) and First Aid; Layout > All windows > Open a row from set to Full row. (a) Hover a crafting row and left-click
  it: that profession's window opens. (b) Shift-click the same row with the chat edit box open: the profession link is
  inserted and no profession window opens. (c) Right-click the row: the row menu opens. (d) Hover a weapon row and
  left-click it: the character panel opens on the Skills tab with that line selected. (e) `SO.MouseFoci` prints only from the
  plain-row fallback: a left click, out of combat, that reaches a crafting row with no armed overlay (an armed
  overlay takes the click, and hovering prints nothing), which a normal hover-then-click does not produce. With
  `/cl debug on` for the steps above, if a crafting click ever fails to open its window, the debug console shows
  `[Click] no armed crafting overlay under the click: re-synced`, then `before:`, `under the pointer:` (each frame as
  `tag@strata/level<parent`) and `after:` lines; if no such click happens, record (e) as n/a (the line's format is
  covered headless, `secure overlay: MouseFoci names each frame under the pointer`). No Lua error, no taint
  message. Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-7** (new, F-003, SM-10: combat refusal after the `postClick` refactor) Enter combat (attack a training
  dummy) and click a crafting row: one chat line says why it cannot open, and there is **no** `Interface action failed
  because of an AddOn`. Leave combat and click it again: the profession's window opens. Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-8** (new, F-003, SM-10: group merges and detached frames after the `M.Merge`, `M.Normalize`, `G.Render`
  and `D.Refresh` refactors) Detach two blocks and drag one onto the other's top edge: they merge stacked; detach one
  again and drag it onto the other's right edge: they merge as side-by-side columns, each window sized to its content.
  Fold and unfold a merged section: the window resizes and every other section stays drawn. `/reload`: the merged
  layout persists. Dock a detached sub-category back: its frame hides and the parent block shows it again. No Lua
  error. Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-9** (new, F-003, SM-10: the remaining refactors, `bindCell`, the Diagnostics `groups`, RepData `lines`,
  `C.TooltipFontSize`, `C.SetIcon`) (a) `/cl journal`, the Alts tab: every column cell shows its value and its
  tooltip. (b) `/cl diagnostics`: the report prints every group, as before. (c) Hover a reputation with a bar (not
  exalted): the tooltip shows Standing, Progress `value / max` and the bar, then At war and the description where
  they apply, and This session once you gained standing; an exalted faction has no Progress line; the same faction on
  the Journal's Alts tab has no This session line. (d) Bars > Main window tooltip > Size > Font size 16 (SM-OPT-16), hover a row:
  every line takes the size and the title is 2 px larger; a bag item's tooltip is the game's normal size. (e) Every
  header mark (gear, lock, detach, close) draws its icon, rotated where it was before. Result: PASS (owner, 2026-11-29: "smoke tests pass")
- **SM-AR-10** (new, F-005, F-008, F-009: the rename and text fixes) (a) Open `docs/perf-analysis/README.md` and
  follow "Taking a capture" literally: every command it names (`/cl perf`, `/cl perf finish`) answers, and the
  SavedVariables file it names (`CharacterLedgerPerfDB`) exists under `WTF\Account\<acct>\SavedVariables\`.
  (b) `/cl help`: the `lock` and `unlock` lines say every window; `/cl lock`, then `/cl skills` and
  `/cl professions`: neither window drags. (c) Train a skill to its cap with a next rank available (or `/cl sim` and
  step to the cap step): the chat line reads `<Skill> <rank> / <max>. Train <Rank> (Lv N)`, unchanged in enUS; on a
  deDE or frFR client it renders through the enUS fallback with no `nil` and no raw key. Result: PASS (owner, 2026-11-29: "smoke tests pass")

## Per-surface looks (GitHub issue #1, 2026-11-30)

The Bars page has one tab per surface: Main window, Detached windows, Main window tooltip, LDB tooltip
and Journal. Each tab other than Main window opens with *Link to Main window* (on by default) and ends
with *Copy settings from* (design `docs/superpowers/specs/2026-11-29-surface-looks-design.md` §10).

- **SM-LOOK-1** (new) A fresh profile: all four *Link to Main window* switches are ticked, and every
  surface looks exactly as before the change: the main window, a detached block, a merged window, the
  row tooltip, the LDB tooltip in both Tooltip styles, and the Journal's Alts tab. Each tab other than
  Main window shows the hint "Linked to Main window. Untick Link to Main window above to give this tab
  its own look." directly under its switch, with no heading between them.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-2** (new) Customize Bars > Main window (Fill > Fill direction Right to left, a Bar texture).
  On Bars > Detached windows, untick *Link to Main window*: the rows below lift in place and the hint
  goes. Detached blocks **and merged windows** now draw at the addon defaults, not at the main window's
  look. Set Fill direction and a Bar texture on the Detached windows tab: detached blocks and merged
  windows change, and the main window does not.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-3** (new) Bars > Detached windows > Copy settings from (the last subsection on the tab):
  *Source tab* reads Bars > Main window. Hover *Copy settings…*: the tooltip lists what is copied and
  what is not. Click it, then *Copy*: the detached blocks match the main window. Repeat and choose
  *Cancel*: nothing changes. Pick Bars > Journal as the source and copy: only the settings the Journal
  tab shows change (the Journal tab has no Expiry timer, Bar text, Font or Icon rows).
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-4** (new) Bars > Detached windows: tick *Link to Main window* again. The detached blocks
  return to the main window's look, the rows dim in place, and the hint returns.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-5** (new) Bars > Main window tooltip: untick *Link to Main window*; under Bar border tick
  *Show border*, untick *Use the skin's color* and pick a *Border color* (or, under Colors, untick
  *Use the skin's colors* and pick a swatch). Hover a row: the tooltip's bar changes and the window's
  rows do not. While linked, the
  Size rows (Bar height (px), Row height (px)) and Marks > Thresholds in the row tooltip stay editable.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-6** (new) Bars > LDB tooltip:
  (a) With *Tooltip style* (Broker > Tooltip) on Classic, the rows only the Main window style draws
  (Bar text, Text position, Font, Icon, Icon border, Expiry timer) are hidden with their headings, and
  the Size rows are shown.
  (b) On Broker > Tooltip, set Tooltip style to Main window, then open Bars > LDB tooltip again:
  those rows are shown, and the Size heading and its two rows are gone.
  (c) Untick *Link to Main window* and change a Colors swatch (Use the skin's colors off): the open LDB
  tooltip closes, and the next hover shows the new color. The Journal's Alts bars are unaffected.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-7** (new) Bars > Journal: no Marks heading; Fill ends with *Bar height (px)* and *Spark*;
  Colors has no Temporary bonus or Permanent bonus swatch. Untick *Link to Main window* and set Colors >
  Color mode Flat: the Journal's Alts mini bars and its currency bars change, and the LDB tooltip's
  Classic bars do not. The Journal's Bar height (px) changes only the Journal.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-8** (new) Tooltips page: the four height rows are gone from Main window tooltip and LDB
  tooltip, and the page's Defaults tooltip names Bars > Main window tooltip and Bars > LDB tooltip.
  (The Tooltips page retired in the settings rework of 2026-12-09; its rows are checked by SM-SR-2 and SM-SR-3.)
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-9** (new) With a few tabs unlinked and customized, click the Bars page's Defaults: every
  tab resets, every *Link to Main window* is ticked again, and the moved heights reset. One redraw, no
  flicker.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-10** (new) A profile stored before this build with a custom LDB tooltip bar height
  (`bars.miniHeight` 6): after login, Bars > Journal > Fill > Bar height (px) reads 6 and Bars > LDB
  tooltip > Size > Bar height (px) still reads 6 (schemaVersion 20, `journalHeightSplit`).
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-11** (new) Unlink one tab (say Bars > Detached windows) with its *Use the skin's …*
  companions ticked (the default), then switch the skin (`/cl skin`, Apply): that surface follows the
  new skin, and so does the main window.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-12** (new) A profile from before schemaVersion 12 (its `icons.borderColorFromRow` stored
  true): untick *Link to Main window* on Bars > Detached windows. The detached icon borders change from
  the row's color to the skin's icon border. Bars > Detached windows > Copy settings from, *Source tab*
  Bars > Main window, *Copy settings…*, *Copy*: the row's color comes back.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-13** (new) In combat: the Bars page's tab strip is locked by the library, *Copy settings…*
  does nothing, and no taint warning appears. Out of combat, click *Copy settings…*, leave the popup
  open, enter combat and click *Copy*: chat prints "Not available in combat." and nothing changes.
  (From LibKa0s v1.130.0 the accept prints the library's gray notice instead of that line: SM-LG-1.)
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").
- **SM-LOOK-14** (new) Bars > LDB tooltip under Tooltip style Classic, with a custom (non-preset) Bar
  text template stored: the *Custom text* box shows though Classic draws no text (the documented
  deviation in `docs/ARCHITECTURE.md`, until LibKa0s#125). *Expiry timer* is hidden under Classic and
  shown under Main window style.
  Result: PASS (owner, 2026-11-30: "looks good, mark them as pass").

## LibKa0s v1.124.0 adoptions (RV124A-CL, 2026-12-01)

The *Custom text* box takes the AND form of `shownWhen` (OptionsSwitch minor 2, LibKa0s#125), which
retires SM-LOOK-14's documented deviation. A tooltip's Font size and the least width on the shared
GameTooltip go through LibKa0s-TooltipBlock-1.0's block, so the game's tooltip lines keep their own font
objects and the width goes back for the next owner.

- **SM-RV124A-CL-1** (new) Bars > LDB tooltip with a custom (non-preset) Bar text template stored. Under
  Tooltip style Classic the *Custom text* box is gone. Set Tooltip style to Main window (Broker >
  Tooltip), then open Bars > LDB tooltip again: the box shows with your template. Pick a preset in Bar
  text: the box goes. Bars > Main window shows its own *Custom text* box whenever its Bar text reads Custom.
- **SM-RV124A-CL-2** (new) Bars > Main window tooltip > Size > Font size 16. Hover a skill row in the main
  window: the row tooltip's lines are larger, its title 2 px larger than the rest, and the bar sits under
  the numbers line at its Bar width (px) with room to spare. Move off, then hover a bag item: the item
  tooltip's lines are the game's normal size and it is not widened. Set Font size back to 12, hover the row
  again, then reload (`/reload`) and hover a bag item: still the normal size (no size stuck until reload).
- **SM-RV124A-CL-3** (new) Broker > Tooltip: Tooltip style Classic, Apply skin off; Bars > LDB tooltip > Size: Font size 14.
  Hover the Professions broker: the plain tooltip's lines are at the size, its mini bars at their usual
  width. Move off, then hover a bag item or a unit: that tooltip is its own normal width (not about 380 px
  wide) and its own font size.
- **SM-RV124A-CL-4** (new) The same with Apply skin on (the feed's own skinned tooltip): the lines are drawn
  at Font size in the skin's faces (the title in the title face), and a skin switch (`/cl skin`, Apply)
  while it is closed leaves the next hover at the size in the new skin's faces.

## Band header marks on the library strip (HB-CL, 2026-12-01)

A detached block's band (dock, collapse, sort, filter, restore) and a merged window's band (dock all,
collapse all) are LibKa0s `HeaderButtons` extras now (WidgetsHeader 3, LibKa0s#114): the badge, the
ink-box crop and the shown flag are the library mark's own. The window header's block headers, a merged
section's sub-header and a row's fold keep this addon's marks, so the same states are drawn by two paint
paths that read the same tokens; these checks compare them.

- **SM-HB-CL-1** (new) Detach Weapon skills. Its band reads, left to right: title, funnel, sort, chevron,
  attach mark (the detach arrow turned, pointing down-left), settings. Every mark the same size, on one
  vertical center, crisp (no half-pixel blur) wherever the window is dropped, and the spacing between marks
  the same as before. Hover each: it lights orange (`text.link`) and its tooltip opens above it.
- **SM-HB-CL-2** (new) On that band pick the funnel's *Learned*: the funnel sits on a filled square in the
  marks' rest color, drawn dark on it. Hover: the square lights, the funnel stays dark. With the main
  window open and Secondary skills set to *Below cap*, the main window header's funnel and the band's
  look identical (square size, colors, funnel size). Switch skin (`/cl skin`, another skin, Apply): both
  keep their badge in the new skin's colors. Set *All*: the badge goes and the funnel is its own size again.
- **SM-HB-CL-3** (new) Hide a weapon row (row menu, Hide). The band's eye mark appears left of the funnel
  with no gap, its tooltip "1 hidden row...". Click it: the row comes back, the eye goes, and the funnel
  sits where it was with no gap left. With Layout > Detached windows > Title band *On hover*, the eye
  follows the band (hidden with the pointer away, back with it over the window while a row is hidden).
- **SM-HB-CL-4** (new) Click the band's chevron: it turns to point right and the rows fold; again: back
  down. Click the sort mark: its art follows the order picked. Click the attach mark: the block docks.
- **SM-HB-CL-5** (new) Merge two detached windows. The merged band reads: title, collapse-all chevron,
  attach mark (turned), settings, all one size and pitch. Collapse every section from the chevron: it
  turns right; expand one section from its sub-header: it turns down again. Click the attach mark: every
  section docks.

## Collection sweep (CS-CL, 2026-12-08)

- **SM-CS-CL-1** (new, CL-2: the ratified events-frames-taint-§10 row) Turn on taint logging
  (`/console taintLog 1`), `/reload`, close the character panel. Hover a weapon row in the main window
  (Guns, say) and click its mark: the panel opens on the Skills tab with that line selected. Click a second
  weapon row's mark with the panel already on the Skills tab, then a stat row's mark (the paper doll).
  No Lua error, and `Logs/taint.log` names no `CharacterLedger` line against `CharacterFrame`, `SkillsFrame`
  or `PlayerFrame`. Any such line is the deviation row's re-check trigger: copy it to the author.
  Result:
- **SM-CS-CL-2** (new, CL-2) With an addon that replaces the micro menu (so `CharacterMicroButton` is
  gone) and the character panel closed, click a weapon row's mark, then a stat row's: the panel does not
  open, and each click prints one line, "Open the character panel yourself: Character Ledger shows it only
  through its secure button." Open the panel on the Skills tab yourself and click the weapon row's mark
  again: its line is selected, no line printed.
  Result:

## LibKa0s v1.129.0 re-vendor (RV-CharacterLedger, 2026-12-08)

- **SM-RV129-CL-1** (new, LibKa0s#127: the note's row gap) Open Options > Character Ledger > Layout >
  All windows (its Block order list), then Rows (any block's tab), then Broker > Pins. On each the note at the top sits one row
  gap (8 px) above the first boxed row or column header, the same gap a schema row leaves under its line:
  not flush on it, and not the doubled gap of two spacers. Switch skin once and look again.
  Result:

## Settings rework (SR, 2026-12-09)

The settings rework of 2026-12-09 (`docs/settings-rework/2026-12-09/`): the Skills and Tooltips pages are
gone (nine sub-pages), Layout has one tab per window, and every row kept its schema path, so stored values
carry over. These rows describe page layouts and are new.

- **SM-SR-1** (new) Open Settings > Character Ledger. The sidebar lists General, Layout, Bars, Rows, Broker,
  Alerts, Journal, Trainers and Waypoints and Profiles: no Skills page, no Tooltips page. Layout's strip reads
  All windows, Professions, Skills, Character Stats, Currencies, Reputations, Statistics, Detached windows, on
  one line. All windows: Spacing and clicks (Block spacing (px), Open a row from), then Block order with its
  note and drag list. Professions: Window, Primary, Secondary, Gathering hints. Skills: Window (ending with Show
  unlearned skills), Weapons, Other. Character Stats: Window and its four stat blocks. Currencies, Reputations
  and Statistics: Window, Block. Each block's width slider reads Block width (px). Drag a block on All windows:
  the window reorders. Layout's Defaults tooltip lists the block order, the windows, the blocks, the gathering
  hints and Show unlearned skills.
  Result: pass (owner-marked 2026-12-10)
- **SM-SR-2** (new) Bars > Main window tooltip > Size: Bar height, Row height, Bar width (px), Font size. Bars >
  LDB tooltip with Tooltip style on Main window: the Size heading holds one note, "These sizes apply in the
  Classic style. Tooltip style is on Broker > Tooltip > Style and size." Switch the style to Classic: the note
  goes and the four Size sliders show. The window thresholds read Thresholds in the detached windows on
  Detached windows and Thresholds in the LDB tooltip on LDB tooltip. Bars' Defaults tooltip names the two
  tooltips' bar widths and font sizes; press it after changing one and it resets.
  Result: pass (owner-marked 2026-12-10)
- **SM-SR-3** (new) Broker > Tooltip opens on Style and size: Tooltip style, then Width (px) and Height (px) in
  the Main window style, or Apply skin to the tooltip in Classic. The other style's rows are hidden, not
  dimmed. Then Professions, Skills and Character Stats, and one Currencies, reputations and statistics
  subsection with the three tree switches. A Tooltip style change here shows the right rows on Bars > LDB
  tooltip next time it opens.
  Result: pass (owner-marked 2026-12-10)
- **SM-SR-4** (new) Alerts > Alerts: four headings, Rank and currency caps, Weapon skills, Skill ups, Sound. No
  row sits without a heading. Hover Play a sound: it names the rank cap, weapon skill and currency cap toasts.
  Hover Play a sound on skill up: it ends "Needs Skill-up alert." Alerts > Muted weapons: each Mute row's
  tooltip ends "Needs Weapon skill alert. (Alerts > Alerts)".
  Result: pass (owner-marked 2026-12-10)

## Test and sim mode re-look (TS, 2026-12-09)

The `/dev-copilot:wow-test-sim-mode-data` re-look of 2026-12-09 (`docs/test-sim/2026-12-09/`): every surface that
shows sample or simulated data now carries its marker, the sample names Forever's own currencies, factions and
statistics, and it shows the states it used to leave out. These rows are new.

- **SM-TS-1** (TS-1) `/cl test`, then General > Master controls > Reset all settings and close the skin picker it
  reopens: the amber strip is gone and your own data shows. Repeat with a simulation running: the session ends
  and its step panel goes.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-2** (TS-2) Detach a block and merge two others, then `/cl test`: the detached window and the merged
  window each show the amber strip under their band, the rows below it. Set Layout > Detached windows > Title band
  to On hover, then Never: with the band hidden the strip still shows across the window's top and nothing
  overlaps. `/cl test` again: the strips go and the rows move back up.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-3** (TS-2) With the same detached and merged windows, start the fishing trip: each shows the cyan
  simulation strip (never the amber one too), and stopping the session clears it.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-4** (TS-7) `/cl test`, the Currencies window: Honor Points shows its icon (not a blank square) and
  "1,200 / 25,000". Open the character panel's Currency tab on Forever and compare the name and the cap.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-5** (TS-8) On Forever, note where the Reputation tab lists Darkmoon Faire and Bloodsail Buccaneers
  (under a header, or none), and which categories the Statistics tab files Times camped, Talent tree respecs,
  Auctions posted, Largest hit dealt and Total kills under. Compare with `/cl test`: the two factions sit before
  the headers, and the statistics sit under Character, Wealth, Combat and Kills.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-6** (TS-10) `/cl test`, set the secondary block's filter to At cap: First Aid shows, 150/150, its bar
  full.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-7** (TS-11) `/cl test`: the Skinning row shows a permanent bonus segment (+5) beside its rank, the
  legend's permanent swatch is in use, and the row's tooltip names Enchant Gloves - Skinning.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-8** (TS-12) `/cl test`, the Reputations window: Bloodsail Buccaneers draws a red Hostile bar,
  Gnomeregan Exiles an Exalted bar, and the Steamwheedle Cartel header carries a bar of its own.
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-9** (TS-13) `/cl test`, the Currencies window: Tarnished Undermine Real shows a full bar, "165 / 165".
  Result: pass (owner-marked 2026-12-10)
- **SM-TS-10** (TS-16) `/cl test empty`: each family window shows its "No ... to show yet." line under the amber
  strip, the Journal's Log and Alts tab are empty, the feeds show no pins and no toast appears. `/cl test bogus`
  changes nothing and prints the usage line. `/cl test` turns test mode off, and `/cl test` again shows the sample.
  Result: pass (owner-marked 2026-12-10)

## LibKa0s v1.130.0 re-vendor (LG, 2026-12-09)

- **SM-LG-1** (LG-07, G-37: the settings pages' confirmations in combat) Out of combat, Bars > Detached windows >
  Copy settings from, click *Copy settings…* and leave the popup open; enter combat and click *Copy*:
  nothing changes, chat shows the library's one gray "settings are locked during combat" notice (once per
  combat) and no "Not available in combat." line. Out of combat, General > Master controls > *Reset all
  settings*, leave the popup open, enter combat and click *Yes*: nothing resets, the same notice at most
  once. `/cl reset` in combat, *Yes*: the slash verb keeps its own rule and resets.
  Result: pass (owner-marked 2026-12-10)
- **SM-LG-2** (LG-10's Toast note, G-16: the toasts' tag) `/cl test`: every test toast's title starts with an
  amber "TEST ·", and no amber strip sits on the stack's top edge; drag the stack and let a toast go: no strip
  is left on the toast that becomes the head. Start the fishing trip (Sim mode): the Cooking cap toast's title
  starts with "SIM ·". With test mode on, gain a real skill point: its toast carries no tag.
  Result: pass (owner-marked 2026-12-10)
- **SM-LG-3** (LG-11, G-20: the arrow's strip is the library's) `/cl test`: the sample arrow carries one amber
  strip on its top edge reading "Test mode: everything shown is sample data.", never two stacked. With a trainer
  waypoint set, `/cl test` and then right-click the sample and pick Clear waypoint: the strip goes with the sample
  and the real arrow shows without it. `/cl test` again (test mode off): no strip is left on the arrow.
  Result: pass (owner-marked 2026-12-10)

## Standard v2.129.0 consumer items (STD, 2026-12-09)

- **SM-STD-1** (GAPS G-30, options-ui-§22 a selector on another page or tab) Broker > Tooltip > Style and size,
  set Tooltip style to Classic, then open Bars > LDB tooltip: Content holds Rows show and one note, "These apply
  in the Main window style alone, so the Classic style hides them here: Bar text, Text position, Font, Icon,
  Icon border and Expiry timer. Tooltip style is on Broker > Tooltip > Style and size." No Font, Icon or Icon
  border heading. Set the style back to Main window: that note goes, the hidden rows return, and the Size
  heading holds its own note (SM-SR-2).
  Result: pass (owner-marked 2026-12-10)

## LibKa0s v1.132.0 re-vendor (RV-CL, 2026-12-13)

- **SM-RV132-1** (LibKa0s#138, the real-name check) `/cl test`, then open the Professions, Skills and Character
  Stats windows, `/cl journal` and hover the LDB launcher: no window, tooltip or chat line shows your character's
  name or realm; the summary line names the sample character. `/cl test` off, start the fishing trip (`/cl sim
  start fishingTrip`) and let it play to the end: the same, nowhere your own name.
  Result: pass (owner-marked 2026-12-16)
- **SM-RV132-2** (LibKa0s#135 SR-SF-4, options-ui-§21) The Character Stats window's block headers, the Rows page's
  sub-tabs (Bars > Rows), the Journal's stat chips and both LDB tooltip styles read Base and Combat, Spell and
  Regen, Defense and Resists, never "&". Detach a stat block: its frame reads "Stats · Base and Combat". Rows you
  hid under the old names stay hidden after the update.
  Result: pass (owner-marked 2026-12-16)
- **SM-RV132-3** (LibKa0s v1.132.0, Perf minor 19) `/cl perf`, start a capture, wait a few seconds, finish it: the
  report's context opens with a `client:    WoW Forever (<interface>)` line, and its `who:` line reads your whole
  two-word name with the realm's ruleset in brackets.
  Result: pass (owner-marked 2026-12-16)

## Seed tool peel (CL-21, 2026-12-13)

- **SM-CL21-1** (GitHub issue #21, dev tool, no client) The next `/dev-copilot:wow-validate-seeds CharacterLedger forever`
  run goes through end to end on the split tool (`tools/seeds/seeds.py`, with `lua_read.py` and `source.py` beside
  it): `status`, a fresh `derive` that fetches the new build's tables, `check`, `report`, `apply` and `evidence`
  all run with no import error, and every file under `tools/seeds/` stays at or under 1500 lines. (Checked offline
  on 2026-12-13: the seed tests pass, `status` answers, and a `--replay` derive plus `evidence` over
  `2026-11-29-forever` give byte-identical output before and after the split.)
  Result: pass (owner-marked 2026-12-16)

## Profession specializations (CL-12, GitHub issue #12, 2026-12-14)

- **SM-SPEC-1** (Engineering) On a character with Engineering 200+ and no specialization, hover the Engineering
  row: a "Specialization" line reads "available: Gnomish or Goblin" (below level 30, "at level 30: Gnomish or
  Goblin"). Click the row for the trainer window: after the rank groups, "Gnomish Engineering" and "Goblin
  Engineering" headings list Tinkmaster Overspark (Alliance) or Oglethorpe Obnoticus (Horde) with "Quest: Show Your
  Work (requires level 30 and Engineering 200)", and Nixx Sprocketspring (Gadgetzan) with the same quest, then
  Vazario Linkgrease and Melbin Powderfuse reading "Trains Goblin Engineering". Set waypoint on each: the pin stands
  on the NPC. Does each NPC stand there, and does Vazario Linkgrease (Ratchet) train Goblin recipes?
  Result: pass (owner-marked 2026-12-16)
- **SM-SPEC-2** (detection) Finish "Show Your Work" (or use a character that already holds a school): hover the
  Engineering row, the line reads "Specialization | Gnomish Engineering" (or Goblin) with no "(set by hand)",
  and `/cl spec` says "(from your spellbook)". This is the check that Forever's spellbook reports spell 20219 or
  20222: if it reads nothing, note it here, then `/cl spec gnomish` and the line shows "(set by hand)".
  Result: pass (owner-marked 2026-12-16)
- **SM-SPEC-3** (Leatherworking) Leatherworking 225+, level 40+, no specialization: the row's line reads
  "available: Dragonscale, Elemental or Tribal", and the trainer window lists the faction's three masters (Alliance:
  Peter Galen, Azshara; Sarah Tanner, Searing Gorge; Caryssia Moonhunter, Feralas. Horde: Thorkaf Dragoneye, Badlands;
  Brumn Winterhoof, Arathi Highlands; Se'Jib, Stranglethorn Vale), each with its quest. Spot-check one pin and one
  quest's level and skill requirement in the quest log.
  Result: pass (owner-marked 2026-12-16)
- **SM-SPEC-4** (Blacksmithing) Blacksmithing 200+, level 40+: "available: Armor or Weapon", and the window lists
  Grumnus Steelshaper and Ironus Coldsteel (Ironforge) or Okothos Ironrager and Borgosh Corebender (Orgrimmar). On a
  Weaponsmith at 250+: the tooltip reads "Weaponsmith" and "available: Axe, Hammer or Sword", and the window lists
  "Weaponsmith (yours)" then Kilram, Lilith the Lithe and Seril Scourgebane in Everlook (Winterspring) with their
  quests. An Armorsmith sees no masters. Does Forever's Blacksmithing quest come from the classic quest (5283/5284,
  5301/5302) or from Forever's own re-issues (82662, 85712, 85713)?
  Result: pass (owner-marked 2026-12-16)
- **SM-SPEC-5** (Journal) Log out a character with a specialization, log in another, open the Journal's Alts tab:
  that character's profession cell reads like "230/300 · Gnomish" (a Weaponsmith with a master, "· Sword"), and
  hovering the cell names the specialization; a character with none shows no suffix, and never the logged-in
  character's.
  Result: pass (owner-marked 2026-12-16)
- **SM-SPEC-6** (unlearning) At the specialization's master, is there any way to unlearn or switch it short of
  unlearning the profession? The data says no (vanilla's rule).
  Result: pass (owner-marked 2026-12-16)
- **SM-SPEC-7** (`/cl spec`) `/cl spec` lists your specializations and the ids; `/cl spec goblin` on a character
  whose spellbook names Gnomish refuses ("already shows your Engineering specialization"); on one with none it sets
  Goblin by hand; `/cl spec clear engineering` clears it; `/cl spec nonsense` lists the valid ids. In test mode
  (`/cl test`) setting is refused.
  Result: pass (owner-marked 2026-12-16)
- **SM-SPEC-8** (Norzsh, Durotar) Talk to Norzsh (40.5, 68.1): what does he train? QuestieDB titles him Weaponsmith,
  the newest evidence tag Junior Mining Trainer (with Kagil and Zor'la beside him as Junior Skinning and Herbalism
  trainers). The data keeps him as a Journeyman Blacksmithing trainer and does not relabel him until this is known.
  Result: passed (owner, 2026-12-14)

## Stat and weapon-skill explanations (CL-20, GitHub issue #20, 2026-12-14)

- **SM-CL20-1** (primary stats) Out of combat, open the Character Stats window beside the stock character panel and
  hover Strength, Agility, Stamina, Intellect and Spirit: under the numbers a "What it gives you" section lists, with
  no "~", Agility's crit chance (its "1% crit per | N Agility" rate on an indented line under it), attack power,
  ranged attack power, armor and dodge, the health from Stamina, the mana and spell crit from Intellect, and
  Spirit's health and mana regen per 5 s (amended for CL-TIP, 2026-12-15). Each number equals the stock panel's
  stat tooltip for your class (a warrior's or rogue's Intellect shows no mana; a warrior, paladin or shaman's
  Strength adds shield block value). Probe P15 records any number that differs.
  Result: pass (owner-marked 2026-12-16)
- **SM-CL20-2** (combat stats) Hover Attack Power, Ranged Attack Power, Melee Hit, Spell Hit, Armor, Defense and a
  resistance: AP reads its damage per second (AP / 14) and the per-hit amount at your weapon's speed; Melee Hit
  reads, under "You miss", a same-level target and a +3 boss (with a "~" dual-wield line while dual wielding); Armor
  reads, under "Physical damage cut", a same-level attacker and a +3 boss, matching the stock Armor tooltip; Defense
  reads, under "Same-level mob" and "+3 boss", how often each misses and crits you (and crushing blows against a
  boss), then "No crits from a +3 boss at 440" at level 60 (amended for CL-TIP, 2026-12-15).
  Result: pass (owner-marked 2026-12-16)
- **SM-CL20-3** (weapon skills) Hover a weapon row below its cap (for example Swords 290/300) in the Skills window:
  the tooltip lists, under "Lv 60 target · defense 300" and "Lv 63 boss · defense 315", indented, your miss,
  dual-wield miss (one-handed weapons only), dodge, parry, glancing blows and your crit chance (never below 0%),
  each marked "~", then under the boss "At 300, you miss" and "At 300, glancing hits deal". A bow or gun shows no
  parry, glancing or dual-wield line. A weapon at its cap has no "At ..." line. A note at the foot explains the
  "~" (amended for CL-TIP, 2026-12-15).
  Result: pass (owner-marked 2026-12-16)
- **SM-CL20-4** (the switch, test mode, alts) Layout > Character Stats > Window ends with Explain stats and weapon
  skills, on. Untick it: the stat and weapon tooltips lose the "What it means" section and keep everything else;
  tick it again. `/cl test`: the sample's stat tooltips still explain, with "The client's own readings show
  outside test and sim modes." and no number from your own character. In the Journal's Alts tab, a weapon cell's tooltip
  uses that character's level (amended for CL-TIP, 2026-12-15: the heading reads "What it gives you" on a primary
  stat, and the test-mode note sits at the tooltip's foot).
  Result: pass (owner-marked 2026-12-16)
- **SM-CL20-5** (combat and secrets) Enter combat and hover a stat row: no Lua error; a line whose reading the
  client keeps secret is left out or shows its "~" estimate, never a wrong number. Leave combat: the lines return.
  Result: pass (owner-marked 2026-12-16)

## LibKa0s v1.133.0 re-vendor (RV133-CL, 2026-12-14)

- **SM-RV133-1** (LibKa0s#139, DebugLogWindow minor 6) `/cl debug` opens the debug console: its title bar reads,
  left to right, Copy, Clear, a minimize mark (-), settings and close, and the minimize mark draws its art, not a
  blank square. Click it: the console folds to its title bar (log, scrollbar, footer and grip hidden) and the mark
  turns to expand (+); the title bar stays where it was. Click again: the console comes back at its height. Close
  and reopen it in the same session: it keeps the fold; after a `/reload` it opens expanded.
  Result: pass (owner-marked 2026-12-16)

## LibKa0s v1.134.0 re-vendor (FF-1, 2026-12-15)

- **SM-FF-1** (the library's windows fade, LibKa0s#98) `/cl debug` opens the debug console with a short fade-in
  (about 0.2 s) and its close fades it out; the same for `/cl sim`'s step panel and a copy window (the console's
  Copy). Pressing Escape on one hides it at once. No Lua error.
  Result: pass (owner-marked 2026-12-16)

## The fade (FF-2, LibKa0s#98, 2026-12-15)

- **SM-FADE-1** (the Window tab) Settings → AddOns → Ka0s Character Ledger → General: the tabs read Master controls, Window, Skin, Keybindings. Window holds *Fade windows and displays* (ticked), *Fade-in duration (s)* and *Fade-out duration (s)* (both 0.2, sliding 0 to 1 in 0.05 steps). Untick the box: both sliders gray out; tick it: they come back.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-2** (the family windows) `/cl professions`: the window fades in over about 0.2 s; `/cl professions` again fades it out. Do the same with `/cl skills`, `/cl stats`, `/cl currencies`, `/cl reputations` and `/cl statistics`, and `/cl toggle` for all six at once.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-3** (reversal) Set both durations to 1 s. `/cl professions` to open, wait, then press its key binding twice quickly (or type `/cl professions` twice fast): the second press stops the fade-out and the window fades back in from where it was, never vanishing or flickering in between.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-4** (0 s) Set both durations to 0: every window opens and closes at once. Set them back to 0.2.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-5** (setting off) Untick *Fade windows and displays*: the six windows, the Journal, the trainer popup, a detached block window, a merged window and the debug console (`/cl debug`) all open and close at once. Tick it again.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-6** (opacity) General → Master controls → Master opacity at 60%: close and reopen the Professions window: it fades in to 60%, not to full, and stays there. Layout → Detached windows' opacity at 70%: a detached block fades in to 70%. Put both back.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-7** (the Journal) `/cl journal` fades the Journal in; its close button fades it out; pressing Escape hides it at once.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-8** (the trainer popup) Click an unlearned skill's row: the trainer popup fades in; its close fades it out. Closing the Skills window also closes the popup.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-9** (detached and merged windows) Pull a block out with its header mark: its window fades in; dock it: it fades out with its rows still drawn, then is gone. Merge two detached blocks, then Dock all from the merged window's menu: the merged window fades out.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-10** (combat and click targets) With fade-out at 1 s, open the Professions window, close it and at once hover where a profession row was: no secure click overlay arms there (the fading window's plain rows still take hover and clicks until it is gone: the fader leaves input alone, LibKa0s v1.134.0). Close a window and start a fight during its fade-out: it disappears at once. No Lua error.
  Result: pass (owner-marked 2026-12-16)
- **SM-FADE-11** (Tool window scale, RV-CL, LibKa0s#167) Settings → General → Window → a fourth row, **Tool window scale**, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/cl debug`) → the console grows around its own center. Open the copy window (the console's **Copy**), the performance panel (`/cl perf`), the Simulation step panel (`/cl sim`) and the skin picker (`/cl skin`) → all are larger, and each opens where it did before. The Professions window and the Journal do not change size. Fold the console → its title bar stays put. Set the row back to 1 → every open one returns to its size. At scale 2, on the smallest screen you use, the console's title bar and close mark can still be reached; drag it, `/reload`, open it → it is on screen. Fail: a window that jumps, one that opens somewhere else or off screen, a close mark out of reach, or a Lua error.
  Result: pass (owner-marked 2026-12-29)
- **SM-FADE-12** (a composed row's tooltip says its default, RV-CL, LibKa0s#168) Hover three rows the library composes: General → Master controls → Master scale ("Default: 1."), General → Window → Fade-in duration ("Default: 0.2 seconds.") and Bars → Main window → Font size ("Default: 11."). Each tooltip gives the default once, and before any "Needs ..." line. Fail: no default, the default twice, or a Lua error.
  Result: pass (owner-marked 2026-12-29)
- **SM-FADE-13** (the scale tooltip names this addon's own windows, R2-CL, LibKa0s#179) Settings → General → Window → hover **Tool window scale**. The tooltip reads "Scales this addon's debug console, copy, simulator, performance and skin picker windows. Separate from Master scale. Default: 1." Fail: an export or an icon window named, one of those five missing, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)

Owed by the LibKa0s v1.148.0 re-vendor (2026-12-28; `docs/revendor/2026-12-28-v1.148.0/`, RV-CL of Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): SM-FADE-11 and SM-FADE-12, new. Results blank.

Owed by the LibKa0s v1.149.0 re-vendor (2026-12-29; `docs/revendor/2026-12-29-v1.149.0/`, R2-CL of Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`): SM-FADE-13, new. Result blank.

## The folded mode marker (FF-3, LibKa0s WidgetsHeader 6, 2026-12-15)

- **SM-FOLD-1** (a family window) `/cl test`, then fold the Professions window by its minimize mark: the amber
  strip goes, the title still reads Character Ledger · Professions, and "Test mode" follows it in amber, in the
  title's font. Expand it: the word goes and the amber strip is back. `/cl test` off, start `/cl sim`'s trip and fold
  the Skills window: "Simulation" follows the title in cyan.
  Result: pass (owner-marked 2026-12-16)
- **SM-FOLD-2** (the Journal) `/cl test`, `/cl journal`, fold it: the title stays Character Ledger · Journal and
  "Test mode" follows it in amber, with no strip. The same during a session: "Simulation" in cyan.
  Result: pass (owner-marked 2026-12-16)
- **SM-FOLD-3** (a mode changing while folded) Fold the Professions window, then `/cl test`: "Test mode" appears
  after its title without expanding it and no strip shows; `/cl test` again: the word goes. Switch skins (`/cl skin`,
  apply another) while it shows: the word keeps the new skin's amber.
  Result: pass (owner-marked 2026-12-16)

## The minimize mark (MIN-CL, WowAddonStandards v2.132.0, 2026-12-14)

- **SM-MIN-1** (the family windows) Open the Professions window: its title bar reads, left to right, lock,
  journal, Expand / Collapse all, a minimize mark (-), settings and close. Hover the mark: "Minimize window". Click
  it: the window folds to its title bar, which stays exactly where it was; the summary line, the rows, the footer
  and the resize grip are gone, and the mark turns to expand (+), "Expand window". Click it again: the window comes
  back at its Window height with its rows. Do the same on the Skills, Character Stats, Currencies, Reputations and
  Statistics windows.
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-2** (the state is the profile's) Fold the Skills window, `/reload`: it opens folded where you left it.
  Expand it, `/reload`: expanded. Fold it, switch to another profile (Settings > Profiles): the window follows
  that profile (expanded on a profile that never folded it); switch back: folded again.
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-3** (geometry kept) Drag the Professions window somewhere, resize it with its grip, then fold and expand it a
  few times and `/reload` once while folded: it expands at the size and place you gave it, and Layout >
  Professions > Window's Window width and Window height are unchanged.
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-4** (combat) With the Professions window open, start a fight and click its minimize mark: nothing folds and
  one chat line reads "Can't minimize or expand this window in combat." Leave combat and click again: it folds.
  While folded, hover where a profession row was: no click target is left there, in or out of combat.
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-5** (test mode) `/cl test`, then fold the Professions window: the amber strip goes and the title reads
  "Professions - Test mode". Expand it: the strip is back and the title plain. The same with `/cl sim` running:
  "Simulation" in the title while folded (amended for FF-3, 2026-12-15: the title stays plain and the word follows
  it in the strip's amber or cyan; SM-FOLD-1).
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-6** (the Journal) `/cl journal`: its title bar reads lock, minimize, settings, close. Fold it: only the
  title bar is left, where it stood. Expand it: the tabs and the log come back at the saved size. Resize it, fold
  it, `/reload`: it opens folded, and expands to the size you gave it. In combat it folds and expands.
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-7** (a detached block, ruling D1 B) Detach the Weapon Skills block: its title band reads restore (when
  rows are hidden), filter, sort, dock, then the minimize mark and settings; the old chevron is gone. Click the
  mark: the block collapses to its band (as the chevron did) and the mark shows expand; click again to open it.
  A detached sub-category (Reputations > Alliance) does the same.
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-8** (a merged window, ruling D1 B) Merge two detached blocks: the band reads Dock all, the minimize mark,
  settings. Click the mark: every section collapses to its sub-header and the mark shows expand; click again: all
  open. Collapse the sections one by one from their own chevrons: once the last one closes, the band's mark shows
  expand.
  Result: pass (owner-marked 2026-12-16)
- **SM-MIN-9** (a folded drag, CL-M6REV) Fold the Professions window and the Journal, drag each into the lower half of
  the screen and `/reload`: each opens folded with its title bar exactly where you dropped it, and expanding it
  grows it downward from there. Repeat in the upper half.
  Result: pass (owner-marked 2026-12-16)

## The title bar can no longer be hidden (TB-CL, owner ruling D3, 2026-12-14)

- **SM-TB-1** (the row is gone) Open Settings > Layout > Detached windows: the Window subsection lists Window scale,
  Window opacity and Detached block strata, with no Title band row.
  Result: pass (owner-marked 2026-12-16)
- **SM-TB-2** (a stored Never or On hover) On a profile that had Title band set to Never or On hover before this
  build, `/reload`: every detached window and merged window shows its title band, its title and its marks, with
  the pointer away from it too, and drags by the band. After a logout the SavedVariables hold no
  `titleBand` key under `layout.detached`.
  Result: pass (owner-marked 2026-12-16)
- **SM-TB-3** (test mode) `/cl test` with a block detached: the amber strip sits right under the window's band and the
  rows start under the strip.
  Result: pass (owner-marked 2026-12-16)

## Test and sim mode re-look (TS, 2026-12-14)

The `/dev-copilot:wow-test-sim-mode-data` re-look of 2026-12-14 (`docs/test-sim/2026-12-14/`) for the 2026-12-13
batch's features: test mode and a simulation now draw the specializations and the explanations' missing states,
and a simulation no longer shows the player's own specialization or stat level on the sample. Forever, the one
client. These rows are new.

- **SM-TS-11** (TS-1, Forever) On a character holding a specialization (or with one set by hand, `/cl spec
  dragonscale`), start the fishing trip: the sample's Leatherworking row tooltip (146/150) has no Specialization
  line and its trainer popup lists no specialization group; `/cl spec` lists "No specialization recorded.". Stop
  the session: your own row's Specialization line is back.
  Result: pass (owner-marked 2026-12-16)
- **SM-TS-12** (TS-2, Forever) `/cl test`, the Journal's Alts tab, Professions: the Paladin's Blacksmithing cell
  reads "300/300 · Hammer"; its tooltip reads "Specialization | Weaponsmith · Master Hammersmith (set by hand)".
  The Warrior's Blacksmithing cell reads "218/225" with no suffix, its tooltip "Specialization | available: Armor
  or Weapon".
  Result: pass (owner-marked 2026-12-16)
- **SM-TS-13** (TS-3, Forever) `/cl test specs`: the Leatherworking row reads 225/225 and its tooltip
  "Specialization | at level 40: Dragonscale, Elemental or Tribal". Click the row's trainer mark: the popup lists
  Dragonscale, Elemental and Tribal Leatherworking, each with its quest giver's card (Peter Galen, Sarah Tanner,
  Caryssia Moonhunter) and "Needs level 40.". The Journal's Log shows Leatherworking rising to 225. `/cl test
  sample` puts 146/150 back; `/cl test bogus` prints a line naming `sample`, `empty` and `specs`.
  Result: pass (owner-marked 2026-12-16)
- **SM-TS-14** (TS-4, Forever) `/cl test`, the Journal's Alts tab, Weapons: the Warrior's Swords cell reads
  "205/205" and Maces "188/205". Hover Swords: "Lv 41 target · defense 205" and no "At 205, you miss" line. Hover
  Maces: "At 205, you miss" is there (amended for CL-TIP, 2026-12-15).
  Result: pass (owner-marked 2026-12-16)
- **SM-TS-15** (TS-5, Forever) On a character above level 22, start the fishing trip and hover the Defense stat in
  the Character Stats window: "No crits from a +3 boss at" reads your own level's number (440 at level 60), not
  250, and no line says the readings show outside test and sim modes. Hover the Guns skill row: it still reads
  "Lv 22 target · defense 110", and its foot notes that the readings show outside test and sim modes (amended for
  CL-TIP, 2026-12-15).
  Result: pass (owner-marked 2026-12-16)
- **SM-TS-16** (TS-6, Forever) Detach a block and merge two others. `/cl test`: fold the Journal by its minimize
  mark (no strip, its title ends "- Test mode"); collapse the detached block by its mark and fold every section of
  the merged window: each keeps its amber strip under its band. Expand all, `/cl test` off, start the fishing trip
  and repeat: the folded Journal's title ends "- Simulation", a folded family window's "<Family> - Simulation",
  and the collapsed detached and merged windows keep their cyan strip (amended for FF-3, 2026-12-15: the folded
  Journal's and family window's titles stay plain and the word follows them in amber or cyan; SM-FOLD-2).
  Result: pass (owner-marked 2026-12-16)

## Row tooltips, option A (CL-TIP, 2026-12-15)

- **SM-ROWTIP-1** (a weapon skill) Hover Bows (or any weapon below its cap) in the Skills window: the first line is
  "Bows" with "253 / 255" on the right, then a muted "Weapon skill", then the bar. "Bonuses | none" is one muted
  line (with a bonus source: a Bonuses heading and its rows). After a divider: "This session | +3 · 2 per hour" and
  "To 255 | about 26 min" while you are skilling, "Your cap (Lv 51) | 255" and "Below cap | 2 · fine" in its color.
  After a divider, "What it means", then "Lv 51 target · defense 255" and "Lv 54 boss · defense 270", muted, each
  with its rows indented and the values right-aligned; "Your crit chance" is your own crit for that target, never
  below 0%; "At 255, you miss" sits indented under the boss. At the foot, after a divider, "Before hit from gear and
  talents." and the "~ estimate ..." note, muted, one per line.
  Result: pass (owner-marked 2026-12-16)
- **SM-ROWTIP-2** (a profession) Hover Fishing and a primary profession: the name with its numbers right ("107 +25 /
  150 · effective 132" with a lure on), "Secondary skill" or "Primary skill" muted under it, the bar, then the
  bonus, session, next rank and trainer lines; no "What it means".
  Result: pass (owner-marked 2026-12-16)
- **SM-ROWTIP-3** (Ranged Crit) Hover Ranged Crit: "Ranged Crit | 18.5%", a muted "Bar scale: 30% is full" under it, the
  bar, then "What it means": "Same-level target", "+3 boss, at weapon cap" (marked "~") and "A crit deals"; the
  "~ estimate ..." note at the foot.
  Result: pass (owner-marked 2026-12-16)
- **SM-ROWTIP-4** (Agility) Hover Agility: "Agility | 242", a muted "Bar scale: 242 is full, your highest primary stat"
  (whatever your highest primary stat is), the bar, then "What it gives you": "Crit chance | +5.5%" with an indented
  muted "1% crit per | 43.7 Agility" under it, then Attack power, Ranged attack power, Armor and Dodge, each without
  "from Agility". Hover Armor, Defense, a resistance and Run Speed: each names what its full bar stands for (the top
  threshold, the skill cap at your level, the resist cap at your level, 200%).
  Result: pass (owner-marked 2026-12-16)
- **SM-ROWTIP-5** (an alt's tooltip) In the Journal's Alts tab, hover another character's weapon cell and a stat cell:
  the weapon's tooltip reads "Their cap (Lv N)" and its target groups at that character's level with "Crit chance
  lost" rows (no crit of theirs is known), and no hint lines; the stat's explanation uses that character's level and
  none of your own character's numbers.
  Result: pass (owner-marked 2026-12-16)
- **SM-ROWTIP-6** (the click hints) Hover a skill row, a stat row and an unlearned row (Full row, then Layout's Open a
  row from set to Go icon only): after a divider the hints read one per line, the key muted left and what it does
  right: "Click | Skills tab" (or "Arrow | ..." under Go icon only), "Shift-click | link in chat", "Right-click |
  menu"; the unlearned row has no Shift-click line. No hint wraps mid-word, and every row tooltip opens at least as
  wide as these (about 310 px, wider with a wider Bar width).
  Result: pass (owner-marked 2026-12-16)

## Owner feedback round 8 (R8-CL, 2026-12-15)

- **SM-R8CL-1** (R8-CL1, the title bounded) Drag each family window's grip (Professions, Skills, Character Stats,
  Currencies, Reputations, Statistics) to its narrowest: the title moves to the left edge and ends in "..." short of
  the lock mark; it never runs under a mark and never wraps to a second line. Drag it wide again: the title is centered
  once it clears the marks, both while dragging and after the release.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-2** (R8-CL1, a skin switch) With a family window at its narrowest, switch the skin (General > Skin) and
  back: the title stays on the left, bounded by the marks, in each skin; widen the window and it is centered again.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-3** (R8-CL1, the folded mode word) `/cl test`, then fold a narrow family window with its minimize mark:
  the title reads from the left and the amber "Test mode" word follows the title's text after a small gap, clear
  of the marks (a long title is cut short with "..." to leave room for the word). Widen it: title and word sit
  centered together. Expand it: the word goes and the strip is back. `/cl test` again to end test mode.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-4** (R8-CL3, the row) Trainers and Waypoints > Waypoints > Map pin and chat: *Arrow source* sits right
  after Waypoint method, set to TomTom, with the choices TomTom and Character Ledger's arrow; hover it: the tooltip
  says TomTom is used when installed, otherwise Character Ledger's arrow. Waypoint method's and Show Character Ledger's
  arrow's tooltips name Arrow source.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-5** (R8-CL3, Character Ledger's arrow with TomTom) With **TomTom** installed and enabled, set Arrow source
  to Character Ledger's arrow, then Set waypoint on an unlearned weapon's trainer: the map pin and Character Ledger's
  arrow, no TomTom waypoint (none on the map, the minimap or TomTom's arrow), and chat says `Map pin set: ...`. Note
  whether the arrow stays (if TomTom clears the pin, the arrow goes with it: report it). `/cl test`: the sample arrow
  names the trainer, not "Sample: TomTom's arrow points to real waypoints".
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-6** (R8-CL3, TomTom without TomTom) Set Arrow source back to TomTom: Set waypoint places TomTom's waypoint
  and chat says `Waypoint set (TomTom): ...`. Disable TomTom and `/reload`: Set waypoint is the map pin with Character
  Ledger's arrow, and chat says `Map pin set: ...`.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-7** (R8-CL2, option A on a stat) Hover Agility and Armor in the Character Stats window: the name in the
  tooltip's gold title color, a size larger than the rest, its value white; "Bar scale: ..." muted and a size smaller;
  "What it gives you" / "What it means" gold, a size larger; each row's label in the body color with a white value;
  Armor's "Physical damage cut" sub-heading sky blue, the rows under it indented with a dimmer label, each "~" muted;
  the footnote in the footer color, a size smaller; each divider a thin line across the tooltip, not a blank gap; the
  click hints one per line, the key (Click, Shift-click, Right-click) yellow and the action muted, a size smaller.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-8** (R8-CL2, option B on a weapon) Hover a weapon skill below its cap (Daggers, or any): "Bonuses" (with
  a bonus) and "What it means" each sit on a tinted band across the tooltip; under it a table: a sky-blue header row
  "Lv N" and "Lv N+3 boss" over two value columns, a muted "target defense" row, then You miss, White hits miss
  (dual wielding, one-hand weapons), It dodges, It parries, Glancing white hits with a muted indented "their damage"
  row, and Your crit chance (or Crit chance lost); the two columns line up down the table and never overlap a label.
  Then one green line "At <cap> skill: boss miss ~X%, glancing hits deal ~Y%" (none at the cap). The footnotes are one
  wrapped line; the hints one line, "Click Skills tab · Shift-click link in chat · Right-click menu", keys yellow.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-9** (R8-CL2, option B elsewhere) Hover a ranged weapon (Bows): the table has no dual-wield, parry or
  glancing rows and the green line names only the miss. Hover a profession and Defense: their headings on a band,
  the notes and hints each on one line, no table. Hover an unlearned skill: its hint line names the trainers.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-10** (R8-CL2, tree rows) Hover a currency, a reputation and a statistic: the name gold and larger, each
  row's label body and value white, then a divider and the hints "Shift-click | link in chat" and "Right-click | menu";
  a header row's tooltip says "Click | collapse or expand". In the broker panel's rows no hints show.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-11** (R8-CL2, the LDB tooltip's Classic style) Broker > Tooltip style Classic, hover a feed: the section
  headers' titles gold on their band; the footer's "Click label" and "Right-click label" yellow, the rest muted.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-12** (R8-CL2, the next owner) After each of the tooltips above, hover a bag item and a unit: no rule,
  band or column value is left on the game's tooltip, and its lines are their usual size.
  Result: pass (owner-marked 2026-12-16)

## Owner feedback round 8b (R8B-CL, 2026-12-16)

Re-check SM-R8CL-7..12 with these: the round-8b fix (R8B-CL1) moves the weapon table's header row and columns.

- **SM-R8CL-13** (R8B-CL1, the weapon table's header row) Hover Axes (or any weapon skill below its cap, the owner's
  1 / 255 case included): under the "What it means" band the sky-blue "Lv N" and "Lv N+3 boss" sit on a line of
  their own, above "target defense", touching no other line and not up in the band; the band covers "What it means"
  only. Under "Weapon skill" the bar is there, its dark track the bar width (at 1 / 255 the fill is a one-pixel sliver
  at its left end: expected). Each divider's thin line sits midway between the lines around it.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-14** (R8B-CL1, the columns at a larger size) Tooltips > Main window tooltip > Font size at its largest,
  hover the same weapon: the two value columns stay right-aligned down the table, a clear gap between them ("Lv N"
  never runs into "Lv N+3 boss"), and the longest label ("White hits miss, dual wielding") never reaches the first
  column: the tooltip is wider instead. Put the Font size back.
  Result: pass (owner-marked 2026-12-16)
- **SM-R8CL-15** (R8B-CL1, every window's tooltips) Hover a weapon skill, then in turn a row of every window
  (Professions, Skills, Character Stats, Reputations, Currencies, Statistics), a Journal Alts weapon cell, a trainer
  popup card, the waypoint arrow, the broker panel's rows and the LDB tooltip (Classic style): none shows a band, a
  thin rule or a column value left from the weapon tooltip, and no line of any of them is missing or drawn over
  another.
  Result: pass (owner-marked 2026-12-16)

## LibKa0s v1.135.0 re-vendor (R8B-RV1, 2026-12-16)

- **SM-RV135-1** (OptionsComposeMaster minor 4) Settings → AddOns → Ka0s Character Ledger → General → Master controls:
  hover *Lock frame*: its tooltip reads "Stop the frame being dragged or resized." No Lua error on opening the panel.
  Result: pass (owner-marked 2026-12-16)

## A locked window hides its resize grip (R8B-GRIP, 2026-12-16)

The owner's ruling of 2026-12-16 (WowAddonStandards v2.134.0, standalone-windows *Locking*; LibKa0s v1.135.0, Core 22).
Each row runs four checks on WoW Forever, the one client this addon ships on. Lock with any route: `/cl lock`, a title
bar's lock mark, General → Master controls → *Lock frame*, or the minimap/launcher menu's Locked.

- **SM-GRIP-1** (the six family windows) For each of Professions, Skills, Character Stats, Currencies, Reputations and
  Statistics: (a) open it, `/cl lock`: the bottom-right grip is gone, and pressing and dragging that corner does not
  resize the window; (b) `/cl unlock`: the grip is back and resizes; (c) lock, minimize the window with its title-bar
  mark, expand it again: still no grip; unlock: the grip shows; (d) close the window, lock, open it: no grip; unlock
  with the window closed, open it: the grip is there. No Lua error.
  Result: pass (owner-marked 2026-12-16)
- **SM-GRIP-2** (the Journal, `/cl journal`) The same four checks: (a) locked (its own title-bar lock mark too): no
  grip and its corner does not resize; (b) unlocked: the grip is back; (c) locked, minimize and expand: no grip;
  (d) lock with the Journal closed, open it: no grip. Before this change the Journal kept a grip that did nothing
  while locked. No Lua error.
  Result: pass (owner-marked 2026-12-16)
- **SM-GRIP-3** (a detached block) Pull a block out with its header mark: (a) `/cl lock`: its grip is gone and the
  corner does not resize; (b) `/cl unlock`: back; then Layout → Blocks → that block's *Lock this block* (its tooltip
  now reads "Stop the detached frame from being dragged or resized."): the grip hides, unticked it returns;
  (c) collapse and expand the block with its chevron while locked: still no grip; (d) lock, `/reload`: the block opens
  with no grip; unlock: the grip shows. No Lua error.
  Result: pass (owner-marked 2026-12-16)
- **SM-GRIP-4** (a merged window) Merge two detached blocks: (a) `/cl lock`: its grip is gone and the corner does not
  resize; (b) `/cl unlock`: back; lock one member with *Lock this block*: the merged window's grip hides; unlock it:
  back; (c) Collapse all and expand again while locked: still no grip; (d) lock, `/reload`: no grip; unlock: shown.
  No Lua error.
  Result: pass (owner-marked 2026-12-16)
- **SM-GRIP-5** (profile switch and Reset all) Lock in one profile, switch to a profile that is unlocked: every open
  window's grip (family window, Journal, detached, merged) shows; switch back: they hide. In the unlocked profile
  lock, then General → *Reset all settings* and accept: the lock is off and every grip shows. `/cl help` reads
  "Unlock every window so it can be dragged and resized".
  Result: pass (owner-marked 2026-12-16)

## Owner feedback round 9 (R9-CL, 2026-12-16)

The owner's round-9 tooltip feedback on WoW Forever: the gap around the green summary line (R9-CL2) and the colors of
the labels and numbers (R9-CL1, [tooltip-colors.md](tooltip-colors.md): option B labels, option C numbers). Explain
stats and weapon skills on (the default).

- **SM-R9CL-1** (R9-CL2, the summary's gap) Hover a weapon skill below its cap (Daggers, or any): the green line "At
  <cap> skill: boss miss ~X%, glancing hits deal ~Y%" has a clear gap above it (after the crit row) and below it
  (before the notes' rule), wider than the gap between two table rows, and no rule of its own. Hover Defense (the
  skill, and the Defense stat in Character Stats): "No crits from a +3 boss at N defense" is one green line (440 at
  level 60) with the same gap above and below, no longer a label with a number on the right. Then hover a bag item:
  its lines are their usual height.
  Result: pass (owner-marked 2026-12-16)
- **SM-R9CL-2** (R9-CL1, the weapon table) Hover a one-hand weapon skill below its cap (Daggers): the labels You miss,
  White hits miss (dual wielding) and Crit chance lost (or Your crit chance) pale blue; It dodges, It parries (from the
  front) and Glancing white hits pale orange; the indented "their damage" a dimmer orange; "target defense" gray and
  the "Lv N" / "Lv N boss" heads sky blue as before. Each number is colored on its own: under 5% green, under 10% lime,
  under 20% yellow, under 40% orange, 40% or more red for a miss, dodge, parry or glance, the boss column hotter than
  the same-level one where the number is higher; the "~" in front stays gray. The green cap sentence is unchanged.
  Result: pass (owner-marked 2026-12-16)
- **SM-R9CL-3** (R9-CL1, Defense) Hover Defense (the skill row, then the Defense stat): "Same-level mob" and "+3 boss"
  sky blue; Misses you, Crits you and Crushing blows a dim pale orange (what the mob does); at the cap (300 at level
  60) Misses you and Crits you yellow on the same-level mob and orange on the +3 boss, Crushing blows yellow; the
  summary line green.
  Result: pass (owner-marked 2026-12-16)
- **SM-R9CL-4** (R9-CL1, a stat) Hover Melee Hit (or Ranged Hit) and Melee Crit in Character Stats: "You miss" sky blue,
  its rows a dim pale blue with their percentages on the heat scale (a low miss green); Melee Crit's Same-level target
  and +3 boss pale blue, a crit chance of 15% or more green, 12% lime, 8% yellow, lower orange. Hover Armor: its rows
  pale blue, its percentages in the plain colors (no heat). Hover Agility: its labels pale blue, the "1% crit per"
  rate gray.
  Result: pass (owner-marked 2026-12-16)
- **SM-R9CL-5** (R9-CL1, the skill's upper part) Hover a weapon skill well below its cap: "Your cap (Lv N)" and "Below
  cap" pale blue, Below cap's value green (fine), orange (low) or red (far below) as before. Hover a profession with a
  session gain: "This session" and "To N" pale blue; "Trainer" stays in the body color.
  Result: pass (owner-marked 2026-12-16)
- **SM-R9CL-6** (R9-CL1, tree rows) Hover a capped currency at its cap: Amount and Cap pale blue, the cap's number
  orange. Hover a reputation: Standing and Progress pale blue; one at war says "At war" in red; a session gain green,
  a loss red. Hover a statistic: Value pale blue, Category in the body color.
  Result: pass (owner-marked 2026-12-16)
- **SM-R9CL-7** (R9-CL1, the LDB tooltip) Gain a skill point, then hover the Professions or Skills broker feed (Classic
  style): the "+N" after the skill's value is the same green as the row tooltip's cap sentence. The Main window style's
  row tooltips read as SM-R9CL-2..6.
  Result: pass (owner-marked 2026-12-16)
- **SM-R9CL-8** (R9-CL1, a skin switch) Switch the skin to High Contrast and hover Daggers and Defense: the indented
  rows ("their damage", Misses you) are as bright as their parents (no dim tint); the label tints and the heat colors
  otherwise as under Ka0s Default. Switch to two other skins (Obsidian, WoW Default): the tooltip's label and number
  colors stay the same (GameTooltip keeps its dark backing), and no Lua error. Back to your own skin.
  Result: pass (owner-marked 2026-12-16)

## Test and sim mode re-look (TS, 2026-12-16)

The `/dev-copilot:wow-test-sim-mode-data` re-look of 2026-12-16 (`docs/test-sim/2026-12-16/`) before the release:
test mode now draws the states the release recolored or added on the sample (its own session gains, "Your crit
chance", an alt's stats, "At war"), and test mode's fade has a case. Forever, the one client. These rows are new.

- **SM-TS-17** (TS-1, Forever) Gain some reputation (or spend a currency) this session, then `/cl test`. Hover the
  sample's Stormwind and Ironforge: each reads "This session | +25" in green, never your own gain; Honor Points reads
  "+34" in green, Darkmoon Prize Ticket "-8" in red, and Tarnished Undermine Real has no session line. `/cl test` off:
  your own row's session line shows your gain again.
  Result: pass (owner-marked 2026-12-17)
- **SM-TS-18** (TS-2, Forever) `/cl test`, hover the sample's Bows: the weapon table's crit row reads "Your crit
  chance" with about 8.0% against the Lv 22 target and 6.2% against the Lv 25 boss, each on the heat scale (yellow,
  orange), and no "Crit chance lost" row; Daggers reads its own (melee) chance. `/cl test` off, start the fishing
  trip and hover Bows: it reads "Crit chance lost" again.
  Result: pass (owner-marked 2026-12-17)
- **SM-TS-19** (TS-3, Forever) `/cl test`, the Journal's Alts tab: on the Defense stats sub-tab the Warrior's Defense
  cell reads 205; hover it: the explanation is at level 41 ("Same-level mob" with Misses you and Crits you, and the
  green "No crits from a +3 boss at 345 defense"). On the Base stats sub-tab its Strength reads 128. The Mage's and
  the Paladin's stat cells are dashes.
  Result: pass (owner-marked 2026-12-17)
- **SM-TS-20** (TS-4, Forever) `/cl test`, the Reputations window: hover Bloodsail Buccaneers (Hostile): its tooltip
  says "At war" in red; Darkmoon Faire's does not. `/cl test` off, start the fishing trip and hover the session's
  Bloodsail Buccaneers: "At war" in red there too.
  Result: pass (owner-marked 2026-12-17)
- **SM-TS-21** (TS-5, Forever) Fade windows and displays on (the default), the main window and the Journal closed.
  `/cl test`: both fade in, the amber strip with the main window. `/cl test` off: both fade out. Now `/cl test` and,
  while they fade out, `/cl test` again: both fade back in from where they were, never vanishing in between; a last
  `/cl test` off fades both out and leaves them closed.
  Result: pass (owner-marked 2026-12-17)

## A first detach or merge fades in (JOBS-1, 2026-12-17)

Found by the `--jobs` sweep: a detached block's and a merged window's frame used to be built shown, so the very
first show skipped the fade-in. Both are now built hidden. Forever, the one client. This row is new.

- **SM-JOBS-1** (JOBS-1, Forever) Fade windows and displays on, fade-in at 1 s, after a `/reload`. Detach a block
  for the first time this session: it fades in over about a second, never appearing at once. Then merge two windows
  for the first time: the merged window fades in the same way. Close and reopen each: they still fade.
  Result: pass (owner-marked 2026-12-17)

## Window titles read the bare name (WT-CL, 2026-12-18)

The owner's ruling of 2026-12-18 (Ka0sAddonsCommonTasks `docs/2026-12-18-WINDOW_TITLES/`): a window's title bar
reads the addon's name without the brand word. The debug console and the perf panel took the brand; every other
window was already plain. Forever, the one client.

- **SM-WT-1** (WT-CL, Forever) `/cl debug`: the console's title bar reads **Character Ledger — Debug**. Open the perf
  panel (`/cl perf help` names the verb): its title bar reads **Character Ledger — Perf Run**. Neither says "Ka0s";
  Settings → AddOns, Options → Keybindings and the minimap button's tooltip still read **Ka0s Character Ledger**.
  Result: pass (owner-marked 2026-12-19)

## Perf and loads (PL-R-CharacterLedger, 2026-12-20)

The perf/loads run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`): the windows and the LDB panel draw
only the rows in view, the Statistics read is stepped, a fold re-lays only its window, and every open is timed.
Forever, the one client. These rows are new; [performance.md](performance.md) has the figures.

- **SM-PL-1** (F1, Forever) Open the Statistics window and click Expand all (every category open). Scroll from the
  top to the bottom with the wheel, then drag the scroll bar back to the top: every row is drawn wherever the view
  stops, no blank gap, no row drawn twice, the stripes alternating. Resize the window taller: the rows the new height
  reaches are drawn at once.
  Result: owner reported pass (2026-12-25)
- **SM-PL-2** (F1, Forever) With the Statistics window scrolled to the middle, a statistic changes (kill a creature
  or loot an item that counts in a shown category): the shown rows take their new values; scroll to a row that was
  off-screen when it changed: it shows the new value too.
  Result: owner reported pass (2026-12-25)
- **SM-PL-3** (F2, Forever) After a `/reload`, open the Statistics window with every category folded, then click
  Expand all. The window draws at once; the categories further down show one "Loading..." row each, replaced by
  their statistics over the next few frames, with no hitch. A "Loading..." row has no pin entry in its right-click
  menu and its tooltip shows the category's name only.
  Result: owner reported pass (2026-12-25)
- **SM-PL-4** (F3, Forever) Open all six windows. Fold and unfold a reputation header in the Reputations window, and
  collapse and expand a block in the Professions window: each change shows at once in its own window and the other
  windows do not flicker or jump their scroll position.
  Result: owner reported pass (2026-12-25)
- **SM-PL-5** (F4, Forever) Open the Character Stats window, close it, and open it again with nothing changed: it
  reopens at once, rows in place. Close it, change a layout setting (for example a block's order on the Layout
  page), open it again: the new layout shows.
  Result: owner reported pass (2026-12-25)
- **SM-PL-6** (F5, Forever) Open the Journal's Alts tab with three or more stored characters: every character
  column shows its cells. Widen the Journal until more columns fit: the new columns fill their cells with no empty
  column.
  Result: owner reported pass (2026-12-25)
- **SM-PL-7** (F6, Forever) Windows and the Journal closed. `/cl test`: the main window shows with its amber strip,
  then the Journal, test mode's toasts and the arrow appear a moment later. `/cl test` off: all of them close.
  `/cl test` and at once `/cl test` again: no Journal or toast is left behind.
  Result: owner reported pass (2026-12-25)
- **SM-PL-8** (F7, Forever) `/cl debug` on. Open a family window, then the Journal, then switch Journal tabs: the
  debug console writes one `[TIMING]` line for each, naming it (for example "statistics window", "journal",
  "journal tab"), the first of each marked as the session's first. `/cl diagnostics`: the report ends with a timing
  section listing each label's count and its first, last and largest milliseconds.
  Result: owner reported pass (2026-12-25)
- **SM-PL-9** (F7, Forever) With `/cl debug` on, do something that takes the client a long frame (open the
  Statistics window cold right after a `/reload`, or a loading screen): a long-frame line names the last timed open
  if a frame ran past 100 ms. With `/cl debug` off, no such line is written.
  Result: owner reported pass (2026-12-25)
- **SM-PL-10** (F8, Forever) With a long Log (a farming session, or `/cl test`), open the Journal's Log tab. Scroll
  it with the wheel: smooth, the summary and ETA cards unchanged. Set a Type filter, then a Name filter, then clear
  them: the rows, the summary and the ETA card follow each change at once. Gain a skill-up while the Log shows: the
  new row and the summary appear.
  Result: owner reported pass (2026-12-25)
- **SM-PL-11** (F9, Forever) The LDB tooltip in the Main window style on the Statistics feed, with many categories
  open in it. Hover the feed: the tooltip shows at once. Scroll its body to the end with the wheel and back: every
  row is drawn, no gap. Fold a category from its header: it folds where it stands. Leave and hover again: the
  tooltip shows the same rows.
  Result: owner reported pass (2026-12-25)

## Item Search redesign rollout (IR-R-CharacterLedger, 2026-12-22)

The LibKa0s v1.138.0 adoption run (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`): the 0.08 icon crop
through the library, the family window titles bounded by the library (#140), the shared waypoint list (#141), the
row tooltip on the library's role table (#142) and the window's rows on the library's VirtualBand (#162). Forever,
the one client. The Block order list stays on ReorderList (#161, reason in `settings/BoxList.lua`).

- **IR-CL-1** (icon crop) Open the Professions and Character Stats windows: every row icon shows its art with no
  baked-in border at the edge, a touch tighter than before. Trigger a rank-cap toast (`/cl test`): its icon is cropped
  the same. In the options, Layout > Rows and Broker > Pins lists: each row's label icon is cropped the same; the
  summary strip's class icon is unchanged.
  Result: owner reported pass (2026-12-25)
- **IR-CL-2** (zoom floor) Bars > Main window > Icon: the Icon zoom slider starts at 8 and its help reads "8 is the
  least". A profile that had zoom 7 shows 8 and draws the icons as at 8. Raise it to 20: the icons zoom in; back to
  8: as before.
  Result: owner reported pass (2026-12-25)
- **IR-CL-3** (#140 titles) Open each of the six windows at its default width: the title sits centered between the
  marks, unclipped. Narrow a window with the resize grip until the title cannot fit centered: it moves left of the
  marks, then ends in "..." without ever running under the lock, journal, Expand all, minimize, settings or close
  marks. Widen it again: the title comes back centered. Fold a window to its title bar: the title still reads whole
  or truncates cleanly beside the marks.
  Result: owner reported pass (2026-12-25)
- **IR-CL-4** (#141 setting) Trainers and Waypoints: the row reads "Show waypoints with" with Automatic, TomTom,
  Character Ledger's arrow and Chat only, Automatic the default. A profile that had Chat only before keeps Chat only;
  one that had Arrow source set to Character Ledger's arrow keeps Character Ledger's arrow; any other profile reads
  Automatic.
  Result: owner reported pass (2026-12-25)
- **IR-CL-5** (#141 behavior) Without TomTom, Automatic: a trainer's Set waypoint puts the map pin and Character
  Ledger's arrow up, and chat reads "Waypoint set: <trainer> (<zone>, x, y), shown by Character Ledger's arrow." (or
  "the map pin" with the arrow off). Chat only: Set waypoint is disabled with the why-tooltip and Print to chat gives
  directions. With TomTom installed: Automatic and TomTom put a TomTom waypoint up and the line ends "shown by
  TomTom."; Character Ledger's arrow uses the pin and our arrow.
  Result: owner reported pass (2026-12-25)
- **IR-CL-6** (#142 tooltip) Hover a skill row, a stat row and a weapon-skill row: the tooltip looks as before (the
  name two sizes up, hairline dividers under the head and between groups, a skill's section headings on their band,
  notes and click hints in their colors). Hover another row and back, then the LDB feed: no divider or band is left
  behind, and the default GameTooltip (an item, a unit) shows no hairline or band.
  Result: owner reported pass (2026-12-25)
- **IR-CL-7** (#162 scroll) The Statistics window with every category unfolded (Expand all): scroll top to bottom
  with the wheel and by dragging the bar: every row is drawn, none blank, none doubled, none overlapping a header,
  each block's header and note in place. In the two-column layout (a wide window), both columns fill as you scroll.
  Fold and unfold a category mid-scroll, and switch skin: the rows redraw in place. Hover and click a row far down:
  its tooltip and its action work.
  Result: owner reported pass (2026-12-25)
- **IR-CL-8** (review fixes) Show waypoints with on Chat only: open a trainer popup and hover the disabled Set
  waypoint button: the tooltip reads "Show waypoints with is set to Chat only (Trainers and Waypoints page); Print to
  chat gives directions." With TomTom installed and Show waypoints with on Character Ledger's arrow, Set waypoint
  never puts a TomTom waypoint up, on any map (where the map takes no pin, the button is disabled and Print to chat
  gives directions). The README's feature list and FAQ name Show waypoints with, not Arrow source.
  Result: owner reported pass (2026-12-25)

## Boxed lists on the pooled reorder list (FU-CL-BOX, 2026-12-22)

The owner's call C6 (Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`): the Rows page, Layout > All windows >
Block order and Broker > Pins move from ReorderList onto LibKa0s v1.139.0's pooled reorder list, each keeping its
rows as drawn. Nothing on screen should differ from the build before; compare against a screenshot taken before if
you have one. Forever, the one client.

- **FU-CL-BOX-1** (Rows) Settings > Rows, each tab in turn: the caption line (Window, LDB tooltip) over its two
  columns, the block's heading with its two eyes, then one box per skill or stat: icon, name, two eyes, 28 px boxes
  with a 4 px gap, the names and eyes where they were. Click a row's window eye, then its tooltip eye: each dims, and
  with both the box dims and the name and icon mute. A heading's eye shows that group's hidden rows again. Hover an
  eye: its tooltip names that row ("Hide Axes"), also after switching tabs and back.
  Result: owner reported pass (2026-12-25)
- **FU-CL-BOX-2** (Block order) Layout > All windows > Block order: one box per block with its handle. Drag a block
  by its handle: the ghost and the insertion line show, and the drop moves it (the window follows). The eye hides a
  block: its box and name dim and it keeps its place; the eye shows it again.
  Result: owner reported pass (2026-12-25)
- **FU-CL-BOX-3** (Pins) Pin a few rows in two feeds (a row's menu, Pin). Broker > Pins: each feed's heading (indented
  to the handle where the feed has pins), its pins with handles, and "Nothing pinned." in a dimmed box with no handle
  for a feed with none. Drag a pin past its feed's end and over its heading: the line stops at its feed's ends and the
  drop never lands in another feed. Unpin removes it and the tab redraws.
  Result: owner reported pass (2026-12-25)
- **FU-CL-BOX-4** (re-render and size) Switch between the Rows tabs, to another settings page (Bars, another addon's
  page) and back, several times: no row, box or handle is left on another page or doubled on these. Widen and narrow
  the settings window: the names and eyes keep their columns. Switch skin, and toggle the skin's Ignore settings
  panel: the eyes retint, the boxes follow the skin and a dimmed eye stays dimmed. `/reload` with the panel open and
  open these pages again: no Lua error.
  Result: owner reported pass (2026-12-25)
- **FU-CL-REV-1** (leaving by the strip) Broker > Pins with a few pins, then click the page's Feed tab in the strip:
  no heading, pin box, handle or Unpin mark is left on the Feed tab, and none shows on another settings page or
  another addon's options opened next. Do the same from Layout > All windows (Block order) to the Detached windows
  tab and to a family tab: no Block order row is left behind. Click back to Pins and All windows: each list draws
  once, in place.
  Result: owner reported pass (2026-12-25)

## Test and sim mode re-look (TS3, 2026-12-26)

The `/dev-copilot:wow-test-sim-mode-data` re-look of 2026-12-26 (`docs/test-sim/2026-12-26/`) before the release:
test mode's sample arrow no longer names a trainer when *Show waypoints with* is on Chat only, where a real Set draws
no arrow. Forever, the one client. This row is new.

- **SM-TS-22** (TS3-1, Forever) Settings > Trainers and Waypoints, *Show waypoints with* on **Chat only**, then
  `/cl test`: the sample arrow shows, labeled "Sample: waypoints are written to chat". Set *Show waypoints with* to
  **Character Ledger's arrow** and toggle `/cl test` off and on: the label is the trainer's name. `/cl test` off, and
  put the setting back. **Fail:** a trainer's name under the sample while Chat only is chosen, or no sample arrow.
  Result: ruled passed (owner, 2026-12-26)

## The figure boxes (2026-12-26)

The owner's rule: a small box showing a figure looks like the boxes of Loot History's Farm Session panel. Here that is
the Journal's session card, and the ETA card under it matches. Forever, the one client. This row is new.

- **SM-FIG-1** (Forever) `/cl journal`, Log tab, with a few skill-ups in the range: in the first card on the right a
  small gray label comes first, the count under it large and white, the average small and gray last, all centered.
  The ETA to cap card's heading is the same small gray, centered; its rows still read skill left, time right. The
  cards are the size they were and nothing overlaps or leaves its card. Pick Last 30 days, then All time: the average
  still fits its card. Clear log and accept: the ETA card's note is centered and wraps inside the card. Switch skin:
  both cards follow. **Fail:** a gold label or figure, a line flush left (the ETA rows apart), or text past an edge.
  Result: pass (the owner's word, 2027-01-01)
## Settings review (SET, 2026-12-31)

The settings panel review of 2026-12-30 (`docs/settings/2026-12-30/`), each decision taken as recommended. Forever, the
one client. Every row is new.

- **SET-1** (D-7, Forever) Settings > Broker > Feed: two headings, *What each feed shows* and *Skill-up flash*. Six
  dropdowns under the first, each named for its feed. Set *Skills feed text* to **Custom**: *Skills custom text* appears
  right under it and no other box does. Type `{equippedWeapon}`, Save: the Skills feed on your broker display follows and
  the other five do not. **Fail:** two rows that read alike, a box under the wrong feed, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **SET-2** (D-1, Forever) Settings > Alerts > Alerts, last section *Toasts*. `/cl test`, then drag *Toast scale* to 1.5:
  the three test toasts grow as you drag, their head where you placed it. At 0.5 the text is small, at 2 a toast is
  about 840 px wide; both still show their close mark. Put it back to 1 and turn test mode off. Set *Skill-up toast
  duration (seconds)* to 10 and gain a skill point: the green toast stays about 10 seconds. **Fail:** a toast that jumps
  away from its place, or one gone after 4 seconds.
  Result: pass (the owner's word, 2027-01-01)
- **SET-3** (D-1, Forever) Untick *Print rank cap alerts in chat*, then bring a profession to its rank's cap (or run
  `/cl sim`, whose trip reaches one): the toast shows and chat stays quiet. Tick it: the next cap also writes its line.
  Tick *Play a sound*, set *Sound channel* to **Dialog** and turn the game's Dialog volume to 0: the next alert is
  silent. Set it back to **Master**. **Fail:** a chat line with the row off, or a sound at Dialog volume 0.
  Result: pass (the owner's word, 2027-01-01)
- **SET-4** (D-13, Forever) Same tab: untick *Weapon skill alert*. *Weapons that alert* and *Weapon skill gap (points)*
  gray at once, and so do the sixteen *Mute* rows on Muted weapons. Untick *Skill-up alert*: *Skill-up alerts for*, *Play
  a sound on skill up* and *Skill-up toast duration (seconds)* gray. Hover *Weapon skill gap (points)*: the tooltip ends
  "Default: 25. Needs Weapon skill alert." Tick both back. **Fail:** a row that stays live, or one still gray after.
  Result: pass (the owner's word, 2027-01-01)
- **SET-5** (D-2, Forever) `/cl journal` and drag it toward a corner. Settings > Journal, *Window*: drag *Journal scale* to
  1.3: it grows while its top left corner stays put, or about its middle if you never dragged it. Drag it, resize it by
  its corner, `/reload`, open it: same place, same size. At 2 the grip stops at the screen's edge. *Journal opacity* at
  60%: it fades in to 60%. *Journal strata* on **High**: it draws over the Professions window. The Professions window
  changes in none of these. Defaults puts all three back and keeps the log. **Fail:** a Journal that jumps, a grip that
  drags past the screen, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **SET-6** (D-3, Forever) Settings > Trainers and Waypoints > Trainers: tick *Show all trainers*, then click a
  profession's row so its trainer popup opens beside the settings. Drag *Maximum popup height (px)* down to 300: the open
  popup shortens and its list scrolls with the wheel and the bar. Drag *Popup scale* to 1.3: it grows and its top left
  corner stays put. Close it and open another profession's: the same scale and height, a little above the middle of the
  screen. *Trainer name color* and *Use class color* still sit side by side. Defaults puts both sliders back. **Fail:** a
  popup that jumps, a list cut off with no scroll bar, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **SET-7** (D-4, Forever) Settings > Layout > All windows > *Row tooltip*: untick *Show click hints* and hover a profession in
  its window: the tooltip has no click lines and no loose rule at its foot. Untick *Show row tooltips*: hovering shows
  none, the row still lights, and a click still opens the profession; *Show click hints* is gray. Hover a cell on the
  Journal's Alts tab: none there either. Tick both again. **Fail:** a click that stops working, or a tooltip with an
  empty foot.
  Result: pass (the owner's word, 2027-01-01)
- **SET-8** (D-9, Forever) Settings > Layout > Skills: with *Weapons* docked, its *Lock this block*, *Block scale*, *Block
  width (px)* and *Equipped and below cap only* are gray and their tooltips say why. Untick *Dock in the window*: all four
  come live. On Detached windows, *Border style* and *Border thickness (px)* are gray until *Use the skin's border* is off
  and *Show border* on, and *Window opacity* reads 100%. Hover *Window strata* and *Window width (px)*: each says its
  default. **Fail:** a gray row that should be live, or a tooltip with its default in the middle of a sentence.
  Result: pass (the owner's word, 2027-01-01)
- **SET-9** (D-5, Forever) Drag the Professions window, the Journal and, with *Test mode* on, a sample toast each to a corner. Settings >
  General > *Reset position*: all three go back to where they started, the open ones at once. A detached block and the
  waypoint arrow stay where they were. **Fail:** a Journal or a toast that keeps its corner, or a detached block that
  moves.
  Result: pass (the owner's word, 2027-01-01)
- **SET-10** (D-11, Forever) Settings > Rows: the fourth tab reads *Other skills*, and Layout > Skills has a section of the same
  name. Hover the LDB tooltip's eye on any row: it speaks of the row's own feed. The Journal's Alts sub-tab still reads
  *Other*. **Fail:** a tab strip that wraps to a second line because of the longer name.
  Result: pass (the owner's word, 2027-01-01)
- **SET-11** (D-12, Forever) Settings > Broker: hover each row on Feed and Tooltip. Every tooltip ends with its default, a feed's
  text by its preset's name. **Fail:** a row with no default, or a sentence that runs off the tooltip.
  Result: pass (the owner's word, 2027-01-01)
- **SET-12** (D-10, Forever) Settings > Bars > Main window, *Colors*: step *Color mode* through its four choices. The five palette
  swatches show in *By category*, *Stats* alone in *By skill-up chance*, none in the other two; the two bonus swatches
  always show, and *Rank tier colors* (Marks) shows in *By category* alone. All seven swatches are gray until *Use the
  skin's colors* is off. Untick *Show icons*: Icon size, Icon zoom and the whole Icon border section gray. Untick *Show
  border* under Bar border: its style and thickness gray. Do the same on Detached windows with its link off. **Fail:** a
  page that jumps to the top on each choice, or a swatch that stays live and does nothing.
  Result: pass (the owner's word, 2027-01-01)

## Test and sim mode re-look (TS4, 2026-12-31)

The re-look before the release (`docs/test-sim/2026-12-31/`): three steps the fishing trip did not play. Forever, the
one client. Every row is new. The Alerts rows on sample and simulated toasts are SET-2 and SET-3's to read.

- **SM-TS-23** (TS4-1, Forever) `/cl sim`, let the fishing trip play past *Level up: 23* with the Skills window open:
  every weapon's cap and Defense's goes from 110 to 115, and the alerts show a weapon gap toast for Bows and one for
  Daggers, each starting SIM. Stop: your own level and weapon caps are back, also after your next real skill-up.
  **Fail:** a cap still at 110, no gap toast with *Weapon skill alert* on, or your own weapon caps read too high after
  the stop.
  Result: pass (the owner's word, 2027-01-01)
- **SM-TS-24** (TS4-2, Forever) Same trip, at *New skill: Fist Weapons*: its row in the Skills window stops reading as
  not learned and shows 1 / 115. No skill-up toast shows for it and the Journal's Log gains no row. **Fail:** a row
  still gray, a second Fist Weapons row, or a toast.
  Result: pass (the owner's word, 2027-01-01)
- **SM-TS-25** (TS4-3, Forever) Open `/cl statistics` and unfold *Kills*, then play the trip past *Statistic: Total
  kills +1*: about a second later Total kills goes from 1,840 to 1,841. Stop: your own statistics are back. **Fail:** a
  number that does not move, or the sample's number left after the stop.
  Result: pass (the owner's word, 2027-01-01)

## Test and sim mode re-look, second run (TS5, 2026-12-31)

The same day's second look (`docs/test-sim/2026-12-31-2/`), after Poisons joined the skills: test mode had no character
that could show it. Forever, the one client. The row is new.

- **SM-TS-26** (TS5-1, Forever) `/cl test`, the Journal's Alts tab, Other: Defense, Lockpicking, Poisons and Riding are
  listed. The Rogue, Mockcopper Samplecoin, reads 96/140 in Lockpicking and 120/140 in Poisons, each over a small bar;
  every other character has a dash in both. All five characters fit the Journal's smallest size. `/cl test` off: your
  own characters are back, and Poisons is listed only if one of them is a rogue. **Fail:** no Poisons row, or a bar under a character who is no rogue.
  Result: pass (the owner's word, 2027-01-01)

## Seed run 2026-12-31 (SEED1231, 2026-12-31)

The owner's rulings on the seed run (`docs/seed-research/2026-12-31-forever/ANALYSIS.md`): five trainers' roles, one
trainer gone, two skill lines and Undercity's district labels. Forever, the one client. Every row is new.

- **SM-SEED1231-1** (five trainers' roles) Talk to each and check what it trains. On Zephras Isle: Aedi Thriceforged
  (44.9, 44.4) Blacksmithing, Eaysaa Brightgust (59.2, 76.4) and Nasalanna Windsinger (43.2, 43.2) Enchanting, Messana
  Crestwind (44.8, 44.6) Mining. In Durotar: Norzsh (40.5, 68.1) Mining, up to 75. With Show all trainers ticked, each
  profession's trainer popup lists them, and Mining, Alchemy, Skinning, Leatherworking and Blacksmithing no longer list
  the one they had. **Fail:** an NPC that trains something else, or a name still under its old profession.
  Result: pass (the owner's word, 2027-01-01)
- **SM-SEED1231-2** (Miriaan Mistblade) The Skinning trainer popup with Show all trainers ticked no longer lists her; it
  still lists Ishlee Breezewhisper and Mendalass Tattermend on Zephras Isle. If you can reach her (43.2, 43.3), she
  trains rogues, not Skinning. **Fail:** she is listed, or she does train Skinning.
  Result: pass (the owner's word, 2027-01-01)
- **SM-SEED1231-3** (Poisons) On a rogue who has learned Poisons, the Skills window's Other skills list Poisons after
  Lockpicking with its rank and cap and a poison icon, and a click opens the character panel's Skills tab. Settings >
  Rows > Other skills has a Poisons line with both eyes. The Journal's Alts tab, Other, shows a Poisons row only when a
  rogue is among your characters. **Fail:** no row, a question-mark icon, or a second Poisons row.
  Result: pass (the owner's word, 2027-01-01)
- **SM-SEED1231-4** (Galestrider Riding) On a character with Galestrider Riding, the Other skills show one Riding row at
  its rank, no separate Galestrider Riding row with a question mark. **Fail:** two riding rows.
  Result: pass (the owner's word, 2027-01-01)
- **SM-SEED1231-5** (Undercity's districts) On a Horde character, open the trainer popup for Blacksmithing, Engineering,
  Tailoring and Cooking and print chat directions to an Undercity trainer: the districts read War Quarter, Rogues'
  Quarter, Magic Quarter and Trade Quarter, as the minimap names them, with no "The". **Fail:** a "The" before a name.
  Result: pass (the owner's word, 2027-01-01)
- **SM-SEED1231-6** (Kagil and Zor'la) On a Horde character, open the Skinning trainer popup with Show all trainers
  ticked: Kagil is listed in Durotar at 40.8, 67.9. The Herbalism popup lists Zor'la in Durotar at 42.7, 67.4. Go there,
  beside Norzsh, and talk to each: Kagil trains Skinning and Zor'la Herbalism, up to 75. On an Alliance character neither
  popup lists them. **Fail:** a name missing, or an NPC who only sells goods.
  Result: pass (the owner's word, 2027-01-01)

## Debug trace (DBG1231, 2026-12-31)

What the log says now (`docs/debug-coverage/2026-12-31/`, rows DC-1 to DC-21). Forever, the one client. Every row is new;
type `/cl debug on` first and read the console (`/cl debug`).

- **SM-DBG-1** (DC-2, DC-17) Gain a point in any skill. One `[Skills] up:` line names it with both ranks and "(in the
  Journal)", and the Journal's Log has the row. Mine, fish or cast on for a minute without a point: no new `[Skills]`
  line. **Fail:** a counts line at every event, or a skill-up with no line.
  Result: pass (the owner's word, 2027-01-01)
- **SM-DBG-2** (DC-3, DC-4, DC-17) Kill something that gives reputation: one `[Reps] changed:` line with the old and new
  standing. Go through two loading screens: no second `[Reps] full read` line. If you meet a new faction in combat, a
  `full read waits: combat` line comes first and a `full read` line follows as combat ends. **Fail:** a wait with no
  read after it, or a line per loading screen.
  Result: pass (the owner's word, 2027-01-01)
- **SM-DBG-3** (DC-1, DC-11, DC-19) Left-click a crafting mark: one `crafting overlay ... cast` line and the window opens.
  Right-click it: one line naming RightButton. In combat, click it: `refused: crafting window for ... (in combat)`.
  Detach or dock a section in combat: a `queued` line, then `ran 1 held action` as combat ends. **Fail:** four lines for
  one click, or a queued line with nothing after it.
  Result: pass (the owner's word, 2027-01-01)
- **SM-DBG-4** (DC-8, DC-18) Open the Skills window, fold a section, then hide a row. Each act gives one `[Window] skills:`
  line whose counts match what you see. Leave the window open through a fight: no further `[Window]` line unless a row
  came or went. Open the Journal and change tab and filter: one `[Journal]` line each. **Fail:** counts that do not
  match the window, or a line at every update.
  Result: pass (the owner's word, 2027-01-01)
- **SM-DBG-5** (DC-5, DC-6, DC-7, DC-9) Log in with logging turned on early: an `[Alts] saved this character` line. Clear
  the Journal's log: `log cleared` with the number of rows. Remove a pin on the Broker page: `[Set] pins... removed`. Gain
  a point in a weapon skill near its cap: one `no weapon alert for ...` line with the reason, and none at the next point.
  **Fail:** an act with no line, or an alert reason repeated.
  Result: pass (the owner's word, 2027-01-01)
- **SM-DBG-6** (DC-12, DC-13) Open a trainer popup and press Set waypoint: one `[Waypoint]` line names the trainer and who
  shows it. Clear the pin on the map: `arrow hidden: the pin was cleared`. Fight with the Character Stats window open: at
  most one `[Stats] ... hidden by the game` line when it starts and one `readable again` line after. **Fail:** a stat's
  value in a line, or a line at every update.
  Result: pass (the owner's word, 2027-01-01)
- **SM-DBG-7** (DC-16) Type `/cl diagnostics`. Seven `lists` lines give the reputations, currencies, statistics, pins,
  alerts, waypoint and Journal view, and they match what the windows show. Repeat with the addon disabled: the report
  still ends with its closing marker. **Fail:** a section that says `raised`, or counts that do not match.
  Result: pass (the owner's word, 2027-01-01)

## Release load check

- **REL-LOAD-1. The release build loads clean on WoW Forever (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on WoW Forever, then `/reload`. No Lua
  error and no taint warning at login or after the reload. **Fail:** any Lua error naming this addon or
  LibKa0s, at login or after the reload.
  Result: pass (the owner's word, 2027-01-01)
