-- tests/test_skin_defaults.lua — the skin-defaults run (LibKa0s#97, Ka0sAddonsCommonTasks
-- docs/2026-11-20-SKIN_DEFAULTS_AUDIT, item SD-SK-SM): the waypoint arrow's text color and shadow
-- follow the skin (SD-SK-SM.2, SM.3), the settings list's eye marks take the skin's icon tint
-- (SD-SK-SM.1), lines written onto the stock GameTooltip read the gtip family (the owner's U-7), and
-- a trainer card takes the skin's hover wash (the owner's U-31, CharacterLedger#9). The Journal's
-- side cards wear the figure box look (the owner's rule of 2026-12-26).
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local WA, TP = NS.WaypointArrow, NS.TrainerPopup

local function skinLib() return M.LibStub("LibKa0s-Skin-1.0") end

local function rgb(r, g, b) return ("%.3f %.3f %.3f"):format(r or -1, g or -1, b or -1) end
local function tok(name)
    local c = NS.SkinColor(name)
    return c and rgb(c[1], c[2], c[3]) or "nil"
end

--- Run `fn(key)` under the first shipped skin (other than the current one) where `differs()`
--- answers true, then put the stored choice back. Raises when no skin differs.
local function underSkinWhere(differs, fn)
    local lib = skinLib()
    local source, current = lib:GetChoice("CharacterLedger")
    local picked
    for _, opt in ipairs(NS.SKIN_OPTIONS) do
        if opt.value ~= current then
            lib:SetChoice("CharacterLedger", source, opt.value)
            if differs() then picked = opt.value break end
        end
    end
    local ok, err = true, nil
    if picked then ok, err = pcall(fn, picked) end
    lib:SetChoice("CharacterLedger", source, current)
    assertTrue(picked ~= nil, "a shipped skin draws it differently")
    if not ok then error(err, 0) end
end

local function arrowText()
    for _, r in ipairs({ WA.Frame():GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "FontString" then return r end
    end
    return nil
end

-- ── SD-SK-SM.2, SM.3: the arrow's text color and shadow ──────────────────────────────────────

test("skin defaults: the arrow's text color and shadow companions default on, the schema agreeing (SD-SK-SM.2, SM.3)", function()
    -- red under: no waypoints.arrowFontColorFromSkin / arrowFontShadowFromSkin seed in the defaults
    local PW = NS.defaults.profile.waypoints
    local at = {}
    for _, row in ipairs(NS.Schema) do if row.path then at[row.path] = row end end   -- a note row has no path
    for _, key in ipairs({ "arrowFontColorFromSkin", "arrowFontShadowFromSkin" }) do
        assertEqual(PW[key], true, key .. " is seeded true")
        local row = at["waypoints." .. key]
        assertTrue(row ~= nil, key .. " is a schema row (WaypointArrowSettings minor 3)")
        assertEqual(row.default, PW[key], key .. ": the row's default and the AceDB seed agree")
    end
end)

test("skin defaults: the arrow's text takes the skin's HUD text color and moves on a skin switch (SD-SK-SM.2)", function()
    -- red under: no Restyle from the skin listener, so the shown arrow keeps the old skin's color
    local wp = NS.db.profile.waypoints
    local savedArrow = wp.arrow
    wp.arrow = true
    WA.ShowTest()
    local ok, err = pcall(function()
        local fs = arrowText()
        assertTrue(fs ~= nil, "the sample arrow shows its distance")
        assertEqual(rgb(fs:GetTextColor()), tok("hud.text"), "the skin's hud.text while the companion is on")
        local before = tok("hud.text")
        underSkinWhere(function() return tok("hud.text") ~= before end, function()
            assertEqual(rgb(fs:GetTextColor()), tok("hud.text"), "a switch repaints the shown arrow's text")
        end)
        NS.SetByPath("waypoints.arrowFontColorFromSkin", false)
        local c = wp.arrowFontColor
        assertEqual(rgb(fs:GetTextColor()), rgb(c[1], c[2], c[3]), "off: the swatch")
        NS.SetByPath("waypoints.arrowFontColorFromSkin", true)
    end)
    WA.HideTest()
    wp.arrow = savedArrow
    WA.ApplySettings()
    if not ok then error(err, 0) end
end)

-- ── SD-SK-SM.1: the settings list's eye marks ────────────────────────────────────────────────

--- The addon's AceGUI with a painting "Icon" (tests/fixture_icon_widget.lua) while `fn(aceGUI)` runs.
local installIcon = dofile("tests/fixture_icon_widget.lua")
local function withTextureIcons(fn)
    local uninstall, AceGUI = installIcon(NS, M)
    local ok, err = pcall(fn, AceGUI)
    uninstall()
    if not ok then error(err, 0) end
end

-- One row's eye: the mark a pooled row of the list wears (FU-CL-BOX: NS.OptionsList.Mark paints it).
local function eyeRow(_, dimmed)
    return NS.OptionsList.Mark({ image = NS.Icon("eye"), title = "Window", dimmed = dimmed })
end

test("skin defaults: a list row's eye takes the skin's icon tint with the Scope cleared, the dim as alpha only (SD-SK-SM.1)", function()
    -- red under: settings/BoxList.lua's SetVertexColor(1, 1, 1, a.dimmed and 0.35 or 1)
    local lib = skinLib()
    local panel, fonts = lib:GetIgnore("CharacterLedger")
    withTextureIcons(function(AceGUI)
        lib:SetIgnore("CharacterLedger", false, fonts)
        local ok, err = pcall(function()
            local eye = eyeRow(AceGUI, true)
            assertEqual(rgb(eye.image:GetVertexColor()), tok("icon.tint"), "the skin's icon.tint")
            assertTrue(math.abs(eye.image:GetAlpha() - 0.35) < 1e-6, "a dimmed eye is dimmed by alpha")
            local lit = eyeRow(AceGUI, false)
            assertEqual(lit.image:GetAlpha(), 1, "a lit eye at full alpha")
            local before = tok("icon.tint")
            underSkinWhere(function() return tok("icon.tint") ~= before end, function()
                assertEqual(rgb(eye.image:GetVertexColor()), tok("icon.tint"), "a switch retints it")
            end)
            AceGUI:Release(eye)
            assertEqual(rgb(eye.image:GetVertexColor()), rgb(1, 1, 1), "release gives the pooled image its white back")
            assertEqual(eye.image:GetAlpha(), 1, "and its full alpha")
        end)
        lib:SetIgnore("CharacterLedger", panel, fonts)
        if not ok then error(err, 0) end
    end)
end)

test("skin defaults: with Ignore settings panel on, the eye keeps the client's white (SD-SK-SM.1)", function()
    local lib = skinLib()
    local panel, fonts = lib:GetIgnore("CharacterLedger")
    withTextureIcons(function(AceGUI)
        lib:SetIgnore("CharacterLedger", true, fonts)
        local ok, err = pcall(function()
            local eye = eyeRow(AceGUI, true)
            assertEqual(rgb(eye.image:GetVertexColor()), rgb(1, 1, 1), "the stock white")
            assertTrue(math.abs(eye.image:GetAlpha() - 0.35) < 1e-6, "still dimmed")
        end)
        lib:SetIgnore("CharacterLedger", panel, fonts)
        if not ok then error(err, 0) end
    end)
end)

-- ── U-7: lines on the stock GameTooltip read gtip.* ──────────────────────────────────────────

--- A GameTooltip that records each AddLine's text and color while `fn()` runs.
local function withLineTip(fn)
    local saved = M.GameTooltip
    local lines = {}
    local tip = setmetatable({}, { __index = saved })
    tip.AddLine = function(_, s, r, g, b) lines[#lines + 1] = { s = s, c = rgb(r, g, b) } end
    tip.AddDoubleLine = function(_, s, _, r, g, b) lines[#lines + 1] = { s = s, c = rgb(r, g, b) } end
    tip.SetOwner = function() end
    tip.IsOwned = function() return true end
    M.GameTooltip = tip
    local ok, err = pcall(fn, lines)
    M.GameTooltip = saved
    if not ok then error(err, 0) end
    return lines
end

local function withPopup(fn)
    local savedFaction = M.UnitFactionGroup
    M.UnitFactionGroup = function() return "Alliance", "Alliance" end
    TP.Show("fistWeapons")
    local ok, err = pcall(fn)
    TP.Hide()
    M.UnitFactionGroup = savedFaction
    if not ok then error(err, 0) end
end

-- A skin whose tooltip title and body differ from its window accent and body (Obsidian, for one).
local function gtipDiffers()
    return tok("gtip.title") ~= tok("text.accent") and tok("gtip.body") ~= tok("text.body")
end
-- A skin whose tooltip muted differs from its window muted (Ka0s Default).
local function mutedDiffers() return tok("gtip.muted") ~= tok("text.muted") end

test("skin defaults: a trainer card's tooltip lines read gtip.title and gtip.body (U-7)", function()
    -- red under: tipLine(self.trainer.name, "text.accent") and the text.body place line
    underSkinWhere(gtipDiffers, function()
        withPopup(function()
            local card = TP.Cards()[1]
            local lines = withLineTip(function() card:GetScript("OnEnter")(card) end)
            assertEqual(lines[1].s, card.trainer.name)
            assertEqual(lines[1].c, tok("gtip.title"), "the name in gtip.title")
            assertEqual(lines[2].c, tok("gtip.body"), "the place in gtip.body")
            card:GetScript("OnLeave")(card)
        end)
    end)
end)

test("skin defaults: the waypoint arrow's tooltip lines read the gtip family (U-7)", function()
    local wp = NS.db.profile.waypoints
    local savedArrow = wp.arrow
    wp.arrow = true
    WA.ShowTest()
    local ok, err = pcall(function()
        underSkinWhere(gtipDiffers, function()
            local f = WA.Frame()
            local lines = withLineTip(function() f:__fire("OnEnter") end)
            assertEqual(lines[1].c, tok("gtip.title"), "the trainer in gtip.title")
            assertEqual(lines[2].c, tok("gtip.body"), "the place in gtip.body")
            f:__fire("OnLeave")
        end)
        underSkinWhere(mutedDiffers, function()
            local f = WA.Frame()
            local lines = withLineTip(function() f:__fire("OnEnter") end)
            assertEqual(lines[#lines].c, tok("gtip.muted"), "the hint in gtip.muted")
            f:__fire("OnLeave")
        end)
    end)
    WA.HideTest()
    wp.arrow = savedArrow
    WA.ApplySettings()
    if not ok then error(err, 0) end
end)

test("skin defaults: the row tooltip's tones read the gtip family, meaning colors kept (U-7)", function()
    local RT = NS.RowTooltip
    assertEqual(RT.TONES.body, "gtip.body")
    assertEqual(RT.TONES.muted, "gtip.muted")
    assertEqual(RT.TONES.heading, "gtip.title")
    assertEqual(RT.TONES.accent, "gtip.title")
    -- R9-CL1: a meaning color is the heat scale's step, whose token follows the semantic one
    assertEqual(RT.TONES.good, "cl.heat1", "good: the heat scale's green")
    assertEqual(NS.SKIN_OWNER_TOKENS["cl.heat1"].follow, "sem.good", "a meaning color still follows its semantic token")
    assertEqual(NS.SKIN_OWNER_TOKENS["cl.heat4"].follow, "sem.warn")
    assertEqual(NS.SKIN_OWNER_TOKENS["cl.heat5"].follow, "sem.bad")
end)

-- ── U-31: the trainer card's hover wash ──────────────────────────────────────────────────────

--- The card's ListRow state as the skin facade last painted it.
local function washOf(card)
    local rec = skinLib().painted and skinLib().painted[card]
    local call = rec and rec.calls.ListRow
    return call and call[1]
end

test("skin defaults: a trainer card takes the skin's list.hover wash on hover, back on leave (U-31, CharacterLedger#9)", function()
    -- red under: onCardEnter / onCardLeave painting nothing but the GameTooltip
    withPopup(function()
        local cards = TP.Cards()
        assertTrue(#cards >= 2, "the popup lists two trainers")
        local a, b = cards[1], cards[2]
        TP.Select(1)
        withLineTip(function()
            b:GetScript("OnEnter")(b)
            assertEqual(washOf(b), "hover", "the hovered card wears list.hover")
            b:GetScript("OnLeave")(b)
            assertEqual(washOf(b), "normal", "back to normal on leave")
            a:GetScript("OnEnter")(a)
            assertEqual(washOf(a), "hover", "the selected card shows the hover too")
            a:GetScript("OnLeave")(a)
            assertEqual(washOf(a), "selected", "and is selected again on leave")
        end)
    end)
end)

-- ── the figure boxes (the owner's rule of 2026-12-26) ────────────────────────────────────────

--- The Journal's Log panel, shown.
local function logPanel()
    NS.Journal.Show()
    NS.Journal.SelectTab("log")
    return NS.Journal.Frame().logPanel
end

local function textColor(fs) return rgb(fs:GetTextColor()) end

test("skin defaults: the Journal's session card is a figure box, a muted label over a white figure", function()
    -- red under: a gold title over an accent value, flush left
    local card = logPanel().session
    local function check(when)
        assertEqual(textColor(card.title), tok("text.muted"), when .. ": the label")
        assertEqual(textColor(card.value), tok("text.highlight"), when .. ": the figure")
        assertEqual(textColor(card.rate), tok("text.muted"), when .. ": the average")
    end
    check("as built")
    underSkinWhere(function() return tok("text.highlight") ~= tok("text.accent") end, check)
    local _, over = card.value:GetPoint(1)
    assertTrue(over == card.title, "the figure stands under its label")
    for _, key in ipairs({ "title", "value", "rate" }) do
        assertEqual((card[key]:GetPoint(1)), "TOP", key .. " is centered")
    end
    assertEqual(card.title:GetJustifyH(), "CENTER")
    NS.Journal.Hide()
end)

test("skin defaults: the ETA card's heading and note match the session card's label, its rows a list still", function()
    -- red under: a gold heading, flush left, under the session card's muted label
    local p = logPanel()
    assertEqual(textColor(p.eta.title), tok("text.muted"), "the heading")
    assertEqual(p.eta.title:GetJustifyH(), "CENTER")
    assertEqual(p.eta.none:GetJustifyH(), "CENTER", "the note")
    for _, line in ipairs(p.eta.lines) do
        assertEqual(line.name:GetJustifyH(), "LEFT")
        assertEqual(line.value:GetJustifyH(), "RIGHT")
    end
    NS.Journal.Hide()
end)
