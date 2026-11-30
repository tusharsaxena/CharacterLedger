# #1 Per-surface looks: design (I1-D)

**Status:** design, ruled. The owner's rulings of 2026-11-29 and 2026-11-30 and the standards critic's items from both rechecks are folded in (see "Rulings"). R-open is closed by the ruling of 2026-11-30. The run decisions in "Rulings" stay open to the owner's veto.
**Ledger:** `docs/superpowers/plans/2026-11-29-open-issues.md`, step 5 (I1-D). Implementation is steps 6 to 8 (I1-S, I1-U, I1-C). This design **reorders them**: the consumers (I1-C) land before the settings UI (I1-U), so every commit is shippable (§7). The ledger's step order is the orchestrator's to update.
**Basis:** this design was chosen from two independent designs. The winner was the schema-driven mirror (whole-table switch, `kind` and `surface` as two separate axes). Three ideas were taken from the runner-up, the overlay angle:

- LDB rows that only the Main-window style draws are hidden, not dimmed (options-ui-§22).
- The migration compares against the default, not against whether a key is present.
- An explicit `ValidateSchema` = 0 test.

The runner-up's fourth idea, seeding a surface from main's look when it is unlinked, was **dropped by ruling Q4**. An explicit *Copy settings from* section on each non-main tab replaces it (§4.6, ruling C1 of 2026-11-30).

## 1. Goal and owner rulings

Today every bar in the addon reads one look, the flat `profile.bars` and `profile.icons` tables. #1 lets each surface have its own look.

