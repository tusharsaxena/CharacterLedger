-- tests/test_surface_options.lua — per-surface looks on the Bars page (GitHub issue #1; the design,
-- docs/superpowers/specs/2026-11-29-surface-looks-design.md §4, §6), peeled from tests/test_surface_looks.lua
-- at the layout-§1 cap. S7a: the Main window tab (case e: today's Bars paths flattened into §4.1's
-- subsections, the §21 rewrites, gate 1). S7b: the four surface tabs (case e: the switch and its hint, the
-- gate and its prior dims, the applies matrix, the LDB style's hidden rows and the L1 Custom text box, no
-- orphan heading, the cross-page dirty mark, the moved heights, Defaults; case b: mirror completeness and
-- the defaults; case g: a Bars LDB tab write closes the LDB tooltip once). S7c: Copy settings from (case e:
-- the section and its picker, each tab's generated tooltip, the copy from main and from a narrower tab, the
-- paths it never writes, the LDB's Classic-hidden rows, one redraw, Cancel, the LDB close, combat both
-- routes, the popup's two location strings).
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local SURFACES = { "detached", "rowTooltip", "broker", "journal" }

--- A recursive compare: answers nil when a and b deep-equal, else the first differing path.
local function deepDiff(a, b, path)
    if type(a) ~= "table" or type(b) ~= "table" then
        if a ~= b then return path end
        return nil
    end
    for k, v in pairs(a) do
        local d = deepDiff(v, b[k], path .. "." .. tostring(k)) if d then return d end
    end
    for k in pairs(b) do
        if a[k] == nil then return path .. "." .. tostring(k) end
    end
    return nil
end

--- Run `fn()` with NS.Broker.HideTooltip counted (the real one restored after); answers the count.
local function countHides(fn)
    local Br = NS.Broker
    local real, hides = Br.HideTooltip, 0
    Br.HideTooltip = function() hides = hides + 1 end
    local ok, err = pcall(fn)
    Br.HideTooltip = real
    if not ok then error(err, 0) end
    return hides
end

-- (e) Options, S7a: the Main window tab ------------------------------------------------------------

-- Every path the Bars page drew before #1 (Bar, Colors, Text, Marks and Icons, the session-only
-- template preset included). The Main window tab is that set, no row lost and none added, but for
-- bars.markersTooltip, which moved to Bars > Main window tooltip > Marks at S7b (design §4.5).
local MAIN_GOLDEN = {
    "bars.height", "bars.rowHeight",
    "bars.fillDirection", "bars.barTexture", "bars.barAlpha", "bars.barColor", "bars.useClassColorBar",
    "bars.barTextureFromSkin", "bars.barColorFromSkin",
    "bars.bgColor", "bars.useClassColorBg", "bars.bgColorFromSkin",
    "bars.border", "bars.borderStyle", "bars.borderSize", "bars.borderColor", "bars.useClassColorBorder",
    "bars.borderStyleFromSkin", "bars.borderColorFromSkin",
    "bars.colorMode", "bars.colors.fromSkin", "bars.colors.primary", "bars.colors.secondary",
    "bars.colors.weapon", "bars.colors.other", "bars.colors.stats", "bars.colors.bonusTemp",
    "bars.colors.bonusPerm",
    "bars.rowDisplay", "bars.textPreset", "bars.textTemplate", "bars.textAnchor",
    "bars.font", "bars.fontSize", "bars.fontColor", "bars.useClassColorFont", "bars.fontFlags",
    "bars.fontShadow", "bars.fontFromSkin", "bars.fontColorFromSkin", "bars.fontShadowFromSkin",
    "bars.tierColors", "bars.markersWindow", "bars.timer", "bars.spark",
    "icons.show", "icons.size", "icons.zoom",
    "icons.border", "icons.borderStyle", "icons.borderSize", "icons.borderColor", "icons.useClassColorBorder",
    "icons.borderStyleFromSkin", "icons.borderColorFromRow", "icons.borderColorFromSkin",
}

