local _, NS = ...
-- settings/Bars.lua — the Bars page (design §6.6, mockup "Options"): every look the bar widget
-- (LibKa0s-Widgets-1.0's Bar, through NS.BarStyle) draws. No preview bar (owner feedback round 4): the open window is the preview.
--
-- One tab per surface (GitHub issue #1, docs/superpowers/specs/2026-11-29-surface-looks-design.md §4).
-- The Main window tab is main's Size rows, then lookRows: one builder for a surface's look, its
-- subsections in the design's §4.1 order (options-ui-§16 U-10b, content before font per U-10d):
--
--   Size        the bar and row heights (main's own, never part of a look)
--   Fill        the fill direction, then the composed bar block (flat mode's color)
--   Content     Rows show, the bar text (presets and Custom) and its anchor
--   Font        the composed font block
--   Background  the swatch pair
--   Bar border  the composed border block
--   Colors      the color mode, then the category and bonus palette (a palette: no class companion,
--               options-ui-§17's exemption), following the skin under one companion
--   Marks       the rank tier shades (By category only), the stat markers, the timer and the spark
--   Icon        the rows' in-game icons
--   Icon border the composed border block on the icon family
--
-- Every row's onChange is NS.ApplyLook (LAYOUT_CHANGED): the window, the detached blocks and the
-- journal restyle at once. The composed blocks start on the skin (skinning-§6):
-- each `*FromSkin` companion defaults true in defaults/Profile.lua and in the composer.
local H = NS.Helpers
local L = NS.L
local P = NS.defaults.profile.bars
local PAGE = "bars"
local MAIN = L["Main window"]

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

--- One surface's look rows, in §4.1's subsection order (Size is the caller's). `spec`:
---   surface     the surface key ("main")
---   prefix      the bars look's path prefix ("bars.")
---   iconPrefix  the icons look's path prefix ("icons.")
---   D, DI       the defaults tables those prefixes resolve to
---   group       the tab's label
--- Every path is prefix-relative, so the composers are reused, never typed out (anti-pattern #73).
local function lookRows(spec)
    local pre, ipre, D, DI, G = spec.prefix, spec.iconPrefix, spec.D, spec.DI, spec.group
    local rows = {}
    local FILL, CONTENT, MARKS = L["Fill"], L["Content"], L["Marks"]

    -- Fill: the direction, then the composed bar block.
    rows[#rows + 1] = row({ path = pre .. "fillDirection", group = G, subgroup = FILL, type = "string",
        default = D.fillDirection, label = L["Fill direction"], desc = L["The edge every bar fills from."],
        values = { { value = "LEFT", text = L["Left to right"] }, { value = "RIGHT", text = L["Right to left"] } } })
    add(rows, H.BarGroup({
        prefix = pre, page = PAGE, group = G, subgroup = FILL, fromSkin = true,
        classColor = classColor,
        tooltips = { barColor = L["The fill color while Color mode is Flat. Not read while Use the skin's color is on."] },
        defaults = { barTexture = D.barTexture, barAlpha = D.barAlpha, barColor = D.barColor,
                     useClassColorBar = D.useClassColorBar, barTextureFromSkin = D.barTextureFromSkin },
        extra = { fromSkin(pre .. "barColorFromSkin", L["Use the skin's color"], L["Bar color"]) },
    }))

    -- Content (options-ui-§16, U-10d): Rows show (bars.rowDisplay, feedback round 1 FB-3) is one setting
    -- for skill and stat rows alike. The bar text is a presets dropdown, each preset named by what it
    -- draws for the preview's Fishing 107 +25 / 150, plus "Custom" and its box (NS.TemplateRows, FB-2).
    rows[#rows + 1] = row({
        path = pre .. "rowDisplay", group = G, subgroup = CONTENT, type = "string", default = D.rowDisplay,
        label = L["Rows show"],
        desc = L["What every skill and stat row draws, in the window, the detached blocks and the broker tooltips: the bar and its value, the bar alone, or the value alone in the bar's place."],
        values = { { value = "both", text = L["Bar and value"] }, { value = "bar", text = L["Bar only"] },
                   { value = "text", text = L["Value only"] } },
    })
    add(rows, NS.TemplateRows({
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
    }))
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

    add(rows, H.ColorPair({
        prefix = pre, page = PAGE, group = G, subgroup = L["Background"],
        key = "bgColor", companionKey = "useClassColorBg", label = L["Background color"],
        classColor = classColor,
        tooltips = { bgColor = L["The color behind the fill. Not read while Use the skin's color is on."] },
        defaults = { bgColor = D.bgColor, useClassColorBg = D.useClassColorBg },
        extra = { fromSkin(pre .. "bgColorFromSkin", L["Use the skin's color"], L["Background color"]) },
    }))

    add(rows, H.BorderGroup({
        prefix = pre, page = PAGE, group = G, subgroup = L["Bar border"], show = true, fromSkin = "bar",
        classColor = classColor, keys = { borderShow = "border" },
        tooltips = { borderColor = L["The border's color. Not read while Use the skin's color is on."] },
        defaults = { borderShow = D.border, borderStyle = D.borderStyle, borderSize = D.borderSize,
                     borderColor = D.borderColor, useClassColorBorder = D.useClassColorBorder,
                     borderStyleFromSkin = D.borderStyleFromSkin },
        extra = { fromSkin(pre .. "borderColorFromSkin", L["Use the skin's color"], L["Border color"]) },
    }))

    -- Colors: the mode, then the palette. A palette identifies a category, so no class companion.
    local COLORS = L["Colors"]
    local function swatch(key, label, desc)
        return row({ path = pre .. "colors." .. key, group = G, subgroup = COLORS, type = "color",
                     label = label, desc = desc, default = D.colors[key] })
    end
    rows[#rows + 1] = row({
        path = pre .. "colorMode", group = G, subgroup = COLORS, type = "string", default = D.colorMode,
        label = L["Color mode"],
        desc = L["How a bar's fill is colored: by its category, by progress to its cap, by the chance of a skill-up, or one flat color (Bar color)."],
        values = {
            { value = "category", text = L["By category"] }, { value = "progress", text = L["By progress"] },
            { value = "likelihood", text = L["By skill-up chance"] }, { value = "flat", text = L["Flat"] },
        },
    })
    rows[#rows + 1] = row({
        path = pre .. "colors.fromSkin", group = G, subgroup = COLORS, type = "bool", solo = true,
        default = D.colors.fromSkin, label = L["Use the skin's colors"],
        desc = L["Draw the category and bonus colors in the skin's own. The swatches below are not read while this is on."],
    })
    add(rows, {
        swatch("primary", L["Primary professions"], L["Fill of a primary profession's bar (By category)."]),
        swatch("secondary", L["Secondary professions"], L["Fill of a secondary profession's bar (By category)."]),
        swatch("weapon", L["Weapon skills"], L["Fill of a weapon skill's bar (By category)."]),
        swatch("other", L["Other skills"], L["Fill of the Other block's bars (By category)."]),
        swatch("stats", L["Stats"], L["Fill of a stat's bar (By category)."]),
        swatch("bonusTemp", L["Temporary bonus"], L["The bonus segment of a temporary bonus: a lure, a buff."]),
        swatch("bonusPerm", L["Permanent bonus"], L["The bonus segment of a permanent bonus: a racial, an item."]),
    })

    local function mark(key, label, desc)
        return row({ path = pre .. key, group = G, subgroup = MARKS, type = "bool", default = D[key],
                     label = label, desc = desc })
    end
    add(rows, {
        mark("tierColors", L["Rank tier colors"],
            L["Draw a profession's bar to 300 whatever its cap, its fill split by rank tier: Apprentice to 75 in its category's color, then Journeyman, Expert and Artisan each a shade darker. The trainer popup's rank headings take the same shades. Works only while Color mode is By category."]),
        -- Two switches (owner feedback round 6, R6-4): thresholds off in the window, on in the row tooltip.
        mark("markersWindow", L["Thresholds in the window"],
            L["A stat's marks (the hit cap, the resist cap, crit immunity) on its bar in the main window, and on the bars of every tab linked to it: Bars > Detached windows and Bars > LDB tooltip."]),
    })
    if spec.surface == "main" then
        -- Not part of any look (design §2.2): it belongs to the row tooltip, and stays on main's tab
        -- until that surface has a tab of its own.
        rows[#rows + 1] = row({ path = "bars.markersTooltip", group = G, subgroup = MARKS, type = "bool",
            default = P.markersTooltip, label = L["Thresholds in the row tooltip"],
            desc = L["A stat's marks (the hit cap, the resist cap, crit immunity) on the bar and as lines in the tooltip shown when you hover a row."] })
    end
    add(rows, {
        mark("timer", L["Expiry timer"], L["The time a temporary bonus has left, beside its bar."]),
        mark("spark", L["Spark"], L["A thin line riding the end of the fill."]),
    })

    -- Icon and Icon border (feedback round 2): the rows' in-game icons. The border is the composed block
    -- (options-ui-§16) on the icon family (fromSkin = "icon": its style and thickness follow the skin's
    -- icon border while the companion is on); its color is the row's own while Use the row's color is on
    -- (off on a new profile, round 7, R7-2), else the skin's, else the swatch.
    local ICON = L["Icon"]
    local function iconsHidden() return NS.GetSetting(ipre .. "show") == false end
    add(rows, {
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
    })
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
    return rows
end

-- The Main window tab: its Size first (the four tooltip sizes live on the Tooltips page,
-- settings/Tooltips.lua, owner feedback round 4), then main's look at today's paths.
local SIZE = L["Size"]
local rows = {
    px("bars.height", MAIN, SIZE, L["Bar height (px)"], L["Height of a row's bar in the main window and the detached blocks."], 6, 30),
    px("bars.rowHeight", MAIN, SIZE, L["Row height (px)"], L["Height of one skill or stat row, its bar included, in the main window and the detached blocks."], 14, 40),
}
add(rows, lookRows({ surface = "main", prefix = "bars.", iconPrefix = "icons.", D = P,
                     DI = NS.defaults.profile.icons, group = MAIN }))

-- Every slider on the page commits while it moves (throttled by the library), not only on release:
-- the open window restyles as it moves, and AceGUI's mouse wheel fires no release at all, so a
-- wheel-turned height was never written. (The page's pinned preview bar came off: owner feedback
-- round 4.)
for _, r in ipairs(rows) do
    if r.type == "number" and r.commitOn == nil then r.commitOn = "change" end
end

NS.RegisterSchemaRows(NS.Live(rows))

NS.RegisterSchemaPage(PAGE, L["Bars"], {
    defaultsTooltip = L["Restore every Bars setting on this profile to its default."],
})
