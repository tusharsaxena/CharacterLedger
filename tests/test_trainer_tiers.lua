-- tests/test_trainer_tiers.lua — the trainer popup's rank headings colored by tier (GitHub issue #4,
-- open item 1; the 2026-11-29 open-issues run, I4a). The owner's ruling reuses the bars' Rank tier
-- colors (bars.tierColors, no new setting): while it draws (on, Color mode By category) each rank
-- heading wears its tier's shade of the skill's category color, the same shade the bar's segment of
-- that tier wears (NS.BarStyle.TierColor over W.BarShade); while it does not, the one heading token.
-- A Bars-page write or a skin switch (both LAYOUT_CHANGED) repaints an open popup at once.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local assertNear = T.assertNear
local TP = NS.TrainerPopup

local function set(path, value)
    local ok, err = NS.SetByPath(path, value)
    assertTrue(ok, "write " .. path .. ": " .. tostring(err))
    M.__fireTimers()
end

--- The popup on Fishing at 150 / 150 (Expert and Artisan headings), then everything back.
local function withFishing(fn)
    local Bl = NS.Blocks
    local savedSource, savedFaction, savedRace, savedLevel = Bl.source, M.UnitFactionGroup, M.UnitRace, M.UnitLevel
    local bars = NS.db.profile.bars
    local savedTier, savedMode, savedFromSkin = bars.tierColors, bars.colorMode, bars.colors.fromSkin
    local savedSecondary = bars.colors.secondary
    local skills = { byKey = { fishing = { key = "fishing", rank = 150, max = 150, learned = true, category = "secondary" } },
                     order = { primary = {}, secondary = { "fishing" }, weapon = {}, other = {} } }
    Bl.source = function() return skills, { base = {}, spell = {}, defense = {}, utility = {} } end
    M.UnitFactionGroup = function() return "Alliance", "Alliance" end
    M.UnitRace = function() return "Human", "Human" end
    M.UnitLevel = function() return 40 end
    TP.Show("fishing")
    local ok, err = pcall(fn)
    TP.Hide()
    bars.tierColors, bars.colorMode, bars.colors.fromSkin = savedTier, savedMode, savedFromSkin
    bars.colors.secondary = savedSecondary
    Bl.source, M.UnitFactionGroup, M.UnitRace, M.UnitLevel = savedSource, savedFaction, savedRace, savedLevel
    if not ok then error(err, 0) end
end

local function color(h) return { h:GetTextColor() } end

local function assertColor(got, want, msg)
    for i = 1, 3 do assertNear(got[i], want[i], 1e-6, msg .. " [" .. i .. "]") end
end

--- Tier `i`'s shade of the secondary category's color as the bars draw it now.
local function shade(i)
    return NS.Widgets.BarShade(NS.BarStyle.PlayerColor("secondary", "cl.cat.secondary"), i)
end

test("trainer tiers: Rank tier colors paint each rank heading its tier's shade, live, and off gives the heading token back", function()
    -- red under: every heading on the single `heading` token (modules/TrainerPopup.lua before I4a)
    withFishing(function()
        local hs = TP.Headings()
        assertEqual(#hs, 2, "Expert (225) and Artisan (300)")
        local off = color(hs[1])
        assertColor(color(hs[2]), off, "off: both headings on the one heading token")
        set("bars.tierColors", true)
        hs = TP.Headings()
        assertColor(color(hs[1]), shade(3), "Expert: the bar's third tier shade, at once")
        assertColor(color(hs[2]), shade(4), "Artisan: the fourth, a shade darker")
        assertTrue(color(hs[2])[1] < color(hs[1])[1], "Artisan darker than Expert")
        set("bars.colorMode", "progress")
        assertColor(color(TP.Headings()[1]), off, "By progress draws no tiers: the heading token")
        set("bars.colorMode", "category")
        assertColor(color(TP.Headings()[1]), shade(3), "back under By category")
        set("bars.tierColors", false)
        assertColor(color(TP.Headings()[1]), off, "off again: the heading token")
    end)
end)

test("trainer tiers: the headings follow the palette and a skin switch", function()
    -- red under: a heading color computed once at Show (no LAYOUT_CHANGED repaint)
    withFishing(function()
        set("bars.tierColors", true)
        set("bars.colors.fromSkin", false)
        set("bars.colors.secondary", { 0.8, 0.4, 0.2, 1 })
        assertColor(color(TP.Headings()[1]), NS.Widgets.BarShade({ 0.8, 0.4, 0.2, 1 }, 3), "the player's palette")
        set("bars.colors.fromSkin", true)
        local savedSkinColor = NS.SkinColor
        NS.SkinColor = function(token)
            if token == "cl.cat.secondary" then return { 0.5, 1, 0.25, 1 } end
            return savedSkinColor(token)
        end
        local ok, err = pcall(function()
            NS.bus:SendMessage(NS.MSG.LAYOUT_CHANGED)   -- what a skin switch sends (core/SkinSetup.lua)
            assertColor(color(TP.Headings()[1]), NS.Widgets.BarShade({ 0.5, 1, 0.25, 1 }, 3), "the new skin's category color")
        end)
        NS.SkinColor = savedSkinColor
        if not ok then error(err, 0) end
    end)
end)

test("trainer tiers: the rank headings follow main's Rank tier colors, never a surface's (GitHub issue #1)", function()
    -- red under: the popup's TierColor call passing a surface (or no "main" while the default moves),
    -- e.g. TierColor(category, tier, "journal"): the unlinked Journal's opposite values would win.
    withFishing(function()
        local surfaces = NS.db.profile.surfaces
        local undo = {}
        local function put(tbl, key, value) undo[#undo + 1] = { tbl, key, rawget(tbl, key) } tbl[key] = value end
        local ok, err = pcall(function()
            local off = color(TP.Headings()[1])
            for _, s in ipairs({ "journal", "broker" }) do
                put(surfaces[s], "linked", false)
                put(surfaces[s].bars, "tierColors", false)
                put(surfaces[s].bars, "colorMode", "category")
            end
            set("bars.colorMode", "category")
            set("bars.tierColors", true)
            assertColor(color(TP.Headings()[1]), shade(3), "main on, the surfaces off: the headings tinted")
            for _, s in ipairs({ "journal", "broker" }) do surfaces[s].bars.tierColors = true end
            set("bars.tierColors", false)
            assertColor(color(TP.Headings()[1]), off, "main off, the surfaces on: the heading token")
        end)
        for i = #undo, 1, -1 do local u = undo[i] rawset(u[1], u[2], u[3]) end
        if not ok then error(err, 0) end
    end)
end)