local function mainTabRows()
    local out = {}
    for _, r in ipairs(NS.SchemaForPage("bars")) do
        if r.group == NS.L["Main window"] then out[#out + 1] = r end
    end
    return out
end

test("surface looks (e): the Main window tab holds every Bars path of before, Size first, in the §4.1 order", function()
    -- red under: the Bars page's five tabs of before (Bar, Colors, Text, Marks, Icons), a row lost or
    -- added in the flattening, Color mode left in its own subsection, or a subsection out of order.
    local L = NS.L
    local mine = mainTabRows()
    local want, got = {}, {}
    for _, p in ipairs(MAIN_GOLDEN) do want[p] = true end
    for _, r in ipairs(mine) do
        assertTrue(r.path ~= nil, "every Main window row carries a path")
        assertTrue(got[r.path] == nil, "drawn once: " .. tostring(r.path))
        got[r.path] = true
        assertTrue(want[r.path], "a path the Bars page did not draw before: " .. tostring(r.path))
    end
    for _, p in ipairs(MAIN_GOLDEN) do assertTrue(got[p], "kept on the Main window tab: " .. p) end
    assertEqual(#mine, #MAIN_GOLDEN, "the Main window tab's row count")
    assertEqual(NS.SchemaForPage("bars")[1].group, L["Main window"], "the Main window tab comes first")
    -- The subsections, each one contiguous run, in §4.1's order.
    local ORDER = { L["Size"], L["Fill"], L["Content"], L["Font"], L["Background"], L["Bar border"],
                    L["Colors"], L["Marks"], L["Icon"], L["Icon border"] }
    local runs, seen = {}, {}
    for _, r in ipairs(mine) do
        assertTrue(r.subgroup ~= nil, "every Main window row sits in a subsection: " .. r.path)
        if runs[#runs] ~= r.subgroup then
            assertTrue(not seen[r.subgroup], "one run per subsection: " .. tostring(r.subgroup))
            seen[r.subgroup] = true
            runs[#runs + 1] = r.subgroup
        end
    end
    assertEqual(table.concat(runs, " | "), table.concat(ORDER, " | "), "the §4.1 subsection order")
    assertEqual(mine[1].path, "bars.height", "Size first: the bar height")
    assertEqual(mine[2].path, "bars.rowHeight", "then the row height")
    assertEqual(mine[3].subgroup, L["Fill"], "Size holds the two heights alone")
    local by = {}
    for _, r in ipairs(mine) do by[r.path] = r end
    assertEqual(by["bars.colorMode"].subgroup, L["Colors"], "Color mode is merged into Colors")
    assertTrue(by["bars.markersTooltip"] == nil, "the row tooltip's thresholds left for its own tab (S7b)")
    assertEqual(by["icons.borderColorFromRow"].subgroup, L["Icon border"], "the row's color under Icon border")
end)

test("surface looks (e): the Main window tab's descriptions name no retired tab (§21) and are true of main", function()
    -- red under: today's "(Colors)" and "(Bar > Fill)" parentheses, the markersWindow text naming the
    -- journal (the Journal draws no markers), or the trainer popup sentence dropped from main's tierColors.
    local function desc(path) return NS.FindSchemaRow(path).desc end
    -- The composer appends its class-color note to a color row's tooltip (OptionsCompose withTooltip).
    local tip = NS.FindSchemaRow("bars.barColor").tooltip or ""
    local want = "The color the bar is drawn in while Color mode is Flat, and a capped currency's bar in every mode. Not read while Use the skin's color is on."
    assertEqual(tip:sub(1, #want), want, "the Bar color tooltip")
    assertEqual(desc("bars.colorMode"),
        "How a bar's fill is colored: by its category, by progress to its cap, by the chance of a skill-up, or one flat color (Bar color).")
    assertEqual(desc("bars.tierColors"),
        "Draw a profession's bar to 300 whatever its cap, its fill split by rank tier: Apprentice to 75 in its category's color, then Journeyman, Expert and Artisan each a shade darker. The trainer popup's rank headings take the same shades. Works only while Color mode is By category.")
    assertEqual(desc("bars.markersWindow"),
        "A stat's marks (the hit cap, the resist cap, crit immunity) on its bar in the main window, and on the bars of every tab linked to it: Bars > Detached windows and Bars > LDB tooltip.")
end)

test("surface looks (e): no source string names a retired Bars tab (the §4.3 rename grep, gate 1)", function()
    -- red under: any of the swept comments or strings still naming Bars > Icons, Bars > Marks,
    -- Bars > Colors, Bar > Fill, or a parenthesized (Colors) / (Marks) / (Icons) / (Text).
    local files = {}
    for _, f in ipairs(T.loadedAddonFiles) do
        if f:match("^core/") or f:match("^modules/") or f:match("^locales/") or f:match("^settings/") then
            files[#files + 1] = f
        end
    end
    assertTrue(#files > 20, "the four trees are walked")
    local pats = { "%(Colors%)", "%(Marks%)", "%(Icons%)", "%(Text%)", "%f[%w]Bar > Fill%f[%W]" }
    for _, tab in ipairs({ "Bar", "Colors", "Text", "Marks", "Icons" }) do
        pats[#pats + 1] = "Bars > " .. tab .. "%f[%W]"
    end
    local hits = {}
    for _, f in ipairs(files) do
        local fh = assert(io.open(f, "rb"), f)
        local n = 0
        for line in fh:lines() do
            n = n + 1
            for _, p in ipairs(pats) do
                if line:find(p) then hits[#hits + 1] = f .. ":" .. n end
            end
        end
        fh:close()
    end
    assertEqual(table.concat(hits, ", "), "", "lines naming a retired tab")
end)

-- (e), (b), (g) Options, S7b: the four surface tabs ---------------------------------------------

local L = NS.L
local TABS = { L["Main window"], L["Detached windows"], L["Main window tooltip"], L["LDB tooltip"], L["Journal"] }
local TAB = { detached = TABS[2], rowTooltip = TABS[3], broker = TABS[4], journal = TABS[5] }
local SWITCH_DESC = "Draw this tab's bars with the look set on Bars > Main window. While this is on, the dimmed rows below are not read."
local HINT = "Linked to Main window. Untick Link to Main window above to give this tab its own look."
local WINDOW_ONLY = { path = "tooltips.ldb.style", equals = "window" }
local CLASSIC_ONLY = { path = "tooltips.ldb.style", equals = "classic" }
local SIZE_ROWS = { "bars.height", "bars.rowHeight" }
-- Each surface's own rows (design §4.4, §4.5): on its tab, never behind the switch.
-- The source picker (S7c, design §4.6) is the tab's own too: session-only, and the copy works while linked.
local OWN = {
    detached   = { "surfaces.detached.copyFrom" },
    -- The tooltips' bar widths and font sizes joined their Size (the settings rework of 2026-12-09).
    rowTooltip = { "bars.tooltipHeight", "bars.tooltipRowHeight", "tooltips.row.barWidth", "tooltips.row.fontSize",
                   "bars.markersTooltip", "surfaces.rowTooltip.copyFrom" },
    broker     = { "bars.miniHeight", "bars.brokerRowHeight", "tooltips.ldb.barWidth", "tooltips.ldb.fontSize",
                   "surfaces.broker.copyFrom" },
    journal    = { "bars.journalHeight", "surfaces.journal.copyFrom" },
}
-- §4.4's applies matrix: the main look rows (relative to main's paths) a surface does not draw.
local TEXT_ROWS = { "bars.rowDisplay", "bars.textPreset", "bars.textTemplate", "bars.textAnchor", "bars.font",
    "bars.fontSize", "bars.fontColor", "bars.useClassColorFont", "bars.fontFlags", "bars.fontShadow",
    "bars.fontFromSkin", "bars.fontColorFromSkin", "bars.fontShadowFromSkin" }
local OMIT = { detached = {}, broker = {}, rowTooltip = { "bars.markersWindow", "bars.timer" },
               journal = { "bars.tierColors", "bars.markersWindow", "bars.timer", "bars.colors.bonusTemp",
                           "bars.colors.bonusPerm" } }
for _, s in ipairs({ "rowTooltip", "journal" }) do
    for _, p in ipairs(TEXT_ROWS) do OMIT[s][#OMIT[s] + 1] = p end
end
local NO_ICONS = { rowTooltip = true, journal = true }

local function aceGUI() return M.__libs["AceGUI-3.0"] end
local function linkPath(s) return "surfaces." .. s .. ".linked" end
local function set(list) local t = {} for _, v in ipairs(list) do t[v] = true end return t end

--- The Bars rows of one tab, in declaration order.
local function tabRows(label)
    local out = {}
    for _, r in ipairs(NS.SchemaForPage("bars")) do
        if r.group == label then out[#out + 1] = r end
    end
    return out
end

--- Main's path for a surface's mirror path, or nil for a path that is no mirror.
local function mainTwin(s, path)
    local rest = path:match("^surfaces%." .. s .. "%.bars%.(.+)$")
    if rest then return "bars." .. rest end
    rest = path:match("^surfaces%." .. s .. "%.icons%.(.+)$")
    if rest then return "icons." .. rest end
    return nil
end

--- The rows of surface `s`'s tab that mirror a main look row.
local function mirrorRows(s)
    local out = {}
    for _, r in ipairs(tabRows(TAB[s])) do
        if r.path and mainTwin(s, r.path) then out[#out + 1] = r end
    end
    return out
end

--- The value at `path` in the defaults tree.
local function defaultAt(path)
    local t = NS.defaults.profile
    for seg in path:gmatch("[^.]+") do
        if type(t) ~= "table" then return nil end
        t = t[seg]
    end
    return t
end

--- The library's own reading of a row's `disabledIf` (OptionsWidgets isDisabled, no page lock).
local function dimmed(row)
    local cond = row.disabledIf
    if cond == nil then return false end
    if type(cond) == "function" then
        local ok, v = pcall(cond, row)
        return (ok and v) and true or false
    end
    if row.path == nil and type(row.get) == "function" then return row.get(cond) and true or false end
    return NS.GetSetting(cond) and true or false
end

--- The widgets `from` onward that one render drew and still holds.
local function drawn(from, wtype, label)
    local out = {}
    local list = aceGUI().__created
    for i = from + 1, #list do
        local w = list[i]
        if w.type == wtype and not w.__released and (label == nil or w.labelText == label or w.text == label) then
            out[#out + 1] = w
        end
    end
    return out
end

local function headings(from)
    local out = {}
    for _, h in ipairs(drawn(from, "Heading")) do out[#out + 1] = h.text end
    return out
end

--- Show the Bars page on `tab`; answers the panel and the index its render starts after.
local function showBars(tab)
    local panel = M.__subcategories["Bars"]
    panel:Show()
    panel:__fire("OnShow")
    M.__fireTimers()
    local from = #aceGUI().__created
    assertTrue(NS.Helpers.SelectTab("bars", tab), "the tab is selected: " .. tostring(tab))
    return panel, from
end

local function hidePanel(panel)
    panel:Hide()
    panel:__fire("OnHide")
    M.__fireTimers()
end

local function restoreBars()
    NS.ForgetCustomTemplates()
    NS.Helpers.RestoreDefaults("bars")
    NS.SetByPath("tooltips.ldb.style", NS.defaults.profile.tooltips.ldb.style)
    M.__fireTimers()
end

--- Run `fn()` on a panel, then put everything back whatever it raised.
local function onBars(tab, fn)
    local panel, from = showBars(tab)
    local ok, err = pcall(fn, panel, from)
    hidePanel(panel)
    restoreBars()
    if not ok then error(err, 0) end
end

--- A case that changes settings: whatever it raises, the Bars page, the Tooltip style and this session's
--- Custom choices go back to their defaults, so no later case starts from its leftovers.
local function testBars(name, fn)
    test(name, function()
        local ok, err = pcall(fn)
        restoreBars()
        if not ok then error(err, 0) end
    end)
end

testBars("surface looks (e): the Bars page's tabs are the five surfaces, Main window first (§4.1)", function()
    -- red under: the Bars page holding the Main window tab alone (S7a), or a surface tab out of order.
    local order, seen = {}, {}
    for _, r in ipairs(NS.SchemaForPage("bars")) do
        if not seen[r.group] then seen[r.group] = true order[#order + 1] = r.group end
    end
    assertEqual(table.concat(order, " | "), table.concat(TABS, " | "), "the tab strip's order")
end)

testBars("surface looks (e): each surface tab opens with Link to Main window, then the hint, unheaded", function()
    -- red under: no switch row, a switch with the first draft's "except the heights" text, a hint under a
    -- heading or with a per-tab noun, or a hint shown whatever the switch says.
    for _, s in ipairs(SURFACES) do
        local rows = tabRows(TAB[s])
        local sw, hint = rows[1], rows[2]
        assertTrue(sw ~= nil, TAB[s] .. ": the tab has rows")
        assertEqual(sw.path, linkPath(s), TAB[s] .. ": the switch first")
        assertEqual(sw.type, "bool", s)
        assertEqual(sw.label, "Link to Main window", s)
        assertEqual(sw.desc, SWITCH_DESC, s)
        assertEqual(sw.default, true, s .. ": linked by default")
        assertTrue(sw.subgroup == nil, s .. ": the switch is unheaded (U-05b)")
        assertEqual(hint.type, "note", s .. ": then the hint")
        assertTrue(hint.path == nil and hint.subgroup == nil, s .. ": the hint has no path and no heading")
        assertEqual(hint.text, HINT, s)
        assertEqual(deepDiff(hint.shownWhen, { path = linkPath(s), equals = true }, "shownWhen"), nil,
            s .. ": the hint shows while linked")
    end
end)

testBars("surface looks (e): the hint goes when the switch widget unticks, and comes back when it ticks", function()
    -- red under: a hint with no shownWhen (it stays), or one shown on the wrong value.
    for _, s in ipairs(SURFACES) do
        onBars(TAB[s], function(_, from)
            assertEqual(#drawn(from, "Label", HINT), 1, TAB[s] .. ": the hint is drawn while linked")
            local sw = drawn(from, "CheckBox", "Link to Main window")
            assertEqual(#sw, 1, TAB[s] .. ": the switch is drawn")
            sw[1]:__fire("OnValueChanged", false)
            local mark = #aceGUI().__created
            M.__fireTimers()
            assertEqual(NS.GetSetting(linkPath(s)), false, s .. ": the widget wrote the switch")
            assertTrue(#drawn(mark, "CheckBox", "Link to Main window") == 1, s .. ": the page drew again")
            assertEqual(#drawn(mark, "Label", HINT), 0, s .. ": unlinked, no hint")
            sw = drawn(mark, "CheckBox", "Link to Main window")
            sw[1]:__fire("OnValueChanged", true)
            mark = #aceGUI().__created
            M.__fireTimers()
            assertEqual(#drawn(mark, "Label", HINT), 1, s .. ": linked again, the hint is back")
        end)
    end
end)

--- The mirror paths surface `s` should carry: main's look rows re-prefixed, less its OMIT list and, on a surface
--- without icons, the icon rows (CL-4: split out of the case below to keep it under CCN 15).
local function wantedMirrors(s, mainLook)
    local omit = set(OMIT[s])
    local want = {}
    for _, p in ipairs(mainLook) do
        local skip = omit[p] or (NO_ICONS[s] and p:match("^icons%."))
        if not skip then
            want[(p:gsub("^bars%.", "surfaces." .. s .. ".bars."):gsub("^icons%.", "surfaces." .. s .. ".icons."))] = true
        end
    end
    return want
end

--- Surface `s`'s tab carries exactly `want` besides its link switch and its own rows, and its own rows sit on it.
local function assertMirrors(s, want)
    local own = set(OWN[s])
    local got = {}
    for _, r in ipairs(tabRows(TAB[s])) do
        if r.path and r.path ~= linkPath(s) and not own[r.path] then
            assertTrue(want[r.path], TAB[s] .. ": a row the surface does not draw, or no mirror: " .. r.path)
            got[r.path] = true
        end
    end
    for p in pairs(want) do assertTrue(got[p], TAB[s] .. ": main's look row has no mirror: " .. p) end
    for _, p in ipairs(OWN[s]) do
        local r = NS.FindSchemaRow(p)
        assertTrue(r ~= nil and r.group == TAB[s] and r.page == "bars", p .. " sits on " .. TAB[s])
    end
end

testBars("surface looks (b): each tab's mirror rows are main's look re-prefixed, less what it does not draw", function()
    -- red under: a main look row with no mirror on a tab that draws it, or a row a surface does not draw
    -- generated anyway (the §4.4 applies matrix: an inert row, options-ui-§16/§22).
    local mainLook = {}
    for _, r in ipairs(mainTabRows()) do
        if not set(SIZE_ROWS)[r.path] then mainLook[#mainLook + 1] = r.path end
    end
    assertTrue(#mainLook > 40, "main's look rows are walked")
    for _, s in ipairs(SURFACES) do assertMirrors(s, wantedMirrors(s, mainLook)) end
end)

testBars("surface looks (b): every stored mirror row's default deep-equals its path's default; the carve-out is exact", function()
    -- red under: a mirror composed with main's defaults table typed in, a default that drifts from
    -- defaults/Profile.lua, a hint note given a path, or a stored row marked sessionOnly.
    local skipped = {}
    for _, r in ipairs(NS.SchemaForPage("bars")) do
        if r.path == nil or r.sessionOnly then
            skipped[#skipped + 1] = r.path or ("note:" .. tostring(r.group))
        else
            assertEqual(deepDiff(r.default, defaultAt(r.path), r.path), nil, "the row's default and the AceDB seed agree: " .. r.path)
        end
    end
    table.sort(skipped)
    local want = { "bars.textPreset", "surfaces.broker.bars.textPreset", "surfaces.detached.bars.textPreset" }
    for _, s in ipairs(SURFACES) do
        want[#want + 1] = "note:" .. TAB[s]
        want[#want + 1] = "surfaces." .. s .. ".copyFrom"
    end
    want[#want + 1] = "note:" .. TAB.broker   -- the LDB Size note naming Broker > Tooltip (2026-12-09)
    want[#want + 1] = "note:" .. TAB.broker   -- the LDB Classic note naming the hidden rows (options-ui-§22)
    table.sort(want)
    assertEqual(table.concat(skipped, ", "), table.concat(want, ", "),
        "exactly the preset pickers, the source pickers, one hint note per surface tab and the LDB Size and Classic notes are skipped")
    local errors, resolved, missing = NS.ValidateSchema()
    assertEqual(errors, 0, "ValidateSchema: no error")
    assertEqual(missing, 0, "ValidateSchema: every path resolves")
    assertTrue(resolved > 400, "and the rows resolve")
end)

testBars("surface looks (e): every mirror row is dimmed while linked, and reads as its main twin when unlinked", function()
    -- red under: no gate (a mirror row live while main draws the surface), a gate that drops the
    -- composer's own dims (a fromSkin picker lifted when unlinked), or one that never lifts.
    for _, s in ipairs(SURFACES) do
        local mirrors = mirrorRows(s)
        assertTrue(#mirrors > 15, s .. ": mirror rows")
        for _, r in ipairs(mirrors) do
            assertTrue(dimmed(r), "linked: " .. r.path)
        end
        NS.SetByPath(linkPath(s), false)
        for _, r in ipairs(mirrors) do
            local twin = NS.FindSchemaRow(mainTwin(s, r.path))
            assertTrue(twin ~= nil, "a twin on main: " .. r.path)
            assertEqual(dimmed(r), dimmed(twin), "unlinked, the prior dim alone: " .. r.path)
        end
        NS.SetByPath(linkPath(s), true)
    end
    restoreBars()
end)

testBars("surface looks (e): the gate keeps the prior dims: a fromSkin companion, Show icons, a falsy and a function prior", function()
    -- red under: an `a and b or c` gate (a falsy get falls through to the settings path), a gate that
    -- ignores a function prior or raises with it, or one that drops a path prior.
    local s = "detached"
    NS.SetByPath(linkPath(s), false)
    local tex = NS.FindSchemaRow("surfaces.detached.bars.barTexture")
    NS.SetByPath("surfaces.detached.bars.barTextureFromSkin", true)
    assertTrue(dimmed(tex), "the skin's texture companion on: the picker stays dimmed")
    NS.SetByPath("surfaces.detached.bars.barTextureFromSkin", false)
    assertTrue(not dimmed(tex), "companion off: the picker lifts")
    for _, p in ipairs({ "surfaces.detached.icons.size", "surfaces.detached.icons.zoom" }) do
        NS.SetByPath("surfaces.detached.icons.show", false)
        assertTrue(dimmed(NS.FindSchemaRow(p)), "Show icons off dims " .. p)
        NS.SetByPath("surfaces.detached.icons.show", true)
        assertTrue(not dimmed(NS.FindSchemaRow(p)), "Show icons on lifts " .. p)
    end
    assertEqual(type(NS.GateOnLink), "function", "the gate is the page's one seam (settings/Bars.lua)")
    -- A path-less composed row reads its prior through its own get: false there, though the settings
    -- path the prior names answers true.
    NS.SetByPath("surfaces.detached.bars.spark", true)
    local falsy = NS.GateOnLink({ { get = function() return false end, set = function() end,
                                    disabledIf = "surfaces.detached.bars.spark" } }, linkPath(s))[1]
    assertTrue(not dimmed(falsy), "a falsy prior through the row's own get stays enabled")
    local yes = NS.GateOnLink({ { path = "x.yes", disabledIf = function() return true end } }, linkPath(s))[1]
    local no = NS.GateOnLink({ { path = "x.no", disabledIf = function() return false end } }, linkPath(s))[1]
    local raise = NS.GateOnLink({ { path = "x.raise", disabledIf = function() error("boom") end } }, linkPath(s))[1]
    assertTrue(dimmed(yes), "a function prior answering true stays dimmed")
    assertTrue(not dimmed(no), "a function prior answering false is enabled")
    assertTrue(not dimmed(raise), "a function prior that raises is enabled")
    NS.SetByPath(linkPath(s), true)
    assertTrue(dimmed(no) and dimmed(falsy), "linked, the gate dims whatever the prior says")
    -- The composer's own function priors (the bar border's style, OptionsCompose governed) are honored.
    local style = NS.FindSchemaRow("surfaces.detached.bars.borderStyle")
    assertEqual(type(style.disabledIf), "function", "a gated row's disabledIf is a predicate")
    restoreBars()
end)

testBars("surface looks (e): a swatch and its class-color companion are dimmed while linked (F1)", function()
    -- red under: a gate that skips the class-color pair (anti-pattern #74's exemption: the surface is
    -- drawn by someone else while linked).
    for _, s in ipairs(SURFACES) do
        for _, k in ipairs({ "barColor", "useClassColorBar", "bgColor", "useClassColorBg", "borderColor",
                             "useClassColorBorder" }) do
            local r = NS.FindSchemaRow("surfaces." .. s .. ".bars." .. k)
            assertTrue(r ~= nil and dimmed(r), s .. ": " .. k .. " dimmed while linked")
        end
    end
end)

testBars("surface looks (e): unticking the switch widget lifts the tab's rows in place, before the next frame", function()
    -- red under: a gate that only reads at render (the rows stay dimmed until a re-render), or a switch
    -- written through a path that runs no refresher.
    onBars(TAB.detached, function(_, from)
        local fill = drawn(from, "Dropdown", L["Fill direction"])[1]
        local spark = drawn(from, "CheckBox", L["Spark"])[1]
        local hint = drawn(from, "Label", HINT)[1]
        assertTrue(fill and spark and hint, "the Detached tab's rows are drawn")
        assertTrue(fill.disabled and spark.disabled, "dimmed while linked")
        local sw = drawn(from, "CheckBox", "Link to Main window")[1]
        local mark = #aceGUI().__created
        sw:__fire("OnValueChanged", false)
        assertTrue(not fill.disabled and not spark.disabled, "lifted in place by the widget write")
        assertEqual(#aceGUI().__created, mark, "no re-render yet")
        assertTrue(not hint.__released, "the hint is still drawn until the frame flushes")
        M.__fireTimers()
        assertEqual(#drawn(mark, "Label", HINT), 0, "the next frame drops the hint")
    end)
end)

testBars("surface looks (e): the switch, the hint, the Size rows and the tooltip's thresholds are never dimmed", function()
    -- red under: a gate wrapped over a surface's own rows (a height or the tooltip's thresholds dimmed
    -- while linked, though always read).
    for _, s in ipairs(SURFACES) do
        local rows = tabRows(TAB[s])
        assertTrue(rows[1].disabledIf == nil, s .. ": the switch")
        assertTrue(rows[2].disabledIf == nil, s .. ": the hint")
        for _, p in ipairs(OWN[s]) do
            assertTrue(NS.FindSchemaRow(p).disabledIf == nil, s .. ": " .. p)
        end
    end
end)

testBars("surface looks (e): the applies matrix (§4.4): the Journal's Fill ends in its height and spark", function()
    -- red under: inert rows on the Journal (rank tiers, thresholds, timer, bonus swatches) or the Main
    -- window tooltip (timer), a one-row Marks left on the Journal, or the LDB timer shown under Classic.
    local journal = tabRows(TAB.journal)
    local fill, marks = {}, 0
    for _, r in ipairs(journal) do
        if r.subgroup == L["Fill"] then fill[#fill + 1] = r.path end
        if r.subgroup == L["Marks"] then marks = marks + 1 end
    end
    assertEqual(marks, 0, "the Journal tab has no Marks subsection")
    assertEqual(fill[1], "surfaces.journal.bars.fillDirection", "Fill opens with the direction")
    assertEqual(fill[#fill - 1], "bars.journalHeight", "then the bar block, then the Journal's height")
    assertEqual(fill[#fill], "surfaces.journal.bars.spark", "and the Spark last")
    for _, k in ipairs({ "tierColors", "markersWindow", "timer", "colors.bonusTemp", "colors.bonusPerm" }) do
        assertTrue(NS.FindSchemaRow("surfaces.journal.bars." .. k) == nil, "the Journal draws no " .. k)
    end
    assertTrue(NS.FindSchemaRow("surfaces.rowTooltip.bars.timer") == nil, "the row tooltip draws no timer")
    local timer = NS.FindSchemaRow("surfaces.broker.bars.timer")
    assertEqual(deepDiff(timer.shownWhen, WINDOW_ONLY, "shownWhen"), nil, "the LDB timer is the Main window style's")
    assertEqual(NS.FindSchemaRow("bars.markersTooltip").group, TAB.rowTooltip, "the tooltip's thresholds")
    assertEqual(NS.FindSchemaRow("bars.markersTooltip").subgroup, L["Marks"], "under its Marks")
end)

testBars("surface looks (e): the LDB tab's Main-window-only rows are hidden under Classic, its heights under Main window", function()
    -- red under: those rows dimmed instead of hidden (options-ui-§22), or the Classic heights shown under
    -- the Main window style, which reads main's heights.
    local onlyWindow = { "surfaces.broker.bars.textPreset", "surfaces.broker.bars.textAnchor",
        "surfaces.broker.bars.font", "surfaces.broker.bars.fontSize", "surfaces.broker.bars.fontColor",
        "surfaces.broker.bars.fontShadowFromSkin", "surfaces.broker.bars.timer", "surfaces.broker.icons.show",
        "surfaces.broker.icons.size", "surfaces.broker.icons.borderColorFromRow", "surfaces.broker.icons.borderStyle" }
    for _, p in ipairs(onlyWindow) do
        assertEqual(deepDiff(NS.FindSchemaRow(p).shownWhen, WINDOW_ONLY, "shownWhen"), nil, p)
    end
    for _, p in ipairs({ "bars.miniHeight", "bars.brokerRowHeight" }) do
        assertEqual(deepDiff(NS.FindSchemaRow(p).shownWhen, CLASSIC_ONLY, "shownWhen"), nil, p)
    end
    assertTrue(NS.FindSchemaRow("surfaces.broker.bars.rowDisplay").shownWhen == nil, "Rows show: both styles")
    NS.SetByPath("tooltips.ldb.style", "classic")
    onBars(TAB.broker, function(_, from)
        assertEqual(#drawn(from, "Dropdown", L["Text position"]), 0, "Classic: no text position")
        assertEqual(#drawn(from, "CheckBox", L["Show icons"]), 0, "Classic: no icons")
        assertEqual(#drawn(from, "CheckBox", L["Expiry timer"]), 0, "Classic: no timer")
        assertEqual(#drawn(from, "Slider", L["Bar height (px)"]), 1, "Classic: its bar height")
    end)
    NS.SetByPath("tooltips.ldb.style", "window")
    onBars(TAB.broker, function(_, from)
        assertEqual(#drawn(from, "Dropdown", L["Text position"]), 1, "Main window: the text position")
        assertEqual(#drawn(from, "CheckBox", L["Show icons"]), 1, "Main window: the icons")
        assertEqual(#drawn(from, "CheckBox", L["Expiry timer"]), 1, "Main window: the timer")
        assertEqual(#drawn(from, "Slider", L["Bar height (px)"]), 0, "Main window: no Classic heights")
    end)
end)

testBars("surface looks (e): the LDB Custom text box shows only under Main window and Custom (L1, shownWhen.all)", function()
    -- As ruled (L1): the box shows while the preset reads Custom AND the style is Main window, the AND form
    -- of OptionsSwitch minor 2 (LibKa0s#125, RV124A-CL). red under: the preset condition alone (the box
    -- drawn inert under Classic, the retired Documented deviation), a hand-rolled AND, or the box losing
    -- its preset condition.
    local box = NS.FindSchemaRow("surfaces.broker.bars.textTemplate")
    assertEqual(deepDiff(box.shownWhen, { all = {
        { path = "surfaces.broker.bars.textPreset", equals = NS.CUSTOM_PRESET }, WINDOW_ONLY } },
        "shownWhen"), nil, "the box's shownWhen is both clauses")
    local main = NS.FindSchemaRow("bars.textTemplate")
    assertEqual(deepDiff(main.shownWhen, { path = "bars.textPreset", equals = NS.CUSTOM_PRESET }, "shownWhen"), nil,
        "the main window's box keeps its preset condition alone: no style there")
    local want = { classic = { custom = 0, preset = 0 }, window = { custom = 1, preset = 0 } }
    for _, style in ipairs({ "classic", "window" }) do
        NS.SetByPath("tooltips.ldb.style", style)
        NS.SetByPath("surfaces.broker.bars.textTemplate", "{rank} of {max} odd")
        onBars(TAB.broker, function(_, from)
            assertEqual(#drawn(from, "EditBox", L["Custom text"]), want[style].custom,
                style .. ": a custom template draws the box only under Main window")
        end)
        NS.SetByPath("tooltips.ldb.style", style)   -- onBars put the page back: the stored preset template
        onBars(TAB.broker, function(_, from)
            assertEqual(#drawn(from, "EditBox", L["Custom text"]), want[style].preset, style .. ": a preset template hides it")
        end)
    end
end)

testBars("surface looks (e): no orphan heading: a subsection whose rows are hidden draws no heading", function()
    -- red under: a heading drawn by hand, or rows hidden with a heading left over them.
    NS.SetByPath("tooltips.ldb.style", "classic")
    onBars(TAB.broker, function(_, from)
        assertEqual(table.concat(headings(from), " | "), table.concat({ L["Size"], L["Fill"], L["Content"],
            L["Background"], L["Bar border"], L["Colors"], L["Marks"], L["Copy settings from"] }, " | "),
            "Classic: no Font, Icon or Icon border heading (Content keeps Rows show)")
    end)
    NS.SetByPath("tooltips.ldb.style", "window")
    onBars(TAB.broker, function(_, from)
        -- The settings rework of 2026-12-09 (amendment 1): under Main window the Size heading keeps one
        -- note naming where the style is picked, and none of the four Classic sliders.
        assertEqual(table.concat(headings(from), " | "), table.concat({ L["Size"], L["Fill"], L["Content"], L["Font"],
            L["Background"], L["Bar border"], L["Colors"], L["Marks"], L["Icon"], L["Icon border"],
            L["Copy settings from"] }, " | "), "Main window style: Size holds the note alone")
        assertEqual(#drawn(from, "Label", L["These sizes apply in the Classic style. Tooltip style is on Broker > Tooltip > Style and size."]), 1,
            "the Size note is drawn")
        assertEqual(#drawn(from, "Slider", L["Row height (px)"]), 0, "no Classic row height")
        assertEqual(#drawn(from, "Slider", L["Bar width (px)"]), 0, "no Classic bar width")
    end)
    NS.SetByPath("tooltips.ldb.style", "classic")
    onBars(TAB.broker, function(_, from)
        assertEqual(#drawn(from, "Label", L["These sizes apply in the Classic style. Tooltip style is on Broker > Tooltip > Style and size."]), 0,
            "Classic: no Size note")
        -- options-ui-§22 (v2.129.0, a selector on another page or tab): the rows Classic hides are named
        -- in Content, with where the style is picked. red under: no note, the rows gone unexplained.
        local hiddenNames = NS.JoinList({ L["Bar text"], L["Text position"], L["Font"], L["Icon"],
            L["Icon border"], L["Expiry timer"] })
        assertEqual(#drawn(from, "Label", L["These apply in the Main window style alone, so the Classic style hides them here: %s. Tooltip style is on Broker > Tooltip > Style and size."]:format(hiddenNames)), 1,
            "Classic: Content names the hidden rows and the style's location")
    end)
    NS.SetByPath("tooltips.ldb.style", "window")
    onBars(TAB.broker, function(_, from)
        local n = 0
        for _, w in ipairs(drawn(from, "Label")) do
            if (w.text or ""):find("Tooltip style is on Broker > Tooltip > Style and size.", 1, true) then n = n + 1 end
        end
        assertEqual(n, 1, "Main window style: the Size note alone, no Classic note")
    end)
    NS.SetByPath("tooltips.ldb.style", "window")
    onBars(TAB.journal, function(_, from)
        assertEqual(table.concat(headings(from), " | "), table.concat({ L["Fill"], L["Background"],
            L["Bar border"], L["Colors"], L["Copy settings from"] }, " | "), "the Journal: no Marks heading")
    end)
end)

testBars("surface looks (e): a Tooltip style change on Broker > Tooltip reaches the hidden Bars page", function()
    -- red under: the Bars page not marked dirty by the other page's widget write (it would show
    -- Classic's rows until something else re-rendered it).
    NS.SetByPath("tooltips.ldb.style", "classic")
    local bars, from = showBars(TAB.broker)
    assertEqual(#drawn(from, "Dropdown", L["Text position"]), 0, "Classic: hidden")
    hidePanel(bars)
    local tips = M.__subcategories["Broker"]
    tips:Show()
    tips:__fire("OnShow")
    from = #aceGUI().__created
    assertTrue(NS.Helpers.SelectTab("broker", L["Tooltip"]), "the Broker page's Tooltip tab")
    local style = drawn(from, "Dropdown", L["Tooltip style"])[1]
    assertTrue(style ~= nil, "the Tooltip style dropdown is drawn")
    style:__fire("OnValueChanged", "window")
    hidePanel(tips)
    assertEqual(NS.GetSetting("tooltips.ldb.style"), "window", "the widget wrote the style")
    bars:Show()
    from = #aceGUI().__created
    bars:__fire("OnShow")
    M.__fireTimers()
    assertEqual(#drawn(from, "Dropdown", L["Text position"]), 1, "re-shown, the Main-window-only rows are drawn")
    hidePanel(bars)
    restoreBars()
end)

testBars("surface looks (e): the tooltip sizes and thresholds moved to the Bars page; the Journal's height is bounded as miniHeight", function()
    -- red under: a size left off its tooltip's Bars tab (the Tooltips page retired in the settings rework
    -- of 2026-12-09), or a journalHeight slider whose bounds differ from miniHeight's (migration 20
    -- copies a miniHeight the slider must be able to show).
    assertEqual(#NS.SchemaForPage("tooltips"), 0, "the Tooltips page is gone")
    local TABOF = {
        ["bars.tooltipHeight"] = TAB.rowTooltip, ["bars.tooltipRowHeight"] = TAB.rowTooltip,
        ["tooltips.row.barWidth"] = TAB.rowTooltip, ["tooltips.row.fontSize"] = TAB.rowTooltip,
        ["bars.markersTooltip"] = TAB.rowTooltip,
        ["bars.miniHeight"] = TAB.broker, ["bars.brokerRowHeight"] = TAB.broker,
        ["tooltips.ldb.barWidth"] = TAB.broker, ["tooltips.ldb.fontSize"] = TAB.broker,
    }
    for p, tab in pairs(TABOF) do
        local r = NS.FindSchemaRow(p)
        assertEqual(r.page, "bars", p .. " on the Bars page")
        assertEqual(r.group, tab, p .. " on " .. tab)
        if p ~= "bars.markersTooltip" then assertEqual(r.subgroup, L["Size"], p .. " under Size") end
    end
    local j, m = NS.FindSchemaRow("bars.journalHeight"), NS.FindSchemaRow("bars.miniHeight")
    assertEqual(j.min, 3, "journalHeight min")
    assertEqual(j.max, 16, "journalHeight max")
    assertEqual(j.min, m.min, "as miniHeight's")
    assertEqual(j.max, m.max, "as miniHeight's")
    assertEqual(j.label, L["Bar height (px)"], "labeled Bar height")
    assertEqual(j.desc, "Height of the Alts bars in the Journal window.")
    assertEqual(m.desc, "Height of the bars in the LDB (broker) tooltip, Classic style.")
end)

testBars("surface looks (e): the Bars Defaults resets every tab, each switch and the moved heights; both tooltips say so", function()
    -- red under: a Defaults that misses a surface tab, a switch left off, or a moved height left changed.
    for _, s in ipairs(SURFACES) do NS.SetByPath(linkPath(s), false) end
    NS.SetByPath("surfaces.journal.bars.colorMode", "flat")
    NS.SetByPath("bars.tooltipHeight", NS.defaults.profile.bars.tooltipHeight + 2)
    NS.SetByPath("bars.miniHeight", NS.defaults.profile.bars.miniHeight - 2)
    NS.SetByPath("bars.journalHeight", NS.defaults.profile.bars.journalHeight + 2)
    NS.SetByPath("bars.markersTooltip", not NS.defaults.profile.bars.markersTooltip)
    NS.SetByPath("tooltips.row.barWidth", NS.defaults.profile.tooltips.row.barWidth + 10)
    NS.SetByPath("tooltips.ldb.fontSize", NS.defaults.profile.tooltips.ldb.fontSize + 1)
    NS.Helpers.RestoreDefaults("bars")
    M.__fireTimers()
    for _, s in ipairs(SURFACES) do assertEqual(NS.GetSetting(linkPath(s)), true, s .. " linked again") end
    for _, p in ipairs({ "surfaces.journal.bars.colorMode", "bars.tooltipHeight", "bars.miniHeight",
                         "bars.journalHeight", "bars.markersTooltip", "tooltips.row.barWidth", "tooltips.ldb.fontSize" }) do
        assertEqual(NS.GetSetting(p), defaultAt(p), p .. " reset")
    end
    assertEqual(M.__subcategories["Bars"].defaultsTooltip,
        "Restore every Bars setting on this profile to its default: every tab's look, each Link to Main window, the heights, and the two tooltips' bar widths and font sizes.")
    assertTrue(M.__subcategories["Tooltips"] == nil, "no Tooltips page to say so")
end)

testBars("surface looks (e): no subsection restates its tab's stem, repeats its neighbor, or holds one row", function()
    -- red under: a subsection such as Windows under Detached windows (options-ui-§7, stems included),
    -- two adjacent blocks of one name, or a one-row subsection left unmerged (U-05c).
    local function stems(label)
        local t = {}
        for w in label:lower():gmatch("%a+") do t[(w:gsub("s$", ""))] = true end
        return t
    end
    for _, tab in ipairs(TABS) do
        local tabStems = stems(tab)
        local runs, count = {}, {}
        for _, r in ipairs(tabRows(tab)) do
            if r.subgroup then
                if runs[#runs] ~= r.subgroup then runs[#runs + 1] = r.subgroup end
                count[r.subgroup] = (count[r.subgroup] or 0) + 1
            end
        end
        for i, sub in ipairs(runs) do
            for w in pairs(stems(sub)) do assertTrue(not tabStems[w], tab .. " > " .. sub .. ": shares the stem " .. w) end
            assertTrue(runs[i + 1] ~= sub, tab .. ": two adjacent " .. sub)
            -- Copy settings from is one row and the act the page's hook draws: two widgets under §21's
            -- mandated heading, so U-05c's merge does not apply to it (design §4.6).
            if sub ~= L["Copy settings from"] then
                assertTrue(count[sub] >= 2, tab .. " > " .. sub .. " holds one row")
            end
        end
    end
end)

testBars("surface looks (e): each tab's bar text preset is its own", function()
    -- red under: one presetPath shared by the tabs (a Custom choice on one would show on all).
    restoreBars()
    assertTrue(NS.SetByPath("surfaces.detached.bars.textPreset", NS.CUSTOM_PRESET), "Detached: Custom")
    assertEqual(NS.GetSetting("surfaces.detached.bars.textPreset"), NS.CUSTOM_PRESET, "Detached reads Custom")
    assertTrue(NS.GetSetting("bars.textPreset") ~= NS.CUSTOM_PRESET, "main does not")
    assertTrue(NS.GetSetting("surfaces.broker.bars.textPreset") ~= NS.CUSTOM_PRESET, "the LDB does not")
    assertTrue(NS.SetByPath("surfaces.broker.bars.textPreset", "{rank} / {max}"), "the LDB picks a preset")
    assertEqual(NS.GetSetting("surfaces.broker.bars.textTemplate"), "{rank} / {max}", "the LDB's template")
    assertEqual(NS.GetSetting("bars.textTemplate"), NS.defaults.profile.bars.textTemplate, "main's untouched")
    restoreBars()
end)

testBars("surface looks (e): the mirror descriptions are true of a mirror tab (§4.5)", function()
    -- red under: the trainer popup sentence on a mirror's Rank tier colors (the popup follows main), or
    -- the main markersWindow text naming other tabs on a mirror.
    local tier = "Draw a profession's bar to 300 whatever its cap, its fill split by rank tier: Apprentice to 75 in its category's color, then Journeyman, Expert and Artisan each a shade darker. Works only while Color mode is By category."
    for _, s in ipairs({ "detached", "rowTooltip", "broker" }) do
        assertEqual(NS.FindSchemaRow("surfaces." .. s .. ".bars.tierColors").desc, tier, s .. ": tierColors")
    end
    for _, s in ipairs({ "detached", "broker" }) do
        assertEqual(NS.FindSchemaRow("surfaces." .. s .. ".bars.markersWindow").desc,
            "A stat's marks (the hit cap, the resist cap, crit immunity) on this tab's bars.", s .. ": markersWindow")
    end
    assertEqual(NS.FindSchemaRow("bars.markersTooltip").desc,
        "A stat's marks (the hit cap, the resist cap, crit immunity) on the bar and as lines in the tooltip shown when you hover a row.")
    assertEqual(NS.FindSchemaRow("bars.rowDisplay").desc,
        NS.FindSchemaRow("surfaces.detached.bars.rowDisplay").desc, "Rows show says one thing on every tab")
    assertTrue(not NS.FindSchemaRow("bars.rowDisplay").desc:find("detached", 1, true), "and names no surface")
end)

testBars("surface looks (g): a write to a Bars LDB tab row closes the LDB tooltip once, the switch included", function()
    -- red under: the Bars page's LDB tab not wrapped by NS.ClosesLdb (an open LDB tooltip kept its old look),
    -- or another tab's rows wrapped too.
    local function other(r, v)
        if r.type == "bool" then return not v end
        if r.type == "number" then
            if r.max == nil or v + (r.step or 1) <= r.max then return v + (r.step or 1) end
            return v - (r.step or 1)
        end
        if r.type == "color" then return { 0.11, 0.22, 0.33, 1 } end
        if r.type == "string" and type(r.values) == "table" then
            for _, c in ipairs(r.values) do if c.value ~= v then return c.value end end
        end
        return nil
    end
    local walked, sawSwitch = 0, false
    for _, tab in ipairs({ TAB.broker, TAB.detached }) do
        for _, r in ipairs(tabRows(tab)) do
            if r.path and not r.sessionOnly then
                local was = NS.GetSetting(r.path)
                local v = other(r, was)
                if v ~= nil then
                    local hides = countHides(function()
                        assertTrue(NS.SetByPath(r.path, v), "the write lands: " .. r.path)
                    end)
                    if tab == TAB.broker then
                        walked = walked + 1
                        sawSwitch = sawSwitch or r.path == linkPath("broker")
                        assertEqual(hides, 1, "one close per write: " .. r.path)
                    else
                        assertEqual(hides, 0, "a Detached row closes no LDB tooltip: " .. r.path)
                    end
                    countHides(function() NS.SetByPath(r.path, was) end)
                end
            end
        end
    end
    assertTrue(sawSwitch, "the LDB switch is walked")
    assertTrue(walked > 30, "the LDB tab's rows are walked")
    restoreBars()
end)

-- (e) Options, S7c: Copy settings from (design §4.6, ruling C1) -------------------------------------

local COPY_FROM = L["Copy settings from"]
local COPY_BUTTON = L["Copy settings\226\128\166"]
local POPUP = "CHARACTERLEDGER_COPY_SETTINGS"
local SOURCES = { main = "Bars > Main window", detached = "Bars > Detached windows",
                  rowTooltip = "Bars > Main window tooltip", broker = "Bars > LDB tooltip", journal = "Bars > Journal" }

--- A tab's copy rows, as §4.6 names them: the gated mirror rows that carry a path and are stored.
local function copyRows(s)
    local own = set(OWN[s])
    local out = {}
    for _, r in ipairs(tabRows(TAB[s])) do
        if r.path and not r.sessionOnly and r.path ~= linkPath(s) and not own[r.path] then out[#out + 1] = r end
    end
    return out
end

--- The tooltip a widget shows on hover: the GameTooltip's lines, recorded while OnEnter runs.
local function tooltipOf(w)
    local tip, lines = M.GameTooltip, {}
    rawset(tip, "AddLine", function(_, text) lines[#lines + 1] = text end)
    local ok, err = pcall(w.__fire, w, "OnEnter")
    rawset(tip, "AddLine", nil)
    w:__fire("OnLeave")
    if not ok then error(err, 0) end
    return table.concat(lines, "\n")
end

--- Render surface `s`'s tab and click its Copy settings… button (picking `source` first, when given; the
--- click made in combat when `inCombat`); answers the popup the click showed (nil when none). The page is
--- hidden after, its settings left as the click found them.
local function clickCopy(s, source, inCombat)
    if source then assertTrue(NS.SetByPath("surfaces." .. s .. ".copyFrom", source), "picked " .. source) end
    local panel, from = showBars(TAB[s])
    local realLock, before = M.InCombatLockdown, #M.__popupShows
    local ok, err = pcall(function()
        local btn = drawn(from, "Button", COPY_BUTTON)
        assertEqual(#btn, 1, TAB[s] .. ": the Copy settings button is drawn")
        if inCombat then M.InCombatLockdown = function() return true end end
        btn[1]:__fire("OnClick")
    end)
    M.InCombatLockdown = realLock
    hidePanel(panel)
    if not ok then error(err, 0) end
    return M.__popupShows[before + 1]
end

--- Accept a recorded popup as the client does: its dialog's OnAccept with the popup's data.
local function accept(shown)
    local dialog = M.StaticPopupDialogs[shown.name]
    assertTrue(dialog and type(dialog.OnAccept) == "function", "the dialog accepts")
    dialog.OnAccept(nil, shown.data)
end

--- Run `fn()`, firing the timers it armed; answers how many LAYOUT_CHANGED it sent.
local function countLayout(fn)
    local seen = 0
    local target = NS.NewBusTarget()
    target:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() seen = seen + 1 end)
    local ok, err = pcall(function() fn() M.__fireTimers() end)
    target:UnregisterMessage(NS.MSG.LAYOUT_CHANGED)
    if not ok then error(err, 0) end
    return seen
end

--- Run `fn()` with every NS.SetByPath recorded; answers the paths written, in order.
local function recordWrites(fn)
    local real, paths = NS.SetByPath, {}
    NS.SetByPath = function(path, ...) paths[#paths + 1] = path return real(path, ...) end
    local ok, err = pcall(fn)
    NS.SetByPath = real
    if not ok then error(err, 0) end
    return paths
end

testBars("surface looks (e): each surface tab ends with Copy settings from, its picker declaring the heading, the button after it", function()
    -- red under: no section, a heading the act's hook draws by hand (U-05e), a section not last, a picker
    -- offering the tab itself, or one whose entries are informal names instead of §21 location strings.
    assertTrue(NS.FindSchemaRow("surfaces.main.copyFrom") == nil, "the Main window tab copies from nothing")
    for _, s in ipairs(SURFACES) do
        local rows = tabRows(TAB[s])
        local picker = rows[#rows]
        assertEqual(picker.path, "surfaces." .. s .. ".copyFrom", TAB[s] .. ": the source picker is last")
        assertEqual(picker.subgroup, COPY_FROM, s .. ": it declares the Copy settings from heading")
        assertEqual(picker.label, L["Source tab"], s)
        assertEqual(picker.desc, "The tab whose settings Copy settings\226\128\166 brings onto this one.", s)
        assertTrue(picker.sessionOnly == true and type(picker.get) == "function" and type(picker.set) == "function",
            s .. ": session-only, with its own get and set")
        assertEqual(picker.default, "main", s)
        local want, got = { SOURCES.main }, {}
        for _, o in ipairs(SURFACES) do if o ~= s then want[#want + 1] = SOURCES[o] end end
        for _, v in ipairs(picker.values) do
            assertTrue(v.value ~= s, s .. ": never the tab itself")
            got[#got + 1] = v.text
        end
        assertEqual(picker.values[1].value, "main", s .. ": Bars > Main window first")
        assertEqual(table.concat(got, " | "), table.concat(want, " | "), s .. ": the other four tabs")
        assertEqual(NS.GetSetting(picker.path), "main", s .. ": reads Bars > Main window until picked")
        onBars(TAB[s], function(_, from)
            local list, heading, button = aceGUI().__created, nil, nil
            for i = from + 1, #list do
                local w = list[i]
                if w.type == "Heading" and not w.__released then heading = (w.text == COPY_FROM) and i or false end
                if w.type == "Button" and w.text == COPY_BUTTON and not w.__released then button = i end
            end
            assertTrue(heading, TAB[s] .. ": Copy settings from is the last heading drawn")
            assertTrue(button and button > heading, TAB[s] .. ": the button is drawn after it")
        end)
    end
end)

testBars("surface looks (e): each tab's Copy settings tooltip says exactly what is and is not copied", function()
    -- red under: one tooltip for all four tabs (untrue on three), a subsection listed that the tab does not
    -- draw, a tab's own rows missing from Not copied, or the LDB tab without its Classic line.
    local SAME = { "A setting the chosen tab does not show is left as it is.",
                   "The chosen tab's own settings are copied, even while its Link to Main window is on." }
    local LAST = "While Link to Main window is on, nothing changes on screen until you untick it."
    local function tip(s, subs, notCopied, extra)
        local t = { "Copies the chosen tab's settings onto " .. SOURCES[s] .. ": " .. subs .. ".",
                    "Not copied: " .. notCopied .. ".", SAME[1], SAME[2] }
        if extra then t[#t + 1] = extra end
        t[#t + 1] = LAST
        return table.concat(t, "\n")
    end
    local WANT = {
        detached = tip("detached", "Fill, Content, Font, Background, Bar border, Colors, Marks, Icon and Icon border",
            "Link to Main window and Source tab"),
        rowTooltip = tip("rowTooltip", "Fill, Background, Bar border, Colors and Marks",
            "Link to Main window, Source tab, Bar height (px), Row height (px), Bar width (px), Font size and Thresholds in the row tooltip"),
        broker = tip("broker", "Fill, Content, Font, Background, Bar border, Colors, Marks, Icon and Icon border",
            "Link to Main window, Source tab, Bar height (px), Row height (px), Bar width (px) and Font size",
            "Copied even while Tooltip style (Broker > Tooltip) is Classic hides them: Bar text, Text position, Font, Icon, Icon border and Expiry timer."),
        journal = tip("journal", "Fill, Background, Bar border and Colors", "Link to Main window, Source tab and Bar height (px)"),
    }
    for _, s in ipairs(SURFACES) do
        onBars(TAB[s], function(_, from)
            local btn = drawn(from, "Button", COPY_BUTTON)[1]
            assertTrue(btn ~= nil, TAB[s] .. ": the button")
            assertEqual(tooltipOf(btn), WANT[s], TAB[s] .. ": the tooltip in full")
        end)
    end
end)

testBars("surface looks (e): Copy settings from Bars > Main window brings main's look over, deep-copied", function()
    -- red under: a copy that misses a row, stores main's own color table (a write past NS.SetByPath, whose
    -- copy-on-write keeps the two apart: a later write would land in both), or a popup whose text is not
    -- formatted with the two location strings (a third placeholder raises in the mock, as on the client).
    NS.SetByPath("bars.barColor", { 0.11, 0.22, 0.33, 1 })
    NS.SetByPath("bars.colors.primary", { 0.4, 0.5, 0.6, 1 })
    NS.SetByPath("bars.colorMode", "flat")
    NS.SetByPath("bars.fillDirection", "RIGHT")
    NS.SetByPath("icons.borderColorFromRow", true)
    local shown = clickCopy("detached")
    assertTrue(shown ~= nil, "the click asks first")
    assertEqual(shown.name, POPUP, "the host's confirmation")
    assertEqual(shown.text_arg1, SOURCES.main, "the source's location string")
    assertEqual(shown.text_arg2, SOURCES.detached, "the target's location string")
    assertEqual(shown.text, "Copy settings from Bars > Main window onto Bars > Detached windows? This replaces the copied settings there.",
        "the popup text, formatted as the client formats it")
    assertEqual(deepDiff(shown.data, { target = "detached", source = "main" }, "data"), nil, "target and source ride along")
    local dialog = M.StaticPopupDialogs[POPUP]
    assertEqual(dialog.button1, L["Copy"], "Copy")
    assertEqual(dialog.button2, M.CANCEL, "the client's Cancel")
    assertTrue(dialog.timeout == 0 and dialog.whileDead and dialog.hideOnEscape, "the confirmation's shape")
    accept(shown)
    local rows = copyRows("detached")
    assertTrue(#rows > 40, "the Detached tab's copy rows")
    for _, r in ipairs(rows) do
        local twin = mainTwin("detached", r.path)
        assertEqual(deepDiff(NS.GetSetting(r.path), NS.GetSetting(twin), r.path), nil, "copied: " .. r.path)
        if type(NS.GetSetting(r.path)) == "table" then
            assertTrue(not rawequal(NS.GetSetting(r.path), NS.GetSetting(twin)), "not shared with main: " .. r.path)
        end
    end
    local stored = NS.db.profile.surfaces.detached
    assertTrue(not rawequal(stored.bars.barColor, NS.db.profile.bars.barColor), "the Bar color is a copy")
    assertTrue(not rawequal(stored.bars.colors, NS.db.profile.bars.colors), "the palette is a copy")
    assertEqual(stored.icons.borderColorFromRow, true, "the icon border's row color came over")
    assertEqual(NS.GetSetting(linkPath("detached")), true, "the switch is not copied")
end)

testBars("surface looks (e): Copy settings from a narrower tab writes only the rows that tab has", function()
    -- red under: a copy that reads the source's subtree for a row its tab does not draw (the Journal's
    -- timer, template, font, bonus swatches and icons, which a narrower tab never shows), or one that reads
    -- main's look for a linked source instead of its own settings.
    NS.SetByPath(linkPath("journal"), false)
    NS.SetByPath("surfaces.journal.bars.colorMode", "progress")
    NS.SetByPath("surfaces.journal.bars.spark", true)
    NS.SetByPath(linkPath("journal"), true)   -- a linked source's own settings are copied all the same
    local keep = {
        ["surfaces.detached.bars.timer"] = true, ["surfaces.detached.bars.markersWindow"] = true,
        ["surfaces.detached.bars.textTemplate"] = "{rank} / {max}", ["surfaces.detached.bars.fontSize"] = 15,
        ["surfaces.detached.bars.colors.bonusTemp"] = { 0.9, 0.1, 0.1, 1 }, ["surfaces.detached.icons.size"] = 20,
        ["surfaces.detached.icons.show"] = false,
    }
    for p, v in pairs(keep) do assertTrue(NS.SetByPath(p, v), "set " .. p) end
    -- The Journal's own subtree holds a stray value for a key its tab has no row for.
    NS.db.profile.surfaces.journal.bars.timer = false
    accept(clickCopy("detached", "journal"))
    assertEqual(NS.GetSetting("surfaces.detached.bars.colorMode"), "progress", "the Journal's color mode")
    assertEqual(NS.GetSetting("surfaces.detached.bars.spark"), true, "the Journal's spark")
    for p, v in pairs(keep) do
        assertEqual(deepDiff(NS.GetSetting(p), v, p), nil, "a row the Journal has none of is left as it is: " .. p)
    end
end)

testBars("surface looks (e): Copy settings writes no path that is not a copy row", function()
    -- red under: a copy over the whole subtree or the whole tab (the switch, the heights, the tooltip's
    -- thresholds, the Journal's height, the preset or source picker written).
    NS.SetByPath("bars.markersTooltip", not NS.defaults.profile.bars.markersTooltip)
    for _, s in ipairs(SURFACES) do
        local allowed = {}
        for _, r in ipairs(copyRows(s)) do allowed[r.path] = true end
        local shown = clickCopy(s)
        local before = {}
        for _, p in ipairs(OWN[s]) do before[p] = NS.GetSetting(p) end
        local paths = recordWrites(function() accept(shown) end)
        assertTrue(#paths > 10, s .. ": the copy writes")
        for _, p in ipairs(paths) do
            assertTrue(allowed[p], s .. ": wrote a path that is no copy row: " .. p)
        end
        for _, p in ipairs(OWN[s]) do
            assertEqual(deepDiff(NS.GetSetting(p), before[p], p), nil, s .. ": not written: " .. p)
        end
        assertEqual(NS.GetSetting(linkPath(s)), true, s .. ": the switch is not written")
        for _, p in ipairs({ "surfaces." .. s .. ".bars.textPreset", "surfaces." .. s .. ".copyFrom", linkPath(s),
                             "bars.markersTooltip", "bars.journalHeight", "bars.tooltipHeight", "bars.miniHeight" }) do
            for _, w in ipairs(paths) do assertTrue(w ~= p, s .. ": no write to " .. p) end
        end
    end
end)

testBars("surface looks (e): on the LDB tab under Classic the hidden Main-window-only rows are copied too", function()
    -- red under: a copy over the drawn widgets (Classic hides the text, font, timer and icon rows), which
    -- would leave them behind though the tooltip says they are copied.
    NS.SetByPath("tooltips.ldb.style", "classic")
    NS.SetByPath("bars.textAnchor", "LEFT")
    NS.SetByPath("bars.fontSize", 15)
    NS.SetByPath("bars.timer", not NS.defaults.profile.bars.timer)
    NS.SetByPath("icons.show", false)
    NS.SetByPath("icons.borderColorFromRow", true)
    accept(clickCopy("broker"))
    assertEqual(NS.GetSetting("surfaces.broker.bars.textAnchor"), "LEFT", "Text position")
    assertEqual(NS.GetSetting("surfaces.broker.bars.fontSize"), 15, "Font size")
    assertEqual(NS.GetSetting("surfaces.broker.bars.timer"), not NS.defaults.profile.bars.timer, "Expiry timer")
    assertEqual(NS.GetSetting("surfaces.broker.icons.show"), false, "Show icons")
    assertEqual(NS.GetSetting("surfaces.broker.icons.borderColorFromRow"), true, "Use the row's color")
end)

testBars("surface looks (e): a copy is one redraw; Cancel writes nothing; the LDB copy closes the LDB tooltip", function()
    -- red under: a copy outside one bulk run (a LAYOUT_CHANGED per row), a click that writes before the
    -- confirmation is accepted, or an LDB copy that leaves the open LDB tooltip in its old look.
    NS.SetByPath("bars.colorMode", "flat")
    NS.SetByPath("bars.fillDirection", "RIGHT")
    local shown = clickCopy("detached")
    assertEqual(countLayout(function() accept(shown) end), 1, "one LAYOUT_CHANGED for the whole copy")
    restoreBars()
    NS.SetByPath("bars.colorMode", "flat")
    local paths = recordWrites(function()
        shown = clickCopy("rowTooltip")
        local dialog = M.StaticPopupDialogs[POPUP]
        if dialog.OnCancel then dialog.OnCancel(nil, shown.data) end
    end)
    assertEqual(#paths, 0, "shown and canceled: nothing written")
    assertEqual(NS.GetSetting("surfaces.rowTooltip.bars.colorMode"), NS.defaults.profile.bars.colorMode, "untouched")
    shown = clickCopy("broker")
    assertTrue(countHides(function() accept(shown) end) >= 1, "the LDB copy closes the LDB tooltip")
    shown = clickCopy("journal")
    assertEqual(countHides(function() accept(shown) end), 0, "the Journal's copy closes none")
end)

testBars("surface looks (e): Copy settings is refused in combat, at the click and at the accept", function()
    -- red under: an OnAccept that writes in combat (a popup shown before combat, accepted during it), or one
    -- that refuses in its own words or through InCombatLockdown rather than the library's O.RefuseInCombat
    -- (options-ui-§2, anti-pattern #132; LibKa0s v1.130.0, Options 41).
    NS.SetByPath("bars.colorMode", "flat")
    local realLock, realRefuse = M.InCombatLockdown, NS.Helpers.RefuseInCombat
    local asked = {}
    local ok, err = pcall(function()
        local before = #M.__popupShows
        assertTrue(clickCopy("detached", nil, true) == nil, "in combat the click shows no popup")
        assertEqual(#M.__popupShows, before, "nothing asked")
        local shown = clickCopy("detached")
        assertTrue(shown ~= nil, "out of combat the popup shows")
        M.InCombatLockdown = function() return true end
        rawset(NS.Helpers, "RefuseInCombat", function(kind, ...)
            asked[#asked + 1] = kind
            return realRefuse(kind, ...)
        end)
        local printed = #M.__printed()
        local paths = recordWrites(function() accept(shown) end)
        assertEqual(#paths, 0, "accepted in combat: nothing written")
        assertEqual(#asked, 1, "the accept asks the library's refusal once")
        assertEqual(asked[1], "copy", "naming the act")
        local all = M.__printed()
        for i = printed + 1, #all do
            assertTrue(not tostring(all[i]):find("Not available in combat.", 1, true), "no sentence of its own")
        end
    end)
    M.InCombatLockdown = realLock
    rawset(NS.Helpers, "RefuseInCombat", realRefuse)
    if not ok then error(err, 0) end
    assertEqual(NS.GetSetting("surfaces.detached.bars.colorMode"), NS.defaults.profile.bars.colorMode, "untouched")
end)
