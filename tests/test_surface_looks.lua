-- tests/test_surface_looks.lua — per-surface looks (GitHub issue #1; the design,
-- docs/superpowers/specs/2026-11-29-surface-looks-design.md). S2: the defaults (case a: every surface's
-- look subtree a deep, unshared copy of main's look, linked by default, no sizes) and migration 20
-- (case f: journalHeightSplit, the Journal's own bar height copied from a stored miniHeight choice). S3: the
-- resolver (case c). S4: the rows read their surface (case d: FillColor, Display, IconStyle, a pooled row's
-- surface, treeIcon, spec.values and Blocks.LayRows).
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

-- (c) Resolver (S3) --------------------------------------------------------------------------------

--- Run `fn(put)` where put(tbl, key, value) writes and records the stored value it replaced; every
--- write is undone afterwards (rawget, so a key left at its AceDB default goes back to nil).
local function withWrites(fn)
    local undo = {}
    local function put(tbl, key, value)
        undo[#undo + 1] = { tbl, key, rawget(tbl, key) }
        tbl[key] = value
    end
    local ok, err = pcall(fn, put)
    for i = #undo, 1, -1 do local u = undo[i] rawset(u[1], u[2], u[3]) end
    if not ok then error(err, 0) end
end

local function unlink(put, s) put(NS.db.profile.surfaces[s], "linked", false) end

local function sameColor(got, want, msg)
    assertTrue(type(got) == "table", msg .. ": a color")
    for i = 1, 4 do assertEqual(got[i] or 1, want[i] or 1, msg .. " [" .. i .. "]") end
end

test("surface looks (c): Look.Bars is main's table for main and nil, and for a linked surface", function()
    -- red under: no NS.Look (modules/BarStyle.lua before S3), or a resolver that copies or merges.
    local Look = NS.Look
    assertTrue(type(Look) == "table", "NS.Look exists")
    assertEqual(#Look.SURFACES, 5, "five surfaces")
    assertEqual(Look.SURFACES[1], "main", "main first")
    local bars = NS.db.profile.bars
    assertTrue(rawequal(Look.Bars("main"), bars), "main reads profile.bars")
    assertTrue(rawequal(Look.Bars(nil), bars), "no surface reads profile.bars")
    for _, s in ipairs(SURFACES) do
        assertTrue(Look.Linked(s), s .. " is linked by default")
        assertTrue(rawequal(Look.Bars(s), bars), s .. " linked reads profile.bars (rawequal)")
    end
end)

test("surface looks (c): an unlinked surface reads its own table; a stored linked=false is off", function()
    -- red under: Look.Linked reading `linked == true` loosely or ignoring the stored false, or a
    -- Look.Bars that hands back main's table whatever the switch says.
    local Look = NS.Look
    withWrites(function(put)
        for _, s in ipairs(SURFACES) do
            unlink(put, s)
            assertEqual(Look.Linked(s), false, s .. ": a stored false reads off")
            assertTrue(rawequal(Look.Bars(s), NS.db.profile.surfaces[s].bars), s .. " unlinked reads its own bars")
        end
        assertEqual(Look.Linked("main"), true, "main is always linked")
        assertEqual(Look.Linked(nil), true, "no surface is main")
        assertEqual(Look.Linked("bogus"), true, "an unknown surface reads main")
        assertTrue(rawequal(Look.Bars("bogus"), NS.db.profile.bars), "an unknown surface draws main's look")
    end)
end)

test("surface looks (c): Look.Icons is the surface's own only for detached and broker, unlinked", function()
    -- red under: a Look.Icons that indexes a missing icons subtree (rowTooltip/journal) and errors or
    -- answers nil, or one that ignores the switch.
    local Look = NS.Look
    local icons = NS.db.profile.icons
    withWrites(function(put)
        for _, s in ipairs(SURFACES) do
            assertTrue(rawequal(Look.Icons(s), icons), s .. " linked: main's icons")
            unlink(put, s)
        end
        assertTrue(rawequal(Look.Icons("detached"), NS.db.profile.surfaces.detached.icons), "detached unlinked: its own")
        assertTrue(rawequal(Look.Icons("broker"), NS.db.profile.surfaces.broker.icons), "broker unlinked: its own")
        assertTrue(rawequal(Look.Icons("rowTooltip"), icons), "rowTooltip unlinked: still main's (no icons subtree)")
        assertTrue(rawequal(Look.Icons("journal"), icons), "journal unlinked: still main's")
        assertTrue(rawequal(Look.Icons(nil), icons), "no surface: main's")
    end)
end)

test("surface looks (c): Resolve's height follows the kind and surface table, never the switch", function()
    -- red under: no surface-aware HEIGHT_KEY (("mini", "journal") drawing at miniHeight), or a height
    -- read from the look table (an unlinked surface's bars hold no sizes).
    local BS = NS.BarStyle
    local PAIRS = {
        { "row", "main", "height" }, { "compact", "detached", "height" }, { "row", "broker", "height" },
        { "tooltip", "rowTooltip", "tooltipHeight" }, { "mini", "broker", "miniHeight" },
        { "mini", "journal", "journalHeight" },
    }
    withWrites(function(put)
        local bars = NS.db.profile.bars
        put(bars, "height", 21) put(bars, "tooltipHeight", 7) put(bars, "miniHeight", 6) put(bars, "journalHeight", 12)
        for pass = 1, 2 do
            for _, c in ipairs(PAIRS) do
                assertEqual(BS.Resolve(c[1], c[2]).height, bars[c[3]],
                    ("pass %d: Resolve(%s, %s) draws at %s"):format(pass, c[1], c[2], c[3]))
            end
            for _, s in ipairs(SURFACES) do unlink(put, s) end   -- pass 2: every switch off, same heights
        end
        assertEqual(BS.Resolve("mini").height, 6, "mini with no surface is the broker's miniHeight")
    end)
end)

test("surface looks (c): Resolve and Opts read an unlinked surface's look, main's while linked", function()
    -- red under: a Resolve that reads profileBars() for a look key (the surface's fill direction,
    -- texture, spark or border ignored), or one that drops the surface on the way to Opts.
    local BS = NS.BarStyle
    withWrites(function(put)
        local own = NS.db.profile.surfaces.detached.bars
        put(own, "fillDirection", "RIGHT") put(own, "barTextureFromSkin", false) put(own, "barTexture", "SL-Tex")
        put(own, "spark", true) put(own, "barAlpha", 0.5) put(own, "textAnchor", "LEFT")
        assertEqual(BS.Resolve("compact", "detached").reverse, false, "linked: main's fill direction")
        unlink(put, "detached")
        local st = BS.Resolve("compact", "detached")
        assertEqual(st.reverse, true, "unlinked: the surface's fill direction")
        assertEqual(st.texture, "SL-Tex", "the surface's texture")
        assertEqual(st.spark, "cl.spark", "the surface's spark")
        assertEqual(st.alpha, 0.5, "the surface's alpha")
        assertEqual(st.textAnchor, "LEFT", "the surface's anchor")
        assertEqual(BS.Opts("compact", "detached").style.reverse, true, "Opts carries the surface")
        assertEqual(BS.Resolve("compact").reverse, true, "compact with no surface is detached")
        assertEqual(BS.Resolve("row").reverse, false, "row with no surface is main")
        assertEqual(BS.Resolve("compact", "main").reverse, false, "an explicit main wins over the kind")
    end)
end)

test("surface looks (c): the border and the colors thread the surface's look table", function()
    -- red under: swatchSlot/playerSlot/border reading profileBars() (the bg, border, text and bonus
    -- slots would stay main's on an unlinked surface).
    local BS = NS.BarStyle
    withWrites(function(put)
        local own = NS.db.profile.surfaces.broker.bars
        local bg, edge, txt, temp = { 0.1, 0.2, 0.3, 1 }, { 0.4, 0.5, 0.6, 1 }, { 0.7, 0.8, 0.9, 1 }, { 0.2, 0.9, 0.1, 1 }
        put(own, "bgColorFromSkin", false) put(own, "bgColor", bg)
        put(own, "border", true) put(own, "borderSize", 3) put(own, "borderColorFromSkin", false) put(own, "borderColor", edge)
        put(own, "fontColorFromSkin", false) put(own, "fontColor", txt)
        put(own.colors, "fromSkin", false) put(own.colors, "bonusTemp", temp)
        unlink(put, "broker")
        local st = BS.Resolve("mini", "broker")
        sameColor(st.bg, bg, "the surface's background")
        assertEqual(st.borderShow, true, "the surface's border shows")
        assertEqual(st.borderSize, 3, "the surface's border size")
        sameColor(st.border, edge, "the surface's border color")
        sameColor(st.text, txt, "the surface's text color")
        sameColor(st.bonusTemp, temp, "the surface's bonus tone")
        local main = BS.Resolve("mini", "main")
        assertEqual(main.bg, "cl.barBg", "main keeps the skin's background")
        assertEqual(main.bonusTemp, "cl.bonusTemp", "main keeps the skin's bonus tone")
        sameColor(BS.PlayerColor("bonusTemp", "cl.bonusTemp", "broker"), temp, "PlayerColor reads the surface")
    end)
end)

test("surface looks (c): Swatch and PlayerColor read the surface, main with none", function()
    -- red under: a Swatch/PlayerColor that drops the surface argument.
    local BS = NS.BarStyle
    withWrites(function(put)
        local own = NS.db.profile.surfaces.journal.bars
        local fill, sec = { 0.3, 0.6, 0.9, 1 }, { 0.9, 0.3, 0.1, 1 }
        put(own, "barColorFromSkin", false) put(own, "barColor", fill)
        put(own.colors, "fromSkin", false) put(own.colors, "secondary", sec)
        local mainFill = BS.Swatch("barColor", "cl.barFill", "useClassColorBar")
        sameColor(BS.Swatch("barColor", "cl.barFill", "useClassColorBar", "journal"), mainFill, "linked: main's swatch")
        unlink(put, "journal")
        sameColor(BS.Swatch("barColor", "cl.barFill", "useClassColorBar", "journal"), fill, "unlinked: the surface's swatch")
        sameColor(BS.Swatch("barColor", "cl.barFill", "useClassColorBar"), mainFill, "no surface: main's")
        sameColor(BS.PlayerColor("secondary", "cl.cat.secondary", "journal"), sec, "the surface's palette")
        sameColor(BS.PlayerColor("secondary", "cl.cat.secondary"), NS.SkinColor("cl.cat.secondary"), "no surface: main's (the skin)")
    end)
end)

test("surface looks (c): ShowMarkers on the row tooltip follows markersTooltip whatever the switch says", function()
    -- red under: a ShowMarkers that reads the rowTooltip look's markersWindow once unlinked, or one
    -- that reads main's markersWindow for an unlinked detached surface.
    local BS = NS.BarStyle
    withWrites(function(put)
        local bars = NS.db.profile.bars
        put(NS.db.profile.surfaces.rowTooltip.bars, "markersWindow", true)
        put(NS.db.profile.surfaces.detached.bars, "markersWindow", true)
        for _, flag in ipairs({ false, true }) do
            put(bars, "markersTooltip", flag)
            assertEqual(BS.ShowMarkers("tooltip", "rowTooltip"), flag, "linked: markersTooltip " .. tostring(flag))
            assertEqual(BS.ShowMarkers("tooltip"), flag, "no surface: the row tooltip's")
        end
        unlink(put, "rowTooltip")
        for _, flag in ipairs({ false, true }) do
            put(bars, "markersTooltip", flag)
            assertEqual(BS.ShowMarkers("tooltip", "rowTooltip"), flag, "unlinked: still markersTooltip " .. tostring(flag))
        end
        assertEqual(BS.ShowMarkers("compact", "detached"), false, "linked detached: main's markersWindow")
        unlink(put, "detached")
        assertEqual(BS.ShowMarkers("compact", "detached"), true, "unlinked detached: its own markersWindow")
        assertEqual(BS.ShowMarkers("row"), false, "row with no surface: main's markersWindow")
        assertEqual(BS.Resolve("compact", "detached").showMarkers, true, "Resolve carries the surface's markers")
    end)
end)

test("surface looks (c): TierColors and TierColor read the surface's tierColors, colorMode and palette", function()
    -- red under: TierColors()/TierColor() with no surface parameter (they read profileBars()), so a
    -- surface's Rank tier colors would follow main's.
    local BS = NS.BarStyle
    withWrites(function(put)
        local bars, own = NS.db.profile.bars, NS.db.profile.surfaces.journal.bars
        local sec = { 0.8, 0.4, 0.2, 1 }
        put(bars, "tierColors", false)
        put(own, "tierColors", true) put(own, "colorMode", "category")
        put(own.colors, "fromSkin", false) put(own.colors, "secondary", sec)
        assertEqual(BS.TierColors("journal"), false, "linked: main's (off)")
        unlink(put, "journal")
        assertEqual(BS.TierColors("journal"), true, "unlinked: the surface's (on, by category)")
        assertEqual(BS.TierColors(), false, "no surface: main's")
        assertTrue(BS.TierColor("secondary", 3) == nil, "no surface: main draws no tiers")
        sameColor(BS.TierColor("secondary", 3, "journal"), NS.Widgets.BarShade(sec, 3), "the surface's palette, shaded")
        assertEqual(BS.Resolve("mini", "journal").segmented, true, "Resolve's segments follow the surface")
        assertEqual(BS.Resolve("mini", "broker").segmented, false, "the broker keeps main's")
        put(own, "colorMode", "flat")
        assertEqual(BS.TierColors("journal"), false, "the surface's color mode gates it")
    end)
end)

test("surface looks (c): with no surface argument every BarStyle function reads main, as before #1", function()
    -- red under: a default surface other than the kind's (or main where there is no kind), which would
    -- move an un-updated caller off today's look while every surface is linked.
    local BS = NS.BarStyle
    withWrites(function(put)
        local bars = NS.db.profile.bars
        local fill = { 0.25, 0.5, 0.75, 1 }
        put(bars, "fillDirection", "RIGHT") put(bars, "spark", true) put(bars, "markersWindow", true)
        put(bars, "tierColors", true) put(bars, "colorMode", "category") put(bars, "timer", false)
        put(bars, "barColorFromSkin", false) put(bars, "barColor", fill)
        for _, kind in ipairs({ "row", "compact", "tooltip", "mini" }) do
            local st = BS.Resolve(kind)
            assertEqual(st.reverse, true, kind .. ": main's fill direction")
            assertEqual(st.spark, "cl.spark", kind .. ": main's spark")
            assertEqual(st.segmented, true, kind .. ": main's tier colors")
            assertEqual(st.showTimer, false, kind .. ": main's timer")
            assertEqual(BS.Opts(kind).style.reverse, true, kind .. ": Opts too")
        end
        assertEqual(BS.ShowMarkers("row"), true, "row markers: main's markersWindow")
        assertEqual(BS.ShowMarkers("mini"), true, "mini markers: main's markersWindow")
        assertEqual(BS.TierColors(), true, "TierColors: main's")
        assertTrue(BS.TierColor("secondary", 3) ~= nil, "TierColor: main's")
        sameColor(BS.Swatch("barColor", "cl.barFill", "useClassColorBar"), fill, "Swatch: main's")
        assertEqual(BS.Resolve("mini").height, bars.miniHeight, "mini: miniHeight")
        -- Every surface unlinked with the opposite look: what takes no kind (or the row kind) stays main's.
        for _, s in ipairs(SURFACES) do
            local own = NS.db.profile.surfaces[s].bars
            put(own, "fillDirection", "LEFT") put(own, "spark", false) put(own, "markersWindow", false)
            put(own, "tierColors", false) put(own, "barColorFromSkin", true)
            unlink(put, s)
        end
        assertEqual(BS.Resolve("row").reverse, true, "row: main's fill direction, every surface unlinked")
        assertEqual(BS.Resolve("row").spark, "cl.spark", "row: main's spark")
        assertEqual(BS.Resolve("row").segmented, true, "row: main's tier colors")
        assertEqual(BS.ShowMarkers("row"), true, "row markers: main's")
        assertEqual(BS.TierColors(), true, "TierColors: main's, every surface unlinked")
        assertTrue(BS.TierColor("secondary", 3) ~= nil, "TierColor: main's, every surface unlinked")
        sameColor(BS.Swatch("barColor", "cl.barFill", "useClassColorBar"), fill, "Swatch: main's, every surface unlinked")
        assertEqual(BS.Resolve("compact").reverse, false, "compact: its kind's surface (detached)")
        assertEqual(BS.Resolve("mini").reverse, false, "mini: its kind's surface (broker)")
    end)
end)

-- (d) Per-surface render (S4): the rows read their surface ----------------------------------------

local FLAT = { 0.15, 0.65, 0.35, 1 }   -- the override's Bar color, never a skin token

--- Main by category, the detached override flat in FLAT, right-to-left, Value only and its icons off
--- (design §6 (d)). The detached switch stays as the caller leaves it.
local function override(put)
    local bars, own = NS.db.profile.bars, NS.db.profile.surfaces.detached
    put(bars, "colorMode", "category")
    put(own.bars, "colorMode", "flat") put(own.bars, "barColorFromSkin", false) put(own.bars, "barColor", FLAT)
    put(own.bars, "fillDirection", "RIGHT") put(own.bars, "rowDisplay", "text")
    put(own.icons, "show", false)
end

local SKILL = { key = "leatherworking", name = "Leatherworking", rank = 150, max = 300, learned = true,
                category = "primary", modifier = 0 }
local CURRENCY = { key = "1901", name = "Honor Points", header = false, hasBar = true, quantity = 1200,
                   maxQuantity = 75000, icon = 1455894 }

--- A fresh pool and host; `fn(pool, host)`, then every row released.
local function withPool(fn)
    local R = NS.Rows
    local pool, host = R.NewPool(), T.mocks.CreateFrame("Frame", nil, T.mocks.UIParent)
    local ok, err = pcall(fn, pool, host)
    R.ReleaseAll(pool)
    if not ok then error(err, 0) end
end

--- Capture what `row.bar:<method>` is handed on the next call (rawset over the widget's own).
local function capture(row, method)
    local got = {}
    rawset(row.bar, method, function(_, v) got.v = v end)
    return got, function() rawset(row.bar, method, nil) end
end

test("surface looks (d): FillColor, Display and IconStyle read the surface they are handed", function()
    -- red under: R.FillColor/R.Display/R.IconStyle reading the module's bars()/icons() (main's look)
    -- whatever surface they are handed, so an unlinked detached override never reaches a row.
    local R = NS.Rows
    withWrites(function(put)
        override(put)
        local mainColor = R.FillColor(SKILL)
        sameColor(mainColor, NS.BarStyle.PlayerColor("primary", "cl.cat.primary"), "main: by category")
        sameColor(R.FillColor(SKILL, nil, "detached"), mainColor, "linked detached: main's color mode")
        assertEqual(R.Display("detached"), R.Display(), "linked detached: main's Rows show")
        assertEqual(R.IconStyle(FLAT, 20, "detached").show, true, "linked detached: main's icons")
        unlink(put, "detached")
        sameColor(R.FillColor(SKILL, nil, "detached"), FLAT, "unlinked detached: its own flat Bar color")
        sameColor(R.FillColor({ key = "crit", pct = 10 }, true, "detached"), FLAT, "a stat too")
        sameColor(R.FillColor(SKILL), mainColor, "no surface: main's, unchanged")
        sameColor(R.FillColor(SKILL, nil, "main"), mainColor, "main: unchanged")
        assertEqual(R.Display("detached"), "text", "unlinked detached: its own Rows show")
        assertEqual(R.Display(), "both", "no surface: main's Rows show")
        assertEqual(R.IconStyle(FLAT, 20, "detached").show, false, "unlinked detached: its own icons")
        assertEqual(R.IconStyle(FLAT, 20).show, true, "no surface: main's icons")
    end)
end)

test("surface looks (d): an acquired row draws its surface's look; a pooled row takes the new surface", function()
    -- red under: R.Acquire with no surface parameter (row.surface never set, so SetSkill reads main),
    -- or a row.surface stamped only when the row is built (a pooled row keeps its first surface), or a
    -- bar restyled with Resolve(styleKey) alone (the kind's surface, not the row's).
    local R = NS.Rows
    withWrites(function(put)
        override(put)
        unlink(put, "detached")
        withPool(function(pool, host)
            local row = R.Acquire(pool, host, "compact", "detached")
            assertEqual(row.surface, "detached", "the row carries its surface")
            local got, undo = capture(row, "SetValues")
            row:SetSkill(SKILL)
            undo()
            assertTrue(got.v == nil, "Value only on the detached surface: the bar is not drawn")
            assertEqual(row.iconFrame:IsShown(), false, "the detached icons are off")
            R.ReleaseAll(pool)
            local style, undoStyle = capture(row, "ApplyStyle")
            local again = R.Acquire(pool, host, "row", "main")
            undoStyle()
            assertTrue(rawequal(again, row), "the pool handed the same row back")
            assertEqual(again.surface, "main", "re-acquired for main: the new surface")
            assertEqual(style.v.reverse, false, "its bar restyled to main's fill direction")
            got, undo = capture(again, "SetValues")
            again:SetSkill(SKILL)
            undo()
            assertTrue(got.v ~= nil, "main draws the bar")
            sameColor(got.v.color, R.FillColor(SKILL), "main's color mode")
            assertEqual(again.iconFrame:IsShown(), true, "main's icons are on")
            R.ReleaseAll(pool)
            style, undoStyle = capture(row, "ApplyStyle")
            again = R.Acquire(pool, host, "compact")
            undoStyle()
            assertEqual(again.surface, "detached", "no surface: the kind's (compact is detached)")
            assertEqual(style.v.reverse, true, "its bar restyled to the detached fill direction")
            R.ReleaseAll(pool)
            style, undoStyle = capture(row, "ApplyStyle")
            again = R.Acquire(pool, host, "row", "detached")
            undoStyle()
            assertEqual(again.surface, "detached", "a row kind on detached: the surface given")
            assertEqual(style.v.reverse, true, "a row kind on detached: restyled to the surface, not the kind's")
        end)
    end)
end)

test("surface looks (d): a stat row and a skill row's bar color follow the row's surface", function()
    -- red under: Row:SetSkill/SetStat calling R.FillColor(e)/R.Display() with no self.surface.
    local R = NS.Rows
    withWrites(function(put)
        override(put)
        put(NS.db.profile.surfaces.detached.bars, "rowDisplay", "both")
        unlink(put, "detached")
        withPool(function(pool, host)
            local row = R.Acquire(pool, host, "compact", "detached")
            local got, undo = capture(row, "SetValues")
            row:SetSkill(SKILL)
            sameColor(got.v.color, FLAT, "the skill bar: the detached flat color")
            got.v = nil
            row:SetStat({ key = "crit", label = "Crit", pct = 10, display = "10%" })
            undo()
            sameColor(got.v.color, FLAT, "the stat bar: the detached flat color")
        end)
    end)
end)

test("surface looks (d): a skill row's Value only text takes the surface's template", function()
    -- red under: Row:SetSkill reading bars().textTemplate (main's) on the value-only branch.
    local R = NS.Rows
    withWrites(function(put)
        override(put)
        put(NS.db.profile.bars, "textTemplate", "{rank}")
        put(NS.db.profile.surfaces.detached.bars, "textTemplate", "SL {rank} of {max}")
        unlink(put, "detached")
        withPool(function(pool, host)
            local row = R.Acquire(pool, host, "compact", "detached")
            row:SetSkill(SKILL)
            local text = row.where:GetText()
            assertEqual(text, NS.Widgets.BarText(150, 0, 300, "SL {rank} of {max}"), "the surface's template")
            assertTrue(text ~= NS.Widgets.BarText(150, 0, 300, "{rank}"), "not main's")
        end)
    end)
end)

test("surface looks (d): a tree row's icon and bar follow its surface (treeIcon, spec.values)", function()
    -- red under: treeIcon reading icons().show (main's), or Row:SetTree calling spec.values(e) with no
    -- surface (CD.BarValues then draws main's Bar color on the detached row).
    local R, CD = NS.Rows, NS.CurrencyData
    withWrites(function(put)
        override(put)
        put(NS.db.profile.surfaces.detached.bars, "rowDisplay", "both")
        unlink(put, "detached")
        local spec = NS.Tree.Kind(CD.KIND)
        sameColor(spec.values(CURRENCY, "detached").color, FLAT, "spec.values: the surface's flat Bar color")
        local mainFill = NS.BarStyle.Swatch("barColor", "cl.barFill", "useClassColorBar")
        sameColor(spec.values(CURRENCY).color, mainFill, "spec.values with no surface: main's Bar color")
        sameColor(CD.BarValues(CURRENCY, "main").color, mainFill, "main: main's Bar color")
        withPool(function(pool, host)
            local row = R.Acquire(pool, host, "compact", "detached")
            local got, undo = capture(row, "SetValues")
            row:SetTree({ kind = CD.KIND, entry = CURRENCY, depth = 1, indent = 0 })
            undo()
            assertEqual(row.iconFrame:IsShown(), false, "the detached icons are off: no tree icon")
            sameColor(got.v.color, FLAT, "the tree bar: the detached flat color")
            R.ReleaseAll(pool)
            local main = R.Acquire(pool, host, "row", "main")
            got, undo = capture(main, "SetValues")
            main:SetTree({ kind = CD.KIND, entry = CURRENCY, depth = 1, indent = 0 })
            undo()
            assertEqual(main.iconFrame:IsShown(), true, "main's icons are on: the tree icon shows")
            sameColor(got.v.color, mainFill, "the main tree bar: main's Bar color")
        end)
    end)
end)

test("surface looks (d): Blocks.LayRows hands its surface to every row it acquires", function()
    -- red under: B.LayRows with no surface parameter (its rows take the kind's default surface).
    local R = NS.Rows
    withWrites(function(put)
        override(put)
        unlink(put, "detached")
        withPool(function(pool, host)
            NS.Blocks.LayRows({ { kind = "skill", entry = SKILL } }, host, pool, 0, "compact", 0, "main")
            assertEqual(pool.active[1].surface, "main", "LayRows' surface wins over the kind's")
            R.ReleaseAll(pool)
            NS.Blocks.LayRows({ { kind = "skill", entry = SKILL } }, host, pool, 0, "row", 0, "detached")
            assertEqual(pool.active[1].surface, "detached", "a row kind laid for detached")
            assertEqual(pool.active[1].iconFrame:IsShown(), false, "it draws the detached icons (off)")
            R.ReleaseAll(pool)
            NS.Blocks.LayRows({ { kind = "skill", entry = SKILL } }, host, pool, 0, "row", 0)
            assertEqual(pool.active[1].surface, "main", "no surface: the kind's (row is main)")
        end)
    end)
end)
