# Architecture — Ka0s Character Ledger

The engineer brief and the hub of the doc set (documentation-§3). Topic detail lives in the pages the
Documentation map lists; this file keeps a summary and one link per topic.

## Overview

Ka0s Character Ledger shows a vanilla-era character's weapon skills, professions, Defense, Lockpicking,
Riding and character stats as skinnable data bars, with bonuses, trainer directions, broker feeds,
alerts, a session log, an alt overview and gathering helpers. Since the six-windows run
(`docs/superpowers/specs/2026-11-26-skillmaster-windows-design.md`) it also shows the character panel's other
tabs: reputations (GitHub issue #6), currencies (#7) and the Statistics tab, in six windows, one per family
(`defaults/Families.lua`): Professions, Skills, Character Stats, Currencies, Reputations and Statistics, each with
its own broker feed and up to five pins per feed (#11). The design is
`docs/superpowers/specs/2026-11-10-skill-master-design.md`; the build plan and its status ledger are
under `docs/superpowers/plans/`.

**Clients: WoW Forever only, by owner decision (2026-11-10, clients-§2, clients-§9).** Weapon skills,
Defense, level-tied skill caps and weapon-master trainers do not exist on Retail, and Retail
professions are a different system, so the addon's core has nothing to show there. The TOC carries
`## Interface: 16001` with `## AllowLoadGameType: camelot` and `## ExcludeLoadGameType: standard`.

The build (TOC `2.1.0`; the README's Version History carries the 2.1.0
row) holds the whole v1 design: the Ace3 substrate and one LibKa0s setup file per major, each with
its degradation stub; the data layer (skills, bonuses, stats, trainers, helpers); the display (the
bar widget, the blocks and rows in one or two columns, the detached frames and the merged windows
(round 5), the crafting overlays,
the row tooltip, the trainer popup and waypoints); the broker feed, the alerts, the session log,
the alt overview and the Journal; the settings pages for every display setting; test mode's sample
character and its alts (`modules/Preview.lua` over `defaults/Preview_Forever.lua`, named from
LibKa0s-Sim-1.0's shared `Sim.Sample("forever")` people, the one source of sample names
(LibKa0s#104); a library-absent load draws a nameless sample and no alts) and the simulator
(`modules/Simulator.lua` on LibKa0s-Sim-1.0, every start of which opens the step panel); skins; the launcher, a key
binding per family window and one for the Journal, and the diagnostics dump.

Pure data modules (`SkillData`, `Bonuses`, `StatData`, `RepData`, `CurrencyData`, `StatisticsData`, `Trainers`,
`Helpers`, `SessionLog`, `Alts`) read the client API through `NS.Compat` and publish bus messages; display modules consume only
messages and models, so test mode, the simulator and the headless harness drive them the same way
([data-flow.md](data-flow.md)). Strata and levels come from one table, `NS.Constants.LAYERS`
(`core/Constants.lua`, frame-layering-§5).

## Module Map

Every file, its responsibility and why the TOC orders it as it does: [module-map.md](module-map.md).
In short: `core/` holds the identity, the constants, the one setup file per LibKa0s major (Media,
Env, Core, Skin, Bus, Pool, Widgets, Lifecycle, Perf, DebugLog, Launcher), the AceAddon entry
(`core/CharacterLedger.lua`) and the store (`core/Database.lua`); `core/Compat.lua` is the compat family (the skill-list shims and the reads the simulator answers),
wrapped at load by the simulator's seam (`core/SimSetup.lua`);
`defaults/Profile.lua` is the defaults tree and `defaults/*_Forever.lua` the data tables (the skill
catalog, the class weapon lists, trainers, ranks, gathering, fishing, racials, stat definitions, and what each stat means, `defaults/StatMeaning_Forever.lua`);
`modules/` holds the display (the bar style `NS.BarStyle`, this addon's settings for LibKa0s-Widgets-1.0's
Bar, which draws every data bar, and beside it `NS.Look`, the one resolver every bar reads its look through:
each of the five surfaces (main window, detached and merged windows, row tooltip, LDB tooltip, Journal)
draws main's `profile.bars` / `profile.icons` while its `surfaces.<s>.linked` is on (the default), else its own
`profile.surfaces.<s>` subtree, GitHub issue #1; the title-bar controls `NS.Chrome`, the
blocks `NS.Blocks`, the rows `NS.Rows`, the detached frames, the merged windows `NS.Groups` and their drags `NS.GroupsSnap`, the
main window, the secure crafting
overlays, the click map `NS.Interact`, the row tooltip and its stat and weapon-skill explanations (`NS.StatMeaning`, GitHub issue #20), the profession specializations (`NS.Specs`, GitHub issue #12), the trainer popup, `NS.Waypoints` and
Character Ledger's own waypoint arrow `NS.WaypointArrow`, an adapter on `LibKa0s-WaypointArrow-1.0`), the
`/cl probe` report, the skills model (`SkillData`), the bonus breakdown (`Bonuses`), the stats
model (`StatData`), the trainer lookups (`Trainers`), the skill helpers (`NS.SkillHelpers`,
`modules/Helpers.lua`), the session log (`NS.SessionLog`), the alt snapshots (`NS.Alts`), the
Journal window, the alerts (`NS.Alerts`, the rank-cap and weapon-gap toasts), the broker feed
(`NS.Template`, `NS.Broker`: six feeds, one per family, with `modules/BrokerTooltip.lua`'s Classic lines and `modules/BrokerFolds.lua`'s tooltip-only folds;
`NS.BrokerPanel`, their tooltip in the main window's style; `NS.Pins`, the pins per feed), test mode's data swap
(`NS.Preview`), the simulator (`NS.Sim`, `NS.SimHost`), each titled window's fold to its title bar (`NS.WindowFold`, MIN-CL)
and the diagnostics sections; every window's fade goes through the library's fader (`NS.Fade`, `core/WidgetsSetup.lua`, FF-2). The six-windows run added the
family registry (`NS.Families`, `defaults/Families.lua`), the window factory (`modules/Window.lua`, one instance
per family; `NS.MainWindow` is the Professions window's shim), the block providers (`modules/BlockProviders.lua`),
the tree row model and its addon-side folds (`NS.Tree`, `char.fold`), the detached sub-categories
(`NS.SubBlocks`, `modules/SubBlocks.lua`, R5-SM-09: a tree header popped out as its own window), the Journal Log's
column filters (`NS.JournalFilters`, R5-SM-11), the shared-collapse reader
(`NS.SharedList`) and the three tree models (`RepData`, `CurrencyData`, `StatisticsData`);
`settings/` holds the schema,
the slash table and the settings pages.

Drawing at scale (PL-R-CharacterLedger, the perf/loads run of 2026-12-19; [performance.md](performance.md)): the
family windows and the LDB panel lay every row's place as a slot and bind pooled rows only to the slots within
half a view above and below the scroll (`W.BindRows` on one LibKa0s `VirtualBand` a column since LibKa0s#162,
the panel's own binding); the Statistics read is stepped
over frames past `SD.STEP_ROWS` rows (LibKa0s-Stepper-1.0), a queued category showing one "Loading..." row;
`LAYOUT_CHANGED` carries a family scope, so a fold or a collapse re-lays only the windows showing that family;
the Journal Log caches its filtered rows; and `modules/OpenTimers.lua` runs every window's open, the Journal's
open and tab switch and the trainer popup's open under LibKa0s-DebugLog-1.0's open timer (`/cl diagnostics`
lists them in its `timing` section).

Window chrome (the title band and test strip, the title-bar marks, the footers), the colors written
onto `GameTooltip` and the detached and merged windows' style and snap drags are in `module-map.md`
too, under *Window chrome*, and so is the file-size watch.

### Per-client features

All features serve WoW Forever; the addon is Forever-only by owner decision. Its core (weapon
skills, Defense, level-tied caps, weapon masters) does not exist on Retail (clients-§4, clients-§9).
No feature carries a `clients` declaration, and no code reads the client: the one per-client answer,
the default skin, is the library's (skinning-§2).

| Feature | Retail | WoW Forever |
|---|---|---|
| Skill and stat bars, blocks, detached frames, columns | not listed | yes |
| Bonuses, trainers, waypoints, gathering and fishing helpers | not listed | yes |
| Broker feeds and pins, alerts, session log, alts, Journal | not listed | yes |
| Reputations, Currencies and Statistics windows | not listed | yes |
| Settings pages, skins, test mode, simulator, launcher, key bindings, diagnostics | not listed | yes |

"Not listed": the TOC's load-gating pair keeps the addon out of Retail's AddOns list.

## Settings Schema

One schema (`settings/Schema.lua`, on LibKa0s-Schema-1.0) drives the panel, the CLI and resets; the
single write seam is `NS.SetByPath`. Profile rows live under `CharacterLedgerDB.profiles.<name>`, the
installation's rows under `CharacterLedgerDB.global` and a character's under `CharacterLedgerDB.char.<key>`.
The addon holds no structural registry. Its named non-setting state (architecture-§5) is drag and
resize geometry, the merged windows and detached sub-categories, and per-character records (pins,
tree folds, the session log, the alt snapshots), plus LibDBIcon's own `minimapPos`. Every skin
companion defaults on except `bars.borderStyleFromSkin`, an override the owner named (skinning-§9).
Every row, default and migration, and each piece of named state with its one owner and every writer:
[schema.md](schema.md).

## Message Bus

Every message in `NS.MSG` is declared once in `core/Bus.lua` as `NS.MSG.<KEY>` through
LibKa0s-Bus-1.0's strict catalog. Data modules send the model messages (skills, stats, bonuses, and the reputations,
currencies and statistics trees) and the change messages (`SKILL_UP`, `REP_CHANGED`,
`CURRENCY_CHANGED`); `Blocks` sends `LAYOUT_CHANGED` (with a family scope for a fold or a collapse, none for a
dock or a layout setting); the windows and feed tooltips say when they show;
the simulator sends `SIM_TICK`. The register, with every sender, payload and consumer, is
[message-bus.md](message-bus.md).

## Slash Commands

`/cl` and `/characterledger`, one LibKa0s-Slash-1.0 dispatcher over `NS.COMMANDS` (`settings/Slash.lua`):
`help`, `config`, `skin`, `show`, `hide`, `toggle`, one verb per family window (`professions`, `skills`, `stats`,
`currencies`, `reputations`, `statistics`), `journal`, `spec`, `lock`, `unlock`, `test`, `sim`, `probe`, `enable`, `disable`,
`list`, `get`, `set`, `reset`, `resetall`, `debug`, `diagnostics`, `perf`, `version`. The bare
command opens the settings panel. While disabled, every verb but the library's live set refuses on
one line. A report verb (`probe`, `diagnostics`) writes to the debug console, ungated, and prints
one chat pointer; acknowledgments, refusals, `help` and `list` stay in chat
([debug.md](debug.md#reports)). The table with each verb's handler and refusal:
[slash-dispatch.md](slash-dispatch.md).

## Event Subscriptions

| Event | Registered by | Handler | Why |
|---|---|---|---|
| `PLAYER_REGEN_DISABLED` | `NS.RegisterRuntime` (`core/CharacterLedger.lua`) | `addon:OnEnterCombat` | combat ends test mode (its three toasts and the windows it opened come down) and a running simulation (preview-mode) |
| `PLAYER_REGEN_DISABLED`, `PLAYER_REGEN_ENABLED` | `modules/SecureOverlay.lua` at load, on its own bus target | disarm every crafting overlay at the combat-start edge; after combat run the queued layout work, then re-sync the overlays | Taint Notes below |
| `SKILL_LINES_CHANGED` | `NS.SkillData:Enable` (from `NS.RegisterRuntime`) | debounced `SkillData:Scan` (0.1 s) | the skill list changed; the echo of the scan's own header toggles is ignored for 0.2 s |
| `CHAT_MSG_SKILL` | `NS.SkillData:Enable` | debounced `SkillData:Scan` | a skill-up line |
| `PLAYER_LEVEL_UP` | `NS.SkillData:Enable` | debounced `SkillData:Scan`, with the new level as the weapon-cap floor (5 x level) | the list can still answer the old cap |
| `UNIT_INVENTORY_CHANGED`, `UNIT_AURA` | `NS.UnitEvents` (`core/UnitEventsSetup.lua`), `RegisterUnitEvent` for `"player"` on its one frame, stood up from `NS.RegisterRuntime` | `addon:OnBonusesUnitChanged`: player only, debounced `Bonuses.Refresh` (0.2 s), which drops only the part the event touched and reads no equipped tooltip itself (the live-temp check reads the buffs and the main-hand enchant; the first breakdown a display asks for re-reads the 19 item tooltips, timed inside that display's `windowRender` or `detachedRender`, the revalue's value redraw included; an aura change never does); a 1 s ticker while a temp bonus naming a skill is live | gear, lures and buffs change the breakdown |
| `PLAYER_REGEN_ENABLED` | `modules/Bonuses.lua` at load, on its own bus target | `B.Schedule("buffs")` when a buff read was blocked as secret in combat | a buff read secret in combat can be read again (WoW Forever) |
| `UNIT_STATS`, `UNIT_ATTACK_POWER`, `UNIT_RANGED_ATTACK_POWER`, `UNIT_RESISTANCES`, `UNIT_DAMAGE` | `NS.UnitEvents`, for `"player"` (recorded by `modules/StatData.lua` at load) | `StatData:Request`: one `STATS_UPDATED` 0.2 s after a burst | the stats model follows gear, buffs and level |
| `PLAYER_EQUIPMENT_CHANGED`, `UPDATE_INVENTORY_DURABILITY`, `PLAYER_LEVEL_UP`, `PLAYER_ENTERING_WORLD`, `PLAYER_REGEN_ENABLED` | `modules/StatData.lua` at load, on its own bus target (`NS.SafeRegisterEvents`) | `StatData:Request`: player only, one `STATS_UPDATED` 0.2 s after a burst | the stats model follows gear, buffs and level; leaving combat re-reads what combat answered secret |
| `PLAYER_EQUIPMENT_CHANGED` | `modules/Detached.lua` at load, on its own bus target | `onEquipmentChanged`: re-render the detached weapon block (or the merged window it is a section of) and re-sync the overlays while it is shown; with the header's Equipped filter on a docked weapon block, refresh the main window at once (round 5, R5-10) | a weapon swap changes the weapon block's equipped-only list |
| (timer) | `NS.TrainerPopup.Show` | `P.RefreshDistances` every 1 s (AceTimer, `P.TICK`) while the trainer popup is shown; `P.Hide` and the frame's `OnHide` cancel it, the frame's `OnShow` restarts it (a UIParent hide and show, Alt+Z or a cinematic, runs both; the R5-followups review) (round 5, R5-15) | the player moves: the distances and the nearest-first order follow |
| `PLAYER_LOGOUT` | `modules/Alts.lua` at load, on its own bus target | `Alts:Snapshot` | the last snapshot of the session |
| `UPDATE_FACTION`, `PLAYER_ENTERING_WORLD`, `PLAYER_REGEN_ENABLED` | `modules/RepData.lua` at load, on its own bus target (SMW-08) | `RD:Request`: one read 0.2 s after a burst; the first in full through `NS.SharedList` (expand, read, restore; never in combat or while the Reputation tab shows; its own echo latched), every later one by id; combat's end retries a partial read | a standing moved; the panel's collapse is the client's, never this addon's |
| `CURRENCY_DISPLAY_UPDATE`, `PLAYER_ENTERING_WORLD`, `ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED`, `PLAYER_REGEN_ENABLED` | `modules/CurrencyData.lua` at load, on its own bus target (SMW-09) | `CD:Request`: as RepData's; the event's currency id narrows the read to it, a nil id reads every known one | an amount moved |
| `PLAYER_ENTERING_WORLD` | `modules/StatisticsData.lua` at load, on its own bus target (SMW-10) | with a statistic pinned, the first use (the category tree and the pinned rows' categories) for the feed's text; `SD:Watch` | the Statistics are otherwise read only on first use |
| `CRITERIA_UPDATE` | `modules/StatisticsData.lua`'s `SD:Watch`, on a second bus target, registered ONLY while the Statistics show (its window, a detached or merged Statistics block, its feed's tooltip) or a statistic is pinned, unregistered as soon as none is | one-shot 1 s timer the event starts (a debounce, never a poll), then `SD:Refresh`: the unfolded categories again and each pinned row by its index | the event is noisy and carries no payload |
| `LEARNED_SPELL_IN_SKILL_LINE` | `modules/Specs.lua` at load, on its own bus target (GitHub issue #12) | `Alts:RequestSnapshot`: the snapshot records the specializations the spellbook now names (`NS.Specs.Detect`) | a specialization quest's reward teaches its passive |
| `USER_WAYPOINT_UPDATED` | `modules/WaypointArrow.lua` at load, on its own bus target | `WaypointArrow.OnWaypointUpdated`: with an arrow up, `C_Map.HasUserWaypoint` false, or a pin whose world place lies more than 2 yd from the trainer's, hides it; a pin the client cannot place keeps it (round 6, R6-11) | the native pin was cleared or replaced elsewhere (the world map's own pin) |
| (`OnUpdate`) | `LibKa0s-WaypointArrow-1.0` on show (round 8, R8-5: the adapter's `Show` and `ShowTest`) | one measure every `WA.THROTTLE` (0.03 s, the library's): the player's world place and facing against the trainer's, the art's rotation (a sheet frame for On the ground), color and the yards; armed on show, set to nil on every hide path (the library's `takeDown`); no `OnHide` disarms it, since a UIParent hide and show (Alt+Z, a cinematic) fires `OnHide` and the arrow would come back frozen (round 6, R6-11; the R6-11 review) | the arrow follows the player |

The bus subscribers on their own targets: `modules/Blocks.lua` hears `SKILLS_UPDATED`,
`STATS_UPDATED`, `BONUSES_UPDATED`, `LAYOUT_CHANGED` and `SKILL_UP` (repaint, revalue, relayout,
session gains); `modules/TrainerPopup.lua` hears `LAYOUT_CHANGED` (the names' color while shown);
`modules/SessionLog.lua` hears `SKILL_UP` (one log entry,
with the zone); `modules/Alts.lua` hears `SKILLS_UPDATED` (one snapshot 2 s after a burst);
`modules/Journal.lua` hears `SKILLS_UPDATED`, `REPS_UPDATED`, `CURRENCIES_UPDATED` and `LAYOUT_CHANGED` (a
repaint while shown);
`modules/Alerts.lua` hears `SKILL_UP` and `SKILLS_UPDATED` (the cap and weapon-gap checks);
`modules/Broker.lua` hears `SKILLS_UPDATED`, `SKILL_UP`, `STATS_UPDATED` and `BONUSES_UPDATED`
(the feed texts and the flash), and each tree family's model message (its feed's pins);
`modules/Blocks.lua` hears each tree family's model message too (repaint); `modules/SessionLog.lua` hears
`REP_CHANGED` and `CURRENCY_CHANGED` (a Log row per change, R5-SM-10); `modules/Alts.lua` hears
`REPS_UPDATED` and `CURRENCIES_UPDATED` (the snapshot's standings and amounts); `modules/Alerts.lua` hears
`CURRENCY_CHANGED` (the optional cap alert); `modules/StatisticsData.lua` hears `WINDOW_TOGGLED`,
`FEED_TOOLTIP_TOGGLED` and `LAYOUT_CHANGED` (when to watch `CRITERIA_UPDATE`).

Every registration goes through `NS.SafeRegisterEvent` (events-frames-taint-§1); a refused name
lands in `NS.rejectedEvents`, which the `[Init]` summary and the diagnostics report print. The stand-
down unregisters every event and cancels every timer; the stand-up re-registers from current state.
The player's `UNIT_*` events sit on one private frame, `NS.UnitEvents` (`core/UnitEventsSetup.lua`),
registered through `NS.SafeRegisterUnitEvent` for `"player"` so the client filters other units
(events-frames-taint-§1's unit-filter carve-out); the frame has one dispatching `OnEvent`, and the
latch's stand-down and stand-up are its only teardown and rebuild.

## Taint Notes

The window, the detached frames, the rows, the trainer popup and the waypoint arrow are plain frames
(the arrow stays up in combat: it is not secure), and the key
binding clicks a plain, non-secure button. The settings panel never opens in combat (the library
refuses, options-ui-§2). The one secure surface is the action marks' overlays
(`modules/SecureOverlay.lua`, T3.3; owner feedback round 4: a row's mark is the action; round 8,
R8-1: Layout > All windows > *Open a row from*, `layout.openFrom`, says whether a click anywhere on the row
does it too, *Full row*, the default, or the mark alone, *Go icon only*; the detached and merged
windows follow it). Two kinds of `SecureActionButtonTemplate`: one per profession whose window
opens by a cast (`type1 = "spell"`, the localized open spell), and one per character-panel row (a
stat row's paper doll, a weapon, Other or gathering row's Skills tab) that clicks the micro menu's
`CharacterMicroButton` through a secure macro. On WoW Forever an addon that shows `CharacterFrame`
itself taints its `OnShow`, whose PlayerFrame status-bar text then compares secret health values
and raises (docs/forever-quirks.md, "The character panel and secret geometry"); the micro button's own click shows it untainted. `PreClick`
(out of combat: an overlay is never armed in combat) selects the Skills tab's line and writes the
macro for the panel's state, and `PostClick` switches to the Skills tab on the panel already shown,
which is still a tainted sub-frame switch (no secure route reaches that tab: its mode tabs are
mouse-up frames, not buttons; ratified, Documented deviations, events-frames-taint-§10). Without the
micro button there is no overlay, and the plain click shows no panel: it prints one line asking the
player to open the panel (CL-2). A "spell" overlay's `PreClick` clears its cast for anything but a
plain left click (round 8, R8-1), so a shift-click over it links without opening the window. Each
overlay is parented to `UIParent` and laid over its row's mark (*Go icon only*) or the whole row
(*Full row*, `SO.CoverFor`) at absolute coordinates, one strata above the host and only while the pointer is on that
row (Documented deviations, frame-layering-§1), so no plain frame is ever a secure frame's parent or anchor and
the rows, the window and the detached frames hide, move and re-lay freely in combat. Every
creation, attribute, anchor, strata, level, show and hide of an overlay happens in `Sync`, which in
combat only marks itself dirty; `PLAYER_REGEN_DISABLED` (lockdown not yet on,
events-frames-taint-§2) disarms every overlay so none stays mouse-live in combat, and
`PLAYER_REGEN_ENABLED` replays the combat queue (`SecureOverlay:AfterCombat`: dock, detach,
collapse, and a merge, split or unmerge of merged windows wait there, Review Focus 3) and re-syncs.
The overlays scan the merged windows' rows too and follow each merged window (`SO:Follow`, and
`SetMoving` while its band drags it). A family window folded to its title bar (MIN-CL, the stock minimize mark) offers
no overlay: the scan skips it and the fold syncs the overlays; because its fold hides rows an overlay may cover,
the fold is a secure window's (`NS.WindowFold` with `secure`) and is refused in combat with one chat line. A mark click in combat (or, in *Full row*, a row click)
reaches the plain mark's action and prints one line (a profession, or the character panel). Shift- and right-clicks pass through the overlay (`PostClick`) to the row's
handlers. The broker feed (`modules/Broker.lua`, T4.1) is never secure itself: its tooltip rows are
plain buttons parented to the tooltip frame (its own, or GameTooltip with the skin off) that open windows (the main window, the character frame), and
a crafting row opens the main window scrolled to it rather than casting (design §6.5). Its
character-panel clicks still call `ToggleCharacter` from the addon, so on Forever they can raise the
same tainted `OnShow` error ([known-limitations.md](known-limitations.md)). The exception is the Main window style (round 7,
R7-6): its rows are the window's, and the overlays scan them too while the panel shows
(`NS.BrokerPanel.Armed`, either *Open a row from*), so the hovered row gets the window's own spell
cast or micro-button macro, over the whole row with the LDB tooltip's own *Open a row from* (retired by SMW-07) on
*Full row* (`tooltips.ldb.openFrom = "row"`, the default since round 8, R8-1; each panel row carries
it as `row.openFrom`) or over its go icon on *Go icon only*. Over the panel (TOOLTIP, the top strata, which `STRATA_ABOVE` has no row for)
the overlay stays in TOOLTIP, `LEVEL.SECURE` above the panel, which is not a toplevel window. The
panel's scroll and its hide re-sync the overlays (out of combat; at combat start every overlay is
disarmed as ever), its released rows are forgotten, and the overlay's shift- and right-clicks go to
the panel row's own handler (`row.overlayClick`: the link and the row menu lifted over the tooltip).
In *Go icon only* the row's own left click opens nothing; in *Full row* it, like a go icon click the
overlay did not take, is `NS.Interact.Open`, so in combat it says why it cannot open, as the
window's mark does. In the Classic style (no go icon) the row's click opens as before
(`NS.Broker.OpenRow`) and no overlay is laid. A tooltip row's shift-click links it into chat in both
modes and both styles.

## Known Limitations

What the addon does not do yet, and what is still unverified in game: [known-limitations.md](known-limitations.md).
The main themes are the character panel opened from the Classic-style broker tooltip (a tainted `OnShow`),
the secure overlays' placement and the Skills tab's tainted switch, the trainer popup's and the waypoint
arrow's measurements, test mode and the simulator's reach, and the client APIs `/cl probe` has only partly settled (build 71346; among them
the reputation, currency and Statistics shapes the six-windows run built on Blizzard's Forever source).

## Documentation map

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `ARCHITECTURE.md` | This file — the hub: overview, module map and schema summaries, bus, slash, events, taint, limitations, this map, deviations |
| `scope.md` | What Character Ledger shows, and what it deliberately leaves to the game and to other addons |
| `module-map.md` | Every non-vendored file, its responsibility and the TOC's load order |
| `schema.md` | The SavedVariables shape, every default and the migration path |
| `settings-panel.md` | The `Page \| Covers` table and the page → tab → row tree |
| `data-flow.md` | Events in, data modules, messages, displays |
| `common-tasks.md` | Recipes: add a setting, a slash verb, a message, a locale string |

### Conditional (documentation-§3, Tier 2)

| Doc | Status | Trigger |
|---|---|---|
| `slash-dispatch.md` | Present | `NS.COMMANDS` carries eight or more commands (30 as measured on 2026-12-16) |
| `forever-quirks.md` | Present | Clients includes Forever (forever-quirks-§1); holds the vendored Forever catalog and this addon's assumed-API table |
| `forever-probes.md` | Present | Clients includes Forever and the port carries unanswered probes (documentation-§3, v2.127.0): two `Result:` lines still empty on 2026-12-16, P11 (TomTom by name) and P15 (the stat and weapon-skill explanations, GitHub issue #20) (`grep -cE 'Result:\s*$' docs/forever-probes.md`). The `/cl probe` report's fields, and each probe (P1-P15) with what to read and the default it settles |
| `midnight-quirks.md` | Not applicable | Clients is `Forever`; the Retail catalog is carried only where Clients includes Retail (client-quirks-§1) |
| `debug.md` | Present | The diagnostics dump is a debug surface beyond the default console (debug-logging-§14) |
| `profiles.md` | Present | The Profiles page ships in the options UI |
| `perf-analysis/README.md` | Present | The performance harness is wired (`core/PerfSetup.lua`) |
| `compat-layer.md` | Present | `core/Compat.lua` publishes three or more addon-specific shims (40 functions as measured on 2026-12-25: the skill list, the player, the weapon enchant, the item tooltip, the unit speed, the spell name and icon, the spellbook's trade link and known spells, the world positions, and the reputation, currency and Statistics lists; TomTom's shim went to LibKa0s-WaypointArrow-1.0 with LibKa0s#141, 2026-12-22) |
| `message-bus.md` | Present | More than ten messages: 13 in `NS.MSG` as measured on 2026-11-27 (six on 2026-11-10); the register, split out of `## Message Bus` above |
| `known-limitations.md` | Present | Known Limitations ran past 60 lines (132 on 2026-11-15) |
| `taint.md` | Not applicable | Taint Notes is under 60 lines |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint under the Forever profile; the green commit gate |
| `smoke-tests.md` | The in-game smoke-test suite, Forever only, plus the not-listed-on-Retail check |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page: buckets, brackets, the capture workflow |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column (automated-tests-§4) |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `validate-seeds.md` | The seed-validation contract `/dev-copilot:validate-seeds CharacterLedger forever` runs: `tools/seeds/seeds.py` re-checks the trainer, fishing-zone and skill-catalog seeds against WoW Forever's own DB2 (wago.tools `wowf`), and the trainers and gathering nodes against ForeverDB as secondary evidence (verdicts only, GPL data never copied), with its rulings, precedent and gate |
| `tooltip-colors.md` | The row tooltip's round-9 colors (R9-CL1, R9-CL2): the label tints by who acts, the five-step heat scale and its bands per stat, the CL skin tokens they read, and the gap around the summary line |
| `tooltip-placement.md` | Where each tooltip the addon places opens (`NS.Chrome`'s three placers), and the tooltips it leaves to the library, the client and broker displays |
| `trainer-provenance.md` | How the trainer probe checks `defaults/Trainers_Forever.lua` against its sources, and the licensing rule a trainer data change keeps (GitHub issue #3) |
| `curseforge.json` | The CurseForge-only project settings (categories, flags, relations, logo hash) that `/dev-copilot:wow-update-curseforge-project` manages; absent keys are unmanaged |

Frozen and generated material is out of the map and named once per directory (documentation-§3):
`docs/audits/`, `docs/reviews/`, `docs/automated-tests/<run>/`, `docs/perf-analysis/<run>/`,
`docs/revendor/<date>-v<tag>/`, `docs/test-sim/<date>/` (a `/dev-copilot:wow-test-sim-mode-data` re-look of the test
mode and simulator data: inventory, coverage, fix list and plan), `docs/settings-rework/<date>/` (a
`/dev-copilot:wow-settings-rework` run: the settings inventory, the proposal and its approval), `docs/seed-research/<date>-<flavor>/` (a seed-validation run's frozen
bundle, [validate-seeds.md](validate-seeds.md)), `docs/trainer-probe/<date>[-<run>]/` (a trainer probe
run's report, JSON and suggested patch, [trainer-provenance.md](trainer-provenance.md)), `docs/superpowers/` (dated design specs under `specs/`, with the v1 mockup
sources, and build plans under `plans/`, with the v1 status ledger; the 2026-11-28 and 2026-11-29 plans and spec have
no same-topic partner and stay unrenamed; the next spec and its plan share one `<topic>`: `specs/<date>-<topic>-design.md` beside `plans/<date>-<topic>.md`, documentation-§3)
and `docs/investigations/`. Of these, `docs/audits/`,
`docs/reviews/`, `docs/revendor/`, `docs/test-sim/`, `docs/settings-rework/`, `docs/seed-research/`, `docs/trainer-probe/`,
`docs/superpowers/`, `docs/automated-tests/<run>/` and `docs/perf-analysis/<run>/` exist today.

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| localization-§4 | Two things still match on a localized name, through the locale keys (`NS.L`): the three excluded Skills-tab headers (Class Skills, Armor Proficiencies, Languages), and the crafting spell when `NS.Compat.SpellName` answers nothing for its ID. Every skill line is matched on its skill-line ID (`skillID`, or its `parentSkillLineID` for a profession's child line) through `NS.SkillLineIDToKey` (`modules/SkillData.lua`, `classify`), and the crafting cast uses the name its spell ID resolves to. The name lookup (`NS.SkillNameToKey`) and the 1.12 positional reader (`core/Compat.lua`, `fromList`) stay only as fallbacks Forever does not reach. | The client hands no ID for a header, so the locale key is the only route to the three excluded ones; enUS ships the strings and the other locale files are stubs, so on a non-enUS client those headers' lines are not left out until they are translated ([known-limitations.md](known-limitations.md)). The skill-line half of the row ended with the owner's `/cl probe` on build 70862 (2026-11-10): no 1.12 globals, and every `C_SkillInfo.GetSkillLineInfo` record carries `skillID` (and `parentSkillLineID` on a child line), read by `Compat.SkillLineInfo` (docs/forever-quirks.md, the measured findings). | 2026-11-10, M6 review F-001; narrowed 2026-12-08 (audit SM-23, collection sweep CL-8) | The locale files gain the three header strings, or the client exposes an ID for a skill header |
| skinning-§1 | The skinned broker tooltip (FB-13) is an addon-owned `GameTooltip` frame (`CharacterLedgerBrokerTooltip`) painted with `NS.Skin.Shell` and `NS.Skin.Text`, not the library's `S.Tooltip`. | `S.Tooltip` only recolors a backdrop the frame already has, and a modern `GameTooltipTemplate` frame draws its art through NineSlice, so there was nothing for it to recolor; the shared `GameTooltip` is never restyled. | 2026-11-10, feedback round 2 | LibKa0s ships a tooltip skin that paints an owned or template tooltip frame |
| frame-layering-§1 | The crafting rows' secure overlays (`modules/SecureOverlay.lua`) sit one strata above their host window or detached block (`LAYERS.STRATA_ABOVE`), not in the host's strata at a level over it, and only the hovered crafting row's overlay is armed. | The hosts are toplevel (frame-layering-§4), and the client orders a raised toplevel window with everything in it as one group: an overlay in the host's strata lost the hit test to the row under it at any frame level, so no crafting click ever opened a profession (`GetMouseFoci` named the row alone, the overlay shown, placed and three levels higher). Arming only the hovered row keeps an invisible mouse-live frame a strata up from covering another window: a window over the row takes the pointer first, so the row is never hovered. | 2026-11-11, feedback round 2 | The standard gains a rule for secure click overlays over toplevel windows, or the client hit-tests a separate frame over a toplevel window's children by level |
| frame-layering-§6 | The row menu (LibKa0s-Widgets-1.0 `ContextMenu`, a library-owned popup at FULLSCREEN_DIALOG) is lifted by the host to TOOLTIP strata, at the open LDB tooltip's level + `LAYERS.LEVEL.POPUP`, while it is open from that tooltip (`NS.Broker.RaiseMenu`: the row menu, and the Main window style's test-strip menu, round 6 review), and put back to FULLSCREEN_DIALOG (`LAYERS.STRATA.MENU`) as it hides. The standard names the library's tier as one this addon relies on, not one it moves; flagged in round 6 and accepted by the owner in round 7. | Both LDB tooltip styles sit at TOOLTIP, the strata every tooltip takes, so the menu opened from a row at FULLSCREEN_DIALOG drew under it and was half hidden (owner feedback round 6, R6-10, screenshot 59). The library offers no strata option for `ContextMenu`. | 2026-11-13, owner feedback round 6; owner-accepted 2026-11-13 (round 7, R7-8) | LibKa0s's `ContextMenu` takes a strata (or an opener frame whose strata it sits above) |
| library-stack-§7 | The header's character name (FB-17) is colored from `RAID_CLASS_COLORS[classFile]` directly, not through `Core.ClassColor`. | The helper reads only the live unit, so test mode and the simulator's sample character would show the player's color; the Journal's alt rows already color this way. | 2026-11-10, feedback round 2 | LibKa0s's class-color helper accepts a class file |
| standalone-windows (*Which marks a window owes*, v2.115.0) | A detached block window, a secondary window, carries no close mark in its header: `NS.Detached.BandMarks` builds its band with `close = false` (called from the detached frame's band build in `modules/Detached.lua`), so its marks are the settings mark, the stock minimize mark over the block's collapse (MIN-CL) and the block's own (dock, sort, filter, restore). | The dock mark is the designed way back: docking returns the block to the main window, which carries the close. A close would hide a block the player never docked back, leaving it out of both windows. | Owner waiver of 2026-11-19 (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, its owner rulings; item AF-WVR-SM), named in the bullet's waiver list | A detached window gains state a dock cannot restore, or the standard drops the waiver |
| standalone-windows (*Which marks a window owes*, v2.115.0) | A merged (group) window, a secondary window, carries no close mark in its header: its band is built through the same `NS.Detached.BandMarks` (called from the merged window's band build in `modules/Groups.lua`), `close = false`, so its marks are the settings mark, the stock minimize mark over Collapse all (MIN-CL) and Dock all. | Dock all is the designed way back, as for a detached block: it returns every merged block to the main window, which carries the close. | Owner waiver of 2026-11-19 (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, its owner rulings; item AF-WVR-SM), named in the bullet's waiver list | A merged window gains state Dock all cannot restore, or the standard drops the waiver |
| launcher-§6 | The `toggle` verb shows or hides every family window (`NS.Windows.ToggleAll`: all six hidden while any shows, else all six shown). The launcher's *Show window* entry and the Show window key binding toggle the Professions window, through the handler `/cl professions` runs, so the menu entry, a verb and the key still share one handler; a press while stood down answers the line `toggle` answers. | Owner's round 5 ("Rename /cl toggle to /cl professions. /cl toggle should open all windows."); the key binding stays on Professions (the lead's call), and the launcher menu has room for one Show window row. | 2026-11-26 (owner, round 5, R5-SM-05) | The standard rules on an addon with several primary windows, or the owner asks for the Show window entry or its binding to open every window. |
| slash-commands-§8 | `/cl lock` and `/cl unlock` lock the windows only; the waypoint arrow has its own Lock (`waypoints.arrowLock`, on Trainers and Waypoints › Arrow position and in the arrow's right-click menu), which `/cl lock` does not reach. | Owner decision (round 9): the arrow is moved and locked on its own, apart from the windows, and the library widget owns that lock for every consumer. | 2026-11-14 (owner, round 9) | The standard rules on per-widget locks, or the owner asks for `/cl lock` to hold the arrow too. |
| events-frames-taint-§10 | Insecure addon code still drives Blizzard `CharacterFrame` writers on the secure-overlay path: the overlay's insecure `PostClick` (`modules/SecureOverlay.lua`, `charPostClick`) calls `NS.Interact.ShowSkillsTab`, which runs `ToggleCharacter("SkillsFrame", true)` on the panel the micro button already showed (`modules/Interact.lua`, `toggleCharacter`), `NS.Compat.SelectSkillLine` (`SkillFrame_SetSelection`, `SkillFrame_UpdateSkills`) and `NS.Compat.RefreshSkillsTab` (`CharacterFrame:SetRightPaneCollapsed(false)`, `EventRegistry:TriggerEvent("SkillsFrame.NewSkillLineSelected")`; `core/Compat.lua`). The callees write Blizzard frame fields: wow-ui-source@e52e9b1 `Blizzard_UIPanels_Game/Camelot/CharacterFrame.lua:106-109` (`ShowSubFrame` sets `self.activeSubframe`) and `:279-285` (`SetRightPaneCollapsed` sets `self.rightPaneCollapsed` and calls `UpdateUIPanelPositions`). The plain fallback (no micro button, so no overlay) no longer shows the panel at all: `OPEN.skills` and `OPEN.paperdoll` print one line instead (CL-2). | No secure route reaches the Skills tab: its mode tabs are mouse-up frames, not buttons, so the switch after the micro button's untainted show is the only way to land a row's click on its line. The measured error (docs/forever-quirks.md, "The character panel and secret geometry") is on the panel's *show*, which the micro button now does securely; the tab switch and redraw have raised nothing recorded (docs/known-limitations.md). Audit 2026-12-08 SM-20. | 2026-12-08, owner ruling (collection sweep, CL-2: ratify) | A taint-log line or Lua error after a Skills-target mark click (SM-CS-CL-1); Camelot exposes a secure button or `/click` target for the Skills tab; or the `CharacterFrame.lua` lines above change |

### Files over the 1500-line cap

No authored file is over the cap today (as measured on 2026-12-23). The Forever seed generator
`tools/seeds/seeds.py` was (1584 lines) until GitHub issue #21 peeled its Lua readers into `lua_read.py` and its
build fetch into `source.py`; the largest of the three is now `seeds.py` (1148, after GitHub issue #12's checks). Seven `.lua` files sit in layout-§1's 1000–1500
band: `modules/Journal.lua` (1493) closest, then `tests/test_round6.lua` (1491), `modules/Window.lua` (1281),
`tests/test_surface_looks.lua` (1229), `tests/test_surface_options.lua` (1139), `modules/Blocks.lua` (1022) and
`locales/enUS.lua` (1005). The watch and its planned
splits are in `module-map.md`, under *File-size watch*.
