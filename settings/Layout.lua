local _, NS = ...
-- settings/Layout.lua — the Layout page (design §6.6; the settings rework of 2026-12-09,
-- docs/settings-rework/2026-12-09/): one tab per window, so a player setting up one window stays on
-- one tab (options-ui-§13: eight labels, the ceiling).
--
--   All windows       Spacing and clicks (Block spacing, Open a row from), Row tooltip (the tooltip itself and
--                     its click hints; the settings review of 2026-12-30, D-4), then Block order: the order
--                     rows (skipRender) declare the heading and the page's afterSubgroup hook draws the
--                     drag list, NS.OptionsList's kept LibKa0s ReorderPool (settings/BoxList.lua, options-ui-§18)
--   <family> x 6      Window (its size, summary strip, columns and strata, SMW-04), then one subsection
--                     per block, headed by the block's short name (the Rows page's tab words; a tree
--                     family's one block is "Block"); Professions adds Gathering hints and Skills adds
--                     Show unlearned skills to its Window (both skills.*, moved off the retired Skills page);
--                     Character Stats ends its Window with Explain stats and weapon skills
--                     (tooltips.row.explain, GitHub issue #20)
--   Detached windows  the detached windows' shared style (round 5)
--
-- Rows are declared in strip order, each subgroup contiguous: a tab's order is its group's first row.
--
-- `layout.blocks.<id>.docked`, `.collapsed` and `.order` are written only through NS.SetByPath
-- (architecture-§5): the block header, the detached frame's buttons, the drag list and `/cl set`
-- all call the seam, and the rows' `set` (NS.Blocks.StoreDocked / StoreCollapsed, which wait out
-- combat) or plain store (order, its onChange NS.Blocks.OrderChanged) does the rest. `.point`
-- stays drag-only geometry and has no row.
local H = NS.Helpers
local L = NS.L
local P = NS.defaults.profile.layout
local PS = NS.defaults.profile.skills
local PT = NS.defaults.profile.tooltips.row
local PAGE = "layout"
local ALL, WINDOW, ORDER = L["All windows"], L["Window"], L["Block order"]
local ROWTIP = L["Row tooltip"]

local function row(t)
    t.page = PAGE
    return t
end

local rows = NS.Live({
    row({ path = "layout.blockGap", group = ALL, subgroup = L["Spacing and clicks"], type = "number",
          default = P.blockGap, min = 0, max = 20, step = 1, label = L["Block spacing (px)"],
          desc = L["Gap between two docked blocks, in pixels, in every window and in the LDB tooltip's Main window style."] }),
    -- Round 8 (R8-1): where a left click opens a row (NS.Rows.OpenFrom); the detached and merged
    -- windows follow it. Its onChange (NS.ApplyLook) re-lays the windows and their overlays.
    row({ path = "layout.openFrom", group = ALL, subgroup = L["Spacing and clicks"], type = "string",
          default = P.openFrom,
          values = { { value = "row", text = L["Full row"] }, { value = "icon", text = L["Go icon only"] } },
          label = L["Open a row from"],
          desc = L["What a left click on a row of the main window, a detached window or a merged window opens from. Full row: anywhere on the row does what its go icon does (a profession window, the character panel, the trainers). Go icon only: the go icon alone opens it, and the rest of the row only links (shift-click) and opens the row menu (right-click)."] }),
    row({ path = "tooltips.row.show", group = ALL, subgroup = ROWTIP, type = "bool", default = PT.show,
          label = L["Show row tooltips"],
          desc = L["Show a tooltip when you hover a row in any window, a detached block or the Journal."] }),
    row({ path = "tooltips.row.hints", group = ALL, subgroup = ROWTIP, type = "bool", default = PT.hints,
          label = L["Show click hints"], tail = L["Needs Show row tooltips."],
          disabledIf = function() return NS.GetSetting("tooltips.row.show") == false end,
          desc = L["Show what a click, a shift-click and a right-click do at the foot of the tooltip."] }),
})

local strataValues, strataDesc = NS.StrataValues(), NS.StrataDesc   -- settings/OptionsSetup.lua
-- A window's own apply re-reads every stored look and re-syncs the crafting overlays.
local function applyWindow()
    if NS.Windows then NS.Windows.ApplyAll() end
    NS.ApplyLook()
end

