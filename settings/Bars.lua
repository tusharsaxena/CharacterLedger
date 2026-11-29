local _, NS = ...
-- settings/Bars.lua — the Bars page (design §6.6, mockup "Options"): every look the bar widget
-- (LibKa0s-Widgets-1.0's Bar, through NS.BarStyle) draws. No preview bar (owner feedback round 4): the open window is the preview.
--
-- One tab per surface (GitHub issue #1, docs/superpowers/specs/2026-11-29-surface-looks-design.md §4):
-- Main window, Detached windows (merged windows follow them), Main window tooltip, LDB tooltip and
-- Journal. Each tab is its surface's Size rows (if it has any), then lookRows: one builder for a
-- surface's look, its subsections in the design's §4.1 order (options-ui-§16 U-10b, content before
-- font per U-10d), each left out where the surface does not draw it (the applies matrix, §4.4):
--
--   Size        the bar and row heights (the surface's own, never part of a look; the Journal's one
--               height merges into Fill, U-05c, and Detached has none: it takes main's, R7)
--   Fill        the fill direction, then the composed bar block (flat mode's color)
--   Content     Rows show, the bar text (presets and Custom) and its anchor
--   Font        the composed font block
--   Background  the swatch pair
--   Bar border  the composed border block
--   Colors      the color mode, then the category and bonus palette (a palette: no class companion,
--               options-ui-§17's exemption), following the skin under one companion
--   Marks       the rank tier shades (By category only), the stat markers, the timer and the spark
--               (the Journal's lone Spark merges into Fill; the row tooltip adds its own thresholds)
--   Icon        the rows' in-game icons
--   Icon border the composed border block on the icon family
--
-- A non-main tab opens with its Link to Main window switch (surfaces.<s>.linked, on by default) and,
-- while it is on, the canonical hint under it, both unheaded (U-05b, ruling H1). While linked the
-- surface draws main's look, so its mirror rows are dimmed (NS.GateOnLink; anti-pattern #74's "drawn
-- by someone else"); its Size rows and the row tooltip's thresholds are always read and never dimmed.
-- The LDB tab's rows that only its Main window style draws are hidden under Classic, its Classic
-- heights under Main window (options-ui-§22, hidden is not disabled), and every write on it closes the
-- open LDB tooltip (NS.ClosesLdb).
--
-- Every row's onChange is NS.ApplyLook (LAYOUT_CHANGED): the window, the detached blocks and the
-- journal restyle at once. The composed blocks start on the skin (skinning-§6):
-- each `*FromSkin` companion defaults true in defaults/Profile.lua and in the composer.
local H = NS.Helpers
local L = NS.L
local P = NS.defaults.profile.bars
local PS = NS.defaults.profile.surfaces
local PAGE = "bars"
local MAIN = L["Main window"]
local SIZE, FILL = L["Size"], L["Fill"]
local WINDOW_STYLE = { path = "tooltips.ldb.style", equals = "window" }
local CLASSIC_STYLE = { path = "tooltips.ldb.style", equals = "classic" }

local function row(t)
    t.page = PAGE
    return t
end

local function px(path, group, subgroup, label, desc, lo, hi)
    return row({ path = path, group = group, subgroup = subgroup, type = "number", label = label,
                 desc = desc, default = P[path:match("[^.]+$")], min = lo, max = hi, step = 1 })
end

--- The companion of a swatch or the shadow, for a composed block's `extra` (skinning-§6).
local function fromSkin(path, label, governs)
    return { path = path, page = PAGE, type = "bool", label = label, default = true,
             desc = L["Draw this in the skin's look. %s is not read while this is on."]:format(governs) }
end

local function add(rows, block)
    for _, r in ipairs(block) do rows[#rows + 1] = r end
end

local classColor = { source = "player" }

local function barPreset(value)
    return { value = value, text = NS.Widgets.BarText(107, 25, 150, value) }
end

--- Show every row of `block` only while `when` holds (the LDB tab's style-only rows), keeping a
--- row's own switch (the template's Custom text box: ruling L1, LibKa0s shownWhen has no AND).
local function shownWhen(block, when)
    if not when then return block end
    for _, r in ipairs(block) do
        if r.shownWhen == nil then r.shownWhen = when end
    end
    return block
end

--- Dim every row of `rows` while the switch at `linkPath` is on, keeping each row's own dim (a fromSkin
--- companion, Show icons) once it is off; answers `rows`. The prior's two forms are the library's own
--- (OptionsWidgets isDisabled / readKey), spelled with if/else: an `a and b or c` would fall through to
--- the settings path whenever a path-less row's own get answers false (design §4.4).
function NS.GateOnLink(rows, linkPath)
    for _, r in ipairs(rows) do
        local prior = r.disabledIf
        r.disabledIf = function(self)
            if NS.GetSetting(linkPath) ~= false then return true end
            if prior == nil then return false end
            if type(prior) == "function" then
                local ok, v = pcall(prior, self)
                return (ok and v) and true or false
            end
            local v
            if self.path == nil and type(self.get) == "function" then
                v = self.get(prior)                -- a path-less composed row reads its own record
            else
                v = NS.GetSetting(prior)
            end
            return v and true or false
        end
    end
    return rows
end

-- The applies matrix (design §4.4): what each surface draws, checked against its consumer. A row a
-- surface does not draw is not generated (options-ui-§16/§22). `textShown`/`iconsShown`/`timerShown`
-- hide a row the LDB's Classic style does not draw.
local ALL_MARKS = { tierColors = true, markersWindow = true, timer = true, spark = true }
local APPLIES = {
    main       = { content = true, text = true, bonus = true, icons = true, marks = ALL_MARKS },
    detached   = { content = true, text = true, bonus = true, icons = true, marks = ALL_MARKS },
    broker     = { content = true, text = true, bonus = true, icons = true, marks = ALL_MARKS,
                   textShown = WINDOW_STYLE, iconsShown = WINDOW_STYLE, timerShown = WINDOW_STYLE },
    -- One bar, no lines, no text (showText=false), no icons; placeBar drops `expires`: no timer.
    rowTooltip = { bonus = true, marks = { tierColors = true, spark = true } },
    -- drawMiniBar's { value, max, color }: no segments, markers, bonus or timer; only the spark.
    journal    = { marks = { spark = true }, sparkInFill = true },
}

--- A look's text rows: the bar text (its presets and Custom) and position in Content, then the Font
--- subsection. On the LDB tab both are the Main window style's alone (`a.textShown`); the Custom text
--- box keeps its own preset switch (ruling L1, a Documented deviation).
local function textRows(spec, a)
    local pre, D, G, CONTENT = spec.prefix, spec.D, spec.group, L["Content"]
    local rows = NS.TemplateRows({
        path = pre .. "textTemplate", presetPath = pre .. "textPreset", page = PAGE, group = G, subgroup = CONTENT,
        default = D.textTemplate, label = L["Bar text"],
        desc = L["What a skill's bar says, shown here for 107 +25 / 150. Custom writes your own. A stat's bar shows its value."],
        boxDesc = L["Tokens: {rank}, {bonus} (+25), {max}, {pct} (percent of the cap) and {left} (points to the cap). Press Enter to apply."],
        presets = {
            barPreset(D.textTemplate),
            barPreset("{rank} / {max}"),
            barPreset("{rank} {bonus} / {max} ({pct}%)"),
            barPreset("{pct}%"),
            barPreset(L["{left} to go"]),
            barPreset("{rank}"),
        },
    })
    rows[#rows + 1] = row({
        path = pre .. "textAnchor", group = G, subgroup = CONTENT, type = "string", default = D.textAnchor,
        label = L["Text position"], desc = L["Where the text sits on the bar."],
        values = { { value = "LEFT", text = L["Left"] }, { value = "CENTER", text = L["Center"] },
                   { value = "RIGHT", text = L["Right"] } },
    })
    add(rows, H.FontGroup({
        prefix = pre, page = PAGE, group = G, subgroup = L["Font"], fromSkin = true, flagsFromSkin = true,
        classColor = classColor,
        tooltips = { fontColor = L["The bar text's color. Not read while Use the skin's color is on."] },
        defaults = { font = D.font, fontSize = D.fontSize, fontColor = D.fontColor,
                     useClassColorFont = D.useClassColorFont, fontFlags = D.fontFlags,
                     fontShadow = D.fontShadow, fontFromSkin = D.fontFromSkin },
        extra = {
            fromSkin(pre .. "fontColorFromSkin", L["Use the skin's color"], L["Font color"]),
            fromSkin(pre .. "fontShadowFromSkin", L["Use the skin's shadow"], L["Font shadow"]),
        },
    }))
    return shownWhen(rows, a.textShown)
end

--- A look's Colors subsection: the mode, then the palette. A palette identifies a category, so no
--- class companion. The bonus swatches only where the surface draws a bonus (`a.bonus`).
local function colorRows(spec, a)
    local pre, D, G, COLORS = spec.prefix, spec.D, spec.group, L["Colors"]
    local function swatch(key, label, desc)
        return row({ path = pre .. "colors." .. key, group = G, subgroup = COLORS, type = "color",
                     label = label, desc = desc, default = D.colors[key] })
    end
    local rows = {
        row({
            path = pre .. "colorMode", group = G, subgroup = COLORS, type = "string", default = D.colorMode,
            label = L["Color mode"],
            desc = L["How a bar's fill is colored: by its category, by progress to its cap, by the chance of a skill-up, or one flat color (Bar color)."],
            values = {
                { value = "category", text = L["By category"] }, { value = "progress", text = L["By progress"] },
                { value = "likelihood", text = L["By skill-up chance"] }, { value = "flat", text = L["Flat"] },
            },
        }),
        row({
            path = pre .. "colors.fromSkin", group = G, subgroup = COLORS, type = "bool", solo = true,
            default = D.colors.fromSkin, label = L["Use the skin's colors"],
            desc = L["Draw the category and bonus colors in the skin's own. The swatches below are not read while this is on."],
        }),
        swatch("primary", L["Primary professions"], L["Fill of a primary profession's bar (By category)."]),
        swatch("secondary", L["Secondary professions"], L["Fill of a secondary profession's bar (By category)."]),
        swatch("weapon", L["Weapon skills"], L["Fill of a weapon skill's bar (By category)."]),
        swatch("other", L["Other skills"], L["Fill of the Other block's bars (By category)."]),
        swatch("stats", L["Stats"], L["Fill of a stat's bar (By category)."]),
    }
    if a.bonus then
        add(rows, {
            swatch("bonusTemp", L["Temporary bonus"], L["The bonus segment of a temporary bonus: a lure, a buff."]),
            swatch("bonusPerm", L["Permanent bonus"], L["The bonus segment of a permanent bonus: a racial, an item."]),
        })
    end
    return rows
end

--- A look's Marks subsection: the marks the surface draws (`a.marks`), none for the Journal (its Spark
--- is in Fill). A mirror's descriptions say what is true on its own tab (design §4.5): the trainer popup
--- follows main, and a mirror's thresholds are its own bars'.
local function markRows(spec, a)
    local pre, D, G, MARKS = spec.prefix, spec.D, spec.group, L["Marks"]
    local mirror, m = spec.surface ~= "main", a.marks
    local function mark(key, label, desc)
        return row({ path = pre .. key, group = G, subgroup = MARKS, type = "bool", default = D[key],
                     label = label, desc = desc })
    end
    local rows = {}
    if m.tierColors then
        rows[#rows + 1] = mark("tierColors", L["Rank tier colors"], mirror
            and L["Draw a profession's bar to 300 whatever its cap, its fill split by rank tier: Apprentice to 75 in its category's color, then Journeyman, Expert and Artisan each a shade darker. Works only while Color mode is By category."]
            or L["Draw a profession's bar to 300 whatever its cap, its fill split by rank tier: Apprentice to 75 in its category's color, then Journeyman, Expert and Artisan each a shade darker. The trainer popup's rank headings take the same shades. Works only while Color mode is By category."])
    end
    if m.markersWindow then
        -- Two switches (owner feedback round 6, R6-4): thresholds off in the window, on in the row tooltip.
        rows[#rows + 1] = mark("markersWindow", L["Thresholds in the window"], mirror
            and L["A stat's marks (the hit cap, the resist cap, crit immunity) on this tab's bars."]
            or L["A stat's marks (the hit cap, the resist cap, crit immunity) on its bar in the main window, and on the bars of every tab linked to it: Bars > Detached windows and Bars > LDB tooltip."])
    end
    if m.timer then
        rows[#rows + 1] = shownWhen({ mark("timer", L["Expiry timer"],
            L["The time a temporary bonus has left, beside its bar."]) }, a.timerShown)[1]
    end
    if m.spark and not a.sparkInFill then
        rows[#rows + 1] = mark("spark", L["Spark"], L["A thin line riding the end of the fill."])
    end
    return rows
end

--- A look's Icon and Icon border (feedback round 2): the rows' in-game icons. The border is the composed
--- block (options-ui-§16) on the icon family (fromSkin = "icon": its style and thickness follow the skin's
--- icon border while the companion is on); its color is the row's own while Use the row's color is on
--- (off on a new profile, round 7, R7-2), else the skin's, else the swatch.
local function iconRows(spec, a)
    local ipre, DI, G, ICON = spec.iconPrefix, spec.DI, spec.group, L["Icon"]
    local function iconsHidden() return NS.GetSetting(ipre .. "show") == false end
    local rows = {
        row({ path = ipre .. "show", group = G, subgroup = ICON, type = "bool", default = DI.show,
              label = L["Show icons"], desc = L["Draw each row's in-game icon at its left end."] }),
        row({ path = ipre .. "size", group = G, subgroup = ICON, type = "number", default = DI.size,
              min = 10, max = 28, step = 1, label = L["Icon size (px)"],
              desc = L["The icon's width and height, its border included. Never taller than the row."],
              disabledIf = iconsHidden }),
        row({ path = ipre .. "zoom", group = G, subgroup = ICON, type = "number", default = DI.zoom,
              min = 0, max = 30, step = 1, label = L["Icon zoom (%)"],
              desc = L["How much of the art's edge is cropped away on each side. 7 trims the old icons' baked-in border."],
              disabledIf = iconsHidden }),
    }
    add(rows, H.BorderGroup({
        prefix = ipre, page = PAGE, group = G, subgroup = L["Icon border"], show = true, fromSkin = "icon",
        classColor = classColor, keys = { borderShow = "border" },
        tooltips = { borderColor = L["The icon border's color. Not read while Use the row's color or Use the skin's color is on."] },
        defaults = { borderShow = DI.border, borderStyle = DI.borderStyle, borderSize = DI.borderSize,
                     borderColor = DI.borderColor, useClassColorBorder = DI.useClassColorBorder,
                     borderStyleFromSkin = DI.borderStyleFromSkin },
        extra = {
            { path = ipre .. "borderColorFromRow", page = PAGE, type = "bool", label = L["Use the row's color"],
              default = DI.borderColorFromRow,
              desc = L["Edge each icon in its row's own color (its category, progress or skill-up chance, as Color mode says). Use the skin's color and Border color are not read while this is on."] },
            fromSkin(ipre .. "borderColorFromSkin", L["Use the skin's color"], L["Border color"]),
        },
    }))
    return shownWhen(rows, a.iconsShown)
end

--- One surface's look rows, in §4.1's subsection order (Size is the caller's). `spec`:
---   surface     the surface key ("main", "detached", "rowTooltip", "broker", "journal")
---   prefix      the bars look's path prefix ("bars." or "surfaces.<s>.bars.")
---   iconPrefix  the icons look's path prefix ("icons." or "surfaces.<s>.icons.")
---   D, DI       the defaults tables those prefixes resolve to
---   group       the tab's label
---   link        the surface's switch path: every look row is gated on it (none for main)
---   fillOwn     the surface's own rows appended to Fill after the bar block (the Journal's height)
---   marksOwn    the surface's own rows appended to Marks (the row tooltip's thresholds)
--- Every path is prefix-relative, so the composers are reused, never typed out (anti-pattern #73).
local function lookRows(spec)
    local pre, D, G = spec.prefix, spec.D, spec.group
    local a = APPLIES[spec.surface]
    local rows = {}
    --- A block of look rows: behind the switch on a mirror tab. A surface's own rows go in with `add`.
    local function look(block)
        if spec.link then NS.GateOnLink(block, spec.link) end
        add(rows, block)
    end

    -- Fill: the direction, then the composed bar block.
    look({ row({ path = pre .. "fillDirection", group = G, subgroup = FILL, type = "string",
        default = D.fillDirection, label = L["Fill direction"], desc = L["The edge every bar fills from."],
        values = { { value = "LEFT", text = L["Left to right"] }, { value = "RIGHT", text = L["Right to left"] } } }) })
    look(H.BarGroup({
        prefix = pre, page = PAGE, group = G, subgroup = FILL, fromSkin = true,
        classColor = classColor,
        tooltips = { barColor = L["The fill color while Color mode is Flat. Not read while Use the skin's color is on."] },
        defaults = { barTexture = D.barTexture, barAlpha = D.barAlpha, barColor = D.barColor,
                     useClassColorBar = D.useClassColorBar, barTextureFromSkin = D.barTextureFromSkin },
        extra = { fromSkin(pre .. "barColorFromSkin", L["Use the skin's color"], L["Bar color"]) },
    }))
    if spec.fillOwn then add(rows, spec.fillOwn) end
    if a.sparkInFill then
        -- The Journal's one mark: a Marks heading over one row says nothing its label does not (U-05c).
        look({ row({ path = pre .. "spark", group = G, subgroup = FILL, type = "bool", default = D.spark,
                     label = L["Spark"], desc = L["A thin line riding the end of the fill."] }) })
    end

    -- Content (options-ui-§16, U-10d): Rows show (bars.rowDisplay, feedback round 1 FB-3) is one setting
    -- for skill and stat rows alike. The bar text is a presets dropdown, each preset named by what it
    -- draws for the preview's Fishing 107 +25 / 150, plus "Custom" and its box (NS.TemplateRows, FB-2).
    if a.content then
        look({ row({
            path = pre .. "rowDisplay", group = G, subgroup = L["Content"], type = "string", default = D.rowDisplay,
            label = L["Rows show"],
            desc = L["What every skill and stat row draws: the bar and its value, the bar alone, or the value alone in the bar's place."],
            values = { { value = "both", text = L["Bar and value"] }, { value = "bar", text = L["Bar only"] },
                       { value = "text", text = L["Value only"] } },
        }) })
    end
    if a.text then look(textRows(spec, a)) end

    look(H.ColorPair({
        prefix = pre, page = PAGE, group = G, subgroup = L["Background"],
        key = "bgColor", companionKey = "useClassColorBg", label = L["Background color"],
        classColor = classColor,
        tooltips = { bgColor = L["The color behind the fill. Not read while Use the skin's color is on."] },
        defaults = { bgColor = D.bgColor, useClassColorBg = D.useClassColorBg },
        extra = { fromSkin(pre .. "bgColorFromSkin", L["Use the skin's color"], L["Background color"]) },
    }))

    look(H.BorderGroup({
        prefix = pre, page = PAGE, group = G, subgroup = L["Bar border"], show = true, fromSkin = "bar",
        classColor = classColor, keys = { borderShow = "border" },
        tooltips = { borderColor = L["The border's color. Not read while Use the skin's color is on."] },
        defaults = { borderShow = D.border, borderStyle = D.borderStyle, borderSize = D.borderSize,
                     borderColor = D.borderColor, useClassColorBorder = D.useClassColorBorder,
                     borderStyleFromSkin = D.borderStyleFromSkin },
        extra = { fromSkin(pre .. "borderColorFromSkin", L["Use the skin's color"], L["Border color"]) },
    }))

    look(colorRows(spec, a))
    look(markRows(spec, a))
    if spec.marksOwn then add(rows, spec.marksOwn) end
    if a.icons then look(iconRows(spec, a)) end
    return rows
end

--- Stamp a tab's rows live: NS.ApplyLook on each write (the note has none to run), and every slider
--- commits while it moves (throttled by the library), not only on release: the open window restyles as
--- it moves, and AceGUI's mouse wheel fires no release at all, so a wheel-turned height was never
--- written. (The page's pinned preview bar came off: owner feedback round 4.)
local function live(rows)
    for _, r in ipairs(rows) do
        if r.type ~= "note" and r.onChange == nil then r.onChange = NS.ApplyLook end
        if r.type == "number" and r.commitOn == nil then r.commitOn = "change" end
    end
    return rows
end

-- The Main window tab: its Size first, then main's look at today's paths.
local rows = live({
    px("bars.height", MAIN, SIZE, L["Bar height (px)"], L["Height of a row's bar in the main window and the detached blocks."], 6, 30),
    px("bars.rowHeight", MAIN, SIZE, L["Row height (px)"], L["Height of one skill or stat row, its bar included, in the main window and the detached blocks."], 14, 40),
})
add(rows, live(lookRows({ surface = "main", prefix = "bars.", iconPrefix = "icons.", D = P,
                          DI = NS.defaults.profile.icons, group = MAIN })))

--- One surface tab: its switch and the hint, unheaded (U-05b, ruling H1), its Size rows, then its look
--- behind the switch. `own` = { size, fillOwn, marksOwn } are the surface's own rows, always read.
local function surfaceTab(s, label, own)
    local link = "surfaces." .. s .. ".linked"
    local tab = {
        row({ path = link, group = label, type = "bool", solo = true, default = PS[s].linked,
              label = L["Link to Main window"],
              desc = L["Draw this tab's bars with the look set on Bars > Main window. While this is on, the dimmed rows below are not read."] }),
        row({ type = "note", group = label,
              text = L["Linked to Main window. Untick Link to Main window above to give this tab its own look."],
              shownWhen = { path = link, equals = true } }),
    }
    add(tab, own.size or {})
    add(tab, lookRows({ surface = s, prefix = "surfaces." .. s .. ".bars.", iconPrefix = "surfaces." .. s .. ".icons.",
                        D = PS[s].bars, DI = PS[s].icons, group = label, link = link,
                        fillOwn = own.fillOwn, marksOwn = own.marksOwn }))
    return live(tab)
end

-- Detached windows (merged windows follow them): no height of its own, it takes main's (R7).
add(rows, surfaceTab("detached", L["Detached windows"], {}))

-- The row tooltip: its heights moved here from the Tooltips page (R5, Q5), and its thresholds, read
-- whatever the switch says (the tooltip's own, BS.ShowMarkers), from Main window's Marks.
local ROWTIP = L["Main window tooltip"]
add(rows, surfaceTab("rowTooltip", ROWTIP, {
    size = {
        px("bars.tooltipHeight", ROWTIP, SIZE, L["Bar height (px)"],
            L["Height of the bar in the tooltip of a main window or detached row."], 4, 20),
        px("bars.tooltipRowHeight", ROWTIP, SIZE, L["Row height (px)"],
            L["Height of the bar's line in the tooltip of a main window or detached row. Never shorter than its bar."], 10, 40),
    },
    marksOwn = {
        row({ path = "bars.markersTooltip", group = ROWTIP, subgroup = L["Marks"], type = "bool",
              default = P.markersTooltip, label = L["Thresholds in the row tooltip"],
              desc = L["A stat's marks (the hit cap, the resist cap, crit immunity) on the bar and as lines in the tooltip shown when you hover a row."] }),
    },
}))

-- The LDB tooltip: its Classic heights (the Main window style takes main's and Tooltips > LDB tooltip's
-- Height), shown under Classic alone. Every write on the tab closes the open LDB tooltip.
local LDB = L["LDB tooltip"]
local ldbTab = surfaceTab("broker", LDB, {
    size = shownWhen({
        px("bars.miniHeight", LDB, SIZE, L["Bar height (px)"],
            L["Height of the bars in the LDB (broker) tooltip, Classic style."], 3, 16),
        px("bars.brokerRowHeight", LDB, SIZE, L["Row height (px)"],
            L["Height of one skill or stat line in the LDB (broker) tooltip, Classic style. Never shorter than its bar."], 10, 40),
    }, CLASSIC_STYLE),
})
local ldbSettings = {}   -- the hint note is text: it has no write to close on
for _, r in ipairs(ldbTab) do
    if r.type ~= "note" then ldbSettings[#ldbSettings + 1] = r end
end
NS.ClosesLdb(ldbSettings)
add(rows, ldbTab)

-- The Journal's Alts mini bars and currency bars: its one height merges into Fill (U-05c), its bounds
-- miniHeight's, so migration 20's copy is always a value the slider can show.
local JOURNAL = L["Journal"]
add(rows, surfaceTab("journal", JOURNAL, {
    fillOwn = { px("bars.journalHeight", JOURNAL, FILL, L["Bar height (px)"],
        L["Height of the Alts bars in the Journal window."], 3, 16) },
}))

NS.RegisterSchemaRows(rows)

NS.RegisterSchemaPage(PAGE, L["Bars"], {
    defaultsTooltip = L["Restore every Bars setting on this profile to its default: every tab's look, each Link to Main window, and the heights."],
})
