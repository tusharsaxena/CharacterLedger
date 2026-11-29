-- tests/test_surface_looks.lua — per-surface looks (GitHub issue #1; the design,
-- docs/superpowers/specs/2026-11-29-surface-looks-design.md). S2: the defaults (case a: every surface's
-- look subtree a deep, unshared copy of main's look, linked by default, no sizes) and migration 20
-- (case f: journalHeightSplit, the Journal's own bar height copied from a stored miniHeight choice). S3: the
-- resolver (case c). S4: the rows read their surface (case d: FillColor, Display, IconStyle, a pooled row's
-- surface, treeIcon, spec.values and Blocks.LayRows). S5: the surface consumers (case d: the windows, the
-- detached and merged rows, both LDB styles, the Journal's Alts bars and the row tooltip, each on its own
-- surface; case g: a journal-surface write restyles the open Journal through one LAYOUT_CHANGED). S6: the
-- LDB close seam (case g: NS.ClosesLdb, and a Tooltips LDB row's write closing the LDB tooltip once). S7a:
-- the Main window tab (case e: today's Bars paths flattened into §4.1's subsections, the §21 rewrites, gate 1).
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

-- (d) Per-surface render (S5): the surface consumers ----------------------------------------------

local M = T.mocks
local MAINC = { 0.8, 0.2, 0.6, 1 }   -- main's own flat Bar color, apart from the override's FLAT
local TEMP = { 0.9, 0.5, 0.1, 1 }    -- the row tooltip's own Temporary bonus swatch
local PERM = { 0.3, 0.2, 0.9, 1 }    -- the row tooltip's own Permanent bonus swatch

--- The override of `override` on any surface `s`: flat in FLAT, right-to-left, Rows show Both.
local function overrideOn(put, s)
    local own = NS.db.profile.surfaces[s].bars
    put(NS.db.profile.bars, "colorMode", "category")
    put(own, "colorMode", "flat") put(own, "barColorFromSkin", false) put(own, "barColor", FLAT)
    put(own, "fillDirection", "RIGHT") put(own, "rowDisplay", "both")
end

local function relink(put, s) put(NS.db.profile.surfaces[s], "linked", true) end

--- Run `fn` on the sample character with the three windows open, and always put them back.
local function withSample(fn)
    NS.Preview.Apply(true)
    T.windows.Show()
    local ok, err = pcall(fn)
    M.GameTooltip:Hide()
    T.windows.Hide()
    NS.Preview.Apply(false)
    M.__fireTimers()
    if not ok then error(err, 0) end
end

--- `fn()` with blocks `ids` undocked (detached frames), every block and group put back afterwards.
local function withDetached(ids, fn)
    local layout = NS.db.profile.layout
    for _, id in ipairs(ids) do layout.blocks[id].docked = false end
    layout.groups = {}
    NS.Detached.Refresh()
    local ok, err = pcall(fn)
    layout.groups = {}
    for _, id in ipairs(ids) do layout.blocks[id].docked = true end
    NS.Detached.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

--- The rows of `rows` that draw a bar with values: each { row, values }.
local function barred(rows)
    local out = {}
    for _, row in ipairs(rows) do
        local v = row.bar and row.bar.values
        if v and v.color and row.entry then out[#out + 1] = { row = row, values = v } end
    end
    return out
end

local function isFlat(c)
    return type(c) == "table" and math.abs((c[1] or 0) - FLAT[1]) < 1e-6 and math.abs((c[2] or 0) - FLAT[2]) < 1e-6
        and math.abs((c[3] or 0) - FLAT[3]) < 1e-6
end

test("surface looks (d): a detached block's rows draw the detached look, the main window's main's", function()
    -- red under: D.LayEntries laying its rows with no "detached" (or under main), or Window.lua's
    -- LayRows under another surface than "main" (the main window then draws the detached override).
    withWrites(function(put)
        overrideOn(put, "detached")
        unlink(put, "detached")
        withSample(function()
            withDetached({ "primary" }, function()
                local rows = barred(NS.Detached.Rows("primary"))
                assertTrue(#rows > 0, "the detached block draws barred rows")
                for _, r in ipairs(rows) do
                    assertEqual(r.row.surface, "detached", "a detached row's surface")
                    assertTrue(isFlat(r.values.color), "a detached row: the override's flat color")
                    assertEqual(r.row.bar.style.reverse, true, "a detached row: the override's fill direction")
                end
                T.windows.Refresh(true)
                local main = barred(T.windows.Rows())
                assertTrue(#main > 0, "the main windows draw barred rows")
                for _, r in ipairs(main) do
                    assertEqual(r.row.surface, "main", "a main window row's surface")
                    assertTrue(not isFlat(r.values.color), "a main row: main's category color, not the override")
                    assertEqual(r.row.bar.style.reverse, false, "a main row: main's fill direction")
                end
            end)
        end)
    end)
end)

test("surface looks (d): a merged window's rows follow the detached surface", function()
    -- red under: a merged window laying its sections through another seam than D.LayEntries, or
    -- D.LayEntries with no "detached" (its rows then take another surface's look).
    withWrites(function(put)
        overrideOn(put, "detached")
        unlink(put, "detached")
        withSample(function()
            withDetached({ "primary", "secondary" }, function()
                local gid = NS.Groups.Merge("secondary", "primary", "bottom")
                local rows = barred(NS.Groups.Rows(gid))
                assertTrue(#rows > 0, "the merged window draws barred rows")
                for _, r in ipairs(rows) do
                    assertEqual(r.row.surface, "detached", "a merged row's surface")
                    assertTrue(isFlat(r.values.color), "a merged row: the detached override's flat color")
                end
            end)
        end)
    end)
end)

test("surface looks (d): the detached Show icons off hides only the detached icons", function()
    -- red under: a detached row reading main's icons (Look.Icons with no surface), or the main window's
    -- rows laid for "detached".
    withWrites(function(put)
        put(NS.db.profile.surfaces.detached.icons, "show", false)
        unlink(put, "detached")
        withSample(function()
            withDetached({ "primary" }, function()
                local rows = barred(NS.Detached.Rows("primary"))
                assertTrue(#rows > 0, "detached rows")
                for _, r in ipairs(rows) do assertEqual(r.row.iconFrame:IsShown(), false, "a detached icon: hidden") end
                T.windows.Refresh(true)
                local shown = 0
                for _, r in ipairs(barred(T.windows.Rows())) do
                    if r.row.iconFrame:IsShown() then shown = shown + 1 end
                end
                assertTrue(shown > 0, "the main window's icons still show")
            end)
        end)
    end)
end)

--- Two characters' snapshots for the Journal's Alts tab, a skill and a currency each; `fn()` with the
--- Journal open on Alts, everything put back afterwards.
local function withAlts(fn)
    local saved = NS.db.global.characters
    NS.db.global.characters = {
        ["Samplerealm-Samplehunter Mockstride"] = {
            name = "Samplehunter Mockstride", class = "HUNTER", className = "Hunter", race = "Dwarf", level = 22,
            skills = { leatherworking = { name = "Leatherworking", category = "primary", rank = 146, max = 150 } },
            stats = { strength = { group = "base", value = 61, display = "61", pct = 80 } },
            currencies = { ["1901"] = { name = "Honor Points", quantity = 1200, maxQuantity = 75000 } },
        },
    }
    NS.Journal.Show()
    NS.Journal.SelectTab("alts")
    local ok, err = pcall(fn)
    NS.Journal.SelectFilter("primary")
    NS.Journal.SelectTab("log")
    NS.Journal.Hide()
    NS.db.global.characters = saved
    if not ok then error(err, 0) end
end

--- The Alts cells' shown mini bars as they stand now: no SelectFilter, so nothing re-renders them.
local function drawnBars()
    local out = {}
    for _, row in ipairs(NS.Journal.Frame().altsPanel.pool.active) do
        for _, cell in ipairs(row.cells or {}) do
            if cell.bar:IsShown() then out[#out + 1] = cell.bar end
        end
    end
    return out
end

--- The shown mini bars of the Journal's Alts cells under sub-tab `filter` (SelectFilter re-renders them).
local function cellBars(filter)
    NS.Journal.SelectFilter(filter)
    return drawnBars()
end

--- A recording stand-in tooltip for the Classic LDB tooltip (its lines and TextLeftN regions).
local function recordingTip()
    local tip = M.CreateFrame("GameTooltip", "CharacterLedgerSurfaceTip", M.UIParent)
    tip.lines = {}
    function tip:GetName() return "CharacterLedgerSurfaceTip" end
    function tip:NumLines() return #self.lines end
    function tip:ClearLines() self.lines = {} end
    local function region(n)
        for _, side in ipairs({ "Left", "Right" }) do
            local name = "CharacterLedgerSurfaceTipText" .. side .. n
            _G[name] = _G[name] or M.CreateFrame("Frame", name, tip)
        end
    end
    function tip:AddLine(text) self.lines[#self.lines + 1] = { text } region(#self.lines) end
    function tip:AddDoubleLine(l, r) self.lines[#self.lines + 1] = { l, r } region(#self.lines) end
    return tip
end

--- `fn(tip)` with the LDB tooltip in `style`, put back afterwards.
local function withLdb(style, fn)
    local ldb = NS.db.profile.tooltips.ldb
    local was = ldb.style
    ldb.style = style
    local ok, err = pcall(fn)
    ldb.style = was
    NS.Broker.HideTooltip()
    NS.Broker.SetFeed(NS.Broker.DEFAULT_FEED)
    M.__fireTimers()
    if not ok then error(err, 0) end
end

--- The colors of the Classic tooltip's mini bars.
local function classicBars(feed)
    local tip = recordingTip()
    NS.Broker.FillTooltip(tip, feed)
    local out = {}
    for _, bar in ipairs(NS.Broker.Bars()) do out[#out + 1] = bar end
    return out
end

test("surface looks (d): the broker override reaches the Classic mini bars and the Main window style rows", function()
    -- red under: BrokerTooltip's FillColor(e)/FillColor(e, true) with no "broker" (main's color mode on
    -- the Classic bars), or BrokerPanel.lua's LayRows with no "broker" (its rows then draw main's look).
    withWrites(function(put)
        overrideOn(put, "broker")
        unlink(put, "broker")
        withSample(function()
            withLdb("classic", function()
                local bars = classicBars("professions")
                assertTrue(#bars > 0, "the Classic tooltip draws mini bars")
                for _, bar in ipairs(bars) do
                    assertTrue(isFlat(bar.values.color), "a Classic mini bar: the broker override's flat color")
                    assertEqual(bar.style.reverse, true, "a Classic mini bar: the broker fill direction")
                end
                local stats = classicBars("stats")
                assertTrue(#stats > 0, "the Stats feed draws stat mini bars")
                for _, bar in ipairs(stats) do assertTrue(isFlat(bar.values.color), "a Classic stat bar: flat") end
            end)
            withLdb("window", function()
                NS.Broker.OnEnter(M.UIParent)
                local rows = barred(NS.BrokerPanel.Rows())
                assertTrue(#rows > 0, "the Main window style draws barred rows")
                for _, r in ipairs(rows) do
                    assertEqual(r.row.surface, "broker", "a broker panel row's surface")
                    assertTrue(isFlat(r.values.color), "a broker panel row: the broker override's flat color")
                end
            end)
            relink(put, "broker")
            withLdb("classic", function()
                for _, bar in ipairs(classicBars("professions")) do
                    assertTrue(not isFlat(bar.values.color), "relinked: main's category color again")
                    assertEqual(bar.style.reverse, false, "relinked: main's fill direction")
                end
            end)
        end)
        -- The other half of the split (spec §6 (d) S5): an unlinked broker's distinct look stays off the
        -- Journal's Alts mini bars, which keep main's look (the journal surface is still linked).
        -- red under: Journal.lua's Resolve/FillColor/Opts reading "broker" (or Resolve("mini") meaning the
        -- broker's look) for the Alts cells, which then draw the broker override's flat color and direction.
        unlink(put, "broker")
        withAlts(function()
            for _, filter in ipairs({ "primary", "stats_base" }) do
                local bars = cellBars(filter)
                assertTrue(#bars > 0, filter .. ": the Alts cells draw mini bars")
                for _, bar in ipairs(bars) do
                    assertTrue(not isFlat(bar.values.color), filter .. ": an Alts bar keeps main's color, not the broker's")
                    assertEqual(bar.style.reverse, false, filter .. ": an Alts bar keeps main's fill direction")
                end
            end
        end)
    end)
end)

test("surface looks (d): the broker's Rows show and a tree row's bar reach the Classic tooltip", function()
    -- red under: BrokerTooltip's showsBar/showsValue reading NS.Rows.Display() (main's), or its tree rows'
    -- spec.values(e) with no "broker" (CD.BarValues then draws main's Bar color).
    withWrites(function(put)
        put(NS.db.profile.bars, "barColorFromSkin", false) put(NS.db.profile.bars, "barColor", MAINC)
        overrideOn(put, "broker")
        unlink(put, "broker")
        withSample(function()
            withLdb("classic", function()
                local bars = classicBars("currencies")
                assertTrue(#bars > 0, "the Currencies feed draws tree mini bars")
                for _, bar in ipairs(bars) do
                    assertTrue(isFlat(bar.values.color), "a Classic currency bar: the broker's flat Bar color")
                end
                put(NS.db.profile.surfaces.broker.bars, "rowDisplay", "text")
                assertEqual(#classicBars("professions"), 0, "broker Value only: no Classic mini bar")
                assertEqual(#classicBars("currencies"), 0, "nor on a tree row")
                assertEqual(NS.Rows.Display(), "both", "main's Rows show is untouched")
            end)
        end)
    end)
end)

test("surface looks (d): the journal override reaches the Alts mini bars and currency bars, not the LDB", function()
    -- red under: Journal.lua's Resolve/Opts("mini") (the broker's look) or its FillColor with no
    -- "journal", or AltsTrees.lua's BS.Swatch with no "journal" (main's Bar color on the currency bars).
    withWrites(function(put)
        put(NS.db.profile.bars, "barColorFromSkin", false) put(NS.db.profile.bars, "barColor", MAINC)
        overrideOn(put, "journal")
        unlink(put, "journal")
        withAlts(function()
            for _, filter in ipairs({ "primary", "stats_base", "currencies" }) do
                local bars = cellBars(filter)
                assertTrue(#bars > 0, filter .. ": the Alts cells draw mini bars")
                for _, bar in ipairs(bars) do
                    assertTrue(isFlat(bar.values.color), filter .. ": the journal override's flat color")
                    assertEqual(bar.style.reverse, true, filter .. ": the journal fill direction")
                end
            end
        end)
        withSample(function()
            withLdb("classic", function()
                for _, bar in ipairs(classicBars("professions")) do
                    assertTrue(not isFlat(bar.values.color), "the LDB Classic bars keep main's look")
                    assertEqual(bar.style.reverse, false, "the LDB Classic bars keep main's fill direction")
                end
            end)
        end)
        relink(put, "journal")
        withAlts(function()
            for _, bar in ipairs(cellBars("primary")) do
                assertTrue(not isFlat(bar.values.color), "relinked: main's category color")
                assertEqual(bar.style.reverse, false, "relinked: main's fill direction")
            end
        end)
    end)
end)

test("surface looks (d): the Journal's mini bars draw at journalHeight, the LDB's at miniHeight", function()
    -- red under: Journal.lua's Resolve("mini") with no "journal" (its bars then draw at miniHeight).
    withWrites(function(put)
        put(NS.db.profile.bars, "journalHeight", 7) put(NS.db.profile.bars, "miniHeight", 12)
        withAlts(function()
            local bars = cellBars("primary")
            assertTrue(#bars > 0, "Alts mini bars")
            for _, bar in ipairs(bars) do assertEqual(bar.style.height, 7, "an Alts bar: journalHeight") end
        end)
        withSample(function()
            withLdb("classic", function()
                local bars = classicBars("professions")
                assertTrue(#bars > 0, "Classic mini bars")
                for _, bar in ipairs(bars) do assertEqual(bar.style.height, 12, "a Classic bar: miniHeight") end
            end)
        end)
    end)
end)

--- Every GameTooltip:AddDoubleLine call during `fn()`: { left, right, lr, lg, lb, rr, rg, rb }.
local function tooltipLines(fn)
    local tip, rec = M.GameTooltip, {}
    local raw = rawget(tip, "AddDoubleLine")
    local real = tip.AddDoubleLine
    rawset(tip, "AddDoubleLine", function(self, ...)
        rec[#rec + 1] = { ... }
        if real then return real(self, ...) end
    end)
    local ok, err = pcall(fn)
    rawset(tip, "AddDoubleLine", raw)
    if not ok then error(err, 0) end
    return rec
end

local function windowRow(key)
    for _, row in ipairs(T.windows.Rows()) do
        if row.entry and row.entry.key == key then return row end
    end
end

local function hasTone(lines, c)
    for _, l in ipairs(lines) do
        if math.abs((l[6] or 0) - c[1]) < 1e-6 and math.abs((l[7] or 0) - c[2]) < 1e-6
            and math.abs((l[8] or 0) - c[3]) < 1e-6 then return true end
    end
    return false
end

--- `fn()` with the sample's fishing breakdown carrying a Permanent source beside its lure (the sample
--- has none of its own), the breakdown source put back afterwards.
local function withPermBonus(fn)
    local B = NS.Bonuses
    local was = B.source
    B.source = function(key)
        local b = was and was(key) or { total = 0, sources = {} }
        if key ~= "fishing" then return b end
        local sources = {}
        for i, src in ipairs(b.sources or {}) do sources[i] = src end
        sources[#sources + 1] = { label = "Lucky Fishing Hat", amount = 5, kind = "perm", source = "item" }
        return { total = (b.total or 0) + 5, sources = sources }
    end
    local ok, err = pcall(fn)
    B.source = was
    if not ok then error(err, 0) end
end

test("surface looks (d): the row tooltip override reaches its bar's style, its fill and the bonus tones", function()
    -- red under: RowTooltip.lua's FillColor(entry, stat) or PlayerColor("bonusTemp", ...) with no
    -- "rowTooltip" (main's color mode and palette on an unlinked row tooltip).
    withWrites(function(put)
        overrideOn(put, "rowTooltip")
        local colors = NS.db.profile.surfaces.rowTooltip.bars.colors
        put(colors, "fromSkin", false) put(colors, "bonusTemp", TEMP) put(colors, "bonusPerm", PERM)
        unlink(put, "rowTooltip")
        withSample(function() withPermBonus(function()
            local lines = tooltipLines(function() NS.RowTooltip.Show(windowRow("fishing")) end)
            local bar = NS.RowTooltip.Bar()
            assertEqual(bar.style.reverse, true, "the tooltip bar: the rowTooltip fill direction")
            assertTrue(isFlat(bar.values.color), "the tooltip bar: the rowTooltip flat color")
            assertTrue(hasTone(lines, TEMP), "the lure's line: the rowTooltip Temporary bonus swatch")
            -- red under: RowTooltip.lua's PlayerColor("bonusPerm", "cl.bonusPerm") with no "rowTooltip"
            -- (the hat's line then takes main's Permanent bonus tone).
            assertTrue(hasTone(lines, PERM), "the hat's line: the rowTooltip Permanent bonus swatch")
            local row = windowRow("fishing")
            assertTrue(not isFlat(row.bar.values.color), "the window row it was opened on keeps main's look")
            M.GameTooltip:Hide()
            relink(put, "rowTooltip")
            lines = tooltipLines(function() NS.RowTooltip.Show(windowRow("fishing")) end)
            bar = NS.RowTooltip.Bar()
            assertEqual(bar.style.reverse, false, "relinked: main's fill direction")
            assertTrue(not isFlat(bar.values.color), "relinked: main's category color")
            assertTrue(not hasTone(lines, TEMP), "relinked: main's bonus tone")
            assertTrue(not hasTone(lines, PERM), "relinked: main's Permanent bonus tone")
        end) end)
    end)
end)

test("surface looks (d): a currency row's tooltip bar takes the rowTooltip surface's flat Bar color", function()
    -- red under: RowTooltip.lua:314's tree.values(entry) with no "rowTooltip" (CD.BarValues then draws
    -- main's Bar color on an unlinked row tooltip).
    local CD = NS.CurrencyData
    withWrites(function(put)
        put(NS.db.profile.bars, "barColorFromSkin", false) put(NS.db.profile.bars, "barColor", MAINC)
        overrideOn(put, "rowTooltip")
        unlink(put, "rowTooltip")
        NS.RowTooltip.ShowEntry(M.UIParent, CURRENCY, CD.KIND, { openFrom = "none" })
        local bar = NS.RowTooltip.Bar()
        assertTrue(bar ~= nil and bar.values ~= nil, "a currency row's tooltip draws its bar")
        assertTrue(isFlat(bar.values.color), "the rowTooltip surface's flat Bar color, not main's")
        M.GameTooltip:Hide()
        relink(put, "rowTooltip")
        NS.RowTooltip.ShowEntry(M.UIParent, CURRENCY, CD.KIND, { openFrom = "none" })
        sameColor(NS.RowTooltip.Bar().values.color, MAINC, "relinked: main's Bar color")
        M.GameTooltip:Hide()
    end)
end)

-- (g) Live (S5) ------------------------------------------------------------------------------------

local function countLayoutChanged(fn)
    local seen = 0
    local target = NS.NewBusTarget()
    target:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() seen = seen + 1 end)
    local ok, err = pcall(fn)
    target:UnregisterMessage(NS.MSG.LAYOUT_CHANGED)
    if not ok then error(err, 0) end
    return seen
end

test("surface looks (g): a journal-surface write's one LAYOUT_CHANGED restyles the open Journal (J.Refresh)", function()
    -- The bars are rendered once (cellBars), then only read (drawnBars, and the very bar objects drawn
    -- before the write): the restyle must come from the LAYOUT_CHANGED -> J.Refresh repaint alone.
    -- red under: Journal.lua's LAYOUT_CHANGED -> J.Refresh subscription removed (the drawn bars keep
    -- main's fill direction), or drawMiniBar restyling with Resolve("mini") (the broker's look).
    withWrites(function(put)
        withAlts(function()
            local before = cellBars("primary")
            assertTrue(#before > 0, "Alts mini bars")
            for _, bar in ipairs(before) do assertEqual(bar.style.reverse, false, "linked: main's fill direction") end
            local seen = countLayoutChanged(function()
                put(NS.db.profile.surfaces.journal.bars, "fillDirection", "RIGHT")
                unlink(put, "journal")
                NS.ApplyLook()
            end)
            assertEqual(seen, 1, "one write, one LAYOUT_CHANGED")
            local after = drawnBars()
            assertEqual(#after, #before, "the repaint draws the same cells")
            for _, bar in ipairs(after) do
                assertEqual(bar.style.reverse, true, "the Journal restyled to its own fill direction, no re-render")
            end
            for _, bar in ipairs(before) do
                assertEqual(bar.style.reverse, true, "a bar drawn before the write: restyled in place")
            end
            seen = countLayoutChanged(function()
                NS.SchemaRuntime.BulkRun("reset", "surfaces.journal", function()
                    relink(put, "journal")
                    NS.ApplyLook()
                    put(NS.db.profile.surfaces.journal.bars, "fillDirection", "LEFT")
                    NS.ApplyLook()
                end)
                M.__fireTimers()
            end)
            assertEqual(seen, 1, "a bulk of writes coalesces to one LAYOUT_CHANGED")
            -- red under: the LAYOUT_CHANGED -> J.Refresh subscription removed (the bars stay reversed).
            local relinked = drawnBars()
            assertTrue(#relinked > 0, "Alts mini bars after the bulk")
            for _, bar in ipairs(relinked) do
                assertEqual(bar.style.reverse, false, "relinked: main's fill direction again, no re-render")
            end
        end)
    end)
end)

-- (g) Live (S6): the LDB close seam ---------------------------------------------------------------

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

--- A value for `row` other than `v`, inside the row's own bounds and choices.
local function another(row, v)
    if row.type == "bool" then return not v end
    if row.type == "number" then
        local step = row.step or 1
        if row.max == nil or v + step <= row.max then return v + step end
        return v - step
    end
    for _, choice in ipairs(row.values or {}) do
        if choice.value ~= v then return choice.value end
    end
    error("no other value for " .. tostring(row.path))
end

test("surface looks (g): NS.ClosesLdb runs each row's own onChange, then closes the LDB tooltip once", function()
    -- red under: no NS.ClosesLdb in settings/OptionsSetup.lua (the close lived in a Tooltips.lua
    -- file-local), or a wrap that drops the row's own onChange or closes before it runs.
    assertEqual(type(NS.ClosesLdb), "function", "the shared seam (settings/OptionsSetup.lua)")
    local order = {}
    local live = { path = "x.live", onChange = function(v) order[#order + 1] = "live:" .. tostring(v) end }
    local bare = { path = "x.bare" }
    local rows = { live, bare }
    assertTrue(rawequal(NS.ClosesLdb(rows), rows), "it answers the rows it wrapped")
    local real = NS.Broker.HideTooltip
    NS.Broker.HideTooltip = function() order[#order + 1] = "hide" end
    local ok, err = pcall(function()
        live.onChange(7)
        assertEqual(table.concat(order, ","), "live:7,hide", "the row's own onChange first, then one close")
        order = {}
        bare.onChange(true)
        assertEqual(table.concat(order, ","), "hide", "a row with no onChange of its own still closes")
    end)
    NS.Broker.HideTooltip = real
    if not ok then error(err, 0) end
end)

test("surface looks (g): a write to a Tooltips LDB row closes the LDB tooltip once and still repaints", function()
    -- The seam keeps today's behavior: every LDB tooltip row's write closes the open tooltip.
    -- red under: settings/Tooltips.lua's wrap loop dropped without NS.ClosesLdb(ldbRows) in its place,
    -- or the seam wrapping the Main window tooltip rows too.
    local LDB, ROW = NS.L["LDB tooltip"], NS.L["Main window tooltip"]
    local ldb, row = 0, 0
    for _, r in ipairs(NS.SchemaForPage("tooltips")) do
        if r.path and (r.group == LDB or r.group == ROW) then
            local was = NS.GetSetting(r.path)
            local repaints
            local hides = countHides(function()
                repaints = countLayoutChanged(function()
                    assertTrue(NS.SetByPath(r.path, another(r, was)), "the write lands: " .. r.path)
                end)
            end)
            if r.group == LDB then
                ldb = ldb + 1
                assertEqual(hides, 1, "one close per write: " .. r.path)
            else
                row = row + 1
                assertEqual(hides, 0, "the row tooltip's rows close no LDB tooltip: " .. r.path)
            end
            assertEqual(repaints, 1, "the row's own live apply still runs: " .. r.path)
            countHides(function() NS.SetByPath(r.path, was) end)
        end
    end
    assertTrue(ldb >= 2 and row >= 2, "both tabs' rows walked")
end)

-- (e) Options, S7a: the Main window tab ------------------------------------------------------------

-- Every path the Bars page drew before #1 (Bar, Colors, Text, Marks and Icons, the session-only
-- template preset included). The Main window tab is that set: no row lost, none added.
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
    "bars.tierColors", "bars.markersWindow", "bars.markersTooltip", "bars.timer", "bars.spark",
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
    assertEqual(#mine, #NS.SchemaForPage("bars"), "the Bars page holds the Main window tab alone")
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
    assertEqual(by["bars.markersTooltip"].subgroup, L["Marks"], "the row tooltip's thresholds under Marks")
    assertEqual(by["icons.borderColorFromRow"].subgroup, L["Icon border"], "the row's color under Icon border")
end)

test("surface looks (e): the Main window tab's descriptions name no retired tab (§21) and are true of main", function()
    -- red under: today's "(Colors)" and "(Bar > Fill)" parentheses, the markersWindow text naming the
    -- journal (the Journal draws no markers), or the trainer popup sentence dropped from main's tierColors.
    local function desc(path) return NS.FindSchemaRow(path).desc end
    -- The composer appends its class-color note to a color row's tooltip (OptionsCompose withTooltip).
    local tip = NS.FindSchemaRow("bars.barColor").tooltip or ""
    local want = "The fill color while Color mode is Flat. Not read while Use the skin's color is on."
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
