local _, NS = ...
-- settings/Broker.lua — the Broker page (design §6.7; feedback round 2, FB-12 and FB-13; SMW-05): each
-- family feed's text template (one section, in the family order), the skill-up flash, and
-- each feed's tooltip sections, its family's blocks. A write repaints the feeds at once (NS.Broker.Refresh).
--
--   Feed            -- What each feed shows: each feed's template (presets + Custom)   -- Skill-up flash
--   Tooltip         -- Style and size (the LDB tooltip's style, skin, width and height, moved off the
--                      retired Tooltips page in the settings rework of 2026-12-09), then one subsection
--                      per feed: a switch per section (the last three, one each, merged into one)
--   Pins            -- each feed's pins, reordered and removed (settings/BrokerPins.lua, SMW-06)
--
-- The template is a presets dropdown plus "Custom", which shows a text box taking the tokens
-- (NS.TemplateRows, settings/OptionsSetup.lua). A preset whose text carries a word goes through L;
-- the shipped default (defaults/Profile.lua) is matched as it is stored.
--
-- The tooltip's Hide sets (`broker.tooltip.hiddenSkills`, `broker.tooltip.hiddenStats`) are drawn
-- on the Rows page (settings/Rows.lua, round 5, R5-13), beside the main window's.
local L = NS.L
local P = NS.defaults.profile.broker
local PAGE = "broker"
local FEED, TOOLTIP = L["Feed"], L["Tooltip"]

local function refresh()
    if NS.Broker and NS.Broker.Refresh then NS.Broker.Refresh() end
end

local TOKENS = table.concat(NS.Template.TOKENS, ", ")
local DOT = " \194\183 "

local function preset(value, text) return { value = value, text = ("%s: %s"):format(text, value) } end

-- Each feed's presets, its shipped default first (defaults/Profile.lua broker.feeds.<family>.template).
-- The Professions feed keeps the one feed's presets, the four old feeds' best, over skills and stats
-- alike; the others start from {pinned}. The tokens: modules/Template.lua.
local function presetsFor(fid)
    local d = P.feeds[fid].template
    if fid == "professions" then
        return {
            preset(d, L["Pinned skill and session gains"]),
            preset("{pinned}", L["Pinned skill"]),
            preset("{lowestProf}" .. DOT .. "+{gains}", L["Lowest profession and session gains"]),
            preset("{last}" .. DOT .. "+{gains}", L["Last skill-up and session gains"]),
            preset("{equippedWeapon}" .. DOT .. "{skill:defense}", L["Equipped weapon and Defense"]),
            preset(L["{pinned} \194\183 {stat:crit} crit"], L["Pinned skill and crit"]),
            preset(L["{stat:crit} crit \194\183 {stat:speed}"], L["Crit and speed"]),
        }
    elseif fid == "skills" then
        return {
            preset(d, L["Pinned skill"]),
            preset("{equippedWeapon}" .. DOT .. "{skill:defense}", L["Equipped weapon and Defense"]),
            preset("{last}" .. DOT .. "+{gains}", L["Last skill-up and session gains"]),
        }
    elseif fid == "stats" then
        return { preset(d, L["Pinned stat"]), preset(L["{stat:crit} crit \194\183 {stat:speed}"], L["Crit and speed"]) }
    end
    return { preset(d, L["Pinned element"]) }
end