-- Each family window's own rows (SMW-04): its size, its summary strip, its columns and its strata, the
-- Window subsection of its own tab, under profile.windows.<family> (defaults/Profile.lua).
local function windowRows(fid)
    local d, base, tab = NS.defaults.profile.windows[fid], "windows." .. fid .. ".", NS.Families[fid].short
    local function w(t)
        t.group, t.subgroup = tab, WINDOW
        return row(t)
    end
    return NS.Live({
        w({ path = base .. "width", type = "number", default = d.width, min = 320, max = 800, step = 10,
            label = L["Window width (px)"],
            desc = L["Width of this window."],
            tail = L["Multiplied by Master scale on General > Master controls."] }),
        w({ path = base .. "maxHeight", type = "number", default = d.maxHeight, min = 200, max = 1200, step = 10,
            label = L["Window height (px)"], desc = L["Height of this window; the rows scroll inside it."] }),
        w({ path = base .. "fitHeight", type = "bool", default = d.fitHeight, label = L["Shrink to fit the rows"],
            desc = L["Shrink the window when its rows take less than Window height, so it grows and shrinks as blocks expand and collapse."] }),
        w({ path = base .. "summary", type = "bool", default = d.summary, label = L["Show summary strip"],
            desc = L["The line under the title: your level, this session's skill-ups and the next rank to train."] }),
        w({ path = base .. "columns", type = "number", default = d.columns,
            values = { { value = 1, text = L["One column"] }, { value = 2, text = L["Two columns"] } },
            label = L["Columns"],
            desc = L["Lay the docked blocks in one column, or in two side by side. Each column is Window width wide."] }),
        w({ path = base .. "strata", type = "string", default = d.strata, values = strataValues,
            label = L["Window strata"], onChange = applyWindow, desc = strataDesc(L["Which layer this window draws in. A higher layer draws over a lower one."]) }),
    })
end

-- ---------------------------------------------------------------------------------------------
-- The Detached windows tab (round 5, R5-7): one style for every detached window, and for a merged
-- group's window (modules/Detached.lua D.ApplyStyle). Every row's onChange is NS.ApplyLook: the
-- LAYOUT_CHANGED it sends re-renders every open detached window. The background is a background
-- swatch and its class companion (options-ui-§16: a group over a background is not a bar group), the
-- border the composed border block; each takes a "Use the skin's ..." companion, on by default
-- (skinning-§6). The strata row moved here from the old Window tab (same path, nothing migrated).
-- ---------------------------------------------------------------------------------------------
local DETACHED = L["Detached windows"]
local PD = P.detached
local DWIN = L["Window"]
local classColor = { source = "player" }
local function detached(t)
    t.group, t.subgroup = DETACHED, t.subgroup or DWIN
    return row(t)
end
-- Appended after every window's rows, so the tab closes the strip.
local detachedRows = {}
local function add(list)
    for _, r in ipairs(list) do detachedRows[#detachedRows + 1] = r end
end

add(NS.Live({
    detached({ path = "layout.detached.scale", type = "number", default = PD.scale, min = 0.5, max = 2, step = 0.05,
               label = L["Window scale"], commitOn = "change",
               desc = L["Scale of every detached window. Multiplies each block's own Block scale, on its window's tab of this page."] }),
    detached({ path = "layout.detached.alpha", type = "number", default = PD.alpha, min = 0, max = 1, step = 0.05,
               isPercent = true, label = L["Window opacity"], commitOn = "change",
               desc = L["Opacity of every detached window, its rows and title band included."] }),
    detached({ path = "layout.detachedStrata", type = "string", default = P.detachedStrata,
               values = strataValues, label = L["Detached block strata"],
               desc = strataDesc(L["Which layer a detached block draws in. A higher layer draws over a lower one."]) }),
}))

--- The swatch at `path` starts on the skin's color, under the tab's one companion: its default says so, as the
--- composer's own companion makes it say (OptionsDefaultLine's defaultSkin). Answers `block`.
local function startsOnSkin(block, path)
    for _, r in ipairs(block) do
        if r.path == path then r.defaultSkin = function() return "color" end end
    end
    return block
end

--- A "Use the skin's ..." companion for a composed block's `extra` (skinning-§6).
local function fromSkin(path, label, desc)
    return { path = path, page = PAGE, type = "bool", default = true, label = label, desc = desc }
end

add(startsOnSkin(NS.Live(H.ColorPair({
    prefix = "layout.detached.", page = PAGE, group = DETACHED, subgroup = L["Background"],
    key = "bgColor", companionKey = "useClassColorBg", label = L["Background color"],
    classColor = classColor,
    tooltips = { bgColor = L["The fill behind a detached window's rows. Not read while Use the skin's background is on."] },
    defaults = { bgColor = PD.bgColor, useClassColorBg = PD.useClassColorBg },
    -- Use the skin's background below governs the whole fill, so the composer's own swatch
    -- companion (LibKa0s v1.108.0, OptionsCompose minor 20) would be a second switch for one swatch.
    omit = { bgColorFromSkin = true },
    extra = { fromSkin("layout.detached.bgFromSkin", L["Use the skin's background"],
        L["Fill every detached window as the skin fills its windows. Background color is not read while this is on."]) },
})), "layout.detached.bgColor"))

