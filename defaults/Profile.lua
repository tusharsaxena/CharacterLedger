local _, NS = ...
-- defaults/Profile.lua — the AceDB defaults tree, the only place a default is written
-- (savedvariables-§2). Every schema row's `default` reads it.

NS.defaults = {
    profile = {
        enabled = true,     -- the Enable Ka0s Character Ledger row (slash `enable` / `disable`)
        scale   = 1,        -- the main window's scale (0.5 .. 2)
        alpha   = 1,        -- the main window's opacity (0 .. 1)
        locked  = false,    -- the main window cannot be dragged while true
        -- General > Window (FF-2, LibKa0s#98): every window and display fades in and out, 0 s = at once.
        general = {
            fade = true, fadeIn = 0.2, fadeOut = 0.2,
            toolScale = 1,   -- the scale of the library's own windows (Tool window scale)
        },
        -- The six family windows (SMW-04, modules/Window.lua; defaults/Families.lua): each its own size,
        -- columns, summary strip and strata (rows on Layout > <window> > Window), and its drop point, `point`, drag-only
        -- geometry no control sets, written by modules/Window.lua alone (architecture-§5's named-owner rule;
        -- docs/schema.md names the writer). schemaVersion 14 moved the old one window's
        -- `window.point` and `layout.width/maxHeight/fitHeight/columns/summary/strata` to `professions`.
        -- The summary strip (level, session skill-ups, next rank) is on for the two skill windows only.
        windows = {
            professions = { point = false, width = 420, maxHeight = 560, fitHeight = false, columns = 1, summary = true, strata = "MEDIUM", minimized = false },
            skills      = { point = false, width = 420, maxHeight = 560, fitHeight = false, columns = 1, summary = true, strata = "MEDIUM", minimized = false },
            stats       = { point = false, width = 420, maxHeight = 560, fitHeight = false, columns = 1, summary = false, strata = "MEDIUM", minimized = false },
            currencies  = { point = false, width = 420, maxHeight = 560, fitHeight = false, columns = 1, summary = false, strata = "MEDIUM", minimized = false },
            reputations = { point = false, width = 420, maxHeight = 560, fitHeight = false, columns = 1, summary = false, strata = "MEDIUM", minimized = false },
            statistics  = { point = false, width = 420, maxHeight = 560, fitHeight = false, columns = 1, summary = false, strata = "MEDIUM", minimized = false },
        },
        -- T3.2 the main window's body and the blocks (modules/Blocks.lua). `blocks[id].point` is
        -- named non-setting state (the detached frames' drag writes it); every other key has a row
        -- on the Layout page (T5.1), and `docked`, `order` and `collapsed` write through NS.Blocks.
        layout = {
            -- The window size, columns, summary strip and strata moved to `windows.<family>` (SMW-04).
            blockGap  = 0,       -- px between two docked blocks, in every family window
            -- Open a row from (round 8, R8-1; NS.Rows.OpenFrom): "row" (Full row), a left click
            -- anywhere on a main window, detached or merged window row does what its go icon does;
            -- "icon" (Go icon only), the go icon alone opens it.
            openFrom  = "row",
            -- The player's strata (frame-layering-§1: BACKGROUND, LOW, MEDIUM or HIGH) for every detached
            -- block (each family window's own is `windows.<family>.strata`). The crafting overlays take their host's.
            detachedStrata = "MEDIUM",
            -- Layout > Detached windows (round 5, R5-7): one style for every detached window
            -- (modules/Detached.lua D.ApplyStyle). scale multiplies each block's own; alpha is the
            -- whole window's; the background and the border take the class color while their class
            -- companions are on, else follow the skin while their skin companions are on
            -- (skinning-§6), else the swatches (options-ui-§17, class first; FB-SM-02). The title band
            -- always shows: titleBand is retired (TB-CL, owner ruling D3; schemaVersion 22 drops it).
            detached = {
                scale               = 1,
                alpha               = 1,
                bgColor             = { 0.05, 0.05, 0.06, 0.9 },
                useClassColorBg     = false,
                bgFromSkin          = true,
                border              = true,
                borderStyle         = "Solid",
                borderSize          = 1,
                borderColor         = { 0.24, 0.22, 0.20, 1 },
                useClassColorBorder = false,
                borderFromSkin      = true,
            },
            -- Merged detached windows (round 5, R5-6; modules/Groups.lua, their one owner; named
            -- non-setting state, no row sets it): [gid] = { point = {...} | false, columns = { { id,
            -- ... }, ... } }, each column a list of detached block ids, top to bottom.
            groups = {},
            -- Detached sub-categories (R5-SM-09, modules/SubBlocks.lua): ["sub:<family>:<nodeKey>"] = { docked =
            -- false, name, collapsed, point, width }, a row only while one is detached. Named state, no schema row.
            subs = {},
            -- sort: the block's row order (modules/Blocks.lua B.SORTS; owner feedback round 3).
            -- filter: the header's filter mark (modules/Blocks.lua B.FILTER_SETS; the weapon block's,
            -- round 5, R5-10; every block's, round 7, R7-1), "all" by default.
            blocks = {
                primary       = { docked = true, order = 1, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name", filter = "all" },
                secondary     = { docked = true, order = 2, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name", filter = "all" },
                -- width: the detached window's width (FB-SM-04, 200 to 600; its grip writes it).
                -- belowCapOnly: the detached compact preset shows only the equipped weapons and the
                -- skills below their cap (Detached.dc.html; Layout > Skills > Weapons).
                weapon        = { docked = true, order = 3, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name",
                                  belowCapOnly = false, filter = "all" },
                other         = { docked = true, order = 4, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name", filter = "all" },
                stats_base    = { docked = true, order = 5, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name", filter = "all" },
                stats_spell   = { docked = true, order = 6, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name", filter = "all" },
                stats_defense = { docked = true, order = 7, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name", filter = "all" },
                stats_utility = { docked = true, order = 8, collapsed = false, point = false, scale = 1, width = 280, locked = false, shown = true, sort = "name", filter = "all" },
                -- The tree families' one block each (SMW-08..10): its rows keep the client's order (no sort) and
                -- fold per header (char.fold), so no sort or filter of its own takes effect.
                currencies    = { docked = true, order = 9, collapsed = false, point = false, scale = 1, width = 320, locked = false, shown = true },
                reputations   = { docked = true, order = 10, collapsed = false, point = false, scale = 1, width = 320, locked = false, shown = true },
                statistics    = { docked = true, order = 11, collapsed = false, point = false, scale = 1, width = 320, locked = false, shown = true },
            },
        },
        -- Rows a player hid from the row menu (T3.3) or the Skills and Stats pages, whether unlearned
        -- rows show, the gathering and fishing helper lines in a row's tooltip (helperTooltip) and
        -- the optional one-line hint drawn under the row (helperHint, off by default: design §12.4).
        skills = { showUnlearned = true, hidden = {}, helperTooltip = true, helperHint = false },
        -- Stat rows the player hid. How a row draws is bars.rowDisplay, for skills and stats alike
        -- (schemaVersion 2 moved a stored stats.display there: core/Database.lua).
        stats  = { hidden = {} },
        -- T3.1 the bar widget's look (LibKa0s-Widgets-1.0's Bar, through NS.BarStyle). The colors are the player's picks; while
        -- `colors.fromSkin` is on (the default, skinning-§6) the skin's owner tokens draw instead
        -- (core/SkinSetup.lua, cl.cat.* and cl.bonus*). Both carry the approved mockup's colors
        -- (docs/superpowers/specs/2026-11-10-skill-master-mockups).
        -- The rows' in-game icons (Bars > Icons, feedback round 2): shown, their size, how far the
        -- art is cropped each side (the 1.x art's baked-in border; 7 is the old fixed crop), and the
        -- composed border. Its color is the row's own (the meaning color FB-14 chose, so it takes no
        -- skin companion, options-ui-§17) while borderColorFromRow is on; off, the skin's icon border
        -- while borderColorFromSkin is on, else the swatch; a class companion on comes before the
        -- skin's (options-ui-§17, class first; FB-SM-02).
        -- borderColorFromRow is off on a new profile (round 7, R7-2); schemaVersion 12 kept the old
        -- true on every profile stored before.
        icons = {
            show                = true,
            size                = 16,
            zoom                = 8,
            border              = true,
            borderStyle         = "Solid",
            borderSize          = 1,
            borderColor         = { 0.24, 0.22, 0.20, 1 },
            useClassColorBorder = false,
            borderStyleFromSkin = true,
            borderColorFromRow  = false,
            borderColorFromSkin = true,
        },
        bars = {
            height        = 14,          -- a row's bar, px
            tooltipHeight = 8,           -- the bar inside the main window's row tooltip
            tooltipRowHeight = 14,       -- that bar's line in the row tooltip
            -- The LDB (broker) tooltip's bars and its lines: a little over the old 6 and 14, under the
            -- window's 14 and 20 (feedback round 2). The Journal's Alts bars have their own,
            -- bars.journalHeight (GitHub issue #1, schemaVersion 20), set below from this one.
            miniHeight    = 10,
            brokerRowHeight = 18,
            rowHeight     = 20,          -- one skill or stat row (the detached blocks' too)
            fontSize      = 11,          -- the bar text, before the skin's HUD scale
            textAnchor    = "CENTER",    -- "LEFT" | "CENTER" | "RIGHT"
            fillDirection = "LEFT",      -- the edge the fill grows from: "LEFT" (left to right) | "RIGHT"
            -- What every skill and stat row draws: "both" (bar and value), "bar" (no value text)
            -- or "text" (the value alone, no bar). The Bars page's Rows show.
            rowDisplay    = "both",
            -- The bar text; tokens {rank} {bonus} {max} {pct} {left} (W.BarText; {rank} is {value}'s alias).
            textTemplate  = "{rank} {bonus} / {max}",
            spark         = false,       -- a thin line riding the end of the fill (off: feedback round 2)
            -- Color mode By category only: a profession's fill split per rank tier (Apprentice 0-75,
            -- Journeyman 75-150, Expert 150-225, Artisan 225-300) on a scale to 300 whatever the cap,
            -- each tier a darker shade of the category's color (W.BarShade, BAR.SHADE). The
            -- tier ticks it replaced are gone (feedback round 2; schemaVersion 4 drops `ticks`).
            tierColors    = false,
            -- A stat's threshold markers (hit cap, resist cap), one switch per surface (owner feedback
            -- round 6, R6-4): off on the window's bars (the detached and merged windows', the LDB
            -- tooltip's and the journal's too), on in the row tooltip's bar and lines. schemaVersion 7
            -- carried a stored `markers = false` to both.
            markersWindow  = false,
            markersTooltip = true,
            timer         = true,        -- the temporary bonus's time left beside the bar
            colorMode     = "category",  -- "category" | "progress" | "likelihood" | "flat"
            -- T5.1 the composed blocks (options-ui-§16): the fill (the flat color mode's color),
            -- the background, the border and the text. Every `*FromSkin` companion starts on the
            -- skin (skinning-§6): the stored pick waits for the player to turn it off. A class
            -- companion on comes first (options-ui-§17, class first; FB-SM-02).
            barTexture          = "Ka0s Default",
            barAlpha            = 1,
            barColor            = { 0.27, 0.59, 0.90, 1 },
            useClassColorBar    = false,
            barTextureFromSkin  = true,
            barColorFromSkin    = true,
            bgColor             = { 0.04, 0.03, 0.02, 0.9 },
            useClassColorBg     = false,
            bgColorFromSkin     = true,
            -- Show border: off by default (feedback round 2, FB-10). No migration: AceDB strips a
            -- stored value equal to the old default (true), so no profile can carry it as a choice.
            border              = false,
            borderStyle         = "Solid",
            borderSize          = 1,
            borderColor         = { 0.24, 0.22, 0.20, 1 },
            useClassColorBorder = false,
            -- Off by default, unlike every other companion (feedback round 2, the owner's ruling):
            -- under a skin stating a real bar border (Azeroth, High Contrast, WoW Midnight) the
            -- companion on would draw that edge over Show border off. An override the owner named
            -- (FB-19), the opt-out skinning-§9 allows when the ruling is cited beside it, as here
            -- (docs/schema.md). No migration: AceDB stripped a stored true.
            borderStyleFromSkin = false,
            borderColorFromSkin = true,
            font                = "Ka0s Prototype",
            fontColor           = { 1, 1, 1, 1 },
            useClassColorFont   = false,
            fontFlags           = "@skin",
            fontShadow          = false,
            fontFromSkin        = true,
            fontColorFromSkin   = true,
            fontShadowFromSkin  = true,
            colors = {
                fromSkin  = true,
                primary   = { 0.357, 0.608, 0.878, 1 },
                secondary = { 0.373, 0.702, 0.427, 1 },
                weapon    = { 0.851, 0.569, 0.247, 1 },
                other     = { 0.627, 0.549, 0.878, 1 },
                stats     = { 0.788, 0.627, 0.478, 1 },
                bonusTemp = { 0.498, 0.847, 0.769, 1 },
                bonusPerm = { 0.553, 0.722, 1, 1 },
            },
        },
        -- The Journal window: its drop point and size ({ w, h }, from its resize grip; the same rule:
        -- written by modules/Journal.lua alone), the log's length per character, the Log tab's
        -- range (FB-32) and the Alts sub-tab on open (a block id, NS.BLOCKS; FB-33).
        -- scale, alpha, strata (the settings review of 2026-12-30, D-2): the Journal's own; Master scale and
        -- Master opacity never reached it, and still do not.
        journal = { point = false, size = false, minimized = false, keep = 500, range = "all", filter = "primary",
                    scale = 1, alpha = 1, strata = "MEDIUM" },   -- range: All time (round 4)
        -- Owner feedback round 4 (rows on Bars > <tooltip> > Size since 2026-12-09): each tooltip's own
        -- bar width and font size. Its
        -- bar and row heights stay at bars.tooltipHeight / tooltipRowHeight (the main window's) and
        -- bars.miniHeight / brokerRowHeight (the LDB tooltip's), their rows moved to that page.
        tooltips = {
            -- The tooltip of a main window or detached row. explain (GitHub issue #20): what a stat or weapon-skill
            -- value does in game, with this character's numbers (modules/StatMeaning.lua).
            -- show, hints (the settings review of 2026-12-30, D-4): the tooltip itself, and the click hints at its foot.
            row = { show = true, hints = true, barWidth = 200, fontSize = 12, explain = true },
            -- The LDB (broker) tooltip. style (round 6, R6-10): "window", drawn as the main window (its
            -- own frame, the window's headers, rows, bars and fonts; width and height its own, the main
            -- window's default size to start), or "classic", the tooltip lines with mini bars (barWidth,
            -- 128 keeps its old 380 px, and fontSize, read by that style only). A new profile starts on
            -- "window"; schemaVersion 8 kept every profile that existed before on "classic".
            -- SMW-07: only a section's fold chevron acts in the LDB tooltip, so Open a row from
            -- (openFrom, round 7) is retired (schemaVersion 16). folds: the tooltip's own folds, named
            -- non-setting state (modules/BrokerFolds.lua, its one writer): blocks[id] = true folded,
            -- nodes[family] a tree family's header folds.
            ldb = { style = "window", width = 420, height = 560, barWidth = 128, fontSize = 12,
                    folds = { blocks = {}, nodes = {} } },
        },
        -- T5.1 the Trainers and Waypoints page (modules/Waypoints.lua, modules/TrainerPopup.lua).
        waypoints = {
            -- Who shows a waypoint, the shared list (LibKa0s#141, the owner's R14): "auto" (TomTom's waypoint
            -- when the real TomTom is loaded, AF-SM-TOMTOM; else the map pin, else chat) | "tomtom" | "arrow"
            -- (the map pin and Character Ledger's arrow even with TomTom loaded) | "chat". schemaVersion 23
            -- folded round 8's `method` and `provider` (R8-CL3) into it.
            provider = "auto",
            announce = true,     -- say in chat where a waypoint was set
            -- Round 6, R6-11: the native pin comes with Character Ledger's own arrow
            -- (modules/WaypointArrow.lua) and is not super-tracked; off, the client's arrow again.
            arrow      = true,
            arrowScale = 1,      -- the arrow frame's scale (0.5 .. 2)
            -- Round 8, R8-5: the arrow is LibKa0s-WaypointArrow-1.0; these four seed its settings
            -- block (the library's DEFAULTS; tests/test_round8.lua holds them equal). The look,
            -- one of flat | ridge | raised | faceted | ground; the skin's accent and sem.good while
            -- arrowSkinColors is on, else the far and near swatches, faded by distance.
            arrowStyle      = "raised",
            arrowSkinColors = true,
            arrowFar        = { 1, 0.82, 0, 1 },
            arrowNear       = { 0.35, 0.80, 0.45, 1 },
            -- Round 9, R9-1/R9-3: the library's Text block (the canonical Font block, options-ui-§16,
            -- with its "Use the skin's font" companion at arrowFont .. "FromSkin", then Text position,
            -- the trainer name line and Distance units: yards | compact). LibKa0s v1.108.0
            -- (WaypointArrow 3.3, SD-SK-SM.2/.3, skinning-§9): the text color and shadow follow the
            -- skin through companions at their paths plus "FromSkin", on by default; the swatch and
            -- the shadow switch are read only with them off.
            arrowFont          = "Ka0s Prototype",
            arrowFontFromSkin  = true,
            arrowFontSize      = 12,
            arrowFontColor     = { 1, 1, 1, 1 },
            arrowFontClass     = false,
            arrowFontFlags     = "@skin",
            arrowFontShadow    = true,
            arrowFontColorFromSkin  = true,
            arrowFontShadowFromSkin = true,
            arrowTextPosition  = "BELOW",   -- BELOW | ABOVE | LEFT | RIGHT | HIDDEN
            arrowShowLabel     = false,
            arrowUnits         = "yards",
            -- Round 9, R9-1: the Position block, offsets from the screen's center in UIParent's units
            -- (a drag writes them through NS.SetByPath), and the arrow's own lock. The round-6 drag
            -- point (waypoints.arrowFrame.point) is gone, with no migration: the addon is unreleased.
            arrowX    = 0,
            arrowY    = 200,
            arrowLock = false,
        },
        trainers = {
            showAll = false,     -- round 2: the popup lists every rank's trainers, Artisan first
            -- The trainer popup's trainer name (feedback round 2, FB-11): the class color while
            -- useClassColorName is on (options-ui-§17, class first; FB-SM-02), else the skin's accent
            -- while nameColorFromSkin is on (the default, skinning-§6), else the swatch. The swatch
            -- starts on WoW Forever's tan accent.
            nameColor         = { 0.788, 0.627, 0.478, 1 },
            useClassColorName = false,
            nameColorFromSkin = true,
            -- The popup's own scale and its tallest, past which the trainers scroll (the settings review of
            -- 2026-12-30, D-3). Master scale never reached it.
            popupScale     = 1,
            popupMaxHeight = 600,
        },
        skin = {
            source      = "ka0s",                     -- Ka0s skins, or EllesmereUI
            skin        = NS.DEFAULT_SKIN or "ka0s",  -- the library's per-client default: WoW Forever here
            ignorePanel = true,                       -- skinning-§3: the settings panel keeps the client look by default
            ignoreFonts = false,
            font        = "",                         -- a LibSharedMedia key; "" keeps the skin's
            texture     = "",                         -- a LibSharedMedia key; "" keeps the skin's
            outline     = "hud",
            pickerSeen  = false,                      -- the first-run skin picker was closed here
        },
        -- T4.2: the alerts (modules/Alerts.lua). `point` is drag-only toast geometry, written by
        -- modules/Alerts.lua alone (architecture-§5's named-owner rule), like window.point.
        alerts = {
            cap       = true,   -- a profession at its rank's cap, with a next rank: toast + chat
            weapon    = true,   -- a weapon skill weaponGap or more below its cap: toast
            weaponGap = 25,     -- skill points below the cap (5 x level) that count as behind
            -- Which weapons the gap alert reads (owner feedback round 3): "untrained" skips a weapon
            -- still at A.UNTRAINED points or fewer (never really used), "equipped" reads only the
            -- weapons equipped now, "all" every learned weapon. weaponMuted: weapons never alerted.
            weaponMode  = "untrained",
            weaponMuted = {},
            sound     = false,  -- play the toast's sound as each alert shows
            -- The skill-up toast (owner feedback round 4): on by default, for "all" skills,
            -- "professions" (primary and secondary) or "combat" (weapon and Other); its own sound.
            skillUp      = true,
            skillUpScope = "all",
            skillUpSound = false,
            -- A currency reaching its cap (SMW-09, GitHub issue #7): a toast, once per currency per session; off
            -- by default (the spec's call: an optional alert).
            currencyCap = false,
            -- The toasts themselves (the settings review of 2026-12-30, D-1), each at the value it had when it
            -- was fixed: the seconds a toast stays, a skill-up's own, the scale, the cap alert's chat line and
            -- the sound's channel (one of the library's Master, SFX and Dialog).
            toastSeconds   = 8,
            skillUpSeconds = 4,
            toastScale     = 1,
            capChat        = true,
            soundChannel   = "Master",
            point     = false,  -- the toast stack's drop point, in UIParent's units
        },
        -- The one broker data feed, "Character Ledger" (modules/Broker.lua, design §6.7; feedback round
        -- 2, FB-12). Tokens: modules/Template.lua. schemaVersion 3 carried a stored
        -- `broker.templates.all` here and dropped the other three feeds' templates (core/Database.lua).
        broker = {
            flashSeconds = 5,   -- how long "^ Bows 81" replaces the feed's text after a skill-up
            -- One text template per feed, one feed per family (SMW-05, modules/Broker.lua); schemaVersion 15
            -- moved the one `broker.template` to the Professions feed's. A feed whose template shows
            -- {pinned} with nothing pinned reads its family's short name.
            feeds = {
                professions = { template = "{pinned} \194\183 +{gains}" },
                skills      = { template = "{pinned}" },
                stats       = { template = "{pinned}" },
                currencies  = { template = "{pinned}" },
                reputations = { template = "{pinned}" },
                statistics  = { template = "{pinned}" },
            },
            -- The feed's tooltip: its sections, the rows it leaves out (sets of keys, apart from the
            -- main window's skills.hidden / stats.hidden) and whether it wears the skin (FB-13).
            tooltip = {
                skin     = true,
                -- One switch per block, each in its own family's feed (SMW-05: Professions' two, Skills'
                -- two, Character Stats' four; round 6, R6-9; schemaVersion 9 dropped a stored `stats`).
                sections = { primary = true, secondary = true, weapon = true, other = true,
                             stats_base = true, stats_spell = true, stats_defense = true, stats_utility = true,
                             currencies = true, reputations = true, statistics = true },
                hiddenSkills = {},
                hiddenStats  = {},
            },
        },
    },
    -- 0, never the current version: AceDB strips a value equal to its default at logout
    -- (savedvariables-§1). `minimap` is LibDBIcon's own table (launcher-§3), per installation.
    -- `characters` is the alt overview's store (modules/Alts.lua), keyed "<realm>-<name>".
    global = { schemaVersion = 0, minimap = { hide = false }, characters = {} },
    -- Per character: the pins per broker (GitHub issue #11, SMW-06; modules/Pins.lua, its one writer),
    -- { [family] = { key, ... } } in order, up to five each, set from a row's menu and the Broker page's
    -- Pins tab: each feed's {pinned}. The one-pin fields of before (pinned, the Character Ledger feed's skill;
    -- pinnedStat, round 6's Character Ledger Stats stat) are folded into it when read. And the session log's
    -- ring (modules/SessionLog.lua).
    -- fold: the tree windows' folds, { [family] = { [nodeKey] = true folded | false open } } (modules/Tree.lua,
    -- its one writer; SMW-03); an absent node takes its family's default.
    char = { pins = {}, log = {}, fold = {} },
}

-- Per-surface looks (GitHub issue #1, docs/superpowers/specs/2026-11-29-surface-looks-design.md §2.2).
-- Each non-main surface carries a whole copy of main's look, generated from the bars and icons defaults
-- above, so no default literal is written twice (savedvariables-§2). `linked` (on) draws the surface
-- with main's look (NS.Look); off, with its own subtree. AceDB strips a value equal to its default, so a
-- surface the player never touched stores nothing. Sizes and bars.markersTooltip are no look keys: they
-- belong to each surface and are always read from bars. Every `*FromSkin` companion copies as it is,
-- borderStyleFromSkin false included (FB-19). The copy is deep: a shared color table would make AceDB
-- write one surface's pick into main's defaults too.
local LOOK_KEYS = {
    -- Bar
    "fillDirection", "barTexture", "barAlpha", "barColor", "useClassColorBar", "barTextureFromSkin", "barColorFromSkin",
    "bgColor", "useClassColorBg", "bgColorFromSkin",
    "border", "borderStyle", "borderSize", "borderColor", "useClassColorBorder",
    "borderStyleFromSkin", "borderColorFromSkin",
    -- Colors
    "colorMode", "colors",
    -- Text
    "rowDisplay", "textTemplate", "textAnchor", "font", "fontSize", "fontColor", "useClassColorFont",
    "fontFlags", "fontShadow", "fontFromSkin", "fontColorFromSkin", "fontShadowFromSkin",
    -- Marks
    "tierColors", "markersWindow", "timer", "spark",
}

local function deepCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = deepCopy(x) end
    return t
end

local function lookOf(src)
    local t = {}
    for _, k in ipairs(LOOK_KEYS) do t[k] = deepCopy(src[k]) end
    return t
end

do
    local profile = NS.defaults.profile
    -- The Journal's Alts bars' own height (schemaVersion 20 copies a stored miniHeight choice to it).
    profile.bars.journalHeight = profile.bars.miniHeight
    -- Detached windows (merged windows follow them), the row tooltip, the LDB tooltip (both styles) and
    -- the Journal's Alts bars. Only detached and broker draw row icons, so only they carry an icons look.
    profile.surfaces = {
        detached   = { linked = true, bars = lookOf(profile.bars), icons = deepCopy(profile.icons) },
        rowTooltip = { linked = true, bars = lookOf(profile.bars) },
        broker     = { linked = true, bars = lookOf(profile.bars), icons = deepCopy(profile.icons) },
        journal    = { linked = true, bars = lookOf(profile.bars) },
    }
end
