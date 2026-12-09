# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework` (dev-copilot 2.13.1) for Ka0s Character Ledger, on branch
`feat/2026-12-09-addon-polish` at `7b77bf7`. Read-only on addon code. No earlier settings-rework bundle
exists, so this is the first one.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0 (2026-12-08)**, fetched from
  `tusharsaxena/WowAddonStandards@master` (`standards/STANDARDS.md`, then `options-ui`, `skinning`,
  `preview-mode`, `launcher`, `savedvariables`, `localization`, `testing`, `documentation` and
  `anti-patterns`, followed from its Sections list).
- **Library:** the vendored `libs/LibKa0s/` at v1.129.0 (CLAUDE.md provenance line). The renderer rules
  below come from that copy.
- **Deviation register:** `docs/ARCHITECTURE.md` `## Documented deviations` has no settings-panel row,
  so none of the findings below is already ratified.
- **Latest audit:** `docs/audits/2026-12-08/02_DEVIATIONS.md` has no settings-panel finding.
- **Method:** the row table comes from a headless load of the addon's own TOC and LibKa0s.xml through
  the vendored kit, the way `tests/run.lua` loads it, followed by a walk of `NS.Schema` in
  declaration order. It does not come from `docs/settings-panel.md`. *Read by* comes from greps under
  `core/`, `modules/` and `settings/`, grouped by path family.

## 1.1 Pages and tabs

Sidebar order is the TOC order of the `settings/` files (`CharacterLedger.toc`, the `# Settings` block).
Rows are the drawn schema rows; `skipRender` rows are counted separately.

| # | Page (key) | File | Tabs, in strip order | Drawn rows | Defaults button resets | Host tabs and hooks |
|---|---|---|---|---|---|---|
| 0 | Ka0s Character Ledger (landing) | `settings/General.lua` (`NS.LANDING`) | none (options-ui-§13 exemption) | 0 | none | `BuildLandingPage` |
| 1 | General (`general`) | `settings/General.lua` | Master controls, Skin, Keybindings | 8 (+8 skipRender skin rows) | the global reset (`O.ResetAllTooltip(O.KEYBINDS_UNCHANGED)`, a confirmation) | `afterGroup[Master controls]` = the composer's reset pair; host tabs `AppearanceTab`, `KeybindingsTab` |
| 2 | Layout (`layout`) | `settings/Layout.lua` | Window, Blocks, Detached windows, Block order | 134 (38 + 83 + 13) (+11 skipRender order rows) | "the window, every block and the block order" | host tab `Block order` keyed by its group (`Order.Render`); `beforeRender = Order.Cancel` |
| 3 | Bars (`bars`) | `settings/Bars.lua` | Main window, Detached windows, Main window tooltip, LDB tooltip, Journal | 235 | "every tab's look, each Link to Main window, and the heights" | `afterSubgroup[Copy settings from] = drawCopy` |
| 4 | Skills (`skills`) | `settings/Skills.lua` | General | 3 | Skills rows; says hidden rows stay hidden | none |
| 5 | Rows (`rows`) | `settings/Rows.lua` | Primary, Secondary, Weapons, Other, Base & Combat, Spell & Regen, Defense & Resists, Utility | 122 drawn by host tabs (+4 skipRender set rows) | both hidden sets cleared | 8 host tabs keyed by group (`Rows.tabs`), a boxed list each |
| 6 | Broker (`broker`) | `settings/Broker.lua`, `settings/BrokerPins.lua` | Feed, Tooltip, Pins | 24 | Broker rows; says hidden tooltip rows stay hidden | host tab `Pins` (no rows; per-character pins); `beforeRender = NS.OptionsList.Cancel` |
| 7 | Tooltips (`tooltips`) | `settings/Tooltips.lua` | Main window tooltip, LDB tooltip | 8 | Tooltips rows; names the heights on Bars | none |
| 8 | Alerts (`alerts`) | `settings/Alerts.lua` | Alerts, Muted weapons | 25 (+1 skipRender set row) | every Alerts row | none |
| 9 | Journal (`journal`) | `settings/Journal.lua` | Journal | 3 | Journal rows; the log is kept | none |
| 10 | Trainers and Waypoints (`trainers`) | `settings/Trainers.lua` | Trainers, Waypoints | 27 | every row on the page | `afterSubgroup` = the WaypointArrow block's Reset position hook |
| 11 | Profiles (`profiles`) | `settings/Profiles.lua` | none (AceConfigDialog, options-ui-§13 exemption) | n/a | n/a (`skipRestoreAll`) | AceDBOptions |

**Sub-page count:** 11 sub-pages under the landing page, Profiles included. options-ui-§4 sets the
load-on-demand threshold at 5.

### Library drop-ins (where each takes its page, group and words)