-- Neither the style nor the thickness is read while the skin's border is drawn, nor while none is (the settings
-- review of 2026-12-30, SR-3); the color keeps the dim the composer gave it.
local function noOwnBorder()
    return NS.GetSetting("layout.detached.borderFromSkin") ~= false or NS.GetSetting("layout.detached.border") == false
end
local border = H.BorderGroup({
    prefix = "layout.detached.", page = PAGE, group = DETACHED, subgroup = L["Border"], show = true,
    classColor = classColor, keys = { borderShow = "border" },
    tooltips = { borderColor = L["The edge of a detached window. Not read while Use the skin's border is on."] },
    defaults = { borderShow = PD.border, borderStyle = PD.borderStyle, borderSize = PD.borderSize,
                 borderColor = PD.borderColor, useClassColorBorder = PD.useClassColorBorder },
    -- Use the skin's border below governs style, thickness and color together, so the composer's
    -- per-part companions (OptionsCompose minor 20) are left out rather than doubled.
    omit = { borderStyleFromSkin = true, borderColorFromSkin = true },
    extra = { fromSkin("layout.detached.borderFromSkin", L["Use the skin's border"],
        L["Edge every detached window as the skin edges its windows. Border style, thickness and color are not read while this is on."]) },
})
for _, r in ipairs(border) do
    if r.path == "layout.detached.borderStyle" or r.path == "layout.detached.borderSize" then
        NS.GrayWhile({ r }, noOwnBorder, L["Needs Show border."])
    end
end
startsOnSkin(border, "layout.detached.borderColor")
add(NS.Live(border))

local B = NS.Blocks
local sortValues = {}
for i, m in ipairs(B.SORTS) do sortValues[i] = { value = m, text = B.SORT_LABEL[m] } end
-- Each block's Show rows values: its own filter set (round 7, R7-1), in its header menu's order.
local function filterValues(id)
    local out = {}
    for i, m in ipairs(B.FiltersOf(id)) do out[i] = { value = m, text = B.FILTER_LABEL[m] } end
    return out
end

-- What each block's Show rows row says its filters keep, by the block's source and category.
local FILTER_DESC = {
    primary   = L["Which of the block's rows show, here, in its detached frame, in a merged window and in the LDB tooltip: all of them, the learned skills still below their rank's cap, or the learned skills at their cap with a higher rank to train. The filter mark on its header picks it."],
    weapon    = L["Which of the block's rows show, here, in its detached frame, in a merged window and in the LDB tooltip: all of them, the skills you have learned, the weapons you have equipped (main hand, off hand, ranged), or the learned skills still below their cap. The filter mark on its header picks it."],
    other     = L["Which of the block's rows show, here, in its detached frame, in a merged window and in the LDB tooltip: all of them, the skills you have learned, or the learned skills still below their cap. The filter mark on its header picks it."],
    stats     = L["Which of the block's rows show, here, in its detached frame, in a merged window and in the LDB tooltip: all of them, or only the stats whose value is not 0. The filter mark on its header picks it."],
}
FILTER_DESC.secondary = FILTER_DESC.primary
local function filterDesc(id)
    local d = NS.BlockDefs[id]
    return d.source == "stats" and FILTER_DESC.stats or FILTER_DESC[id]
end

-- A row that acts on a block's detached window alone: grayed while the block is docked (SR-2).
local function detachedOnly(id, r)
    r.desc = r.desc .. " " .. L["Not read while Dock in the window is on."]   -- before its default (options-ui-§32)
    NS.GrayWhile({ r }, function() return B.Settings(id).docked ~= false end)
    return r
end