Owner rulings (plan, scope table, row #1, and the rulings of 2026-11-29):

| # | Ruling | Where this design honors it |
|---|---|---|
| R1 | **Five surfaces.** Main window, detached windows (merged windows follow detached), row tooltip, broker (LDB) tooltip, Journal Alts mini bars. | §3 `Look.SURFACES`; §5 |
| R2 | Each non-main surface gets a link switch, **default on**. Labeled **Link to Main window** (D1, standard wording). | §2 `surfaces.<s>.linked`; §4.3 |
| R3 | A surface can override **Bar** (fill direction, texture, background, border), **Colors** (palette, mode), **Text** (row display, template/preset, anchor, font), and **Marks + Icons**, narrowed to what each surface draws (D3). | §2 look subset; §4.4 applies matrix |
| R4 | **Bars page, one tab per surface.** Tab 1 is main. Each other tab has its switch on top and its rows below, **disabled while the switch is on**. Today's five tabs become subsections (D2). | §4.1 |
| R5 | That surface's **existing height rows move into its tab**, both bar and line height (Q5). | §4.5; §2 no path moves |
| R6 (plan I1-D) | New paths only. No existing path moves unless a migration step is written. Resolution order is surface override, then main. | §2, §3 |
| R7 (round 2) | Detached windows have no height of their own. They use main's `bars.height` / `bars.rowHeight`. | §4.5 (Detached tab has no Size subsection) |
| R8 (Q3) | The Journal gets its own `bars.journalHeight`, migration step 20. | §2.3 |
| R9 (Q4, C1) | No seed on unlink. A conforming options-ui-§21 *Copy settings from* section per non-main tab: a source dropdown and a *Copy settings…* button (ruling C1, 2026-11-30). | §4.6 |

## 2. Schema

### 2.1 Surfaces

| Key | Surface | Today's style key | Notes |
|---|---|---|---|
| `main` | Main window | `row` (`modules/Window.lua:672`) | Stays at the existing `bars.*` and `icons.*` paths. |
| `detached` | Detached windows **and merged windows** | `compact` (`modules/Detached.lua:34` `D.STYLE`) | Merged windows lay rows through `NS.Detached.LayEntries` (`modules/Detached.lua:171`). They follow detached with no change to Groups.lua. |
| `rowTooltip` | Row tooltip | `tooltip` (`modules/RowTooltip.lua`) | |
| `broker` | LDB tooltip, both styles | `mini` (Classic, `modules/BrokerTooltip.lua`) and `row` (Main-window style, `modules/BrokerPanel.lua:282,312`) | The Main-window style currently shares main's look. Under the design it reads broker's look, which is identical while linked. |
| `journal` | Journal Alts mini bars and Alts currency bars | `mini` (`modules/Journal.lua:159,871`; `modules/AltsTrees.lua:44`) | Today it shares `mini` with the LDB Classic style. |

The trainer popup's rank-heading tints (`modules/TrainerPopup.lua:428`, `NS.BarStyle.TierColor`, issue #4) are **not a surface**. They follow **main** explicitly (§3).

### 2.2 New paths (no existing path moves)

`defaults/Profile.lua` remains the only place a default literal is written (savedvariables-§2). A local `LOOK_KEYS` list sits beside `bars`, and a local `deepCopy` builds each surface subtree from the main defaults. No new color literal is written, so the kit's `test_skin_values` sees nothing new.

```lua
-- bars look subset (sizes and markersTooltip excluded: they belong to each surface, not to the look)
local LOOK_KEYS = {
  -- Bar
  "fillDirection", "barTexture", "barAlpha", "barColor", "useClassColorBar", "barTextureFromSkin", "barColorFromSkin",
  "bgColor", "useClassColorBg", "bgColorFromSkin",
  "border", "borderStyle", "borderSize", "borderColor", "useClassColorBorder",
  "borderStyleFromSkin", "borderColorFromSkin",          -- borderStyleFromSkin stays false (FB-19 ruling) by copy
  -- Colors
  "colorMode", "colors",                                 -- colors = { fromSkin, primary, secondary, weapon, other, stats, bonusTemp, bonusPerm }
  -- Text
  "rowDisplay", "textTemplate", "textAnchor", "font", "fontSize", "fontColor", "useClassColorFont",
  "fontFlags", "fontShadow", "fontFromSkin", "fontColorFromSkin", "fontShadowFromSkin",
  -- Marks
  "tierColors", "markersWindow", "timer", "spark",
}
local function lookOf(src) local t = {} for _, k in ipairs(LOOK_KEYS) do t[k] = deepCopy(src[k]) end return t end

profile.bars.journalHeight = profile.bars.miniHeight   -- NEW (§2.3); miniHeight's default, read, never retyped
profile.surfaces = {
  detached   = { linked = true, bars = lookOf(profile.bars), icons = deepCopy(profile.icons) },
  rowTooltip = { linked = true, bars = lookOf(profile.bars) },
  broker     = { linked = true, bars = lookOf(profile.bars), icons = deepCopy(profile.icons) },
  journal    = { linked = true, bars = lookOf(profile.bars) },
}
```

| Path | Type | Default | Notes |
|---|---|---|---|
| `surfaces.<s>.linked` (4) | bool | `true` | The *Link to Main window* switch. Read `~= false` (savedvariables-§5), so a stored `false` is a choice. |
| `surfaces.<s>.bars.<k>` | per key | main's default (deep copy) | The subtree is complete, so the resolver never sees a hole. Rows exist only for the keys the applies matrix (§4.4) emits; a key with no row is never read by that surface and never written (§4.6). |
| `surfaces.<s>.icons.<k>` | per key | main's `icons.*` default | `detached` and `broker` only. These are the only surfaces that draw row icons. |
| `bars.journalHeight` | number | `profile.bars.miniHeight` (10 today) | §2.3. Its row's `min`/`max` are `miniHeight`'s, 3 and 16 (`settings/Tooltips.lua:76-77`), so migration step 20 never stores a value the slider cannot show. |

- **Sparseness comes from AceDB, not from closures.** AceDB strips values equal to their default at logout. A surface the player never touched stores nothing, and an override stores only the keys that differ. No row is closure-backed, so architecture-§5 (every row's path resolves against the defaults) holds and the page's Defaults can reset every row. The runner-up's literal sparse overlay was rejected (see "Standards check").
- **Skin companions.** Every `*FromSkin` companion is copied as `true`, except `borderStyleFromSkin=false` (skinning-§6/§9, FB-19). Nothing is stored, so no `Skin.ResetToSkin` step is needed.
- **Aliasing guard.** The copy must be deep. A shallow copy would share `colors` and the color tables between main's defaults and a surface's, and AceDB would then write into both. Test (a) covers this.
- **A surface's defaults are the addon's defaults, not main's current look.** With no seed (Q4), a player who unlinks a surface sees it drawn at the addon defaults for every key they had customized on main. The *Copy settings from* section (§4.6) is how they carry main's look over. One case is visible even for a player who customized nothing: a profile stored before schema 12 carries `icons.borderColorFromRow = true` (step 12, `iconRowColorKept`), while the surface default is `false`. Unlinking Detached or LDB on such a profile changes the icon borders from the row's color to the skin's icon border. Smoke case 12 (§10) pins it; *Copy settings…* from Bars > Main window restores it.

### 2.3 Schema version bump: 19 to 20, `journalHeightSplit` (I1-S claims 20)

The Journal is its own surface, but today it borrows `bars.miniHeight` with the LDB Classic tooltip. Q3 gives the Journal `bars.journalHeight`, so `miniHeight` stays the LDB tooltip's. This is a **copy**, not a move, so `miniHeight` keeps its meaning. `NS.SCHEMA_VERSION` is 19 today (`core/Database.lua:6`); I1-S claims **20**.

`core/Database.lua`, in the windowsSplit pattern (`core/Database.lua:173`), run per profile:

```lua
--- 19 -> 20 (#1, I1-S): the Journal's Alts bars get their own height. A stored miniHeight other than its
--- default was the player's choice for both surfaces, so it is copied to journalHeight. The guard compares
--- to the DEFAULT, never to presence: a stored journalHeight equal to the default is no choice.
local function journalHeightSplit(_, profile)
    if type(profile) ~= "table" then return end
    local bars = rawget(profile, "bars"); if type(bars) ~= "table" then return end
    local D = NS.defaults.profile.bars
    local own = rawget(bars, "journalHeight")
    if own ~= nil and own ~= D.journalHeight then return end            -- a stored choice wins
    local mini = rawget(bars, "miniHeight")
    if type(mini) == "number" and mini ~= D.miniHeight then bars.journalHeight = mini end
end
-- STEPS: { to = 20, run = journalHeightSplit, perProfile = true }
NS.SCHEMA_VERSION = 20
```

- The step is idempotent. A fresh profile passes through it, and non-active stored profiles are reached because it runs per profile.
- Both literals are read from `NS.defaults.profile.bars`, never typed out again.
- `docs/schema.md`: add the `surfaces` shape, `bars.journalHeight`, the surfaces subtree under "Skin companions", a Migrations row for 20 (`journalHeightSplit`, per profile), and correct line 128's comment (`miniHeight: the journal's too` becomes the LDB tooltip's alone, `journalHeight` the Journal's). A "Writers" note: the *Copy settings from* act (§4.6) writes through `NS.SetByPath`. The two session-only pickers per surface (`surfaces.<s>.bars.textPreset`, `surfaces.<s>.copyFrom`) are not stored and are not in the defaults.

## 3. Resolver

There is **one resolver**, `NS.Look`, about 30 lines in `modules/BarStyle.lua` (168 lines today). No new file and no change to the TOC or xml load order. Every consumer reads its look through it.

```lua
NS.Look = {}
local Look = NS.Look
Look.SURFACES     = { "main", "detached", "rowTooltip", "broker", "journal" }
Look.KIND_SURFACE = { row = "main", compact = "detached", tooltip = "rowTooltip", mini = "broker" }

local function prof() return (NS.db and NS.db.profile) or NS.defaults.profile end

--- true for "main", nil or an unknown surface; else the surface's switch (`~= false`).
function Look.Linked(s)
    if s == nil or s == "main" then return true end
    local all = prof().surfaces
    local t = type(all) == "table" and all[s]
    return not (type(t) == "table" and t.linked == false)
end
--- the look table the surface draws with: main's while linked, the surface's own otherwise.
function Look.Bars(s)  if Look.Linked(s) then return prof().bars end  return prof().surfaces[s].bars end
function Look.Icons(s)
    local own = not Look.Linked(s) and prof().surfaces[s].icons
    return own or prof().icons            -- rowTooltip/journal have no icons subtree: main's
end
```

**Resolution order.** Each surface `s` resolves as follows:

1. If `surfaces.<s>.linked ~= false`, the look comes from `bars.*` / `icons.*` (main).
2. Otherwise it comes from `surfaces.<s>.bars.*` / `surfaces.<s>.icons.*`.

The pick is a whole-table pick, never a per-key merge. AceDB defaults make the surface table complete, so one switch selects exactly one source. Sizes and `bars.markersTooltip` never go through the switch. They are always read from `profile.bars`.

**Two axes.** `kind` (`row | compact | tooltip | mini`) decides geometry: the height and `showText`. `surface` decides the look table. Each function below defaults `surface` to `Look.KIND_SURFACE[kind]` (or `"main"` where there is no kind), so a caller that is not yet updated behaves as it does today. That is what keeps I1-S behavior-neutral.

| Function | New signature | Look from | Height from |
|---|---|---|---|
| `BS.Resolve` | `(kind, surface)` | `Look.Bars(surface)`; its `segmented` is `BS.TierColors(surface)` | the height table below |
| `BS.Opts` | `(kind, surface)` | same | same |
| `BS.ShowMarkers` | `(kind, surface)` | `rowTooltip`: `bars.markersTooltip` (always, whatever the switch says). Others: `Look.Bars(s).markersWindow` | none |
| `BS.Swatch` | `(key, token, classKey, surface)` | `Look.Bars(surface)` | none |
| `BS.PlayerColor` | `(key, token, surface)` | `Look.Bars(surface)` | none |
| `BS.TierColors` | `(surface)` | `Look.Bars(surface).tierColors` and `.colorMode` | none |
| `BS.TierColor` | `(category, tier, surface)` | `BS.TierColors(surface)`, then `BS.PlayerColor(category, token, surface)` | none |
| `BS.TooltipRowHeight` | `(kind)`, unchanged | none | unchanged |

The local `playerSlot`, `swatchSlot`, `border(p)` and `font(p)` take the resolved look table `p` (`border` passes `p` on to `swatchSlot`), so `Resolve` threads one table through them and never reads `profileBars()` for a look key. `profileBars()` stays for the heights alone.

**The trainer popup follows main.** `modules/TrainerPopup.lua:428` becomes `NS.BarStyle.TierColor(cat.category or "other", tierOf(state.key, h.cap), "main")`. The `"main"` is explicit, not the default, so a later change to the default cannot move the popup onto a surface. Test (c) pins it with main and a surface set to opposite values.

Height table (always `profile.bars`):

| Surface / kind | Bar height | Line height |
|---|---|---|
| main `row`, detached `compact`, broker `row` (Main-window style) | `height` | `rowHeight` |
| rowTooltip `tooltip` | `tooltipHeight` | `tooltipRowHeight` |
| broker `mini` (Classic) | `miniHeight` | `brokerRowHeight` |
| journal `mini` | `journalHeight` | none |

`HEIGHT_KEY` gains a surface-aware branch: `kind == "mini" and surface == "journal"` reads `journalHeight`. Every other pair is today's `HEIGHT_KEY[kind]`.

**Caching and live refresh.** Nothing is cached. The resolver costs two table lookups per read and returns live AceDB tables, so a profile switch, a reset or a skin change is picked up on the next read. Refresh uses the existing buses with no new message:

- Every look row's `onChange` is `NS.ApplyLook`, which sends one `LAYOUT_CHANGED`, coalesced in bulk.
- Blocks relayout restyles the main, detached and merged rows. `R.Acquire` re-applies `Resolve(kind, surface)`.
- `J.Refresh` restyles the Journal (`Journal.lua:159` drawMiniBar).
- The row tooltip re-resolves on each show (`RowTooltip.lua:304`).
- Any write on the LDB tab closes the open LDB tooltip through the shared seam `NS.ClosesLdb` (§4.7), and the next hover redraws it.

## 4. Settings UI (Bars page)

### 4.1 Tabs (D2: surface tabs)

`group` becomes the surface label, so the existing tab strip (one tab per `group`, `RenderTabbedSchema`) draws five tabs in this order:

| Tab | Locale key (existing) | Content |
|---|---|---|
| Main window | `L["Main window"]` (enUS:823) | Size (`bars.height`, `bars.rowHeight`, first, as today), then today's Bars rows at today's paths |
| Detached windows | `L["Detached windows"]` (enUS:766) | switch, hint, detached mirror, *Copy settings from* |
| Main window tooltip | `L["Main window tooltip"]` (enUS:729) | switch, hint, Size, rowTooltip mirror, `bars.markersTooltip`, *Copy settings from* |
| LDB tooltip | `L["LDB tooltip"]` (enUS:730) | switch, hint, Size (Classic only), broker mirror, *Copy settings from* |
| Journal | `L["Journal"]` (enUS:623) | switch, hint, journal mirror with the Journal height and Spark in Fill, *Copy settings from* |

These are the names the Tooltips and Layout pages already use (options-ui-§14, one vocabulary). Five tabs is within the eight-tab SHOULD (options-ui-§13).

Today's five tabs (Bar, Colors, Text, Marks, Icons) become **subsections** inside each surface tab. options-ui-§7 requires a tab that covers several subjects to carry subsection headings. A surface omits the subsections it does not draw (§4.4). The order is:

1. Size (`L["Size"]`, existing): main and the two tooltips only.
2. Fill
3. Content
4. Font
5. Background
6. Bar border (new key)
7. Colors (Color mode merged into the palette; the subsection takes the existing `L["Colors"]` key)
8. Marks
9. Icon
10. Icon border (new key)
11. Copy settings from (new key, options-ui-§21): non-main tabs only, last on the tab (§4.6)

**Why this order (options-ui-§16, U-10a against U-10b).** The two SHOULDs disagree. U-10a orders a dedicated *Bar* tab as Fill, Background, Border. U-10b orders a styled tab as Size, Fill, Font, Background, Border, then effects, and U-10d puts content toggles in a subsection before Font. **U-10b wins** because the flattening removes the dedicated Bar tab that U-10a describes: each surface tab is now one styled tab holding bar, text and icon rows, which is exactly U-10b's case. Content goes before Font (U-10d). U-10b names no slot for a palette, so Colors goes after the border and before the effects. Marks (spark, timer, tier shades, thresholds) take the effects slot. Icon and Icon border close the tab, being a second styled object on the same row.

"Border" becomes "Bar border" and "Icon border", because two subsections with the same heading in one tab read as one subject. Marks keeps its own subsection so its rows do not sit under the Font heading.

**options-ui-§7, one-row subsections.** The Journal draws one height (no line height), so a Journal *Size* subsection would hold one row. Its heading would say nothing the row's label (*Bar height (px)*) does not, so per U-05c the row **merges into Fill**, appended after the composed bar block and fill direction. options-ui-§16 allows a host to append rows of the same kind after a mandated block. The Journal tab therefore has no Size subsection.

The Journal's *Marks* would also hold one row. Its bars get only `{ value, max, color }` (`drawMiniBar`, `modules/Journal.lua:158-162`): no `segments`, so no rank tiers; no markers (`Journal.lua:924` says so); no bonus. Of the four marks only *Spark* is drawn, so *Rank tier colors*, *Thresholds in the window* and *Expiry timer* are not generated on the Journal tab (§4.4). The lone *Spark* row **merges into Fill** too (U-05c: a *Marks* heading over one *Spark* row says nothing the label does not), after *Bar height (px)*: a spark is the fill's own end, the same kind of row that options-ui-§16 lets a host append after the bar block. The Journal Colors subsection holds Color mode, *Use the skin's colors* and the five category swatches (the two bonus swatches are not generated, §4.4); the other surfaces' Colors hold Color mode, the skin toggle and all seven swatches. No other one-row subsection is left: the Main window tooltip's Marks holds *Rank tier colors*, *Spark* and *Thresholds in the row tooltip*, and each *Copy settings from* holds the source picker and the act.

**Copy settings from goes last.** It is an act on the whole tab, not a styled object, so it sits after Icon border (or after the tab's last look subsection), which is where options-ui-§7 puts a tab's act. Its heading is declared by a row (the source picker, §4.6), so it is not a builder-drawn heading over an act (U-05e).

**No orphan heading.** A heading is drawn only when a *drawn* row's `subgroup` changes. `shownWhen` drops rows before the flow engine walks them (LibKa0s OptionsSwitch `switchedRows`), so a subsection whose rows are all hidden draws no heading. Two cases depend on this, and test (e) pins both. On the LDB tab under *Classic*, Content, Font, Icon and Icon border draw no heading. Under *Main window* style, Size draws no heading, because both of its rows are Classic-only.

**options-ui-§7, a subsection never restates its tab.** No subsection label shares a stem with its tab's label. Test (e) compares stems, not whole strings: it lowercases both labels, splits them into words, drops a trailing "s", and asserts the two sets are disjoint. That is the rule's "stems included". The case would fail on, say, a *Windows* subsection under *Detached windows*, or a *Tooltip* subsection under *LDB tooltip*.

### 4.2 One builder

`settings/Bars.lua` (222 lines) turns its body into `lookRows(spec)`. The spec is:

- `surface`
- `prefix`, which is `"bars."` or `"surfaces.<s>.bars."`
- `iconPrefix`, which is `"icons."` or `"surfaces.<s>.icons."`
- `D`, the defaults table: `P` or `NS.defaults.profile.surfaces[s].bars` (and `DI` for icons)
- `group`
- `applies`, the applies matrix row for the surface

The existing `px`, `fromSkin`, `swatch` and `mark` helpers, and the `H.BarGroup`, `H.ColorPair`, `H.BorderGroup`, `H.FontGroup` and `NS.TemplateRows` calls, are reused with the prefix and `D` substituted. That is composition, not typed-out copies, so anti-pattern #73 is not hit. Paths that are hardcoded today become prefix-relative: the `icons.size`/`zoom` `disabledIf` closures (`NS.GetSetting(iconPrefix .. "show") == false`), the `fromSkin(...)` extras and the `icons.borderColorFromRow` extra. `TemplateRows` gets `presetPath = prefix .. "textPreset"`. It is session-only per path, so the preset choice is independent per surface.

Main is `lookRows{ surface = "main", prefix = "bars.", iconPrefix = "icons.", D = P, group = L["Main window"], applies = ALL }`, preceded by main's Size rows. Each other surface is the same call, plus its switch row and hint first, its Size rows, and its *Copy settings from* rows last (the source picker row, with the act drawn by the page's `afterSubgroup` hook, §4.6).

**Pre-existing, kept as is (F7).** Today `bars.fillDirection` is declared ahead of the composed bar block under Fill (`settings/Bars.lua:46`). options-ui-§16 says mandated rows come first and appended rows go after. The builder keeps today's order and does not fix it silently. File it as an issue.

### 4.3 The switch and the hint (D1: standard wording)

The switch is the first row of each non-main tab and has no heading. options-ui-§7 U-05b allows a leading master switch to sit unheaded.

```lua
{ path = "surfaces.<s>.linked", page = "bars", group = <tab>, type = "bool", solo = true, default = true,
  label = L["Link to Main window"],
  desc  = L["Draw this tab's bars with the look set on Bars > Main window. While this is on, the dimmed rows below are not read."],
  onChange = NS.ApplyLook }   -- the broker's is wrapped by NS.ClosesLdb (§4.7)
```

The description names no exception list, so it is true on every tab: the rows that are always read (Size, `bars.journalHeight`, `bars.markersTooltip`, §4.4) are the ones never dimmed. The earlier "except the heights" was untrue on the Main window tooltip tab, where *Thresholds in the row tooltip* is read too.

The switch itself is never gated. Unticking it **does not seed**: the surface draws from its own stored values, which default to the addon defaults (§2.2).

**The hint (ruling H1, 2026-11-30).** While linked, the tab carries the standard's canonical hint (options-ui-§14, U-08c), as a `type = "note"` row **unheaded, directly under the switch**:

```lua
{ type = "note", page = "bars", group = <tab>, text = L["Linked to Main window. Untick Link to Main window above to give this tab its own look."],
  shownWhen = { path = "surfaces.<s>.linked", equals = true } }
```

One locale key serves all four tabs. The noun is **this tab** on every tab, so every hint keeps U-08c's canonical shape, "Linked to <Source>. Untick Link to <Source> above to give this <noun> its own look.", with no plural form and no per-tab wording.

options-ui-§7 U-05b ("it is the only row that may" sit unheaded) is read as governing **setting** rows only. A note has no path or value, /list and both reset walks skip it (LibKa0s OptionsFlow, the `note` field), and it belongs to the switch's block. The owner ruled that reading on 2026-11-30, and the upstream clarification is filed as [tusharsaxena/WowAddonStandards#29](https://github.com/tusharsaxena/WowAddonStandards/issues/29). No Documented deviation row is written (§8).

The switch is the hint's `shownWhen` selector and is drawn on the same tab, so the library watches it. A widget write to the switch dims or lifts the tab's predicates in place (options-ui-§11, the widget's own `O.RefreshScalars`), and the page re-renders once, on the next frame, which drops or adds the hint. A write through `NS.SetByPath` (`S.Set`, `settings/Schema.lua:212`) runs neither, so the tests drive the switch widget's `OnValueChanged` (§6 (e)).

**§21 location strings.** Every string the settings draw that names a place follows options-ui-§21: `<Page> > <Tab>[ > <Subsection>]`, with every control quoted by its exact label. Where the target is on the same tab, the string names no location (§21, *Dependent rows*). The mirrored rows sit on the same tab as the rows they name, so their descriptions drop today's parenthesized tab names instead of retargeting them:

| Today (enUS) | Becomes |
|---|---|
| "The fill color while Color mode (Colors) is Flat. ..." (`enUS.lua:463`, `Bars.lua:57`) | "The fill color while Color mode is Flat. ..." |
| "... or one flat color (Bar > Fill)." (`enUS.lua:475`, `Bars.lua:91`) | "... or one flat color (Bar color)." |
| "... Works only while Color mode (Colors) is By category." (`enUS.lua:533`, `Bars.lua:167`) | "... Works only while Color mode is By category." (and see the `tierColors` split in §4.5) |

Every **new** string that names another tab or page uses the form. The full list (test (e) S7a/S7b asserts each enUS text):

| String | Where it is drawn | Text (enUS) |
|---|---|---|
| Switch description | every non-main tab | "Draw this tab's bars with the look set on Bars > Main window. While this is on, the dimmed rows below are not read." |
| Hint | every non-main tab | "Linked to Main window. Untick Link to Main window above to give this tab its own look." (same-tab control, no location) |
| `markersWindow` description, main | Bars > Main window > Marks | "A stat's marks (the hit cap, the resist cap, crit immunity) on its bar in the main window, and on the bars of every tab linked to it: Bars > Detached windows and Bars > LDB tooltip." |
| Tooltips Defaults tooltip | Tooltips page | "Restore every Tooltips setting on this profile to its default. The tooltips' bar and row heights are set on Bars > Main window tooltip and Bars > LDB tooltip." |
| Source picker entries | each *Copy settings from* | "Bars > Main window", "Bars > Detached windows", "Bars > Main window tooltip", "Bars > LDB tooltip", "Bars > Journal" (built as `L["Bars"] .. " > " .. <tab label>`, the tab's own locale key) |
| Copy tooltip | each *Copy settings…* | generated per tab (§4.6); its location strings are built as above |
| Copy popup | the confirm | "Copy settings from %s onto %s? This replaces the copied settings there." with the two location strings (§4.6) |
| LDB Copy tooltip, Classic note | Bars > LDB tooltip | "Copied even while hidden under Tooltips > LDB tooltip > Tooltip style Classic: %s." |

Code comments that name retired tabs are swept in the same slice, so a reader is not sent to a tab that no longer exists: `modules/BarStyle.lua:111,119`, `modules/Rows.lua:123,246`, `modules/RowTooltip.lua:203,318`, `core/Database.lua:144` and `core/SkinSetup.lua:44`. §21 binds drawn strings, but the rename grep it mandates covers `core/`, `modules/`, `locales/` and `settings/`. **Grep gates** (slice S7a, again at S7b and S7c, and at S8 widened to `docs/*.md` outside the frozen bundles):

```sh
# 1. retired tab names
git grep -nE '\((Colors|Marks|Icons|Text)\)|Bars > (Bar|Colors|Text|Marks|Icons)\b|\bBar > Fill\b' -- core modules locales settings
# 2. informal names for a tab or page, in every enUS line the change adds or edits
git diff -U0 master -- locales/enUS.lua | grep -E '^\+L\[' \
  | grep -nE "\b(Main window|Detached windows|Main window tooltip|LDB tooltip|Journal|Bars|Tooltips)('s| tab\b| page\b)|\b(the|that|on) (Bars|Tooltips) page\b"
```

Both must print nothing. Gate 2 catches "the Main window tab", "the Main window's look", "on the Bars page" and "the Journal's", the forms the first draft used; it does not trip on the canonical *Link to Main window* / *Linked to Main window*, the LDB style value *Main window style*, or a `Bars > Main window` location. The strings built in code (picker entries, the Copy tooltip, the popup) are not in `locales/`, so test (e) asserts their generated text instead. The other locale files hold no such key today (`grep -l` finds only `locales/enUS.lua`).

### 4.4 Disabled while linked

After generation, a `gate(rows, linkPath)` pass wraps each mirror row's `disabledIf`. Its non-function arm mirrors the library's `readKey` (`libs/LibKa0s/OptionsWidgets.lua:407-410`) with an explicit if/else, because an `a and b or c` form falls through to the settings path whenever the row's own `get` answers `false`:

```lua
local function gate(rows, linkPath)
    for _, r in ipairs(rows) do
        local prior = r.disabledIf
        r.disabledIf = function(row)
            if NS.GetSetting(linkPath) ~= false then return true end
            if prior == nil then return false end
            if type(prior) == "function" then
                local ok, v = pcall(prior, row)
                return (ok and v) and true or false
            end
            local v
            if row.path == nil and type(row.get) == "function" then
                v = row.get(prior)                -- a path-less composed row reads its own record (library readKey)
            else
                v = NS.GetSetting(prior)
            end
            return v and true or false
        end
    end
    return rows
end
```

- `prior` reproduces both of the library's forms, so the composer's `fromSkin` dims and the `icons.show` dims are kept. Test (e) pins that a `fromSkin` companion still dims its picker when unlinked. It also pins a **falsy prior**: a path-less row whose `get(prior)` answers `false` while `NS.GetSetting(prior)` answers `true` stays enabled. And it pins a **function prior**: the composer's own pickers carry function predicates (`OptionsCompose.lua:531`), so a row whose prior is a function that answers true stays dimmed when unlinked, and one that answers false (or raises) is enabled.
- The library re-checks predicates after every **widget** write (OptionsWidgets minor 16, `O.RefreshScalars`, options-ui-§11). Ticking or unticking the switch dims or lifts the whole tab in place. `NS.SetByPath` alone runs no refresher, so a `/cl set` does not repaint an open page (pre-existing, every page).
- **Never gated:** the switch, the hint, the Size rows, `bars.journalHeight`, `bars.markersTooltip` and the *Copy settings from* source picker (and its act). The first five belong to the surface and are always read; the copy works while linked (§4.6).

**F1: the swatch and its class-color companion are dimmed too.** While linked, nothing in the surface's look is read: main's swatch, companion and alpha draw instead. anti-pattern #74 forbids dimming a color row *whose class-color companion is on*, because the swatch's alpha is still read. It names "the surface drawn by someone else" as the case that is **not** the anti-pattern and MAY be dimmed (options-ui-§17, §22; v2.122.0). The link switch is that case. §22's "never for its class-color companion" covers the companion under the class-color condition, and this condition is a different one.

*Verified against the library.* The OptionsCompose comment "NO `disabledIf`, on either row, ever" (`libs/LibKa0s/OptionsCompose.lua:353`) is a statement about what the **composer emits** for the pair under CLASS_COLOR_NOTE's condition, the class color on and the alpha still read. Nothing in the library inspects or strips a `disabledIf` a host sets after composition. `isDisabled` (`OptionsWidgets.lua:435-443`) honors any row's predicate, and no kit suite audits `disabledIf` on `classColorSource` rows. The library's own `WaypointArrowSettings.lua:411` dims color rows on a wholly-unread condition. So a post-composition `disabledIf` is the conforming mechanism, and no other is needed.

**Applies matrix.** It follows what each consumer actually draws. Rows a surface does not draw are not generated (options-ui-§16/§22, D3):

| Surface | Bar (Fill, Background, Bar border) | Colors | Content: Rows show | Content: template, anchor; Font | Marks | Icons |
|---|---|---|---|---|---|---|
| detached | yes | all seven swatches | yes | yes | tier, thresholds (`markersWindow`), timer, spark | yes |
| broker | yes | all seven swatches | yes | yes, **Main-window style only** | tier, thresholds, spark; timer **Main-window style only** | yes, **Main-window style only** |
| rowTooltip | yes | all seven swatches | no (one bar, no lines) | no (`showText=false`) | tier, spark, plus the ungated `bars.markersTooltip`; **no timer** | no |
| journal | yes | the five category swatches; **no bonus swatches** | no | no (`showText=false`) | spark only, **merged into Fill** (§4.1); no tier, thresholds or timer | no |

Each omission was checked against the code (recheck of 2026-11-30):

- **Journal.** `drawMiniBar` (`modules/Journal.lua:158-162`) passes only `{ value, max, color }`. No `segments` means `W.BarCompute` draws no rank tiers, so *Rank tier colors* is inert. No markers (`Journal.lua:924`), so *Thresholds in the window* is inert. No bonus, so *Temporary bonus* and *Permanent bonus* are inert, and no timer. Only *Spark* is drawn. The AltsTrees currency bars (`AltsTrees.lua:33,44`) go through the same `J.CellBar`.
- **Main window tooltip.** `placeBar` (`modules/RowTooltip.lua:313-322`) takes `R.SkillValues`' first return only and drops `expires`, and never calls `SetTimer`, so *Expiry timer* is inert. The bonus is drawn (`SkillValues` carries `bonus`), so both bonus swatches stay.
- **LDB tooltip.** `modules/BrokerTooltip.lua` never calls `SetTimer`; only the Main-window style's `NS.Rows` rows do (`Rows.lua:358`). So *Expiry timer* carries `shownWhen = { path = "tooltips.ldb.style", equals = "window" }` like the other Main-window-only rows. Thresholds stay for both styles: the Classic stat bars carry `R.StatValues`' `markers`, read through `BS.ShowMarkers("mini")`. The bonus swatches stay: the Classic skill bars carry `bonus`.

The LDB rows that only the Main-window style draws carry `shownWhen = { path = "tooltips.ldb.style", equals = "window" }`. They are **hidden** under Classic, not dimmed (options-ui-§22, "hidden is not disabled"). The existing `onlyIn` dims on the Tooltips page are a pre-existing §22 finding and out of scope (F6).

**The LDB *Custom text* box (ruling L1, 2026-11-30; a Documented deviation).** The broker's template comes from `NS.TemplateRows`, whose box row already carries `shownWhen = { path = presetPath, equals = NS.CUSTOM_PRESET }` (`settings/OptionsSetup.lua:110-112`). D3 would also want `tooltips.ldb.style == "window"` on it, but LibKa0s `shownWhen` has the single form and `any` (OR) only (`libs/LibKa0s/OptionsSwitch.lua:40-60`), no AND. The box therefore **keeps the preset condition alone**: it is shown while the LDB tab's preset picker reads Custom. The picker itself is a Main-window-only row and is hidden under Classic, so the box can show under Classic only when the session's choice or the stored template already reads Custom; there it is inert. The builder does not hand-roll an AND (a host predicate that re-renders would break §22's "MUST NOT hand-roll it"). S7b writes this row to `docs/ARCHITECTURE.md` -> `## Documented deviations`:

`| options-ui-§16, options-ui-§22 | On Bars > LDB tooltip, the template's *Custom text* box is shown while its preset picker reads Custom, under either Tooltip style; under Classic it is an inert row (the Classic style draws no text). | The box needs two conditions (preset is Custom AND Tooltip style is Main window), and LibKa0s `shownWhen` has no AND form: only the single form and `any` (OptionsSwitch.lua). Hand-rolling the AND is what §22 forbids. | 2026-11-30 (owner ruling L1, #1 surface looks) | tusharsaxena/LibKa0s#125 lands (a `shownWhen` AND form); then the box gets both clauses and the row is removed |`

Test (e) S7b pins the state as ruled: under Classic with the template stored as a non-preset string, the box is drawn; under Main window style it is drawn; with a preset template it is hidden under both.

**`shownWhen` on another page's selector.** `tooltips.ldb.style` is drawn on the Tooltips page, so the Bars page does not watch it: the library installs a watcher only for a selector row the render drew (`OptionsSwitch.lua` `watchSelector`). The Bars page still picks up a change made on the Tooltips page. Every widget write runs `O.RefreshScalars()` (`OptionsWidgets.lua:470-473`), which marks every hidden rendered page dirty (`Options.lua` `refreshCtx`). The Bars page then re-renders on its next OnShow, and `switchedRows` re-evaluates. options-ui-§22 forbids hand-rolling this ("re-rendering from its own onChange"), so **the host adds no code**. Test (e) pins the path. A `/cl set tooltips.ldb.style` from chat does not run the refreshers. That is pre-existing for every page and out of scope.

### 4.5 Height rows' new homes (R5, Q5)

No path changes. Only the `page` key moves from `"tooltips"` to `"bars"`. Re-stamping a row is no migration (options-ui-§14).

| Path | From | To | Gate |
|---|---|---|---|
| `bars.height`, `bars.rowHeight` | Bars > Bar > Size | Bars > Main window > Size (first, as today) | never by a switch |
| `bars.tooltipHeight` | Tooltips > Main window tooltip | Bars > Main window tooltip > Size | never by the switch |
| `bars.tooltipRowHeight` | Tooltips > Main window tooltip | Bars > Main window tooltip > Size | never by the switch |
| `bars.miniHeight` | Tooltips > LDB tooltip | Bars > LDB tooltip > Size | `shownWhen` `tooltips.ldb.style == "classic"` (it is the Classic bar's alone now), plus `NS.ClosesLdb` |
| `bars.brokerRowHeight` | Tooltips > LDB tooltip | Bars > LDB tooltip > Size | as above (today an `onlyIn` dim; hidden is §22's form) |
| `bars.journalHeight` (new) | none | Bars > Journal > Fill (U-05c merge, §4.1) | never |
| `bars.markersTooltip` | Bars > Marks | Bars > Main window tooltip > Marks | never. It keeps today's default: on in the tooltip, off in the window. |

Detached has no Size subsection (R7). Under the LDB Main-window style, the LDB bars use main's `height`/`rowHeight` and the Tooltips page's `tooltips.ldb.height`, so the LDB Size subsection is empty and draws no heading (§4.1).

The Bars page Defaults stays page-wide (options-ui-§13). It now covers all five tabs, every `linked` and the moved rows. Its tooltip is rewritten to say so: "Restore every Bars setting on this profile to its default: every tab's look, each Link to Main window, and the heights." The Tooltips page Defaults tooltip is rewritten in the same change, because its set shrank (options-ui-§14): "Restore every Tooltips setting on this profile to its default. The tooltips' bar and row heights are set on Bars > Main window tooltip and Bars > LDB tooltip." (§21 location strings, §4.3) The Tooltips tabs keep at least two rows each (§13): Main window tooltip keeps *Bar width (px)* and *Font size*, and LDB tooltip keeps six. Rewrite the Tooltips page header comment (`settings/Tooltips.lua:1-17`), which still lists the heights and says "the fill, background, border and colors still follow the Bars page".

**Locales (enUS, US spelling, sentence case):**

- `Link to Main window`; its description (§4.3, one key for all four tabs); the hint (one key, "this tab", §4.3).
- `Copy settings from` (the subsection), `Source tab` and its description, `Copy settings…`, the Copy tooltip's pieces, the popup text and its *Copy* button (*Cancel* is the client's `CANCEL`) (§4.6). The combat refusal reuses the existing `L["Not available in combat."]` (`enUS.lua:869`).
- `Bar border`, `Icon border`.
- `bars.journalHeight`: *Bar height (px)*, "Height of the Alts bars in the Journal window." The reworded `bars.miniHeight` description: "Height of the bars in the LDB (broker) tooltip, Classic style." (it no longer says "and in the Journal's Alts tab").
- Descriptions that become untrue once surfaces exist, each split into a main key and a mirror key where the two differ:

| Row | Today | Main window tab | Mirror tabs |
|---|---|---|---|
| `tierColors` (`settings/Bars.lua:166-167`) | "... The trainer popup's rank headings take the same shades. Works only while Color mode (Colors) is By category." | keeps the popup sentence (the popup follows main, §3); "(Colors)" dropped | drops the popup sentence, which is false on a mirror: "Draw a profession's bar to 300 whatever its cap, its fill split by rank tier: Apprentice to 75 in its category's color, then Journeyman, Expert and Artisan each a shade darker. Works only while Color mode is By category." |
| `markersWindow` (`settings/Bars.lua:169-170`) | "... on its bar in the main window, the detached and merged windows, the LDB tooltip and the journal." (the Journal draws no markers) | "A stat's marks (the hit cap, the resist cap, crit immunity) on its bar in the main window, and on the bars of every tab linked to it: Bars > Detached windows and Bars > LDB tooltip." | "A stat's marks (the hit cap, the resist cap, crit immunity) on this tab's bars." (detached and broker only; the Journal has no such row, §4.4) |
| `markersTooltip` | "... on the bar and as lines in the tooltip shown when you hover a row." | n/a (moves to Bars > Main window tooltip > Marks) | text unchanged: still true |
| Link switch | (new) "except the heights" in the first draft | n/a | "Draw this tab's bars with the look set on Bars > Main window. While this is on, the dimmed rows below are not read." (§4.3) |

- Any other main-row description that names surfaces is made surface-neutral the same way; S7b greps the Bars rows' descriptions for "window", "tooltip" and "journal" and the slice summary lists each hit with its verdict.
- The three §21 rewrites in §4.3, and the new location strings in §4.3's second table.

Retired keys are removed, because `test_locale` fails on keys nothing reads.

### 4.6 Copy settings from (Q4, ruling C1)

Each non-main tab ends with a conforming options-ui-§21 **Copy settings from** subsection (ruling C1, 2026-11-30; it replaces the first draft's lone *Copy from Main window…* button, which had no such section). It holds two things:

1. **The source picker**, a schema row:

   ```lua
   { path = "surfaces.<s>.copyFrom", page = "bars", group = <tab>, subgroup = L["Copy settings from"],
     type = "string", sessionOnly = true, default = "main",
     values = <every surface but s, "main" first, each as { value = <key>, text = L["Bars"] .. " > " .. <tab label> }>,
     get = function() return copyFrom[s] or "main" end,
     set = function(v) copyFrom[s] = v end,           -- a file-local, session-only choice
     label = L["Source tab"], desc = L["The tab whose settings Copy settings… brings onto this one."],
     onChange = function() end }
   ```

   It is `sessionOnly` with its own get/set, the shape the template preset picker already uses (`settings/OptionsSetup.lua:77-100`), so nothing is stored, the library's `resolvesInDefaults` skips it (`libs/LibKa0s/Schema.lua:233-236`), and /list skips it. A page Defaults puts it back to `"main"`.
2. **The act**, *Copy settings…*, drawn by the page's existing `afterSubgroup` seam keyed by `L["Copy settings from"]`. `NS.RegisterSchemaPage` already passes `spec.afterSubgroup` to `RenderTabbedSchema` (`settings/OptionsSetup.lua:141`, the Trainers page's *Reset position*), and the flow engine hands the hook the group (`libs/LibKa0s/OptionsFlow.lua:180-191`), so one hook serves all four tabs and reads the surface from the group label. It draws `H.InlineButtonPair(ctx, { text = L["Copy settings…"], tooltip = copyTooltip(s), onClick = confirm(s) }, nil)`, the library's button, refused in combat by the library (`OptionsWidgets.lua:643`). It ends in "…" because it opens a confirmation (§21).

**Why the act is not a row.** LibKa0s Options has no button or execute row type: `O.RenderField` dispatches `bool`, `number`, `string`, `color` and `note` only (`libs/LibKa0s/OptionsWidgets.lua:906-939`), and an unknown type draws nothing. So the act is a hook, but the **subsection heading is declared by the picker row's `subgroup`**, a normal subgroup heading drawn by the flow engine. That is what options-ui-§7 U-05e asks: no builder-drawn heading over an act. The `afterGroup` plumbing the first draft added to `NS.RegisterSchemaPage` is dropped: the existing `afterSubgroup` seam is enough. The subsection holds two widgets and its heading is §21's MUST name, so U-05c's one-row merge does not apply.

**What is copied.** Exactly the target tab's **copy rows**: the rows `gate` wrapped (§4.4) that carry a `path` and are not `sessionOnly`. That excludes the switch, the hint (a note, no path), the Size rows, `bars.journalHeight`, `bars.markersTooltip`, the template preset picker (`surfaces.<s>.bars.textPreset`, `sessionOnly`; the template itself is copied through its box row's path) and the source picker. For each copy row, the source path is the row's path with the target's prefix (`surfaces.<s>.bars.`, `surfaces.<s>.icons.`) swapped for the source's (`bars.`/`icons.` for main, `surfaces.<src>.bars.`/`surfaces.<src>.icons.` for another surface). A copy row is written **only when the source tab has a row at that source path**: main has every look row; a narrower source (the Journal, say, as source for Detached) leaves the rows it lacks as they are. The values copied are the **source tab's own settings**, the values its rows show, whatever its switch says (run decision, open to veto). Values are **deep-copied**, so a stored color table is never shared between two subtrees.

**The tooltip is generated per tab** from the same applies row that generated the tab's rows, so it cannot drift from them:

- L["Copies the chosen tab's settings onto %s: %s."], with this tab's location string and the drawn subsections that hold copy rows, in tab order (for Detached: Fill, Content, Font, Background, Bar border, Colors, Marks, Icon and Icon border). The list is joined with the host's `NS.JoinList` (L["%s and %s"] for the last pair).
- L["Not copied: %s."], listing by exact label what the tab draws that is not copied: *Link to Main window*, *Source tab*, then the tab's own rows: *Bar height (px)* and *Row height (px)* (Main window tooltip, LDB tooltip), *Thresholds in the row tooltip* (Main window tooltip), *Bar height (px)* (Journal).
- L["A setting the chosen tab does not show is left as it is."]
- L["The chosen tab's own settings are copied, even while its Link to Main window is on."]
- LDB tab only: L["Copied even while hidden under Tooltips > LDB tooltip > Tooltip style Classic: %s."], listing Content, Font, Icon, Icon border and *Expiry timer*. Under Classic these rows are hidden on the tab but are copy rows all the same, and the tooltip says so rather than claiming the tab "shows" them.
- L["While Link to Main window is on, nothing changes on screen until you untick it."]

Test (e) S7c asserts the full enUS tooltip of each of the four tabs.

**Confirmation.** The library's button row has no confirm field (`InlineButtonPair` takes `{ text, tooltip, onClick }` only), so the host adds `StaticPopupDialogs.CHARACTERLEDGER_COPY_SETTINGS` in the pattern of `settings/General.lua:22` (`CHARACTERLEDGER_RESET_ALL`). Its text is L["Copy settings from %s onto %s? This replaces the copied settings there."], formatted with the source's and the target's location strings; buttons L["Copy"] and `CANCEL`; `timeout = 0`, `whileDead`, `hideOnEscape`. `onClick` shows it with `{ target = s, source = <picker value> }` as its data. The text has exactly **two** placeholders (source, then target), because the client's `StaticPopup_Show(name, text_arg1, text_arg2, data)` formats `info.text` with two arguments only; a third `%s` would raise "bad argument (no value)" on click. **Test support (S7c):** extend `tests/wow_mock.lua`'s `StaticPopup_Show` to record `text_arg1`, `text_arg2` and `data` and to format `info.text` with those two arguments exactly as the client does, so case (e) S7c fails on a three-placeholder string; S7c's file list includes `tests/wow_mock.lua`.

**Combat.** The library refuses the click in combat, but a popup opened before combat can be accepted during it. `OnAccept` therefore checks first: `if InCombatLockdown() then NS.Print(L["Not available in combat."]) return end`, the addon's existing refusal line (`modules/WaypointArrow.lua:176,197`). Nothing is written. Test (e) S7c covers both the refused click and an accept during combat.

**One write, one redraw.** All writes run inside one `S.BulkRun("copy", "surfaces." .. s, fn)` through `NS.SetByPath`. `NS.ApplyLook` coalesces to one `LAYOUT_CHANGED`. Then `H.RefreshScalars()` re-reads the widgets, because bulk writes run no widget refresher. The broker's copy also closes the LDB tooltip (`NS.ClosesLdb`).

**While linked.** The act stays live (the picker and the button are never gated, §4.4). The copy writes the surface's own values, and nothing changes on screen until the switch is unticked; the tooltip's last line says so.

### 4.7 The LDB close seam

Today `closeLdb` is a file-local in `settings/Tooltips.lua:28`, and its wrap loop is at `:88-95`. The Bars page needs the same behavior for its LDB tab, and copying the local would make two places to keep in step. The seam moves to `settings/OptionsSetup.lua`, which loads before both pages (TOC: `settings\OptionsSetup.lua`, then `settings\Bars.lua`, then `settings\Tooltips.lua`):

```lua
--- Wrap every row of `rows` so its write also closes the open LDB tooltip (the next hover redraws it); answers `rows`.
function NS.ClosesLdb(rows)
    for _, r in ipairs(rows) do
        local live = r.onChange
        r.onChange = function(...)
            if live then live(...) end
            if NS.Broker and NS.Broker.HideTooltip then NS.Broker.HideTooltip() end
        end
    end
    return rows
end
```

`settings/Tooltips.lua` drops its local and its loop and calls `NS.ClosesLdb(ldbRows)`. The Bars page wraps every LDB tab row, the switch included, and the broker Copy routine calls `NS.Broker.HideTooltip` through the same seam. Test (g) stubs `NS.Broker.HideTooltip` with a counter and asserts one call per write, both for a Tooltips LDB row and for a Bars LDB tab row.

## 5. Consumers

| Surface | File: function | Change |
|---|---|---|
| (all) | `modules/Rows.lua`: `R.Acquire(pool, parent, kind, surface)` (`:645`), `build(parent, kind, surface)` (`:624`) | Set `row.surface = surface or Look.KIND_SURFACE[kind]` on **every** acquire, so a pooled row never keeps a stale surface. `ApplyStyle(BS.Resolve(kind, row.surface))`. |
| (all) | `modules/Rows.lua`: the module helpers `bars()`/`icons()` (`:120-121`) | They take no `self`, so they cannot read a row's surface. They are **removed as look reads**: a height-only `sizes()` keeps `rowHeight` (`:249,314,651`), and every look read takes an explicit surface. |
| (all) | `modules/Rows.lua`: `R.FillColor(e, isStat, surface)` (`:199`) | `Look.Bars(surface).colorMode`; `BS.Swatch(..., surface)`, `BS.PlayerColor(..., surface)`. |
| (all) | `modules/Rows.lua`: `R.Display(surface)` (`:319`) | `Look.Bars(surface).rowDisplay`. |
| (all) | `modules/Rows.lua`: `R.IconStyle(rowColor, rowH, surface)` (`:137`); `iconBorderColor(p, rowColor)` (`:128`) | `p = Look.Icons(surface)`. `iconBorderColor` already takes `p`, so it reads the surface's icons table with no signature change. |
| (all) | `modules/Rows.lua`: `paintIcon` (`:248`), `treeIcon(row, spec, e)` (`:446`) | `paintIcon` passes `row.surface` to `IconStyle`; `treeIcon` reads `Look.Icons(row.surface).show`. |
| (all) | `modules/Rows.lua`: `Row:SetSkill` (`:337`, the template read at `:353`), `Row:SetStat`, `Row:SetTree` (`:458`) | `R.FillColor(e, nil, self.surface)`, `R.Display(self.surface)`, `Look.Bars(self.surface).textTemplate`, `spec.values(e, self.surface)`. |
| (all) | `modules/Blocks.lua:821`: `B.LayRows(entries, host, pool, y, kind, inset, surface)` | Passes `surface` to `R.Acquire`. `:933` (debug line) unchanged. |
| (all) | `modules/Tree.lua:144`: the kind spec's `values` | **Contract change:** `values(e, surface)`. The bar's values for entry `e` as `surface` draws them. A kind whose bar color reads no look ignores the argument: `RD.BarValues` (faction colors) and the Statistics kind (`values` answers nil). The doc line at `Tree.lua:144` is rewritten. |
| (all) | `modules/CurrencyData.lua:307`: `CD.BarValues(e, surface)` | The flat Bar color comes from `BS.Swatch("barColor", "cl.barFill", "useClassColorBar", surface)`. It is called through `spec.values` by `Row:SetTree` (main, detached, broker Main-window style) and by `BrokerTooltip.lua:469` (Classic). |
| main | `modules/Window.lua:672` | `LayRows(..., "row", 0, "main")`. The legend (`Window.lua:348`) uses `Resolve("row", "main")`. |
| detached (+ merged) | `modules/Detached.lua:171`: `D.LayEntries` | `LayRows(..., D.STYLE, D.PAD, "detached")`. Groups.lua needs no change: merged windows lay through `D.LayEntries`. |
| rowTooltip | `modules/RowTooltip.lua:204,235-236,282,304,314,318` | `ShowMarkers("tooltip", "rowTooltip")`, `PlayerColor(..., "rowTooltip")`, `Opts/Resolve("tooltip", "rowTooltip")`, `tree.values(entry, "rowTooltip")` (`:314`: a currency row's tooltip bar goes through `CD.BarValues`, which would otherwise draw main's Bar color on an unlinked tooltip), `FillColor(entry, stat, "rowTooltip")`. |
| broker | `modules/BrokerPanel.lua:282,312` | `LayRows(..., "row", 0, "broker")` (Main-window style). |
| broker | `modules/BrokerTooltip.lua:41,340,363-364,440,469` | `Opts("mini", "broker")`, `FillColor(e, nil, "broker")`, `Display("broker")`, `FillColor(e, true, "broker")`, `spec.values(e, "broker")`. |
| journal | `modules/Journal.lua:159,871,916,921` | `Resolve/Opts("mini", "journal")`, `FillColor(v, true, "journal")`, `FillColor(e, nil, "journal")`. All four are in-place argument edits, so the net line change is zero. Journal.lua is at 1458 lines against the 1500 cap. |
| journal | `modules/AltsTrees.lua:44` | `NS.BarStyle.Swatch("barColor", "cl.barFill", "useClassColorBar", "journal")`. This call reads `BS.Swatch` directly, not `CD.BarValues`. |
| (popup, main) | `modules/TrainerPopup.lua:428` | `TierColor(category, tier, "main")` (§3). |

Any call site that misses the `surface` argument silently falls back to the kind's default surface. For `mini` that is `broker`, which is wrong for the Journal; for `spec.values` and `BS.Swatch`, which take no kind, it is main. Test (d) covers every row of this table. The S5 look-call gate (§7) lists every look call and requires a surface argument at each one.

## 6. Tests

These run under the Forever kit: `KA0S_KIT_CLIENT=forever lua tests/run.lua`. The new file is `tests/test_surface_looks.lua`. Each case is falsifiable: it fails on today's code or on the named regression. Each slice writes its cases **first**, sees them fail, then implements.

**(a) Defaults (S2)**
- Each `surfaces.<s>.bars` key **deep-equals** main's default (a recursive compare, because `colors` and the color tables are tables). No table is shared with main (`rawequal` false for `colors` and for every color table: `barColor`, `bgColor`, `borderColor`, `fontColor` and each palette swatch). Fails on a shallow copy.
- `surfaces.<s>.icons` deep-equals `icons` for detached and broker, unshared. rowTooltip and journal have none.
- `linked` defaults to true for all four.
- No surface table holds a height key or `markersTooltip`.
- `bars.journalHeight == bars.miniHeight` in the defaults.

**(f) Migration 20 (S2)**
- A stored `miniHeight=6` gives `journalHeight=6`.
- A `miniHeight` equal to the default (10) gives nothing stored.
- A stored `journalHeight=12` with `miniHeight=6` keeps 12.
- **A stored `journalHeight` equal to the default (10) with `miniHeight=6` gives 6.** The guard compares to the default, not to presence.
- A second run changes nothing.
- A non-active stored profile is reached.
- A fresh profile passes through, and the stamp equals `NS.SCHEMA_VERSION` (20).

**(c) Resolver (S3)**
- `Look.Bars("main")` and `Look.Bars(nil)` are `profile.bars`.
- A linked surface gets `profile.bars` (rawequal). An unlinked one gets `profile.surfaces[s].bars`.
- A stored `linked=false` reads as off.
- `Look.Icons("rowTooltip")` stays main's even when unlinked.
- The `Resolve(kind, surface)` height comes from the §3 table for every pair, `("mini", "journal")` included. The switch never changes a height.
- `ShowMarkers("tooltip", "rowTooltip")` follows `markersTooltip` whatever the switch says.
- `TierColors`/`TierColor` with a surface read that surface's `tierColors`, `colorMode` and palette.
- **The trainer popup follows main.** Main has `tierColors=true` and `colorMode="category"`. Journal and broker are unlinked with `tierColors=false`. Expect the popup's rank headings tinted. Reverse the values, and expect the headings untinted (the heading token). This lives in `test_trainer_tiers.lua`, beside the #4 cases.
- With no surface argument, every BS function returns today's value (behavior-neutral pin).

**(d) Per-surface render, override on and off (S4, S5)**
Set main `colorMode="category"` and the override `colorMode="flat"`, plus `fillDirection` and `icons.show`, then check:

- (S4) `R.FillColor`, `R.Display` and `R.IconStyle` with a surface read that surface. A pooled row re-acquired for another surface takes the new surface. `treeIcon` honors the surface's `icons.show`. `spec.values(e, surface)` for a currency row gives the surface's flat color.
- (S5) FillColor on a detached row against a main row. A merged window's row follows detached.
- (S5) Detached `icons.show=false` hides only the detached icons.
- (S5) The broker override reaches the BrokerPanel rows and the Classic mini bars and lines (`Display`, `spec.values`), but not the Journal.
- (S5) The journal override reaches the cell mini bars and the AltsTrees currency bars (`BS.Swatch` at `AltsTrees.lua:44`), but not the LDB. `("mini", "journal")` draws at `journalHeight`.
- (S5) The rowTooltip override reaches tipBar's style, its fill and the bonus tones. **A currency row's tooltip bar** (`RowTooltip.lua:314`, `tree.values(entry, "rowTooltip")` through `CD.BarValues`) takes the rowTooltip surface's flat Bar color with main set to a different one; it fails if `:314` passes no surface.
- (S5) Relinking returns each surface to main.

**(g) Live (S5, S6)**
- One mirror write gives one `LAYOUT_CHANGED`. Page Defaults coalesces to one.
- (S6) `NS.ClosesLdb`: a write to a Tooltips LDB row calls `NS.Broker.HideTooltip` once (the seam keeps today's behavior). (S7b) So does a write to a Bars LDB tab row, the switch included.
- The Journal restyles on `J.Refresh` after a journal-surface write.

**(b) Mirror completeness (S7b)**
For each surface, the set of generated paths equals main's look paths re-prefixed, intersected with `applies[s]`. This fails when a main row is added without its mirror. Every mirror row **that carries a path and is not `sessionOnly`** has a `default` that deep-equals the value at its path in `NS.defaults.profile`. The carve-out mirrors the library's own `resolvesInDefaults` (`libs/LibKa0s/Schema.lua:233-236`): the template preset pickers (`surfaces.<s>.bars.textPreset`: the row's default is a template string, the path holds nil) and the source pickers (`surfaces.<s>.copyFrom`) are session-only, and the hint notes have no path. A second assertion pins the carve-out's size: exactly those rows are skipped, two pickers per surface that has them and one note per non-main tab. `NS.ValidateSchema()` reports 0 errors and 0 missing.

**(e) Options (S7a, S7b, S7c)**
Every case that claims a refresh in place drives the **widget**: it renders the page, finds the switch's AceGUI widget (from `AG.__created`) and fires its `OnValueChanged`, the path that runs `O.RefreshScalars` (`OptionsWidgets.lua:470-473`). `NS.SetByPath` is `S.Set` and runs no refresher (§4.3), so no such case uses it.

- (S7a) The Main tab's path set equals today's Bars path set (golden), minus `bars.markersTooltip` at S7b. Its first subsection is Size, holding `bars.height` and `bars.rowHeight`. The subsection order is §4.1's.
- (S7a) The three §21 rewrites read as §4.3 says; the main `tierColors` and `markersWindow` descriptions read as §4.5's table says. Both §4.3 grep gates print nothing.
- (S7b) The Bars page tab keys and order are the five labels in §4.1.
- (S7b) Each non-main tab's first row is `surfaces.<s>.linked`, labeled *Link to Main window*, with §4.3's description, then the hint note, unheaded (no `subgroup`), whose text is exactly "Linked to Main window. Untick Link to Main window above to give this tab its own look." on all four tabs. The hint is drawn while linked. After the switch widget's `OnValueChanged(false)` and one frame (the kit's `C_Timer` flush), it is gone; after `OnValueChanged(true)` and one frame, it is back.
- (S7b) Every mirror row's `disabledIf` is true while linked and false when unlinked. Prior dims are kept: a `fromSkin` companion still dims its picker when unlinked, `icons.show=false` still dims size and zoom, a **falsy prior** read through a row's own `get` stays enabled, and a **function prior** is honored both ways (true stays dimmed, false or a raise is enabled) (§4.4).
- (S7b) The swatch **and** its class-color companion rows are dimmed while linked (F1).
- (S7b) **In place.** Render the Detached tab linked, then fire the switch widget's `OnValueChanged(false)`. Before the next frame, the mirror widgets read `IsEnabled() == true` (the predicate lift ran from the widget write); the hint is still drawn until the frame flushes.
- (S7b) The switch, the hint, the Size rows, `journalHeight`, `markersTooltip` and the source picker are never disabled.
- (S7b) **Applies matrix, per §4.4's table.** The Journal tab has no `tierColors`, `markersWindow`, `timer`, `colors.bonusTemp` or `colors.bonusPerm` row and no Marks subsection; its Fill holds `bars.journalHeight` then `surfaces.journal.bars.spark`, after the bar block. The Main window tooltip tab has no `timer` row. The LDB tab's `timer` row carries `shownWhen = { path = "tooltips.ldb.style", equals = "window" }`.
- (S7b) The LDB Main-window-only rows (Content's template and anchor, Font, Icon, Icon border, *Expiry timer*) are hidden while `tooltips.ldb.style == "classic"` and shown under `"window"`. `miniHeight` and `brokerRowHeight` are hidden under `"window"`.
- (S7b) **The LDB Custom text box, as ruled (L1).** With the broker template stored as a string that matches no preset, the box is drawn under both styles; with a preset template it is hidden under both. The case names the Documented deviation row and the re-check trigger (LibKa0s#125) in its message, so the AND form's arrival shows up as a case to rewrite.
- (S7b) **No orphan heading.** On the LDB tab, the drawn `Section` headings (counted from `AG.__created`) hold no Content, Font, Icon or Icon border under Classic, and no Size under Main window style. On the Journal tab, no Marks heading is drawn.
- (S7b) **Across pages.** Show the Bars page on the LDB tab under Classic, then hide it. Show Tooltips, fire the Tooltip style dropdown's `OnValueChanged` with `"window"`, then hide it. Re-show Bars: the Main-window-only rows are drawn. Fails if the page is not marked dirty.
- (S7b) The four tooltip height rows and `markersTooltip` have `page == "bars"` and are absent from `SchemaForPage("tooltips")`. The `bars.journalHeight` row has `min == 3` and `max == 16`, equal to `bars.miniHeight`'s.
- (S7b) Bars Defaults resets them and every `linked`. Both Defaults tooltip strings are asserted (§4.5).
- (S7b) Subsections: none shares a **stem** with its tab (§4.1's comparison), and no two adjacent subsections share a name. No subsection holds one row (§7 U-05c), so the Journal height and Spark sit in Fill.
- (S7b) The preset pickers are independent per surface.
- (S7b) The mirror `tierColors` description carries no trainer-popup sentence; the mirror `markersWindow` description says "this tab's bars".
- (S7c) **Copy settings from:**
  - Each non-main tab's last subsection is *Copy settings from*, declared by the `surfaces.<s>.copyFrom` row's `subgroup` (a `Section` heading counted from `AG.__created`), and the *Copy settings…* button is drawn after it. The picker's values are the other four tabs as location strings, `"Bars > Main window"` first, never the tab itself.
  - The *Copy settings…* tooltip of each of the four tabs equals its expected enUS text in full (§4.6), the LDB one with its Classic line.
  - From Bars > Main window: customize main (a color, `colorMode`, `icons.borderColorFromRow=true`), click, accept the popup. Detached's copy-row paths deep-equal main's, and no stored table is `rawequal` to main's.
  - From another surface: unlink the Journal, set its `colorMode` and `spark`, then copy from Bars > Journal onto Detached. Detached takes those keys; its rows the Journal has no row for (`timer`, `markersWindow`, the template, Font, the bonus swatches, every icon key) are unchanged.
  - Paths that are not copy rows are not written: `linked`, the heights, `markersTooltip`, `journalHeight`, `surfaces.<s>.bars.textPreset` and `surfaces.<s>.copyFrom` read as before, and no `SetByPath` is recorded for them.
  - On the LDB tab under Classic, the hidden Main-window-only copy rows are written too, as its tooltip says.
  - One `LAYOUT_CHANGED` for the whole copy. Cancel writes nothing.
  - The broker copy closes the LDB tooltip.
  - **Combat, both routes.** The button is refused in combat (the library's refusal, through the kit's combat latch). And a popup shown out of combat, then accepted with the latch set, writes nothing and prints `L["Not available in combat."]` once.
  - The popup text is formatted with both location strings ("Copy settings from Bars > Main window onto Bars > Detached windows? ...").

**(h) Skin gates (S5, S7b)**
The kit's `test_skin_values` is a static scan of the source (`tests/_kit/skin_values.lua`, `V.SCOPE`), so a surface's switch cannot change it; it stays green because §2.2 writes no new color literal. The surface claim is carried by `test_skin_switch`, which probes only what `Kit.skinSwitch.surfaces` lists (`tests/run.lua:94`). S5 adds four entries there, each of which sets `surfaces.<s>.linked = false` in `build` (with its `*FromSkin` companions at their defaults, on) and restores it in `reset`: "a detached block, unlinked", "the row tooltip's bar, unlinked", "the broker feed tooltip in the Classic style, unlinked" and "the journal, unlinked", built as their linked neighbors in the list are. S7b adds no entry (the settings change no painted surface). A surface whose fill does not move with the skin while unlinked then fails `test_skin_switch`, which is what smoke 11 checks by eye.

**Existing suites to update, per slice.** The slice that breaks a suite updates it in the same change. 23 `ipairs(NS.Schema)` walkers sit in 19 files: `test_bars_round2`, `test_bars_sizes`, `test_journal`, `test_m5_leftovers`, `test_m5_seams`, `test_m6_fixes`, `test_options`, `test_round5_followups`, `test_round2_layout`, `test_round5_style`, `test_round6`, `test_round8`, `test_round9`, `test_row_display`, `test_schema`, `test_sim`, `test_sim_start_panel`, `test_skin_defaults` and `test_template_rows`. Each must stay green against roughly 610 rows (439 today).

| Slice | Suites it touches | Why |
|---|---|---|
| S2 | `test_database`, `test_schema`, `test_m5_leftovers` (`:27` walks `defaults.profile.bars` for `*FromSkin`), `test_skin_defaults` | the version stamp (asserted through `NS.SCHEMA_VERSION`, so no edit expected), the new `journalHeight` key, the new subtree |
| S3 | `test_bar`, `test_bars_round2`, `test_class_first`, `test_trainer_tiers`, `test_round2_icons:43` | BS signatures (behavior-neutral: expect green unchanged), the popup-follows-main case |
| S4 | `test_blocks:160` (color modes), `test_currencies`, `test_reputations`, `test_round2_icons:97`, `test_row_display`, `test_round7`, `test_template_rows` | `R.*` and `spec.values` signatures, defaults keep them green |
| S5 | `test_polish`, `test_m5_review:32,94`, `test_round5:116`, `test_journal`, `test_broker`, `test_options:72,176`; `tests/run.lua` (the four unlinked `Kit.skinSwitch.surfaces` entries, (h)) | consumers pass surfaces. Linked by default, so expect green. |
| S6 | `test_round6:909-919` (the `onlyIn` dims stay), `test_broker:275` | the seam replaces the local wrap |
| S7a | `test_round2_layout:109-115` (Marks group), `test_round2_icons:84-93` (Icons tab), `test_row_display:22-30` (Text tab), `test_options:189,204`, `test_bars_live:356` | groups become `L["Main window"]` with new subsections |
| S7b | `test_bars_sizes:74-91` (the heights' page and group), `test_round6` (the Tooltips rows), `test_bars_live:356` (the page walk sees about 4x rows), `test_bars_round2:143`, `test_options:47,83`, `test_broker:275`, `test_m5_leftovers:27` (now sees mirror `fromSkin` rows), `test_template_rows:64,159`, `test_locale`; and the **five path-keyed walkers** `test_schema:20`, `test_round5_style:54`, `test_round8:653`, `test_round9:80`, `test_skin_defaults:52` | moved rows, mirrors, keys. The five walkers build `t[row.path] = ...`; the hint notes are the first `type = "note"` rows in `NS.Schema` (none exists in `settings/` or `core/` today), and `t[nil] = v` raises "table index is nil". Each walker gains `if row.path then ... end` (S7b's first edit, before the notes land, so the suite stays green throughout). The source pickers carry a path and need no skip. |
| S7c | `test_locale`; `tests/run.lua` no change | the *Copy settings from* keys, the popup and tooltip pieces |

Each slice that changes the case inventory regenerates `docs/test-cases.md` (`KA0S_KIT_CLIENT=forever lua tests/run.lua --list`) and the README Tests badge.

**Offline perf (performance-§9, `tests/perf.lua`, outside the green gate).** S1 adds two scenarios **before** the schema grows, so S7b compares within the same machine:

- `validateSchema`: 200 iterations of `NS.ValidateSchema()`. Today it is about 0.68 ms per call over 439 rows (268 resolved). **Budget at S7b:** at most 1.6 times S1's figure (the rows grow about 1.4 times), and under 2 ms per call.
- `barsPageRender`: 50 iterations of Bars panel `Show()`, `OnShow`, `Hide()`, `OnHide`, which draws the Main window tab (about 56 rows). **Budget at S7b:** at most 1.3 times S1's figure. Only the active tab renders, and the Main tab's row count is unchanged, so growth here means the strip or the gate costs per row. A third run with the Detached tab active (`barsDetachedTabRender`) must not exceed the Main figure.

The S7b and S8 runs record both against S1 in the slice summary. A breach stops the slice for a look at `gate`/`switchedRows` cost before going on.

## 7. Implementation slices (in order)

Each slice is one commit-sized change. **No slice commits:** the orchestrator commits after the gate. Tests are written first, in the slice's own suite file(s), and seen failing before the implementation.

**Gate for every slice:** `KA0S_KIT_CLIENT=forever lua tests/run.lua` green; `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` 0/0; `python3 -m pytest -q -p no:cacheprovider tools/seeds` green (or `python3 -m unittest discover -s tools/seeds`); `docs/test-cases.md` and the README badge regenerated when the inventory changed. No version bump.

**I1-S: schema and resolver (behavior-neutral)**

- **S1: perf baseline.**
  - Files: `tests/perf.lua` (scenarios `validateSchema`, `barsPageRender`, `barsDetachedTabRender`; the last is skipped until S7b with a note).
  - Tests: none (perf is outside the gate). Record S1's figures in the slice summary.
  - Gate: the common gate, plus `KA0S_KIT_CLIENT=forever lua tests/perf.lua` runs clean.
- **S2: defaults and migration 20.**
  - Files: `defaults/Profile.lua` (`LOOK_KEYS`, `deepCopy`, `lookOf`, `surfaces`, `bars.journalHeight`); `core/Database.lua` (`journalHeightSplit`, step 20, `SCHEMA_VERSION = 20`); `docs/schema.md` (§2.3 edits, line 128).
  - Tests first: `tests/test_surface_looks.lua` (a), (f).
  - Gate: the common gate. The whole existing suite passes unchanged (the S2 row of §6's table).
- **S3: the resolver.**
  - Files: `modules/BarStyle.lua` (`NS.Look`, the §3 signatures, `TierColors(surface)`/`TierColor(category, tier, surface)`, `p` threaded through `playerSlot`/`swatchSlot`/`border`/`font`, the header comment's interface block); `modules/TrainerPopup.lua:428` (`"main"`).
  - Tests first: (c), with surface tables set directly through `NS.db.profile.surfaces` (no rows yet); the popup case in `tests/test_trainer_tiers.lua`.
  - Gate: the common gate. Behavior-neutral: every pre-existing case green unchanged.

**I1-C: consumers (still invisible: every surface is linked and no row can unlink it)**

- **S4: Rows, Blocks, Tree, CurrencyData.**
  - Files: `modules/Rows.lua` (§5 rows: `row.surface`, `sizes()`, `FillColor`/`Display`/`IconStyle`/`treeIcon`/`paintIcon`/`SetSkill`/`SetStat`/`SetTree`); `modules/Blocks.lua:821`; `modules/Tree.lua:144` (the `values(e, surface)` contract); `modules/CurrencyData.lua:307`.
  - Tests first: (d) S4 cases.
  - Gate: the common gate.
- **S5: the surface consumers.**
  - Files: `modules/Window.lua`, `modules/Detached.lua`, `modules/BrokerPanel.lua`, `modules/BrokerTooltip.lua`, `modules/RowTooltip.lua` (`:314` included), `modules/Journal.lua` (net zero lines: `wc -l` stays 1458), `modules/AltsTrees.lua`; `tests/run.lua` (the four unlinked `Kit.skinSwitch.surfaces` entries, (h)); `docs/ARCHITECTURE.md` (module map: `NS.Look`, the one-resolver note); `docs/module-map.md`; `docs/data-flow.md:181` (the LDB and Journal bars follow their surface's look through `NS.Look`; `miniHeight` is the LDB's and `journalHeight` the Journal's).
  - Tests first: (d) S5 cases (the RowTooltip currency-row case included), (g) first and third bullets, (h).
  - Gate: the common gate, plus two greps over `modules`:
    1. **Look calls carry a surface.** Every look call in the tree, with the lines that already name a surface filtered out:

       ```sh
       git grep -nE 'BarStyle\.(Resolve|Opts|Swatch|PlayerColor|ShowMarkers|TierColors?)\(|\bBar\.(Resolve|Opts|Swatch|PlayerColor|ShowMarkers|TierColors?)\(|\bBS\.(Resolve|Opts|Swatch|PlayerColor|ShowMarkers|TierColors?)\(|Rows\.(FillColor|Display|IconStyle)\(|\bR\.(FillColor|Display|IconStyle)\(|\.values\(|CellBar\(' -- modules \
         | grep -vE '"(main|detached|rowTooltip|broker|journal)"|\b(row|self)\.surface\b|\bsurface\)'
       ```

       It may print only: the definitions in `modules/BarStyle.lua` (`function BS.*`) and `modules/Rows.lua` (`function R.*`); `BarStyle.lua`'s internal calls that pass `surface` on a later argument (each listed); `Blocks.lua:933` (the debug line, `Resolve("row")`, which reads only the height); `AltsTrees.lua:33` (`J.CellBar` with a faction color, no look); `Journal.lua:947` (the `J.CellBar` definition). The slice summary lists every remaining line with its reason. Today the same grep prints 55 lines, comment lines included (checked 2026-11-30), none naming a surface, `RowTooltip.lua:314` among them. A comment line that matches is reworded or listed, so the gate stays readable.
    2. **No direct look-table read.** `git grep -nE "profile\.bars|profileBars\(\)|NS\.defaults\.profile\.bars" -- modules` may print only `BarStyle.lua` (`prof`, `profileBars` for heights), `Rows.lua`'s `sizes()`, and the non-look reads that predate #1, which the slice summary lists by line.

**I1-U: settings UI (the switches become reachable)**

- **S6: the LDB close seam.**
  - Files: `settings/OptionsSetup.lua` (`NS.ClosesLdb`); `settings/Tooltips.lua` (drop the local and the loop, call the seam).
  - Tests first: (g) S6 bullet.
  - Gate: the common gate.
- **S7a: the Main window tab (flattening and §21).**
  - Files: `settings/Bars.lua` (`lookRows` for main only, group `L["Main window"]`, the §4.1 subsections and order, Color mode merged into Colors); `locales/enUS.lua` (`Bar border`, `Icon border`, the §21 rewrites, the main `tierColors` and `markersWindow` descriptions of §4.5, retired keys out); the §4.3 comment sweep in `modules/BarStyle.lua`, `modules/Rows.lua`, `modules/RowTooltip.lua`, `core/Database.lua` and `core/SkinSetup.lua`; `docs/settings-panel.md` (Bars).
  - Tests first: (e) S7a bullets.
  - Gate: the common gate, plus both §4.3 grep gates print nothing.
- **S7b: the four surface tabs.**
  - Files: the five path-keyed walkers first (`tests/test_schema.lua:20`, `tests/test_round5_style.lua:54`, `tests/test_round8.lua:653`, `tests/test_round9.lua:80`, `tests/test_skin_defaults.lua:52`: `if row.path then`), so no walker raises on the first note row; then `settings/Bars.lua` (mirrors, switches, the unheaded hint notes, `gate`, applies per §4.4's corrected table, `shownWhen` (the LDB timer included), the moved Size rows and `markersTooltip`, the `journalHeight` row (min 3, max 16) and the Journal's Spark in Fill, `NS.ClosesLdb` on the LDB tab, the Defaults tooltip); `settings/Tooltips.lua` (rows out, header comment, Defaults tooltip, `miniHeight` description); `locales/enUS.lua` (switch, hint, mirror descriptions, §4.5's table); `docs/settings-panel.md` (Bars and Tooltips); `docs/ARCHITECTURE.md` -> `## Documented deviations` (the L1 row for the LDB *Custom text* box, §4.4, verbatim).
  - Tests first: (b), (e) S7b bullets, (g) second bullet.
  - Gate: the common gate, both §4.3 grep gates, plus the perf run against S1's budget (§6).
- **S7c: Copy settings from.**
  - Files: `settings/Bars.lua` (the four `surfaces.<s>.copyFrom` source picker rows under subgroup `L["Copy settings from"]`, the page's `afterSubgroup` hook drawing *Copy settings…*, `copyTooltip(s)` generated from the applies row, the copy routine over the copy rows, `StaticPopupDialogs.CHARACTERLEDGER_COPY_SETTINGS` with its `InCombatLockdown` check in `OnAccept`); `settings/OptionsSetup.lua` (`NS.JoinList` only; no `afterGroup` plumbing); `locales/enUS.lua`; `docs/settings-panel.md`; `docs/schema.md` (the session-only `copyFrom`).
  - Tests first: (e) S7c bullets.
  - Gate: the common gate, both §4.3 grep gates.
- **S8: smoke and docs.**
  - Files: `docs/smoke-tests.md`. The new SM cases (§10). Rewrite the existing cases that name moved tabs or rows: SM-DISP-15 (`:123`, Bars > Main window > Marks), `:156` (Thresholds in the window), SM-OPT-15 (`:463`, Bars > Main window > Icon), SM-OPT-22 (`:466`), SM-OPT-2 (`:642-643`), SM-OPT-8 (`:667`), SM-OPT-11 (`:679`), SM-TPROBE-15 (`:905`), `:1060`. Also any case that sets a tooltip bar or row height on the Tooltips page (find them with `grep -n "Tooltips > .*\(Bar\|Row\) height" docs/smoke-tests.md`). SM-DISP-50's *Tooltips > LDB tooltip > Height* is `tooltips.ldb.height`, which stays on the Tooltips page, so it is unchanged. Also `docs/schema.md:115` (*Bars > Icons*) and `:403`, `docs/module-map.md:43`.
  - Tests: none new. Run the §4.3 grep gate widened to `docs/*.md` (outside the frozen bundles), and the final perf run.
  - Gate: the common gate.

## 8. Standards check

| Rule | Verdict | Note |
|---|---|---|
| savedvariables-§1 (migration runner, compare to default) | conforms | Step 20 uses rawget, compares both keys to their defaults, and is idempotent. No existing path moves. |
| savedvariables-§2 (one default literal) | conforms | Surface defaults are generated from main's by `deepCopy`; `journalHeight` reads `miniHeight`'s. |
| savedvariables-§5 (`== nil`-safe reads) | conforms | `linked ~= false` |
| architecture-§5 (schema as single source; every row resolves against defaults) | conforms | No closure-backed or `spec.bind` rows. The two session-only pickers per surface are `sessionOnly` with get/set, the shape `resolvesInDefaults` exempts. The copy writes only copy rows' paths (§4.6). |
| skinning-§6/§9 (`*FromSkin` companions) | conforms | Companions copied as `true`; `borderStyleFromSkin` false per FB-19. |
| options-ui-§7 (subsection headings; U-05b unheaded master switch; U-05c one-row merge; U-05e no heading over an act; no restated stem; no orphan heading) | conforms | U-05b is read as governing setting rows, so the hint note sits unheaded under the switch (ruling H1, 2026-11-30; the upstream clarification is [tusharsaxena/WowAddonStandards#29](https://github.com/tusharsaxena/WowAddonStandards/issues/29); no deviation row). Journal height and Spark merged into Fill. *Copy settings from*'s heading is declared by its picker row, not drawn by the act's hook. Stems test. `shownWhen` drops headings with their rows. |
| options-ui-§11 (in-place refresh) | conforms | Predicate `disabledIf` re-checked after each write. |
| options-ui-§13 (one tab per section, eight tabs at most, page-wide Defaults, secondary strip rules) | conforms | Five surface tabs (D2). |
| options-ui-§14 (re-stamping is no migration; both Defaults tooltips rewritten; link vocabulary SHOULD, U-08c hint) | conforms | *Link to Main window*; the canonical hint in its exact shape with the noun *this tab* on all four tabs (H1). The copy act is §21's *Copy settings from* section, whose picker names the source, so §14's *Copy from <Source>* is satisfied by the picker's entry and the section heading together. |
| options-ui-§16 (block order U-10a/U-10b/U-10d; appended rows after the block) | conforms | U-10b wins (§4.1). F7 is pre-existing. |
| options-ui-§16/§22 (no inert rows; hidden is not disabled; no hand-rolled re-render) | conforms, **one Documented deviation (L1)** | D3, with §4.4's matrix corrected against the code (Journal marks and bonus swatches, the two tooltips' timer). Cross-page `shownWhen` rides the library's dirty mark, no host code. The LDB *Custom text* box keeps its preset `shownWhen` and is inert under Classic, because `shownWhen` has no AND: the S7b register row, re-check trigger [tusharsaxena/LibKa0s#125](https://github.com/tusharsaxena/LibKa0s/issues/125). |
| options-ui-§17, §22, anti-pattern #74 (color rows dimmed only while wholly unread) | conforms (F1, verified) | Linked means "the surface drawn by someone else" (#74's exemption). The library allows a post-composition `disabledIf` (§4.4). |
| options-ui-§21 (location strings, '…' on a confirming button, rename grep, Copy-from MUST) | conforms | Every new string that names a place uses `<Page> > <Tab>` (§4.3's table); two grep gates, the second catching informal tab and page names in added enUS lines; generated strings asserted by test (e). *Copy settings…* ends in "…". The *Copy settings from* section's labels and per-tab tooltip say exactly what is and is not copied (§4.6). |
| options-ui-§2/§13 (combat page lock) | conforms | The library's lock covers the strip and refuses the button. The confirm's `OnAccept` refuses in combat too (`InCombatLockdown`, the addon's "Not available in combat." line), for a popup opened before combat. |
| localization (US spelling, sentence case, no dead keys) | conforms | |
| anti-pattern #73 (typed-out groups) | conforms | One builder, composers reused. |
| size cap (1500 lines) | conforms with care | Journal.lua net zero. |

**D2 (options-ui-§13/§7), corrected.** The first draft said a secondary strip would need a Documented deviation. That was wrong. §13 permits **one** secondary strip inside a primary tab whose content is a list of like subjects. Keeping today's Bar/Colors/Text/Marks/Icons as the primary strip, with a secondary strip of the five surfaces inside each, would also conform: the surfaces are like subjects. The reverse nesting (surfaces primary, Bar/Colors/... secondary) would not, because those five are unlike subjects. A nav rail of surfaces would break §14 ("the rail is not a picker"). **The owner chose surface tabs with the old tabs flattened into subsections**, which conforms. The cost is that the Main tab becomes one long scroll.

**D3 (options-ui-§16/§22).** The row tooltip and the Journal bars draw no text (`showText=false`) and no icons. The LDB Classic style draws neither. The Journal bars draw no rank tiers, thresholds, bonus or timer, and neither tooltip draws the timer (only the LDB's Main-window style does). Their rows are omitted, and the LDB Main-window-only rows are hidden under Classic. Shipping them would be inert rows. The one row left inert, the LDB *Custom text* box under Classic, is the L1 deviation (§4.4).

**F6 (pre-existing, out of scope).** `settings/Tooltips.lua` `onlyIn` dims the rows of the LDB style the player has not picked, where §22 asks for hidden. Worth an issue. Not changed here beyond the two rows that move (which become `shownWhen` on their new page).

**F7 (pre-existing, out of scope).** `bars.fillDirection` precedes the composed bar block under Fill (§4.2). Worth an issue.

## 9. Risks

1. **Schema size.** About 175 new rows: detached about 55, broker about 55, rowTooltip about 28 and journal about 24 (no tier, thresholds, timer or bonus swatches), plus 4 switches, 4 hint notes, 4 source pickers and 1 height. That is about 610 in all, up from 439. `ValidateSchema` at load, `/cl list` and the Reset-all walks grow with it. Only the active tab renders. Budgeted in §6 (S1 against S7b).
2. **Journal.lua cap** (1458 of 1500). Its edits are in-place arguments, so the net is zero.
3. **Aliasing.** A shallow copy, in the defaults or in the Copy, makes main and a surface share color tables. Tests (a) and (e, S7c) cover it.
4. **Missed `surface` argument.** A missed argument silently reads the kind's default surface. For `mini` that is broker, which is wrong for journal; for `spec.values` it is main (the case `RowTooltip.lua:314` was, until the recheck). Test (d) covers every consumer row in §5, and the S5 look-call gate prints every look call that names no surface.
5. **Pooled rows** must re-stamp `row.surface` on every acquire. Test (d) covers it.
6. **The `gate` wrapper** could misread a composed row and un-dim a `fromSkin` picker, or fall through on a falsy `get`. Test (e) covers both.
7. **Unlinking shows the addon defaults** (no seed, Q4). A player with a customized main sees the surface change when they untick, including the icon-border case in §2.2. *Copy settings…* from Bars > Main window is the remedy. Smoke 2 and 12 make it visible to the tester.
8. **Broker Main-window style** now reads broker's look, not main's. While linked it is identical to today.
9. **Migration.** A wrong comparison would store a default as if it were a choice. Test (f) covers it, the stored-default case included.
10. **Cross-page `shownWhen`.** It depends on the library marking hidden pages dirty on every widget write. Test (e) pins it, so a library change that stops doing so fails here.
11. **The hint's re-render.** Each switch toggle costs one structural re-render (the hint's `shownWhen`), coalesced to the next frame. Covered by the perf scenario only indirectly. Acceptable for a click.
12. **A copy from a linked source** copies the source tab's own (dimmed) values, not main's look it draws (run decision, §4.6). The tooltip says so. If the owner prefers "what the source draws", the routine reads `Look.Bars(src)` instead; the tests change in one case.
13. **The L1 deviation.** Until LibKa0s#125 lands, the LDB *Custom text* box can show, inert, under Classic. Test (e) pins it so the fix is a visible case change.

## 10. Smoke checks (`docs/smoke-tests.md`, new SM cases, S8)

1. Fresh profile. All four switches are on, and every surface looks exactly as before the change: main, a detached block, a merged window, the row tooltip, the LDB tooltip in both styles, and Journal Alts. Each non-main tab shows the hint "Linked to Main window. Untick Link to Main window above to give this tab its own look." directly under its switch, with no heading between them.
2. Customize main (Fill direction Right to left, a texture). Detached tab: untick. The rows lift in place and the hint goes. Detached blocks **and merged windows** now draw at the addon defaults, not at main's look. Set the fill direction and a texture: detached blocks and merged windows change, and main does not.
3. Detached tab, *Copy settings from* (last on the tab): *Source tab* reads Bars > Main window. Hover *Copy settings…*: the tooltip lists what is and is not copied. Click it, then *Copy*. Detached matches main. Repeat and choose *Cancel*: nothing changes. Pick Bars > Journal as the source and copy: only the settings the Journal tab shows change (the Journal shows no timer, template, font or icon rows).
4. Detached tab: tick again. Detached returns to main's look, the rows dim in place, and the hint returns.
5. Main window tooltip tab: unlink and set a border color. Hover a row: the tooltip bar changes and the window rows do not. Tooltip heights and *Thresholds in the row tooltip* stay editable while linked.
6. LDB tooltip tab:
   - In Classic style, the Main-window-only rows (text, font, icons) are hidden with their headings, and the height rows are shown.
   - On the Tooltips page, switch to Main window style, then open Bars again. Those rows are shown, and the Size heading and its two rows are gone.
   - Unlink and change the palette. The LDB tooltip closes, and the next hover shows the new palette. The Journal is unaffected.
7. Journal tab: no Marks heading; Fill ends with *Bar height (px)* and *Spark*; Colors has no bonus swatches. Unlink and set Flat color mode. The Journal Alts mini bars and currency bars change, and the LDB Classic bars do not. The Journal bar height changes only the Journal.
8. Tooltips page: the four height rows are gone, and its Defaults tooltip names Bars > Main window tooltip and Bars > LDB tooltip.
9. Bars page Defaults: every tab resets, all switches go back on, and the moved heights reset. One redraw, no flicker.
10. Profile with a custom `miniHeight` (6) from before the change: after login, the Journal height reads 6 and the LDB height still reads 6.
11. Skin switch with one surface unlinked and its `*FromSkin` companions on: the surface follows the new skin, and so does main.
12. A profile from before schema 12 (its `icons.borderColorFromRow` stored true): unlink Detached. The detached icon borders change from the row's color to the skin's icon border. *Copy settings…* from Bars > Main window brings the row's color back.
13. In combat: the Bars page strip is locked by the library, *Copy settings…* does nothing, and no taint warning appears. Out of combat, click *Copy settings…*, leave the popup open, enter combat and click *Copy*: chat prints "Not available in combat." and nothing changes.
14. LDB tooltip tab, Classic style, with a custom (non-preset) template stored: the *Custom text* box shows though Classic draws no text (the L1 deviation, `docs/ARCHITECTURE.md`). *Expiry timer* is hidden under Classic and shown under Main window style.

## Rulings

Recorded 2026-11-29, extended 2026-11-30. The owner's rulings are final; the run decisions were taken by this design and are open to the owner's veto.

**Owner rulings (final):**

- **D2: surface tabs.** Five tabs: Main window, Detached windows, Main window tooltip, LDB tooltip, Journal. Bar, Colors, Text, Marks and Icons are flattened to subsections (§4.1). §8's D2 note corrects the earlier claim: a secondary strip of surfaces would also have conformed.
- **D1: standard wording.** The switch is *Link to Main window* at `surfaces.<s>.linked`. The canonical hint shows on the tab while it is linked (§4.3; its noun is fixed by H1). Location strings follow §21 (§4.3 sweep, string table and both grep gates). No Documented deviation row is needed.
- **Q4: no auto-seed.** Unlinking starts from the surface's own stored values, which default to the addon defaults. The way to carry a look over is the *Copy settings from* section (C1).
- **Q3: the Journal's own height.** `bars.journalHeight`, migration step 20 `journalHeightSplit`. I1-S claims `SCHEMA_VERSION` 20. The guard compares to the default, not to key presence (§2.3).

**Owner rulings of 2026-11-30 (final):**

- **H1: the linked hint.** The `type = "note"` hint row ships **unheaded, directly under** the *Link to Main window* switch. options-ui-§7 U-05b is read as governing setting rows only; the upstream clarification is filed as [tusharsaxena/WowAddonStandards#29](https://github.com/tusharsaxena/WowAddonStandards/issues/29), cited in §8, and no Documented deviation row is written. The noun is **this tab** on every tab, so all four hints read exactly "Linked to Main window. Untick Link to Main window above to give this tab its own look." (§4.3). This closes R-open.
- **C1: Copy settings from.** The lone button is replaced by a conforming options-ui-§21 *Copy settings from* section on each non-main tab: a source dropdown (Bars > Main window and every other surface except the tab itself) and a *Copy settings…* button; a per-tab tooltip generated from the tab's applies row that says exactly what is and is not copied; a host StaticPopup confirm whose `OnAccept` refuses in combat (`InCombatLockdown`) with the addon's refusal line; the copy writes only the tab's non-`sessionOnly`, path-bearing copy rows from the chosen source, deep-copied, in one `S.BulkRun` (§4.6). This also ratifies the host confirm the recheck flagged as unapproved. LibKa0s Options has no button or execute row type (`O.RenderField` dispatches `bool`, `number`, `string`, `color`, `note`), so the picker is the schema row that declares the subsection heading and the button is drawn by the existing `afterSubgroup` seam; the `afterGroup` plumbing is dropped.
- **L1: the LDB *Custom text* box.** Its `shownWhen` stays the preset condition: visible while the preset is Custom, inert under Classic. S7b records a Documented deviation row in `docs/ARCHITECTURE.md` (Rule options-ui-§16 and §22; Why: LibKa0s `shownWhen` has no AND; Decided 2026-11-30; Re-check trigger: tusharsaxena/LibKa0s#125 lands). The row's text is in §4.4.

**Run decisions:**

- **Q5: both heights move.** Bar and line height move into each surface's Size subsection, mirroring main. The Journal has one height, so its row merges into Fill (§7 U-05c).
- **D3: omit what a surface does not draw** (options-ui-§16/§22). The LDB Main-window-only rows are hidden with `shownWhen` under Classic.
- **F1: dim the swatch and the companion while linked.** This conforms under anti-pattern #74's "surface drawn by someone else". Verified that the OptionsCompose comment binds the composer's own output, and that a post-composition `disabledIf` is honored and unaudited (§4.4).
- **The trainer popup follows main** explicitly: `TierColor(category, tier, "main")`, with a test (§3).
- **Slice order:** consumers (I1-C) before the settings UI (I1-U), so no commit ships a switch that does nothing (§7). The ledger is the orchestrator's to reorder.
- **The Journal's Spark merges into Fill** (U-05c), after *Bar height (px)*: with Rank tier colors, Thresholds and Expiry timer omitted, its Marks would hold one row (§4.1). Fill, not the adjacent Colors, because a spark is part of the bar, not a color.
- **A copy reads the source tab's own settings**, the values its rows show, even while the source is linked; rows the source tab lacks are left as they are (§4.6, risk 12).
- **The switch description lists no exceptions** ("the dimmed rows below are not read"), so one string is true on every tab (§4.3).

**Standards critic's items, resolved:**

| Item | Resolution |
|---|---|
| §21 location strings naming retired tabs | §4.3 table, comment sweep and grep gate (S7a, widened to docs at S8) |
| §7 one-row subsection | Journal height merged into Fill; test (e) asserts no one-row subsection |
| §7 orphan heading | `shownWhen` drops headings with rows; test (e) counts headings on the LDB tab under both styles |
| §16 U-10a against U-10b | U-10b wins; §4.1 gives the order and why |
| §7 stems | test (e) compares stems |
| §13 D2 wording | corrected in §8 |
| journalHeightSplit guard | compares to the default; test (f) stored 10 and mini 6 gives 6 |
| `TierColors`/`TierColor` threading | §3 signatures; the popup follows main with a test |
| Rows.lua module helpers without `self` | §5: `sizes()` for heights, surface threaded through `FillColor`/`Display`/`IconStyle`/`paintIcon`/`treeIcon` and every caller |
| `CD.BarValues`/`spec.values` contract; the AltsTrees row | §5: `values(e, surface)` stated; `AltsTrees.lua:44` calls `BS.Swatch` |
| `closeLdb` file-local | `NS.ClosesLdb` seam (§4.7, S6) and test (g) |
| `shownWhen` across pages | library dirty mark, no host code (§4.4); test (e) |
| Main tab keeps Size first | §4.1, §4.5; test (e) |
| `gate()` `and`/`or` falsy bug | if/else mirroring `readKey`; test (e) falsy prior |
| Deep equality; `borderColorFromRow` legacy | tests (a), (b), (e) compare deep; §2.2 states the visible change; smoke 12 |
| Existing suites per slice | §6 table and walker list |
| Docs and smoke rewrites | S8 list; `data-flow.md:181` and `schema.md:128` in S5 and S2 |
| Perf scenario and budget | §6: `validateSchema`, `barsPageRender`, `barsDetachedTabRender`; baseline at S1, budget at S7b |

**Recheck of 2026-11-30, resolved (each verified against the code first):**

| Item | Resolution |
|---|---|
| U-08c hint shape (two plural hints) | H1: "this tab" on all four, one key (§4.3) |
| §21 *Copy settings from* section missing | C1: picker row declares the heading, `afterSubgroup` draws the act (§4.6) |
| §21 one tooltip untrue on three tabs | Per-tab tooltip generated from the applies row; LDB Classic line; test (e) S7c asserts all four (§4.6) |
| §21 informal location names in new strings | §4.3 string table; grep gate 2 over added enUS lines; generated strings asserted in (e) |
| Applies matrix: Journal Thresholds, Rank tier colors, bonus swatches inert | Omitted; one-row Marks merged into Fill (§4.1, §4.4; `Journal.lua:158-162,924`) |
| Applies matrix: Main window tooltip Expiry timer inert | Omitted (`RowTooltip.lua:313-322` drops `expires`, no `SetTimer`) |
| Applies matrix: LDB Expiry timer drawn only by the Main-window style | `shownWhen` window style (`BrokerTooltip.lua` has no `SetTimer`; `Rows.lua:358`) |
| U-05b note row unruled | H1 (§8 cites WowAddonStandards#29) |
| `RowTooltip.lua:314` `values(entry)` missed | §5 row; test (d) S5 currency-row case |
| S5 grep cannot catch a missed surface | S5 look-call gate listing every look call; allowlist in the slice summary |
| LDB Custom text box needs AND | L1: Documented deviation row in S7b, trigger LibKa0s#125 |
| Session-only preset in copy and in test (b) | Copy rows exclude `sessionOnly` and path-less rows; (b) carve-out mirrors `resolvesInDefaults` (`Schema.lua:233-236`) |
| Five walkers index `row.path` and raise on a note | `test_schema:20`, `test_round5_style:54`, `test_round8:653`, `test_round9:80`, `test_skin_defaults:52` in the S7b table and S7b files, edited first |
| Refresh-in-place tests used `NS.SetByPath` | (e) drives the switch widget's `OnValueChanged` (§4.3, §6) |
| Test (h) checked nothing new | Four unlinked `Kit.skinSwitch.surfaces` entries in `tests/run.lua` at S5 (§6 (h)) |
| `journalHeight = 10` literal; row bounds | `= profile.bars.miniHeight`; min 3, max 16, asserted (§2.2, (e)) |
| Untrue descriptions (`tierColors` on mirrors, `markersWindow` "the journal", switch "except the heights") | §4.5 table; main and mirror keys; switch description rewritten (§4.3) |
| Q4 host confirm unapproved; accept during combat | C1 ratifies the confirm; `OnAccept` checks `InCombatLockdown`; test (e) and smoke 13 cover both routes |
| Test (e) prior dims: function prior | Added (`OptionsCompose.lua:531`), §4.4 and (e) |

**R-open: closed** by H1 (2026-11-30). No Documented deviation row; the U-05b clarification is upstream as WowAddonStandards#29.

## Build-time rulings (orchestrator, 2026-11-30)

- **Perf criterion (§6, barsDetachedTabRender).** Restated as *at most 1.1x the paired Main figure*. The Detached tab draws all of Main's rows plus the §4.4 gate predicate on each of its 59 mirror rows, a deterministic ~6% more VM work (measured 127k vs 135k instructions, `tests/perf.lua` paired rounds, 6bcaaca). By design, not a defect.
- **`NS.GateOnLink`.** §4.4's file-local `gate(rows, linkPath)` ships as the named seam `NS.GateOnLink` (settings/Bars.lua) so the synthetic-row tests can drive it; a spec deviation, not a standard one. Accepted.
- **LDB Content under Classic.** §4.4's matrix (Rows show applies to both styles, BrokerTooltip reads `Display("broker")`) wins over §4.1/§6 (e)'s "no Content heading under Classic": under Classic the Content heading draws over Rows show (and the L1 Custom text box when its preset is Custom). Accepted.
- **Mock reality (§6 (e)).** The kit's AceGUI mock records `SetDisabled` in `widget.disabled`; in-place enable checks read `not w.disabled`.
- **Peeled suite.** The S7a/S7b (b)/(e)/(g) cases live in `tests/test_surface_options.lua` (layout-§1 1500-line cap on `test_surface_looks.lua`).
- **LDB copy tooltip (§4.6).** Under Classic the Content subsection still draws (ruling above), so the "copied even while hidden" line names the hidden Content rows by label: *Bar text, Text position, Font, Icon, Icon border and Expiry timer* (not "Content").
- **Deep copy (§4.6).** LibKa0s `S.Set` already deep-copies every stored value, so the host deep copy is belt-and-braces; the rawequal assertion catches only a write that bypasses `NS.SetByPath`.
- **Perf budgets restated (§6, after S8).** `barsPageRender` is measured against **S7a** (5042cc6, ~2.65 ms), not S1: S1 timed the old one-subject Bar tab, while the owner's flattened layout (D2) makes the Main window tab draw every Bar/Colors/Text/Marks/Icons row, so the 3.3x jump at S7a is the layout itself (a settings-page render, not a per-frame path). `barsDetachedTabRender` is at most **1.15x** paired Main: the gate predicate (~6%) plus the Copy settings from picker and button only non-main tabs draw (measured 1.102x, 140k vs 127k VM instructions at bf513a6). `validateSchema` stays within its original budget (0.60 ms, 1.5x).