| Drop-in | Where drawn | page / group / subgroup from | Words from |
|---|---|---|---|
| `H.MasterControls` (8 rows and the reset pair) | General > Master controls | the composer (`page = "general"`, `H.MASTER_GROUP`) | the composer; `notes.scale/alpha/locked` appended by the host (`settings/General.lua`) |
| `H.AppearanceTab` | General > Skin (host tab over the 8 skipRender `skin.*` rows) | the library | the library |
| `H.KeybindingsTab` | General > Keybindings (host tab, last) | the library | the library (`BINDING_NAME_*`) |
| `H.ColorPair`, `H.FontGroup`, `H.BorderGroup`, `H.BarGroup` | Bars (every surface tab), Layout > Detached windows (Background, Border), Trainers > Trainer popup | the host's spec | the composers; host tooltips where passed |
| `LibKa0s-WaypointArrow-1.0` `SettingsRows` (18 rows, the Reset position hook) | Trainers and Waypoints > Waypoints > Waypoint arrow / Arrow text / Arrow position | the host's spec (`page`, `group`, `subgroup`, `textSubgroup`, `positionSubgroup`, `settings/Trainers.lua`) | the host's `ARROW_WORDS` through `NS.L` (the library's `SETTINGS_STRINGS` keys) |
| `NS.TemplateRows` (host helper, not library) | Bars > Main window > Content, Broker > Feed | the host | the host |

The arrow block takes its subsection names from the host, so renaming *Waypoint arrow* needs no
upstream change.

### Duplicates

There are none. No control is drawn on two settings pages. Two controls are also written from
outside the panel, and neither is a duplicate *tab*: the trainer popup's own check box writes
`trainers.showAll`, and the Journal window's range picker writes `journal.range` (FB-32). The
Keybindings tab is drawn on General only.

### Location strings and dependent-row tails (player-facing, `locales/enUS*.lua`)

| String (enUS key) | Row or surface | Names |
|---|---|---|
| "…the bars of every tab linked to it: Bars > Detached windows and Bars > LDB tooltip." | `bars.markersWindow` tooltip (`settings/Bars.lua:239`) | two Bars tabs |
| "Draw this tab's bars with the look set on Bars > Main window. …" | every `surfaces.<s>.linked` (`settings/Bars.lua:449`) | Bars > Main window |
| "Copied even while Tooltip style (Tooltips > LDB tooltip) is Classic hides them: %s." | the Copy settings from summary (`settings/Bars.lua:592`) | **Tooltips > LDB tooltip** |
| "The block's place in the window, 1 at the top. Drag it on Layout > Block order." | `layout.blocks.<id>.order` (skipRender; read by the CLI) (`settings/Layout.lua:205`) | **Layout > Block order** |
| "Width of the LDB tooltip in the Main window style, counted as Layout > Window width is." | `tooltips.ldb.width` (`settings/Tooltips.lua:57`) | **Layout > Window**; quotes "Window width", whose label on screen is "Window width (px)" |
| "Restore every Tooltips setting … set on Bars > Main window tooltip and Bars > LDB tooltip." | Tooltips page Defaults (`settings/Tooltips.lua:77`) | two Bars tabs |
| "Width of this window. Multiplied by Master scale on General > Master controls." | `windows.<family>.width` (`locales/enUS_Windows.lua:49`) | General > Master controls |
| "How far below its cap … Needs Weapon skill alert." | `alerts.weaponGap` | same tab (correct) |
| "… Needs Skill-up alert." | `alerts.skillUpScope` | same tab (correct) |

Code comments that name a tab (`modules/Window.lua:106`, `modules/RowTooltip.lua:291`,
`modules/BarStyle.lua:208`) are comments only. They get rewritten with the docs in Phase 2b.

## 1.2 The renderer's rules, read from `libs/LibKa0s/` (v1.129.0)

- **Tab order.** `O.RenderTabbedSchema` partitions a page's rows by `group`, in declaration order
  across every row registered for the page (`OptionsTabbed.lua:45` `partition`). A group's place is
  set by its **first** row, so a row registered later by another file joins the end of that
  group's bucket. The TOC order of the settings files therefore decides both the first tab and where
  late rows land.
- **Host tabs.** A host tab keyed by a group takes that group's place and may relabel it. Any other
  host tab goes before the tab its `before` names, or last (`OptionsTabbed.lua:83` `placeTab`, `:93`
  `collectTabs`).
- **Subsection headings.** One heading per contiguous run of one `subgroup`
  (`OptionsFlow.lua:107` `startSubgroup`, which compares against `ctx.lastSubgroup`). A subgroup
  that comes back after another draws its heading twice. The tracker resets at a group boundary
  (`:80` `startGroup`). Only the selected tab's rows are rendered, with `noHeadings = true` for the
  group heading (`OptionsTabbed.lua:252`).
- **Rows with no `subgroup`.** These draw no heading and **do not reset the tracker**, so an
  unheaded row after a subsection reads as part of that subsection. A row with no subgroup leads a
  tab unheaded only when it comes before the first subgroup.
- **skipRender rows.** `startSubgroup` runs **before** the skipRender check (`OptionsFlow.lua:368`
  then `:370`). A skipRender row with a subgroup therefore still draws that subsection's heading.
- **Hooks.** `afterSubgroup[name]` fires after the subgroup's last row, skipRender or not
  (`OptionsFlow.lua:181` `endSubgroup`, called at `:384` outside the skipRender branch), once per
  render per group. `afterGroup` fires after the group's last row. `NS.RegisterSchemaPage` hands
  through `tabs`, `afterSubgroup` and `beforeRender` only, and no `afterGroup`
  (`settings/OptionsSetup.lua:161-164`).

## 1.3 Row inventory

Every row of `NS.Schema`, 613 in all, in declaration order. Columns as the command specifies. *solo /
skipRender / …* also marks `session` (sessionOnly). *Read by* names the files under `core/` and
`modules/` that read the path family. *Surface it changes* is where misfiled rows show up.

| Path | Page | Tab (`group`) | Subsection (`subgroup`) | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `enabled` | general | Master controls | — | bool | — | core/LifecycleSetup.lua, modules/Window.lua, modules/Detached.lua | every window (frame) |
| `scale` | general | Master controls | — | number | — | core/LifecycleSetup.lua, modules/Window.lua, modules/Detached.lua | every window (frame) |
| `alpha` | general | Master controls | — | number | — | core/LifecycleSetup.lua, modules/Window.lua, modules/Detached.lua | every window (frame) |
| `locked` | general | Master controls | — | bool | — | core/LifecycleSetup.lua, modules/Window.lua, modules/Detached.lua | every window (frame) |
| `state.debugConsole` | general | Master controls | — | bool | session | core/DebugLogSetup.lua (session) | debug console |
| `global.minimap.shown` | general | Master controls | — | bool | — | launcher (LibDBIcon) | minimap button |
| `state.testMode` | general | Master controls | — | bool | session | core/State.lua, core/CharacterLedger.lua (session) | every window (placeholder data) |
| `state.sim` | general | Master controls | — | bool | session | modules/Simulator.lua (session) | sim window |
| `skin.source` | general | Appearance | — | string | skipRender | core/SkinSetup.lua, CharacterLedger.lua | every surface (skin) |
| `skin.skin` | general | Appearance | — | string | skipRender | core/SkinSetup.lua, CharacterLedger.lua | every surface (skin) |
| `skin.ignorePanel` | general | Appearance | — | bool | skipRender | core/SkinSetup.lua, CharacterLedger.lua | every surface (skin) |
| `skin.ignoreFonts` | general | Appearance | — | bool | skipRender | core/SkinSetup.lua, CharacterLedger.lua | every surface (skin) |
| `skin.font` | general | Appearance | — | string | skipRender | core/SkinSetup.lua, CharacterLedger.lua | every surface (skin) |
| `skin.texture` | general | Appearance | — | string | skipRender | core/SkinSetup.lua, CharacterLedger.lua | every surface (skin) |
| `skin.outline` | general | Appearance | — | string | skipRender | core/SkinSetup.lua, CharacterLedger.lua | every surface (skin) |
| `skin.pickerSeen` | general | Appearance | — | bool | skipRender | core/SkinSetup.lua | first-run skin picker |
| `layout.blockGap` | layout | Window | — | number | — | modules/Window.lua, modules/BrokerPanel.lua | every family window AND the LDB tooltip (Main window style) |
| `layout.openFrom` | layout | Window | — | string | — | modules/Rows.lua | a decision: what a row click opens (every window, detached, merged) |
| `windows.professions.width` | layout | Window | Professions | number | — | modules/Window.lua | that family window (frame) |
| `windows.professions.maxHeight` | layout | Window | Professions | number | — | modules/Window.lua | that family window (frame) |
| `windows.professions.fitHeight` | layout | Window | Professions | bool | — | modules/Window.lua | that family window (frame) |
| `windows.professions.summary` | layout | Window | Professions | bool | — | modules/Window.lua | that family window (frame) |
| `windows.professions.columns` | layout | Window | Professions | number | — | modules/Window.lua | that family window (frame) |
| `windows.professions.strata` | layout | Window | Professions | string | — | modules/Window.lua | that family window (frame) |
| `windows.skills.width` | layout | Window | Skills | number | — | modules/Window.lua | that family window (frame) |
| `windows.skills.maxHeight` | layout | Window | Skills | number | — | modules/Window.lua | that family window (frame) |
| `windows.skills.fitHeight` | layout | Window | Skills | bool | — | modules/Window.lua | that family window (frame) |
| `windows.skills.summary` | layout | Window | Skills | bool | — | modules/Window.lua | that family window (frame) |
| `windows.skills.columns` | layout | Window | Skills | number | — | modules/Window.lua | that family window (frame) |
| `windows.skills.strata` | layout | Window | Skills | string | — | modules/Window.lua | that family window (frame) |
| `windows.stats.width` | layout | Window | Character Stats | number | — | modules/Window.lua | that family window (frame) |
| `windows.stats.maxHeight` | layout | Window | Character Stats | number | — | modules/Window.lua | that family window (frame) |
| `windows.stats.fitHeight` | layout | Window | Character Stats | bool | — | modules/Window.lua | that family window (frame) |
| `windows.stats.summary` | layout | Window | Character Stats | bool | — | modules/Window.lua | that family window (frame) |
| `windows.stats.columns` | layout | Window | Character Stats | number | — | modules/Window.lua | that family window (frame) |
| `windows.stats.strata` | layout | Window | Character Stats | string | — | modules/Window.lua | that family window (frame) |
| `windows.currencies.width` | layout | Window | Currencies | number | — | modules/Window.lua | that family window (frame) |
| `windows.currencies.maxHeight` | layout | Window | Currencies | number | — | modules/Window.lua | that family window (frame) |
| `windows.currencies.fitHeight` | layout | Window | Currencies | bool | — | modules/Window.lua | that family window (frame) |
| `windows.currencies.summary` | layout | Window | Currencies | bool | — | modules/Window.lua | that family window (frame) |
| `windows.currencies.columns` | layout | Window | Currencies | number | — | modules/Window.lua | that family window (frame) |
| `windows.currencies.strata` | layout | Window | Currencies | string | — | modules/Window.lua | that family window (frame) |
| `windows.reputations.width` | layout | Window | Reputations | number | — | modules/Window.lua | that family window (frame) |
| `windows.reputations.maxHeight` | layout | Window | Reputations | number | — | modules/Window.lua | that family window (frame) |
| `windows.reputations.fitHeight` | layout | Window | Reputations | bool | — | modules/Window.lua | that family window (frame) |
| `windows.reputations.summary` | layout | Window | Reputations | bool | — | modules/Window.lua | that family window (frame) |
| `windows.reputations.columns` | layout | Window | Reputations | number | — | modules/Window.lua | that family window (frame) |
| `windows.reputations.strata` | layout | Window | Reputations | string | — | modules/Window.lua | that family window (frame) |
| `windows.statistics.width` | layout | Window | Statistics | number | — | modules/Window.lua | that family window (frame) |
| `windows.statistics.maxHeight` | layout | Window | Statistics | number | — | modules/Window.lua | that family window (frame) |
| `windows.statistics.fitHeight` | layout | Window | Statistics | bool | — | modules/Window.lua | that family window (frame) |
| `windows.statistics.summary` | layout | Window | Statistics | bool | — | modules/Window.lua | that family window (frame) |
| `windows.statistics.columns` | layout | Window | Statistics | number | — | modules/Window.lua | that family window (frame) |
| `windows.statistics.strata` | layout | Window | Statistics | string | — | modules/Window.lua | that family window (frame) |
| `layout.blocks.primary.shown` | layout | Blocks | Primary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.primary.docked` | layout | Blocks | Primary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.primary.collapsed` | layout | Blocks | Primary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.primary.locked` | layout | Blocks | Primary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.primary.sort` | layout | Blocks | Primary Professions | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.primary.scale` | layout | Blocks | Primary Professions | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.primary.width` | layout | Blocks | Primary Professions | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.primary.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.primary.filter` | layout | Blocks | Primary Professions | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.secondary.shown` | layout | Blocks | Secondary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.secondary.docked` | layout | Blocks | Secondary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.secondary.collapsed` | layout | Blocks | Secondary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.secondary.locked` | layout | Blocks | Secondary Professions | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.secondary.sort` | layout | Blocks | Secondary Professions | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.secondary.scale` | layout | Blocks | Secondary Professions | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.secondary.width` | layout | Blocks | Secondary Professions | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.secondary.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.secondary.filter` | layout | Blocks | Secondary Professions | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.weapon.shown` | layout | Blocks | Weapon Skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.weapon.docked` | layout | Blocks | Weapon Skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.weapon.collapsed` | layout | Blocks | Weapon Skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.weapon.locked` | layout | Blocks | Weapon Skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.weapon.sort` | layout | Blocks | Weapon Skills | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.weapon.scale` | layout | Blocks | Weapon Skills | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.weapon.width` | layout | Blocks | Weapon Skills | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.weapon.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.weapon.belowCapOnly` | layout | Blocks | Weapon Skills | bool | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.weapon.filter` | layout | Blocks | Weapon Skills | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.other.shown` | layout | Blocks | Other skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.other.docked` | layout | Blocks | Other skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.other.collapsed` | layout | Blocks | Other skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.other.locked` | layout | Blocks | Other skills | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.other.sort` | layout | Blocks | Other skills | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.other.scale` | layout | Blocks | Other skills | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.other.width` | layout | Blocks | Other skills | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.other.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.other.filter` | layout | Blocks | Other skills | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_base.shown` | layout | Blocks | Stats · Base & Combat | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_base.docked` | layout | Blocks | Stats · Base & Combat | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_base.collapsed` | layout | Blocks | Stats · Base & Combat | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_base.locked` | layout | Blocks | Stats · Base & Combat | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_base.sort` | layout | Blocks | Stats · Base & Combat | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_base.scale` | layout | Blocks | Stats · Base & Combat | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_base.width` | layout | Blocks | Stats · Base & Combat | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_base.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.stats_base.filter` | layout | Blocks | Stats · Base & Combat | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_spell.shown` | layout | Blocks | Stats · Spell & Regen | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_spell.docked` | layout | Blocks | Stats · Spell & Regen | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_spell.collapsed` | layout | Blocks | Stats · Spell & Regen | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_spell.locked` | layout | Blocks | Stats · Spell & Regen | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_spell.sort` | layout | Blocks | Stats · Spell & Regen | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_spell.scale` | layout | Blocks | Stats · Spell & Regen | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_spell.width` | layout | Blocks | Stats · Spell & Regen | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_spell.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.stats_spell.filter` | layout | Blocks | Stats · Spell & Regen | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_defense.shown` | layout | Blocks | Stats · Defense & Resists | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_defense.docked` | layout | Blocks | Stats · Defense & Resists | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_defense.collapsed` | layout | Blocks | Stats · Defense & Resists | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_defense.locked` | layout | Blocks | Stats · Defense & Resists | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_defense.sort` | layout | Blocks | Stats · Defense & Resists | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_defense.scale` | layout | Blocks | Stats · Defense & Resists | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_defense.width` | layout | Blocks | Stats · Defense & Resists | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_defense.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.stats_defense.filter` | layout | Blocks | Stats · Defense & Resists | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_utility.shown` | layout | Blocks | Stats · Utility | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_utility.docked` | layout | Blocks | Stats · Utility | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_utility.collapsed` | layout | Blocks | Stats · Utility | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_utility.locked` | layout | Blocks | Stats · Utility | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_utility.sort` | layout | Blocks | Stats · Utility | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.stats_utility.scale` | layout | Blocks | Stats · Utility | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_utility.width` | layout | Blocks | Stats · Utility | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.stats_utility.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.stats_utility.filter` | layout | Blocks | Stats · Utility | string | — | modules/Blocks.lua, modules/SubBlocks.lua | a decision: which rows the block lists |
| `layout.blocks.currencies.shown` | layout | Blocks | Currencies | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.currencies.docked` | layout | Blocks | Currencies | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.currencies.collapsed` | layout | Blocks | Currencies | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.currencies.locked` | layout | Blocks | Currencies | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.currencies.scale` | layout | Blocks | Currencies | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.currencies.width` | layout | Blocks | Currencies | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.currencies.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.reputations.shown` | layout | Blocks | Reputations | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.reputations.docked` | layout | Blocks | Reputations | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.reputations.collapsed` | layout | Blocks | Reputations | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.reputations.locked` | layout | Blocks | Reputations | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.reputations.scale` | layout | Blocks | Reputations | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.reputations.width` | layout | Blocks | Reputations | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.reputations.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.blocks.statistics.shown` | layout | Blocks | Statistics | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.statistics.docked` | layout | Blocks | Statistics | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.statistics.collapsed` | layout | Blocks | Statistics | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.statistics.locked` | layout | Blocks | Statistics | bool | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.statistics.scale` | layout | Blocks | Statistics | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.statistics.width` | layout | Blocks | Statistics | number | — | modules/Blocks.lua, modules/Detached.lua, modules/Groups.lua | that block (docked or detached frame) |
| `layout.blocks.statistics.order` | layout | Block order | — | number | skipRender | modules/Blocks.lua | block order in every window |
| `layout.detached.scale` | layout | Detached windows | Window | number | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.alpha` | layout | Detached windows | Window | number | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.titleBand` | layout | Detached windows | Window | string | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detachedStrata` | layout | Detached windows | Window | string | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.bgColor` | layout | Detached windows | Background | color | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.useClassColorBg` | layout | Detached windows | Background | bool | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.bgFromSkin` | layout | Detached windows | Background | bool | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.border` | layout | Detached windows | Border | bool | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.borderStyle` | layout | Detached windows | Border | string | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.borderSize` | layout | Detached windows | Border | number | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.borderColor` | layout | Detached windows | Border | color | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.useClassColorBorder` | layout | Detached windows | Border | bool | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `layout.detached.borderFromSkin` | layout | Detached windows | Border | bool | — | modules/Detached.lua (strata also modules/TrainerPopup.lua) | every detached and merged window (frame) |
| `bars.height` | bars | Main window | Size | number | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.rowHeight` | bars | Main window | Size | number | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fillDirection` | bars | Main window | Fill | string | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.barTexture` | bars | Main window | Fill | string | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.barAlpha` | bars | Main window | Fill | number | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.barColor` | bars | Main window | Fill | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.useClassColorBar` | bars | Main window | Fill | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.barTextureFromSkin` | bars | Main window | Fill | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.barColorFromSkin` | bars | Main window | Fill | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.rowDisplay` | bars | Main window | Content | string | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.textPreset` | bars | Main window | Content | string | session | modules/Rows.lua, modules/BarStyle.lua | main window bars (and linked surfaces) |
| `bars.textTemplate` | bars | Main window | Content | string | shownWhen(bars.textPreset) | modules/Rows.lua, modules/BarStyle.lua | main window bars (and linked surfaces) |
| `bars.textAnchor` | bars | Main window | Content | string | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.font` | bars | Main window | Font | string | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fontSize` | bars | Main window | Font | number | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fontColor` | bars | Main window | Font | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.useClassColorFont` | bars | Main window | Font | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fontFlags` | bars | Main window | Font | string | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fontShadow` | bars | Main window | Font | bool | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fontFromSkin` | bars | Main window | Font | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fontColorFromSkin` | bars | Main window | Font | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.fontShadowFromSkin` | bars | Main window | Font | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.bgColor` | bars | Main window | Background | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.useClassColorBg` | bars | Main window | Background | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.bgColorFromSkin` | bars | Main window | Background | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.border` | bars | Main window | Bar border | bool | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.borderStyle` | bars | Main window | Bar border | string | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.borderSize` | bars | Main window | Bar border | number | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.borderColor` | bars | Main window | Bar border | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.useClassColorBorder` | bars | Main window | Bar border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.borderStyleFromSkin` | bars | Main window | Bar border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.borderColorFromSkin` | bars | Main window | Bar border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colorMode` | bars | Main window | Colors | string | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.fromSkin` | bars | Main window | Colors | bool | solo | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.primary` | bars | Main window | Colors | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.secondary` | bars | Main window | Colors | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.weapon` | bars | Main window | Colors | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.other` | bars | Main window | Colors | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.stats` | bars | Main window | Colors | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.bonusTemp` | bars | Main window | Colors | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.colors.bonusPerm` | bars | Main window | Colors | color | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.tierColors` | bars | Main window | Marks | bool | — | modules/BarStyle.lua, modules/TrainerPopup.lua | main window bars AND the trainer popup's rank headings |
| `bars.markersWindow` | bars | Main window | Marks | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.timer` | bars | Main window | Marks | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `bars.spark` | bars | Main window | Marks | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window bars (and every linked surface) |
| `icons.show` | bars | Main window | Icon | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.size` | bars | Main window | Icon | number | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.zoom` | bars | Main window | Icon | number | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.border` | bars | Main window | Icon border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.borderStyle` | bars | Main window | Icon border | string | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.borderSize` | bars | Main window | Icon border | number | disabledIf | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.borderColor` | bars | Main window | Icon border | color | — | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.useClassColorBorder` | bars | Main window | Icon border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.borderStyleFromSkin` | bars | Main window | Icon border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.borderColorFromRow` | bars | Main window | Icon border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `icons.borderColorFromSkin` | bars | Main window | Icon border | bool | — | modules/BarStyle.lua (+ linked surfaces) | main window row icons (and every linked surface) |
| `surfaces.detached.linked` | bars | Detached windows | — | bool | solo | modules/BarStyle.lua | that surface's bar look (link) |
| `(note)` | bars | Detached windows | — | note | shownWhen(surfaces.detached.linked) | settings/Bars.lua | note (hint row) |
| `surfaces.detached.bars.fillDirection` | bars | Detached windows | Fill | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.barTexture` | bars | Detached windows | Fill | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.barAlpha` | bars | Detached windows | Fill | number | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.barColor` | bars | Detached windows | Fill | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.useClassColorBar` | bars | Detached windows | Fill | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.barTextureFromSkin` | bars | Detached windows | Fill | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.barColorFromSkin` | bars | Detached windows | Fill | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.rowDisplay` | bars | Detached windows | Content | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.textPreset` | bars | Detached windows | Content | string | disabledIf,session | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.textTemplate` | bars | Detached windows | Content | string | disabledIf,shownWhen(surfaces.detached.bars.textPreset) | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.textAnchor` | bars | Detached windows | Content | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.font` | bars | Detached windows | Font | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.fontSize` | bars | Detached windows | Font | number | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.fontColor` | bars | Detached windows | Font | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.useClassColorFont` | bars | Detached windows | Font | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.fontFlags` | bars | Detached windows | Font | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.fontShadow` | bars | Detached windows | Font | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.fontFromSkin` | bars | Detached windows | Font | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.fontColorFromSkin` | bars | Detached windows | Font | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.fontShadowFromSkin` | bars | Detached windows | Font | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.bgColor` | bars | Detached windows | Background | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.useClassColorBg` | bars | Detached windows | Background | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.bgColorFromSkin` | bars | Detached windows | Background | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.border` | bars | Detached windows | Bar border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.borderStyle` | bars | Detached windows | Bar border | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.borderSize` | bars | Detached windows | Bar border | number | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.borderColor` | bars | Detached windows | Bar border | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.useClassColorBorder` | bars | Detached windows | Bar border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.borderStyleFromSkin` | bars | Detached windows | Bar border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.borderColorFromSkin` | bars | Detached windows | Bar border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colorMode` | bars | Detached windows | Colors | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.fromSkin` | bars | Detached windows | Colors | bool | solo,disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.primary` | bars | Detached windows | Colors | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.secondary` | bars | Detached windows | Colors | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.weapon` | bars | Detached windows | Colors | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.other` | bars | Detached windows | Colors | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.stats` | bars | Detached windows | Colors | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.bonusTemp` | bars | Detached windows | Colors | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.colors.bonusPerm` | bars | Detached windows | Colors | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.tierColors` | bars | Detached windows | Marks | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.markersWindow` | bars | Detached windows | Marks | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.timer` | bars | Detached windows | Marks | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.bars.spark` | bars | Detached windows | Marks | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.show` | bars | Detached windows | Icon | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.size` | bars | Detached windows | Icon | number | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.zoom` | bars | Detached windows | Icon | number | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.border` | bars | Detached windows | Icon border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.borderStyle` | bars | Detached windows | Icon border | string | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.borderSize` | bars | Detached windows | Icon border | number | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.borderColor` | bars | Detached windows | Icon border | color | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.useClassColorBorder` | bars | Detached windows | Icon border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.borderStyleFromSkin` | bars | Detached windows | Icon border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.borderColorFromRow` | bars | Detached windows | Icon border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.icons.borderColorFromSkin` | bars | Detached windows | Icon border | bool | disabledIf | modules/BarStyle.lua | detached and merged windows' bars |
| `surfaces.detached.copyFrom` | bars | Detached windows | Copy settings from | string | session | settings/Bars.lua (session act) | that tab's look (one-shot copy) |
| `surfaces.rowTooltip.linked` | bars | Main window tooltip | — | bool | solo | modules/BarStyle.lua | that surface's bar look (link) |
| `(note)` | bars | Main window tooltip | — | note | shownWhen(surfaces.rowTooltip.linked) | settings/Bars.lua | note (hint row) |
| `bars.tooltipHeight` | bars | Main window tooltip | Size | number | — | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `bars.tooltipRowHeight` | bars | Main window tooltip | Size | number | — | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.fillDirection` | bars | Main window tooltip | Fill | string | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.barTexture` | bars | Main window tooltip | Fill | string | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.barAlpha` | bars | Main window tooltip | Fill | number | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.barColor` | bars | Main window tooltip | Fill | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.useClassColorBar` | bars | Main window tooltip | Fill | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.barTextureFromSkin` | bars | Main window tooltip | Fill | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.barColorFromSkin` | bars | Main window tooltip | Fill | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.bgColor` | bars | Main window tooltip | Background | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.useClassColorBg` | bars | Main window tooltip | Background | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.bgColorFromSkin` | bars | Main window tooltip | Background | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.border` | bars | Main window tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.borderStyle` | bars | Main window tooltip | Bar border | string | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.borderSize` | bars | Main window tooltip | Bar border | number | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.borderColor` | bars | Main window tooltip | Bar border | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.useClassColorBorder` | bars | Main window tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.borderStyleFromSkin` | bars | Main window tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.borderColorFromSkin` | bars | Main window tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colorMode` | bars | Main window tooltip | Colors | string | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.fromSkin` | bars | Main window tooltip | Colors | bool | solo,disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.primary` | bars | Main window tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.secondary` | bars | Main window tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.weapon` | bars | Main window tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.other` | bars | Main window tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.stats` | bars | Main window tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.bonusTemp` | bars | Main window tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.colors.bonusPerm` | bars | Main window tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.tierColors` | bars | Main window tooltip | Marks | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.bars.spark` | bars | Main window tooltip | Marks | bool | disabledIf | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `bars.markersTooltip` | bars | Main window tooltip | Marks | bool | — | modules/BarStyle.lua, modules/RowTooltip.lua | the row tooltip's bars |
| `surfaces.rowTooltip.copyFrom` | bars | Main window tooltip | Copy settings from | string | session | settings/Bars.lua (session act) | that tab's look (one-shot copy) |
| `surfaces.broker.linked` | bars | LDB tooltip | — | bool | solo | modules/BarStyle.lua | that surface's bar look (link) |
| `(note)` | bars | LDB tooltip | — | note | shownWhen(surfaces.broker.linked) | settings/Bars.lua | note (hint row) |
| `bars.miniHeight` | bars | LDB tooltip | Size | number | shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker.lua | the LDB tooltip's bars (Classic) |
| `bars.brokerRowHeight` | bars | LDB tooltip | Size | number | shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker.lua | the LDB tooltip's bars (Classic) |
| `surfaces.broker.bars.fillDirection` | bars | LDB tooltip | Fill | string | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.barTexture` | bars | LDB tooltip | Fill | string | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.barAlpha` | bars | LDB tooltip | Fill | number | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.barColor` | bars | LDB tooltip | Fill | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.useClassColorBar` | bars | LDB tooltip | Fill | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.barTextureFromSkin` | bars | LDB tooltip | Fill | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.barColorFromSkin` | bars | LDB tooltip | Fill | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.rowDisplay` | bars | LDB tooltip | Content | string | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.textPreset` | bars | LDB tooltip | Content | string | disabledIf,shownWhen(tooltips.ldb.style),session | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.textTemplate` | bars | LDB tooltip | Content | string | disabledIf,shownWhen(any) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.textAnchor` | bars | LDB tooltip | Content | string | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.font` | bars | LDB tooltip | Font | string | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.fontSize` | bars | LDB tooltip | Font | number | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.fontColor` | bars | LDB tooltip | Font | color | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.useClassColorFont` | bars | LDB tooltip | Font | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.fontFlags` | bars | LDB tooltip | Font | string | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.fontShadow` | bars | LDB tooltip | Font | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.fontFromSkin` | bars | LDB tooltip | Font | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.fontColorFromSkin` | bars | LDB tooltip | Font | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.fontShadowFromSkin` | bars | LDB tooltip | Font | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.bgColor` | bars | LDB tooltip | Background | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.useClassColorBg` | bars | LDB tooltip | Background | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.bgColorFromSkin` | bars | LDB tooltip | Background | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.border` | bars | LDB tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.borderStyle` | bars | LDB tooltip | Bar border | string | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.borderSize` | bars | LDB tooltip | Bar border | number | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.borderColor` | bars | LDB tooltip | Bar border | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.useClassColorBorder` | bars | LDB tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.borderStyleFromSkin` | bars | LDB tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.borderColorFromSkin` | bars | LDB tooltip | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colorMode` | bars | LDB tooltip | Colors | string | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.fromSkin` | bars | LDB tooltip | Colors | bool | solo,disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.primary` | bars | LDB tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.secondary` | bars | LDB tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.weapon` | bars | LDB tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.other` | bars | LDB tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.stats` | bars | LDB tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.bonusTemp` | bars | LDB tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.colors.bonusPerm` | bars | LDB tooltip | Colors | color | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.tierColors` | bars | LDB tooltip | Marks | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.markersWindow` | bars | LDB tooltip | Marks | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.timer` | bars | LDB tooltip | Marks | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.bars.spark` | bars | LDB tooltip | Marks | bool | disabledIf | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.show` | bars | LDB tooltip | Icon | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.size` | bars | LDB tooltip | Icon | number | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.zoom` | bars | LDB tooltip | Icon | number | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.border` | bars | LDB tooltip | Icon border | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.borderStyle` | bars | LDB tooltip | Icon border | string | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.borderSize` | bars | LDB tooltip | Icon border | number | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.borderColor` | bars | LDB tooltip | Icon border | color | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.useClassColorBorder` | bars | LDB tooltip | Icon border | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.borderStyleFromSkin` | bars | LDB tooltip | Icon border | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.borderColorFromRow` | bars | LDB tooltip | Icon border | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.icons.borderColorFromSkin` | bars | LDB tooltip | Icon border | bool | disabledIf,shownWhen(tooltips.ldb.style) | modules/BarStyle.lua, modules/Broker*.lua | the LDB tooltip's bars |
| `surfaces.broker.copyFrom` | bars | LDB tooltip | Copy settings from | string | session | settings/Bars.lua (session act) | that tab's look (one-shot copy) |
| `surfaces.journal.linked` | bars | Journal | — | bool | solo | modules/BarStyle.lua | that surface's bar look (link) |
| `(note)` | bars | Journal | — | note | shownWhen(surfaces.journal.linked) | settings/Bars.lua | note (hint row) |
| `surfaces.journal.bars.fillDirection` | bars | Journal | Fill | string | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.barTexture` | bars | Journal | Fill | string | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.barAlpha` | bars | Journal | Fill | number | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.barColor` | bars | Journal | Fill | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.useClassColorBar` | bars | Journal | Fill | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.barTextureFromSkin` | bars | Journal | Fill | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.barColorFromSkin` | bars | Journal | Fill | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `bars.journalHeight` | bars | Journal | Fill | number | — | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.spark` | bars | Journal | Fill | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.bgColor` | bars | Journal | Background | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.useClassColorBg` | bars | Journal | Background | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.bgColorFromSkin` | bars | Journal | Background | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.border` | bars | Journal | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.borderStyle` | bars | Journal | Bar border | string | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.borderSize` | bars | Journal | Bar border | number | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.borderColor` | bars | Journal | Bar border | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.useClassColorBorder` | bars | Journal | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.borderStyleFromSkin` | bars | Journal | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.borderColorFromSkin` | bars | Journal | Bar border | bool | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.colorMode` | bars | Journal | Colors | string | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.colors.fromSkin` | bars | Journal | Colors | bool | solo,disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.colors.primary` | bars | Journal | Colors | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.colors.secondary` | bars | Journal | Colors | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.colors.weapon` | bars | Journal | Colors | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.colors.other` | bars | Journal | Colors | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.bars.colors.stats` | bars | Journal | Colors | color | disabledIf | modules/BarStyle.lua, modules/Journal.lua | the Journal's bars |
| `surfaces.journal.copyFrom` | bars | Journal | Copy settings from | string | session | settings/Bars.lua (session act) | that tab's look (one-shot copy) |
| `skills.showUnlearned` | skills | General | — | bool | — | modules/BlockProviders.lua | a decision: which rows the Skills window lists |
| `skills.helperTooltip` | skills | General | — | bool | — | modules/RowTooltip.lua | the row tooltip (gathering lines) |
| `skills.helperHint` | skills | General | — | bool | — | modules/Rows.lua, modules/Window.lua | Professions window rows (hint line) |
| `skills.hidden` | rows | Primary | — | set | skipRender | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `stats.hidden` | rows | Primary | — | set | skipRender | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills` | rows | Primary | — | set | skipRender | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `broker.tooltip.hiddenStats` | rows | Primary | — | set | skipRender | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.alchemy` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.alchemy` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.blacksmithing` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.blacksmithing` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.enchanting` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.enchanting` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.engineering` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.engineering` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.herbalism` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.herbalism` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.leatherworking` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.leatherworking` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.mining` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.mining` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.skinning` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.skinning` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.tailoring` | rows | Primary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.tailoring` | rows | Primary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.cooking` | rows | Secondary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.cooking` | rows | Secondary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.firstAid` | rows | Secondary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.firstAid` | rows | Secondary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.fishing` | rows | Secondary | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.fishing` | rows | Secondary | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.axes` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.axes` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.twoHandedAxes` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.twoHandedAxes` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.bows` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.bows` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.crossbows` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.crossbows` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.daggers` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.daggers` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.fistWeapons` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.fistWeapons` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.guns` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.guns` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.maces` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.maces` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.twoHandedMaces` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.twoHandedMaces` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.polearms` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.polearms` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.staves` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.staves` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.swords` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.swords` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.twoHandedSwords` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.twoHandedSwords` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.thrown` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.thrown` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.unarmed` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.unarmed` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.wands` | rows | Weapons | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.wands` | rows | Weapons | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.defense` | rows | Other | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.defense` | rows | Other | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.lockpicking` | rows | Other | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.lockpicking` | rows | Other | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `skills.hidden.riding` | rows | Other | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenSkills.riding` | rows | Other | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.strength` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.strength` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.agility` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.agility` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.stamina` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.stamina` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.intellect` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.intellect` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.spirit` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.spirit` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.attackPower` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.attackPower` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.rangedAttackPower` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.rangedAttackPower` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.meleeCrit` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.meleeCrit` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.rangedCrit` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.rangedCrit` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.meleeHit` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.meleeHit` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.rangedHit` | rows | Base & Combat | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.rangedHit` | rows | Base & Combat | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.spellDamage` | rows | Spell & Regen | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.spellDamage` | rows | Spell & Regen | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.spellHealing` | rows | Spell & Regen | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.spellHealing` | rows | Spell & Regen | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.spellCrit` | rows | Spell & Regen | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.spellCrit` | rows | Spell & Regen | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.spellHit` | rows | Spell & Regen | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.spellHit` | rows | Spell & Regen | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.manaRegen` | rows | Spell & Regen | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.manaRegen` | rows | Spell & Regen | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.armor` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.armor` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.defense` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.defense` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.dodge` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.dodge` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.parry` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.parry` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.block` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.block` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.fireResist` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.fireResist` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.natureResist` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.natureResist` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.frostResist` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.frostResist` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.shadowResist` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.shadowResist` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.arcaneResist` | rows | Defense & Resists | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.arcaneResist` | rows | Defense & Resists | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.speed` | rows | Utility | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.speed` | rows | Utility | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.runSpeed` | rows | Utility | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.runSpeed` | rows | Utility | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.swimSpeed` | rows | Utility | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.swimSpeed` | rows | Utility | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `stats.hidden.durability` | rows | Utility | — | bool | — | modules/BlockProviders.lua, modules/Blocks.lua | a decision: rows hidden from the windows |
| `broker.tooltip.hiddenStats.durability` | rows | Utility | — | bool | — | modules/Broker.lua | a decision: rows hidden from the LDB tooltip |
| `broker.feeds.professions.preset` | broker | Feed | Professions | string | session | modules/Broker.lua | the LDB feed text |
| `broker.feeds.professions.template` | broker | Feed | Professions | string | shownWhen(broker.feeds.professions.preset) | modules/Broker.lua | the LDB feed text |
| `broker.feeds.skills.preset` | broker | Feed | Skills | string | session | modules/Broker.lua | the LDB feed text |
| `broker.feeds.skills.template` | broker | Feed | Skills | string | shownWhen(broker.feeds.skills.preset) | modules/Broker.lua | the LDB feed text |
| `broker.feeds.stats.preset` | broker | Feed | Character Stats | string | session | modules/Broker.lua | the LDB feed text |
| `broker.feeds.stats.template` | broker | Feed | Character Stats | string | shownWhen(broker.feeds.stats.preset) | modules/Broker.lua | the LDB feed text |
| `broker.feeds.currencies.preset` | broker | Feed | Currencies | string | session | modules/Broker.lua | the LDB feed text |
| `broker.feeds.currencies.template` | broker | Feed | Currencies | string | shownWhen(broker.feeds.currencies.preset) | modules/Broker.lua | the LDB feed text |
| `broker.feeds.reputations.preset` | broker | Feed | Reputations | string | session | modules/Broker.lua | the LDB feed text |
| `broker.feeds.reputations.template` | broker | Feed | Reputations | string | shownWhen(broker.feeds.reputations.preset) | modules/Broker.lua | the LDB feed text |
| `broker.feeds.statistics.preset` | broker | Feed | Statistics | string | session | modules/Broker.lua | the LDB feed text |
| `broker.feeds.statistics.template` | broker | Feed | Statistics | string | shownWhen(broker.feeds.statistics.preset) | modules/Broker.lua | the LDB feed text |
| `broker.flashSeconds` | broker | Feed | Skill-up flash | number | — | modules/Broker.lua | the LDB feed text (flash) |
| `broker.tooltip.sections.primary` | broker | Tooltip | Professions | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.secondary` | broker | Tooltip | Professions | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.weapon` | broker | Tooltip | Skills | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.other` | broker | Tooltip | Skills | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.stats_base` | broker | Tooltip | Character Stats | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.stats_spell` | broker | Tooltip | Character Stats | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.stats_defense` | broker | Tooltip | Character Stats | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.stats_utility` | broker | Tooltip | Character Stats | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.currencies` | broker | Tooltip | Currencies | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.reputations` | broker | Tooltip | Reputations | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `broker.tooltip.sections.statistics` | broker | Tooltip | Statistics | bool | — | modules/Broker.lua | the LDB tooltip (sections) |
| `tooltips.row.barWidth` | tooltips | Main window tooltip | — | number | — | modules/RowTooltip.lua | the row tooltip frame |
| `tooltips.row.fontSize` | tooltips | Main window tooltip | — | number | — | modules/RowTooltip.lua | the row tooltip frame |
| `tooltips.ldb.style` | tooltips | LDB tooltip | — | string | — | modules/Broker.lua, modules/BrokerPanel.lua, modules/BarStyle.lua (shownWhen on Bars) | the LDB tooltip (a decision: which renderer) |
| `tooltips.ldb.width` | tooltips | LDB tooltip | — | number | disabledIf | modules/BrokerPanel.lua | the LDB tooltip frame (Main window style) |
| `tooltips.ldb.height` | tooltips | LDB tooltip | — | number | disabledIf | modules/BrokerPanel.lua | the LDB tooltip frame (Main window style) |
| `broker.tooltip.skin` | tooltips | LDB tooltip | — | bool | disabledIf | modules/Broker.lua | the LDB tooltip frame (Classic) |
| `tooltips.ldb.barWidth` | tooltips | LDB tooltip | — | number | disabledIf | modules/Broker.lua, modules/BrokerTooltip.lua | the LDB tooltip frame (Classic) |
| `tooltips.ldb.fontSize` | tooltips | LDB tooltip | — | number | disabledIf | modules/Broker.lua, modules/BrokerTooltip.lua | the LDB tooltip frame (Classic) |
| `alerts.cap` | alerts | Alerts | — | bool | — | modules/Alerts.lua | alert toast |
| `alerts.weapon` | alerts | Alerts | — | bool | — | modules/Alerts.lua | alert toast |
| `alerts.weaponGap` | alerts | Alerts | — | number | — | modules/Alerts.lua | alert toast |
| `alerts.weaponMode` | alerts | Alerts | — | string | — | modules/Alerts.lua | alert toast |
| `alerts.sound` | alerts | Alerts | — | bool | — | modules/Alerts.lua (every non-skill-up toast) | rank cap, weapon and currency cap toasts (sound) |
| `alerts.currencyCap` | alerts | Alerts | — | bool | — | modules/Alerts.lua | alert toast |
| `alerts.skillUp` | alerts | Alerts | Skill ups | bool | — | modules/Alerts.lua | skill-up toast |
| `alerts.skillUpScope` | alerts | Alerts | Skill ups | string | — | modules/Alerts.lua | skill-up toast |
| `alerts.skillUpSound` | alerts | Alerts | Skill ups | bool | — | modules/Alerts.lua | skill-up toast |
| `alerts.weaponMuted` | alerts | Alerts | — | set | skipRender | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.axes` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.twoHandedAxes` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.bows` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.crossbows` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.daggers` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.fistWeapons` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.guns` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.maces` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.twoHandedMaces` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.polearms` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.staves` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.swords` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.twoHandedSwords` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.thrown` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.unarmed` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `alerts.weaponMuted.wands` | alerts | Muted weapons | — | bool | — | modules/Alerts.lua | a decision: which weapons alert |
| `journal.keep` | journal | Journal | — | number | — | modules/Journal.lua, modules/SessionLog.lua | the Journal window / the log |
| `journal.range` | journal | Journal | — | string | — | modules/Journal.lua, modules/SessionLog.lua | the Journal window / the log |
| `journal.filter` | journal | Journal | — | string | — | modules/Journal.lua, modules/SessionLog.lua | the Journal window / the log |
| `trainers.showAll` | trainers | Trainers | — | bool | — | modules/TrainerPopup.lua | the trainer popup (a decision: which trainers) |
| `trainers.nameColor` | trainers | Trainers | Trainer popup | color | — | modules/TrainerPopup.lua | the trainer popup (name color) |
| `trainers.useClassColorName` | trainers | Trainers | Trainer popup | bool | — | modules/TrainerPopup.lua | the trainer popup (name color) |
| `trainers.nameColorFromSkin` | trainers | Trainers | Trainer popup | bool | — | modules/TrainerPopup.lua | the trainer popup (name color) |
| `waypoints.method` | trainers | Waypoints | — | string | — | modules/Waypoints.lua | a decision: where a waypoint goes |
| `waypoints.announce` | trainers | Waypoints | — | bool | — | modules/Waypoints.lua | a decision: where a waypoint goes |
| `waypoints.arrow` | trainers | Waypoints | Waypoint arrow | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowStyle` | trainers | Waypoints | Waypoint arrow | string | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowSkinColors` | trainers | Waypoints | Waypoint arrow | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFar` | trainers | Waypoints | Waypoint arrow | color | disabledIf | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowNear` | trainers | Waypoints | Waypoint arrow | color | disabledIf | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowScale` | trainers | Waypoints | Waypoint arrow | number | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFont` | trainers | Waypoints | Arrow text | string | disabledIf | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontSize` | trainers | Waypoints | Arrow text | number | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontColor` | trainers | Waypoints | Arrow text | color | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontClass` | trainers | Waypoints | Arrow text | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontFlags` | trainers | Waypoints | Arrow text | string | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontShadow` | trainers | Waypoints | Arrow text | bool | disabledIf | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontFromSkin` | trainers | Waypoints | Arrow text | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontColorFromSkin` | trainers | Waypoints | Arrow text | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowFontShadowFromSkin` | trainers | Waypoints | Arrow text | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowTextPosition` | trainers | Waypoints | Arrow text | string | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowShowLabel` | trainers | Waypoints | Arrow text | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowUnits` | trainers | Waypoints | Arrow text | string | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowX` | trainers | Waypoints | Arrow position | number | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowY` | trainers | Waypoints | Arrow position | number | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |
| `waypoints.arrowLock` | trainers | Waypoints | Arrow position | bool | — | modules/WaypointArrow.lua (LibKa0s-WaypointArrow-1.0) | the waypoint arrow |

## 1.4 Diagnosis: where a player gets lost

Each point gives the row, its tab, and the surface it actually changes. The IDs are referenced from
`02_PROPOSAL.md`.

### D-1. The LDB tooltip's inputs are spread over four pages

A player asking "how do I change the LDB tooltip?" has to visit:

| Page > Tab | Rows | Surface |
|---|---|---|
| Broker > **Tooltip** | `broker.tooltip.sections.*` (11 switches) | the LDB tooltip's sections |
| **Tooltips** > LDB tooltip | `tooltips.ldb.style`, `.width`, `.height`, `broker.tooltip.skin`, `tooltips.ldb.barWidth`, `.fontSize` | the LDB tooltip's renderer, frame size and Classic look |
| Bars > LDB tooltip | `surfaces.broker.*`, `bars.miniHeight`, `bars.brokerRowHeight` | the LDB tooltip's bars |
| Rows > (each block tab) | `broker.tooltip.hiddenSkills.*`, `hiddenStats.*` (the second eye) | rows hidden from the LDB tooltip |

Rows is a deliberate pairing of the window eye and the LDB eye (round 5, R5-13). Bars is one tab per
surface by ruling (GitHub issue #1). The two that are not rulings about the LDB tooltip are the split
between **Broker > Tooltip** and **Tooltips > LDB tooltip**. The second of those was a round-4 split
of frame from bars, and nobody ruled on keeping it apart from the Broker page.

### D-2. One decision's inputs on one page, its dependants hidden on another

`tooltips.ldb.style` (Tooltips > LDB tooltip) picks the renderer. Its Classic-only rows are dimmed
in place on the Tooltips page, while the Classic-only heights and the timer on **Bars > LDB tooltip**
(`bars.miniHeight`, `bars.brokerRowHeight`, `surfaces.broker.bars.timer`) are **hidden** by a
`shownWhen` on that other page's selector. In the Main window style, Bars > LDB tooltip has no *Size*
subsection, and nothing there tells the player that a dropdown on another page is the reason.

### D-3. Name collisions

- Page **Tooltips** beside the tab **Broker > Tooltip** and the tabs **Bars > Main window tooltip** and
  **Bars > LDB tooltip**. "Tooltip" names three different places.
- Page **Skills** (three skill-row switches) beside the **Skills** window, the **Skills** feed
  (Broker > Feed > Skills), **Layout > Window > Skills** and **Broker > Tooltip > Skills**. The page
  is named after a family it only partly concerns: its gathering hints act on the **Professions**
  window's rows (Skinning, Mining, Herbalism, Fishing).
- The Skills page's only tab is **General**. options-ui-§21 then needs the Master controls location
  written "the General page > Master controls". The strings say "General > Master controls"
  (`locales/enUS_Windows.lua:49`).

### D-4. Overloaded tabs

- **Layout > Blocks**: 83 drawn rows under 11 subsections (one per block), several screens long.
- **Layout > Window**: 38 rows, 2 shared and then one subsection per family window (6).
- A player setting up one window (say Skills) visits Layout > Window > Skills for its size, then
  scrolls Layout > Blocks for Weapon Skills and Other skills. Those are the same window's frame and
  its contents, on two tabs.

### D-5. Unheaded rows that are not a leading master switch (options-ui-§7)

- **Layout > Window**: `layout.blockGap` and `layout.openFrom` lead unheaded (two setting rows, two
  subjects: docked-block spacing and row clicks).
- **Alerts > Alerts**: six unheaded rows covering four subjects: rank cap (`alerts.cap`), weapon skills
  (`alerts.weapon`, `.weaponGap`, `.weaponMode`), currency cap (`alerts.currencyCap`) and the sound
  (`alerts.sound`). The *Skill ups* subsection follows them.
- **Trainers and Waypoints > Waypoints**: `waypoints.method` and `waypoints.announce` lead unheaded.
- **Trainers and Waypoints > Trainers**: `trainers.showAll` sits unheaded above *Trainer popup*,
  yet it changes the trainer popup (`modules/TrainerPopup.lua:89`). It belongs to the subject the
  heading names.

### D-6. A subsection restating its tab (options-ui-§7)

- *Waypoint arrow* under the **Waypoints** tab (`settings/Trainers.lua`, `ARROW`), stem "Waypoint".
- The Block order host tab draws a `Section` titled *Block order* under a tab labeled *Block order*
  (`settings/Layout.lua:256`), so the same label appears twice.

### D-7. Dependent rows on another tab with nothing saying where the parent is (options-ui-§21)

- **Alerts > Muted weapons** (16 rows, `alerts.weaponMuted.<key>`). Each row does nothing unless
  *Weapon skill alert* (Alerts > Alerts) is on. The tooltip reads "Never alert for this weapon,
  whatever its gap." and has no "Needs Weapon skill alert. (Alerts > Alerts)".
- `alerts.weaponMode` (*Weapons that alert*), on the same tab as its parent, does not say "Needs
  Weapon skill alert." either, although its siblings `weaponGap` and `skillUpScope` do.

### D-8. A row reaching more surfaces than its words say

- `layout.blockGap` (*Block spacing (px)*, "Space between two docked blocks.") is also read by the
  LDB tooltip's Main window style (`modules/BrokerPanel.lua:258`).
- `alerts.sound` (*Play a sound*, "…as each rank cap or weapon skill alert shows.") plays for every
  toast that is not a skill-up, which includes the currency cap toast (`modules/Alerts.lua:466-467`).
- `bars.tierColors` (*Rank tier colors*, Bars > Main window > Marks) also shades the trainer popup's
  rank headings (`modules/TrainerPopup.lua`, GitHub issue #4). Its tooltip already says so, so this
  needs no fix and is listed for completeness.

### D-9. Labels naming the wrong surface

`surfaces.detached.bars.markersWindow` and `surfaces.broker.bars.markersWindow` read *Thresholds in
the window* on the Bars > Detached windows and Bars > LDB tooltip tabs. On those tabs the bars belong
to a detached window or the LDB tooltip, not "the window". (Words only, reported as a side finding.)

### What is not confusing

- General is canonical: Master controls (composer, Sim mode beside Test mode), Skin, then Keybindings
  last (options-ui-§15, §20, skinning-§3).
- Bars: one tab per surface, with the subsection order of options-ui-§16 and *Link to Main window*
  plus its hint leading each linked tab unheaded (options-ui-§7, §14), and *Copy settings from* last.
- Rows: one host tab per block with rows (8, at the options-ui-§13 ceiling).
- Broker > Feed: one subsection per feed. The heading names the feed and the row says *Feed text*,
  so the one-visible-row subsections earn their headings (options-ui-§7, U-05c).
- Journal: three rows about one window. Its look stays on Bars > Journal by the issue #1 ruling.