local function blockRows(id, tab, sub)
    local def = P.blocks[id]
    local base = "layout.blocks." .. id .. "."
    local function s() return B.Settings(id) end
    local function b(t)
        t.group, t.subgroup = tab, sub
        return row(t)
    end
    local function d(t) return detachedOnly(id, b(t)) end
    return {
        b({ path = base .. "shown", type = "bool", default = def.shown,
            label = L["Show this block"], desc = L["Show this block in the window, or in its own frame while detached."],
            onChange = NS.ApplyLook }),
        b({ path = base .. "docked", type = "bool", default = def.docked,
            label = L["Dock in the window"],
            desc = L["Off pops the block out into a frame of its own, as its header's detach button does."],
            get = function() return s().docked ~= false end,
            set = function(v) B.StoreDocked(id, v) end }),
        b({ path = base .. "collapsed", type = "bool", default = def.collapsed,
            label = L["Collapse"], desc = L["Show the block's header only, as a click on it does."],
            get = function() return s().collapsed == true end,
            set = function(v) B.StoreCollapsed(id, v) end }),
        d({ path = base .. "locked", type = "bool", default = def.locked,
            label = L["Lock this block"], desc = L["Stop the detached frame from being dragged or resized."],
            onChange = NS.ApplyLook }),
        b({ path = base .. "sort", type = "string", default = def.sort,
            values = sortValues, label = L["Sort rows by"], onChange = B.Changed,
            desc = L["The order of the block's rows, here, in its detached frame and in the LDB tooltip. The sort mark on its header opens a menu of every order."] }),
        d({ path = base .. "scale", type = "number", default = def.scale,
            min = 0.5, max = 2, step = 0.05, label = L["Block scale"],
            desc = L["Scale of the block's own frame while it is detached."], onChange = NS.ApplyLook }),
        -- FB-SM-04 (the owner, 2026-11-24): the detached window's width, which its corner grip writes.
        d({ path = base .. "width", type = "number", default = def.width,
            min = NS.Detached.MIN_WIDTH, max = NS.Detached.MAX_WIDTH, step = 10, label = L["Block width (px)"],
            desc = L["Width of the block's own frame while it is detached. Dragging the frame's corner grip sets it. In a merged window every column takes its widest block's width."],
            onChange = NS.ApplyLook }),
    }
end

--- Block `id`'s order row: All windows > Block order, drawn by the drag list (skipRender).
local function orderRow(id)
    local d = NS.BlockDefs[id]
    return row({ path = "layout.blocks." .. id .. ".order", group = ALL, subgroup = ORDER, type = "number",
        default = P.blocks[id].order, skipRender = true, min = 1, max = #NS.BLOCKS, step = 1,
        label = L["Position: %s"]:format(d.title),
        desc = L["The block's place in the window, 1 at the top. Drag it on Layout > All windows."],
        normalize = function(v) v = tonumber(v) return v and math.floor(v) or nil end,
        onChange = B.OrderChanged })
end

--- Block `id`'s rows on its window's tab, under its name in the settings (a tree family's one block: "Block",
--- since its short name is the tab's).
local function addBlock(id, tab)
    local tree = NS.IsTreeBlock(id)
    local sub = tree and L["Block"] or NS.BlockWord(id)
    -- A tree block (SMW-08..10) keeps the client's order: no Sort rows by row of its own.
    for _, r in ipairs(blockRows(id, tab, sub)) do
        if not (tree and r.path:sub(-5) == ".sort") then rows[#rows + 1] = r end
    end
    -- The weapon block's own filter for its detached compact preset (Detached.dc.html).
    if P.blocks[id].belowCapOnly ~= nil then
        rows[#rows + 1] = detachedOnly(id, row({ path = "layout.blocks." .. id .. ".belowCapOnly", group = tab, subgroup = sub,
            type = "bool", default = P.blocks[id].belowCapOnly,
            label = L["Equipped and below cap only"],
            desc = L["While detached, list only the weapons you have equipped and the skills still below their cap."],
            onChange = NS.ApplyLook }))
    end
    -- The header's filter mark (round 5, R5-10; every block, round 7, R7-1): the block's row filter.
    if B.FILTERABLE[id] then
        rows[#rows + 1] = row({ path = "layout.blocks." .. id .. ".filter", group = tab, subgroup = sub,
            type = "string", default = P.blocks[id].filter,
            values = filterValues(id), label = L["Show rows"], onChange = B.Changed,
            desc = filterDesc(id) })
    end
end