-- The six feeds' texts in one section, in the family order (SMW-05; the settings review of 2026-12-30, D-7:
-- a heading over one row each said less than the feed's name in the row's label), then the skill-up flash.
local rows = {}
local FEED_TEXTS = L["What each feed shows"]
for _, fid in ipairs(NS.FAMILY_ORDER) do
    local base, short = "broker.feeds." .. fid .. ".", NS.Families[fid].short
    for _, r in ipairs(NS.TemplateRows({
        path = base .. "template", presetPath = base .. "preset", page = PAGE, group = FEED,
        subgroup = FEED_TEXTS, default = P.feeds[fid].template,
        label = L["%s feed text"]:format(short), boxLabel = L["%s custom text"]:format(short),
        presets = presetsFor(fid),
        desc = L["What the feed shows on your broker display. Custom writes your own."],
        boxDesc = L["The feed's own text. Tokens: %s. Press Enter to apply."]:format(TOKENS),
    })) do rows[#rows + 1] = r end
end
rows[#rows + 1] = {
    path = "broker.flashSeconds", page = PAGE, group = FEED, subgroup = L["Skill-up flash"], type = "number",
    default = P.flashSeconds, min = 0, max = 30, step = 1, label = L["Flash duration (seconds, 0 = off)"],
    desc = L["How long the feed shows the skill that just went up (^ Bows 81) in place of its text."],
}

-- ---------------------------------------------------------------------------------------------
-- Tooltip: Style and size, then the sections
-- ---------------------------------------------------------------------------------------------
-- The LDB tooltip's style (round 6, R6-10): Main window draws it as the main window, at its own Width
-- and Height; Classic is the tooltip lines with mini bars, and only it reads the skin switch (its bar
-- width, font size and heights are on Bars > LDB tooltip > Size). Each style's rows are hidden in the
-- other (options-ui-§22). These rows keep NS.ApplyLook and close the open LDB tooltip (NS.ClosesLdb),
-- stamped before the feed refresh below, which stamps only a row with no onChange.
local PT = NS.defaults.profile.tooltips
local STYLE = L["Style and size"]
local WINDOW_STYLE = { path = "tooltips.ldb.style", equals = "window" }
local CLASSIC_STYLE = { path = "tooltips.ldb.style", equals = "classic" }
local function px(path, label, desc, default, lo, hi, when)
    return { path = path, page = PAGE, group = TOOLTIP, subgroup = STYLE, type = "number", label = label,
             desc = desc, default = default, min = lo, max = hi, step = 1, commitOn = "change", shownWhen = when }
end
local styleRows = NS.ClosesLdb(NS.Live({
    { path = "tooltips.ldb.style", page = PAGE, group = TOOLTIP, subgroup = STYLE, type = "string",
      default = PT.ldb.style, label = L["Tooltip style"],
      desc = L["Main window draws the LDB tooltip as the main window: its block headers, rows, bars and fonts, the window's sort and filter, at the Width and Height below. Classic is the tooltip lines with mini bars. In both, a click on a section's header folds it in the tooltip alone."],
      values = { { value = "window", text = L["Main window"] }, { value = "classic", text = L["Classic"] } } },
    -- Round 7's Open a row from (tooltips.ldb.openFrom) went with SMW-07: a tooltip row opens nothing,
    -- only a section's fold chevron acts (schemaVersion 16 drops a stored value).
    { path = "broker.tooltip.skin", page = PAGE, group = TOOLTIP, subgroup = STYLE, type = "bool",
      default = P.tooltip.skin, label = L["Apply skin to the tooltip"], shownWhen = CLASSIC_STYLE,
      desc = L["Draw the feed's tooltip in the skin's backdrop, border and fonts. Off, it is the game's plain tooltip. Classic style only: the Main window style always wears the skin."] },
    px("tooltips.ldb.width", L["Width (px)"],
        L["Width of the LDB tooltip in the Main window style, counted as each window's Window width (px) on the Layout page is."],
        PT.ldb.width, 300, 800, WINDOW_STYLE),
    px("tooltips.ldb.height", L["Height (px)"],
        L["The tallest the LDB tooltip grows in the Main window style; past it, it scrolls (the mouse wheel or its scroll bar)."],
        PT.ldb.height, 200, 1000, WINDOW_STYLE),
}))
for _, r in ipairs(styleRows) do rows[#rows + 1] = r end

-- Each feed's sections, its family's blocks (SMW-05), one subsection per feed in the family order. A
-- family whose blocks are not built yet has none. The three tree families' one section each share one
-- subsection: a heading over one row that repeats its label is noise (options-ui-§7).
local TREES = L["Currencies, reputations and statistics"]
local SECTION_LABEL = {
    primary = L["Primary professions"], secondary = L["Secondary professions"], weapon = L["Weapon skills"],
    other = L["Other skills"],
}
for _, fid in ipairs(NS.FAMILY_ORDER) do
    for _, id in ipairs(NS.Broker.FEEDS[fid].sections) do
        if NS.BlockDefs[id] then
            rows[#rows + 1] = {
                path = "broker.tooltip.sections." .. id, page = PAGE, group = TOOLTIP,
                subgroup = NS.Families[fid].tree and TREES or NS.Families[fid].short,
                type = "bool", default = P.tooltip.sections[id],
                label = SECTION_LABEL[id] or NS.BlockDefs[id].short,
                desc = L["Draw this section in the feed's tooltip."],
            }
        end
    end
end

NS.RegisterSchemaRows(NS.SayDefaults(NS.Live(rows, refresh)))

NS.RegisterSchemaPage(PAGE, L["Broker"], {
    -- Each broker's pins (SMW-06): their order and unpin, per character (settings/BrokerPins.lua).
    tabs = { NS.OptionsBrokerPins.tab },
    beforeRender = NS.OptionsList.Cancel,
    defaultsTooltip = L["Restore every Broker setting on this profile to its default: each feed's text, the skill-up flash, the LDB tooltip's style and size, and its sections. Pins are kept, and hidden tooltip rows stay hidden: the Rows page's Defaults shows them again."],
})
