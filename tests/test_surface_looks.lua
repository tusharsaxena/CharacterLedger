-- tests/test_surface_looks.lua — per-surface looks (GitHub issue #1; the design,
-- docs/superpowers/specs/2026-11-29-surface-looks-design.md). S2: the defaults (case a: every surface's
-- look subtree a deep, unshared copy of main's look, linked by default, no sizes) and migration 20
-- (case f: journalHeightSplit, the Journal's own bar height copied from a stored miniHeight choice).
local T = _G.CL_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local SURFACES = { "detached", "rowTooltip", "broker", "journal" }
local WITH_ICONS = { detached = true, broker = true }
-- The bars look subset (design §2.2): sizes and markersTooltip excluded.
local LOOK_KEYS = {
    "fillDirection", "barTexture", "barAlpha", "barColor", "useClassColorBar", "barTextureFromSkin", "barColorFromSkin",
    "bgColor", "useClassColorBg", "bgColorFromSkin",
    "border", "borderStyle", "borderSize", "borderColor", "useClassColorBorder",
    "borderStyleFromSkin", "borderColorFromSkin",
    "colorMode", "colors",
    "rowDisplay", "textTemplate", "textAnchor", "font", "fontSize", "fontColor", "useClassColorFont",
    "fontFlags", "fontShadow", "fontFromSkin", "fontColorFromSkin", "fontShadowFromSkin",
    "tierColors", "markersWindow", "timer", "spark",
}
local SIZE_KEYS = { "height", "rowHeight", "tooltipHeight", "tooltipRowHeight", "miniHeight", "brokerRowHeight",
                    "journalHeight", "markersTooltip" }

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

--- Every table under `a` (itself included) that is rawequal to its peer under `b`: answers the first path, or nil.
local function sharedTable(a, b, path)
    if type(a) ~= "table" or type(b) ~= "table" then return nil end
    if rawequal(a, b) then return path end
    for k, v in pairs(a) do
        local s = sharedTable(v, b[k], path .. "." .. tostring(k)) if s then return s end
    end
    return nil
end

local function stored(name) return rawget(_G, "CharacterLedgerDB").profiles[name] end

-- (a) Defaults -------------------------------------------------------------------------------------

test("surface looks (a): each surface's bars look deep-equals main's default, unshared", function()
    -- red under: no `surfaces` subtree in defaults/Profile.lua, or a shallow copy (colors or a color
    -- table shared with main's defaults, so AceDB would write into both).
    local P = NS.defaults.profile
    assertTrue(type(P.surfaces) == "table", "defaults carry a surfaces subtree")
    for _, s in ipairs(SURFACES) do
        local own = P.surfaces[s] and P.surfaces[s].bars
        assertTrue(type(own) == "table", s .. " has a bars look")
        for _, k in ipairs(LOOK_KEYS) do
            assertTrue(own[k] ~= nil, s .. ".bars." .. k .. " is present")
            local d = deepDiff(own[k], P.bars[k], s .. ".bars." .. k)
            assertTrue(d == nil, "deep-equal to main's default: " .. tostring(d))
            local sh = sharedTable(own[k], P.bars[k], s .. ".bars." .. k)
            assertTrue(sh == nil, "no table shared with main: " .. tostring(sh))
        end
        for k in pairs(own) do
            local known = false
            for _, lk in ipairs(LOOK_KEYS) do if lk == k then known = true end end
            assertTrue(known, s .. ".bars." .. tostring(k) .. " is a look key")
        end
    end
end)

test("surface looks (a): the color tables are each their own copy", function()
    -- red under: a lookOf that copies `colors` deep but a color value shallow (or the reverse).
    local P = NS.defaults.profile
    for _, s in ipairs(SURFACES) do
        local own = P.surfaces[s].bars
        for _, k in ipairs({ "barColor", "bgColor", "borderColor", "fontColor", "colors" }) do
            assertTrue(not rawequal(own[k], P.bars[k]), s .. ".bars." .. k .. " is not main's table")
        end
        for sw, v in pairs(P.bars.colors) do
            if type(v) == "table" then
                assertTrue(not rawequal(own.colors[sw], v), s .. ".bars.colors." .. sw .. " is not main's table")
            end
        end
        assertEqual(own.borderStyleFromSkin, false, s .. ": borderStyleFromSkin stays off by copy (FB-19)")
    end
end)

test("surface looks (a): detached and broker carry main's icons, unshared; rowTooltip and journal none", function()
    -- red under: an icons subtree on a surface that draws no row icons, or a shared icons table.
    local P = NS.defaults.profile
    for _, s in ipairs(SURFACES) do
        local icons = P.surfaces[s].icons
        if WITH_ICONS[s] then
            assertTrue(type(icons) == "table", s .. " has an icons look")
            local d = deepDiff(icons, P.icons, s .. ".icons")
            assertTrue(d == nil, "deep-equal to main's icons: " .. tostring(d))
            local sh = sharedTable(icons, P.icons, s .. ".icons")
            assertTrue(sh == nil, "no table shared with main's icons: " .. tostring(sh))
        else
            assertTrue(icons == nil, s .. " has no icons subtree")
        end
    end
end)

test("surface looks (a): every surface is linked by default, in the defaults and on the live profile", function()
    -- red under: a missing `linked` key, or one defaulting to false.
    for _, s in ipairs(SURFACES) do
        assertEqual(NS.defaults.profile.surfaces[s].linked, true, s .. " defaults linked")
        assertEqual(NS.db.profile.surfaces[s].linked, true, s .. " reads linked on the live profile")
    end
end)

test("surface looks (a): no surface table holds a size or markersTooltip", function()
    -- red under: lookOf(profile.bars) walking every bars key instead of LOOK_KEYS.
    for _, s in ipairs(SURFACES) do
        local t = NS.defaults.profile.surfaces[s]
        for _, k in ipairs(SIZE_KEYS) do
            assertTrue(t.bars[k] == nil, s .. ".bars." .. k .. " is no look key")
            assertTrue(t[k] == nil, s .. "." .. k .. " is no surface key")
        end
    end
end)

test("surface looks (a): the Journal's own bar height defaults to miniHeight's", function()
    -- red under: no bars.journalHeight, or a retyped literal that drifts from miniHeight.
    local bars = NS.defaults.profile.bars
    assertTrue(type(bars.journalHeight) == "number", "bars.journalHeight is a default")
    assertEqual(bars.journalHeight, bars.miniHeight)
end)

-- (f) Migration 20 ---------------------------------------------------------------------------------

--- Store the named profiles, run the migrations from stamp 19, hand the store to `fn`, clear them again.
local function from19(profiles, fn)
    local sv = rawget(_G, "CharacterLedgerDB")
    sv.profiles = sv.profiles or {}
    for name, p in pairs(profiles) do sv.profiles[name] = p end
    NS.db.global.schemaVersion = 19
    local ok, err = pcall(function()
        NS:RunMigrations()
        fn(sv.profiles)
    end)
    for name in pairs(profiles) do sv.profiles[name] = nil end
    NS.db.global.schemaVersion = NS.SCHEMA_VERSION
    if not ok then error(err, 0) end
end

test("surface looks (f): the schema version is 20 and a run stamps it", function()
    -- red under: NS.SCHEMA_VERSION left at 19 (no journalHeightSplit step).
    assertEqual(NS.SCHEMA_VERSION, 20)
    from19({ ["SL-Fresh"] = {} }, function(p)
        assertEqual(NS.db.global.schemaVersion, 20, "the stamp is 20")
        assertTrue(p["SL-Fresh"].bars == nil, "a fresh profile passes through")
    end)
end)

test("surface looks (f): a stored miniHeight choice is copied to journalHeight, a default one is not", function()
    -- red under: no step 20 (journalHeight left unset), or a step that copies a stored default.
    from19({ ["SL-Mini6"] = { bars = { miniHeight = 6 } },
             ["SL-Mini10"] = { bars = { miniHeight = 10 } } }, function(p)
        assertEqual(rawget(p["SL-Mini6"].bars, "journalHeight"), 6, "a stored miniHeight 6 gives journalHeight 6")
        assertEqual(rawget(p["SL-Mini6"].bars, "miniHeight"), 6, "a copy, not a move: miniHeight stays")
        assertTrue(rawget(p["SL-Mini10"].bars, "journalHeight") == nil, "miniHeight at its default stores nothing")
    end)
end)

test("surface looks (f): a stored journalHeight choice wins; one equal to the default is no choice", function()
    -- red under: a guard on key presence (`own ~= nil`) instead of on the default: the stored 10 would
    -- keep 10 and lose the player's miniHeight 6.
    from19({ ["SL-Own12"] = { bars = { journalHeight = 12, miniHeight = 6 } },
             ["SL-Own10"] = { bars = { journalHeight = 10, miniHeight = 6 } } }, function(p)
        assertEqual(p["SL-Own12"].bars.journalHeight, 12, "a stored choice wins")
        assertEqual(p["SL-Own10"].bars.journalHeight, 6, "a stored default is no choice: miniHeight's 6")
    end)
end)

test("surface looks (f): the step is idempotent and reaches non-active profiles", function()
    -- red under: a step that runs on the active profile alone (perProfile missing), or one that is not
    -- idempotent (a second run moving a value again).
    local active = NS.db:GetCurrentProfile()
    assertTrue(active ~= "SL-Other", "the case's profile is not the active one")
    from19({ ["SL-Other"] = { bars = { miniHeight = 5 } },
             ["SL-Kept"] = { bars = { journalHeight = 14, miniHeight = 6 } } }, function(p)
        assertEqual(p["SL-Other"].bars.journalHeight, 5, "a non-active stored profile is reached")
        NS.db.global.schemaVersion = 19
        NS:RunMigrations()
        assertEqual(p["SL-Other"].bars.journalHeight, 5, "a second run changes nothing")
        assertEqual(p["SL-Other"].bars.miniHeight, 5)
        assertEqual(p["SL-Kept"].bars.journalHeight, 14)
        assertEqual(stored("SL-Kept").bars.miniHeight, 6)
    end)
end)