-- The skill rows' switches (design §6.6), moved here off the retired Skills page with their paths:
-- Show unlearned skills decides which rows the Skills window lists (modules/BlockProviders.lua), and
-- the gathering hints act on the Professions window's gathering rows (modules/RowTooltip.lua). GitHub
-- issue #20: the stat and weapon-skill explanations in the row tooltip (modules/StatMeaning.lua) end the
-- Character Stats window's Window; the weapon rows they also explain are the Skills window's.
local SKILL_SWITCHES = {
    skills = { sub = WINDOW, rows = {
        { path = "skills.showUnlearned", default = PS.showUnlearned, label = L["Show unlearned skills"],
          desc = L["List the weapon skills and Riding your class can learn but has not, dimmed, with their trainer."] },
    } },
    stats = { sub = WINDOW, rows = {
        { path = "tooltips.row.explain", default = NS.defaults.profile.tooltips.row.explain,
          label = L["Explain stats and weapon skills"],
          desc = L["Under a stat's or weapon skill's numbers in its tooltip: what the value does in game, with this character's numbers (attack power from Agility, the chance to miss a boss, the damage armor cuts). A value marked ~ is an estimate from a published formula."] },
    } },
    professions = { sub = L["Gathering hints"], rows = {
        { path = "skills.helperTooltip", default = PS.helperTooltip, label = L["Gathering and fishing hints"],
          desc = L["In a gathering skill's tooltip: the highest level you can skin, the next node you can gather and the skill a zone's fish need."] },
        { path = "skills.helperHint", default = PS.helperHint, label = L["Hint under the row"],
          desc = L["One muted line under the Skinning, Mining, Herbalism and Fishing rows: what you can gather now and the next step."] },
    } },
}
local function addSwitches(fid, tab)
    local sw = SKILL_SWITCHES[fid]
    if not sw then return end
    for _, r in ipairs(sw.rows) do
        r.group, r.subgroup, r.type = tab, sw.sub, "bool"
        rows[#rows + 1] = row(NS.Live({ r })[1])
    end
end

-- Strip order: All windows (its Block order rows), one tab per window, then Detached windows.
for _, id in ipairs(NS.BLOCKS) do rows[#rows + 1] = orderRow(id) end
for _, fid in ipairs(NS.FAMILY_ORDER) do
    local tab = NS.Families[fid].short
    for _, r in ipairs(windowRows(fid)) do rows[#rows + 1] = r end
    local inWindow = SKILL_SWITCHES[fid] and SKILL_SWITCHES[fid].sub == WINDOW
    if inWindow then addSwitches(fid, tab) end   -- Show unlearned skills, Explain stats: the end of its Window
    for _, id in ipairs(NS.Families[fid].blocks) do addBlock(id, tab) end
    if not inWindow then addSwitches(fid, tab) end   -- Gathering hints closes the Professions tab
end
for _, r in ipairs(detachedRows) do rows[#rows + 1] = r end
NS.RegisterSchemaRows(NS.SayDefaults(rows))

-- ---------------------------------------------------------------------------------------------
-- The Block order list, under All windows > Block order: one boxed, draggable row per block
-- (options-ui-§18), drawn as ConsumableMaster's Priority list is (settings/BoxList.lua, feedback
-- round 2): the handle, the block's name, and an eye that shows or hides it (Show this block, on its
-- window's tab). The order rows declare the heading; the page's afterSubgroup hook draws the rest. The
-- page's pooled list (FU-CL-BOX) is parked before anything is drawn (the page's beforeRender).
-- ---------------------------------------------------------------------------------------------
local Order = {}
NS.OptionsBlockOrder = Order

function Order.Cancel(ctx) NS.OptionsList.Cancel(ctx) end

local function toggleShown(ctx, id)
    return function()
        local path = "layout.blocks." .. id .. ".shown"
        if NS.SetByPath(path, B.Settings(id).shown == false) then H.RefreshPanel(ctx, true) end
    end
end

function Order.Render(ctx)
    local scroll = H.EnsureScroll(ctx)
    if not scroll then return end
    H.TextRow(ctx, L["Drag a block by its handle to move it. The eye shows or hides it; a hidden block keeps its place."], { gapBelow = true })   -- the row gap under the note (LibKa0s#127)
    local list = NS.OptionsList.Begin(ctx, {
        key = "order",
        onMove = function(from, to)
            if B:Move(from, to) then H.RefreshPanel(ctx, true) end
        end,
    })
    local eye = NS.Icon and NS.Icon("eye")
    for _, id in ipairs(B.Ordered()) do
        local hidden = B.Settings(id).shown == false
        NS.OptionsList.Row(scroll, list, {
            text = NS.BlockDefs[id].title, dimmed = hidden,
            actions = { {
                image = eye, dimmed = hidden, onClick = toggleShown(ctx, id),
                title = hidden and L["Show this block"] or L["Hide this block"],
                tooltip = L["Show this block in the window, or in its own frame while detached."],
            } },
        })
    end
    NS.OptionsList.Finish(list, scroll)
end

NS.RegisterSchemaPage(PAGE, L["Layout"], {
    afterSubgroup = { [ORDER] = function(ctx) Order.Render(ctx) end },
    beforeRender = Order.Cancel,
    defaultsTooltip = L["Restore every Layout setting on this profile to its default: the block spacing and clicks, the row tooltip and its click hints, the block order, every window, every block, the gathering hints, Show unlearned skills and the detached windows."],
})
