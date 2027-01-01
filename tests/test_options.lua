-- tests/test_options.lua — the settings pages (plan Task 5.1, design §6.6, mockup "Options"): every
-- page in order, a row for every display setting, the live apply, the Bars page's preview bar, the
-- un-hide rows, the per-block rows through NS.Blocks and the library-absent row counts.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local assertNear = T.assertNear
local loadDegraded = dofile("tests/degraded_env.lua")

local function rowFor(path)
    for _, row in ipairs(NS.Schema) do
        if row.path == path then return row end
    end
    return nil
end

-- A leaf is a value, or a color (an array of numbers): what one control sets.
local function isLeaf(v)
    return type(v) ~= "table" or type(v[1]) == "number"
end

local function eachLeaf(t, prefix, fn)
    for k, v in pairs(t) do
        local path = prefix .. k
        if isLeaf(v) then fn(path, v) else eachLeaf(v, path .. ".", fn) end
    end
end

-- Named non-setting state (docs/schema.md, Writers): geometry only a drag writes, never a row (the
-- detached frames' and the Journal's drop point, and the Journal's size from its resize grip), and a
-- window's folded state, which only its minimize mark writes (MIN-CL).
local NOT_SETTINGS = { point = true, size = true, minimized = true }

local function leafName(path) return path:match("([^%.]+)$") end

-- Defaults whose row lands in a later slice of the same issue, keyed by path to the slice it waits on. An
-- entry goes when the row lands: the case below fails while both the entry and the row exist.
local PENDING_ROW = {}

test("test_options_every_bar_style_key_has_row", function()
    -- red under: a bars.* or layout.* default with no row on any page (a look nobody can change).
    local missing = {}
    for _, root in ipairs({ "bars", "layout" }) do
        eachLeaf(NS.defaults.profile[root], root .. ".", function(path)
            if PENDING_ROW[path] then
                assertTrue(not rowFor(path), path .. " has its row now: drop its PENDING_ROW entry")
            elseif not NOT_SETTINGS[leafName(path)] and not rowFor(path) then
                missing[#missing + 1] = path
            end
        end)
    end
    table.sort(missing)
    assertEqual(#missing, 0, "no row for: " .. table.concat(missing, ", "))
end)

test("options: every display default outside bars and layout has a row too", function()
    local missing = {}
    for _, root in ipairs({ "skills", "stats", "alerts", "broker", "journal", "waypoints", "trainers" }) do
        eachLeaf(NS.defaults.profile[root], root .. ".", function(path)
            if not NOT_SETTINGS[leafName(path)] and not rowFor(path) then missing[#missing + 1] = path end
        end)
    end
    table.sort(missing)
    assertEqual(#missing, 0, "no row for: " .. table.concat(missing, ", "))
end)

test("options: the pages register in the mockup's order, General first and Profiles last", function()
    -- The settings rework of 2026-12-09 retired the Skills and Tooltips pages (their rows moved, paths kept).
    local want = { "General", "Layout", "Bars", "Rows", "Broker", "Alerts", "Journal",
                   "Trainers and Waypoints" }
    for _, gone in ipairs({ "Skills", "Tooltips" }) do
        assertTrue(M.__subcategories[gone] == nil, gone .. " registers no subcategory")
    end
    for _, name in ipairs(want) do
        assertTrue(M.__subcategories[name] ~= nil, name .. " registered a subcategory")
    end
    local keys = {}
    for _, row in ipairs(NS.Schema) do keys[row.page] = true end
    for _, page in ipairs({ "general", "layout", "bars", "rows", "broker", "alerts", "journal",
                            "trainers" }) do
        assertTrue(keys[page], page .. " declares rows")
    end
    assertTrue(not keys.skills and not keys.tooltips, "no row is stamped to a retired page (options-ui-§14)")
end)

test("options: a look row applies live through LAYOUT_CHANGED and reaches the window's bars", function()
    local seen = 0
    local target = NS.NewBusTarget()
    target:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() seen = seen + 1 end)
    NS.SetByPath("bars.height", 18)
    target:UnregisterMessage(NS.MSG.LAYOUT_CHANGED)
    assertEqual(seen, 1, "one LAYOUT_CHANGED per write")
    assertEqual(NS.BarStyle.Resolve("row").height, 18)
    NS.SetByPath("bars.height", NS.defaults.profile.bars.height)
end)

test("options: a reset of a whole page sends one LAYOUT_CHANGED, not one per row", function()
    local seen = 0
    local target = NS.NewBusTarget()
    target:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() seen = seen + 1 end)
    NS.SetByPath("bars.height", 20)
    seen = 0
    NS.Helpers.RestoreDefaults("bars")
    M.__fireTimers()
    target:UnregisterMessage(NS.MSG.LAYOUT_CHANGED)
    assertEqual(seen, 1, "the bulk reset coalesces")
    assertEqual(NS.GetSetting("bars.height"), NS.defaults.profile.bars.height)
end)

test("options: a hidden skill has a row that un-hides it", function()
    NS.db.profile.skills.hidden.bows = true
    assertTrue(NS.GetSetting("skills.hidden.bows") == true, "the row reads the row menu's hide")
    NS.SetByPath("skills.hidden.bows", false)
    assertTrue(NS.db.profile.skills.hidden.bows == nil, "un-hiding clears the entry")
    NS.db.profile.stats.hidden.agility = true
    NS.SetByPath("stats.hidden.agility", false)
    assertTrue(NS.db.profile.stats.hidden.agility == nil, "and a stat's")
    assertTrue(rowFor("skills.hidden.leatherworking") ~= nil, "every catalog skill has one")
    assertTrue(rowFor("stats.hidden.durability") ~= nil, "every stat has one")
end)

test("options: the per-block rows go through NS.Blocks (detach, dock, collapse, order)", function()
    local B = NS.Blocks
    local s = B.Settings("weapon")
    NS.SetByPath("layout.blocks.weapon.docked", false)
    assertFalse(s.docked, "the row detached the block")
    NS.SetByPath("layout.blocks.weapon.docked", true)
    assertTrue(s.docked, "and docked it again")
    NS.SetByPath("layout.blocks.weapon.collapsed", true)
    assertTrue(s.collapsed)
    NS.SetByPath("layout.blocks.weapon.collapsed", false)
    B:Move(3, 1)
    assertEqual(B.Docked()[1], "weapon", "a move renumbers the order")
    assertEqual(NS.GetSetting("layout.blocks.weapon.order"), 1)
    NS.Helpers.RestoreDefaults("layout")
    M.__fireTimers()
    assertEqual(B.Docked()[1], "primary", "the page's Defaults restores the order")
    assertEqual(B.Docked()[3], "weapon")
end)

test("options: a hidden block leaves the window and the detached frames", function()
    NS.SetByPath("layout.blocks.other.shown", false)
    for _, id in ipairs(NS.Blocks.Docked()) do assertTrue(id ~= "other", "not docked") end
    for _, id in ipairs(NS.Blocks.Undocked()) do assertTrue(id ~= "other", "not detached") end
    NS.SetByPath("layout.blocks.other.shown", true)
end)

test("options: Show waypoints with decides the provider", function()
    local Wp = NS.Waypoints
    local t = { name = "Woo Ping", city = "Stormwind", mapID = 1453, x = 57.1, y = 57.7 }
    local saved = { C_Map = M.C_Map, UiMapPoint = M.UiMapPoint }
    M.C_Map = { SetUserWaypoint = function() end, CanSetUserWaypointOnMap = function() return true end }
    M.UiMapPoint = { CreateFromCoordinates = function(id, x, y) return { id = id, x = x, y = y } end }
    assertEqual(Wp:Method(t), "native", "auto is the map pin")
    NS.SetByPath("waypoints.provider", "chat")
    assertEqual(Wp:Method(t), "chat", "chat only")
    NS.SetByPath("waypoints.provider", "auto")
    M.C_Map, M.UiMapPoint = saved.C_Map, saved.UiMapPoint
end)

test("options: an unverified trainer's directions carry no mark (the owner, 2026-11-25)", function()
    local t = { name = "Woo Ping", city = "Stormwind", verified = false }
    assertTrue(NS.Waypoints:Directions(t):find("unverified", 1, true) == nil)
end)

test("options: the bar text template and the timer and marker switches reach the bar", function()
    local bar = NS.Widgets.Bar(M.UIParent, NS.BarStyle.Opts("row"))
    bar:SetValues{ value = 107, max = 150, bonus = 25, bonusKind = "temp" }
    assertEqual(bar.text:GetText(), "107 +25 / 150", "the default template draws the old text")
    NS.SetByPath("bars.textTemplate", "{pct}% ({left} left)")
    bar:ApplyStyle(NS.BarStyle.Resolve("row"))
    bar:SetValues{ value = 75, max = 150 }
    assertEqual(bar.text:GetText(), "50% (75 left)")
    NS.SetByPath("bars.textTemplate", NS.defaults.profile.bars.textTemplate)
    NS.SetByPath("bars.timer", false)
    bar:ApplyStyle(NS.BarStyle.Resolve("row"))
    bar:SetTimer(M.GetTime() + 60)
    assertFalse(bar.timer:IsShown(), "no timer while the switch is off")
    NS.SetByPath("bars.timer", true)
    NS.SetByPath("bars.markersWindow", true)
    bar:ApplyStyle(NS.BarStyle.Resolve("row"))
    bar:SetValues{ value = 50, max = 100, markers = { { at = 9, label = "cap" } } }
    assertEqual(#bar.geom.markers, 1, "a marker while the window switch is on")
    NS.SetByPath("bars.markersWindow", false)
    bar:ApplyStyle(NS.BarStyle.Resolve("row"))
    bar:SetValues{ value = 50, max = 100, markers = { { at = 9, label = "cap" } } }
    assertEqual(#bar.geom.markers, 0, "no markers while the switch is off")
end)

test("options: the flat color mode draws the Bar color, or the skin's while its companion is on", function()
    NS.SetByPath("bars.colorMode", "flat")
    NS.SetByPath("bars.barColorFromSkin", false)
    NS.SetByPath("bars.barColor", { 0.1, 0.2, 0.3, 1 })
    local c = NS.Rows.FillColor({ key = "bows", rank = 10, max = 100, category = "weapon" })
    assertNear(c[1], 0.1, 1e-9, "the player's flat color")
    NS.SetByPath("bars.barColorFromSkin", true)
    c = NS.Rows.FillColor({ key = "bows", rank = 10, max = 100, category = "weapon" })
    assertEqual(c, NS.SkinColor("cl.barFill"), "the skin's fill")
    NS.Helpers.RestoreDefaults("bars")
    M.__fireTimers()
end)

test("options: the Bars page has no preview bar (owner feedback round 4)", function()
    -- red under: the pinned Fishing 107 +25 / 150 preview above the page's strip
    local panel = M.__subcategories["Bars"]
    assertTrue(panel ~= nil, "Bars registered")
    panel:Show()
    panel:__fire("OnShow")
    assertTrue(NS.OptionsPreview == nil, "no preview module")
    local page
    for _, pg in ipairs(NS.SchemaPages or {}) do if pg.key == "bars" or pg.id == "bars" then page = pg end end
    assertTrue(page == nil or page.header == nil, "no pinned header on the page")
    panel:Hide()
    panel:__fire("OnHide")
    M.__fireTimers()
end)

test("options: every new page renders on its first show without raising", function()
    for _, name in ipairs({ "Layout", "Rows", "Broker", "Alerts", "Journal", "Trainers and Waypoints" }) do
        local panel = M.__subcategories[name]
        local ok, err = pcall(function()
            panel:Show()
            panel:__fire("OnShow")
        end)
        assertTrue(ok, name .. ": " .. tostring(err))
        panel:Hide()
        panel:__fire("OnHide")
    end
    M.__fireTimers()   -- the library's deferred repaints, so no timer outlives the case
end)

test("options: the journal's length is honored", function()
    NS.SetByPath("journal.keep", 50)
    assertEqual(NS.SessionLog.Cap(), 50)
    NS.SetByPath("journal.keep", 500)
end)

test("options: the library-absent load keeps every hand-written row; the composers' rows are the gap", function()
    -- options-ui-§1: pin the full count, the degraded count and the delta, attributed to the
    -- composers (Master controls, the Bars page's bar, background, border and font blocks, the
    -- Trainers page's name color pair, and Layout > Detached windows' background pair and border block).
    local NS2 = loadDegraded()
    local full, degraded = #NS.Schema, #NS2.Schema
    -- Round 5 (R5-7): Layout > Detached windows, three hand-written rows (scale, opacity, title band)
    -- and nine composed (the background pair and its skin companion, the border block and its).
    -- Round 5 (R5-10): the weapon block's Show rows filter, one hand-written row in both counts.
    -- Round 5 (R5-11..R5-13): the Rows page took every Hide row and the four whole-set rows over from
    -- the Skills, Stats and Broker pages one for one, same paths: neither count moves (delta 0).
    -- Round 6 (R6-4): Bars > Marks' Threshold markers split into a window and a row-tooltip switch,
    -- hand-written: +1 in both counts, the delta unmoved.
    -- Round 6 (R6-10): Tooltips > LDB tooltip's Tooltip style, Width and Height, hand-written: +3 in
    -- both counts, the delta unmoved.
    -- Round 6 (R6-9): the Broker page's Stats section switch gave way to the stats feed's four stat
    -- block switches, hand-written: -1 +4 = +3 in both counts, the delta unmoved.
    -- Round 6 (R6-11): Trainers and Waypoints' Show Character Ledger's arrow and Arrow scale,
    -- hand-written: +2 in both counts, the delta unmoved.
    -- Round 7 (R7-1): Layout > Blocks' Show rows filter on the seven other blocks, hand-written: +7
    -- in both counts, the delta unmoved.
    -- Round 7 (R7-6): Tooltips > LDB tooltip's Open a row from, hand-written: +1 in both counts,
    -- the delta unmoved.
    -- Round 8 (R8-1): Layout > Window's Open a row from, hand-written: +1 in both counts, the delta
    -- unmoved.
    -- Round 8 (R8-5): Trainers and Waypoints > Arrow source takes LibKa0s-WaypointArrow-1.0's
    -- settings block (Arrow style, Use the skin's colors, Far color, Near color, Arrow scale), five
    -- composed rows, one of them the hand-written Arrow scale it replaces: +4 full, -1 degraded, the
    -- delta +5.
    -- Round 9 (R9-1): the waypoint arrow's block grows by the library's Text block (the six Font
    -- rows, Use the skin's font, Text position, Show the trainer's name, Distance units) and its
    -- Position block (X offset, Y offset, Lock the arrow), thirteen composed rows: +13 full, the
    -- degraded count unmoved, the delta +13.
    -- LibKa0s v1.108.0 (WaypointArrowSettings minor 3): the Text block emits Use the skin's color and
    -- Use the skin's shadow (arrowFontColorFromSkin, arrowFontShadowFromSkin): +2 full, the delta +2.
    -- The detached background and border omit OptionsCompose minor 20's per-part companions.
    -- Round 2 of the trainer probe (GitHub issue #3): the hand-written Show all trainers row, +1 both.
    -- 2026-11-25 (the owner): the hand-written Mark unverified trainers row is gone, -1 both.
    -- GitHub issue #1 (S7b): the Bars page's four surface tabs. Each mirrors main's look less what the
    -- surface does not draw, plus its switch and hint note (hand-written): Detached windows 23 + 33
    -- composed, LDB tooltip 23 + 33, Main window tooltip 14 + 16, Journal 11 + 16; the four tooltip
    -- heights and bars.markersTooltip moved onto them (no net) and bars.journalHeight is new (+1): +170
    -- full, +72 degraded, the delta +98.
    -- The settings rework of 2026-12-09: Bars > LDB tooltip > Size's note naming Broker > Tooltip
    -- (hand-written, shown in the Main window style): +1 in both counts, the delta unmoved.
    -- GitHub issue #20: Layout > Character Stats > Window's Explain stats and weapon skills
    -- (tooltips.row.explain, hand-written): +1 in both counts, the delta unmoved.
    -- R8-CL3 (owner feedback round 8): Trainers and Waypoints > Map pin and chat's Arrow source
    -- (waypoints.provider, hand-written): +1 in both counts, the delta unmoved.
    -- LibKa0s#141 (IR-R-CharacterLedger): Waypoint method and Arrow source fold into one Show waypoints
    -- with row (the library's ProviderRow, hand-written without it): -1 in both counts, the delta unmoved.
    -- The settings review of 2026-12-30: D-1's five toast rows, D-2's three Journal
    -- window rows, D-3's two trainer popup rows and D-4's two row tooltip rows, hand-written, +12 in both counts.
    -- The seeds run of 2026-12-31: Poisons joins the catalog, so its two hide rows (window, LDB tooltip) are +2 in both.
    assertEqual(full, 633, "the full schema (R8-CL3: Arrow source; FF-2: the Window tab's three fade rows; LibKa0s#167: Tool window scale; TB-CL: no Title band row; round 2: Show all trainers; FB-SM-04: eight Block width rows; 2026-11-25: no Mark unverified trainers row; SMW-04: six rows per family window in place of the one window's six; SMW-05: a template pair per feed in place of the one; SMW-07: no LDB Open a row from; SMW-08: the Reputations block's seven Layout rows, no sort or filter, and its tooltip section switch; SMW-09: the Currencies block's eight and the Currency cap alert; SMW-10: the Statistics block's eight; #1 S7b: the four surface tabs; #1 S7c: their four Source tab pickers; the 2026-12-09 rework: the LDB Size note; v2.129.0 options-ui-§22: the LDB Classic note; #20: Explain stats and weapon skills)")
    assertEqual(degraded, 458, "the library-absent schema (R8-CL3: Arrow source; TB-CL: no Title band row; SMW-04: six rows per family window; SMW-05: a template pair per feed; SMW-07: no LDB Open a row from; SMW-08: the Reputations block's eight; SMW-09: the Currencies block's eight and the Currency cap alert; SMW-10: the Statistics block's eight; #1 S7b: the four surface tabs' hand-written rows; #1 S7c: their four Source tab pickers; the 2026-12-09 rework: the LDB Size note; v2.129.0 options-ui-§22: the LDB Classic note; #20: Explain stats and weapon skills)")
    assertEqual(full - degraded, 175, "the Window tab's rows (4: the fade's three, FF-2, and Tool window scale, LibKa0s#167), Master controls (8, Sim mode among them), the Bars blocks (25, and 25 on Detached windows and LDB tooltip each, 16 on Main window tooltip and Journal each), the icon border block (8, and 8 on Detached windows and LDB tooltip each), the trainer name color (3), the detached background and border (9) and the waypoint arrow's blocks (20)")
end)

-- Reset all settings' confirmation sits above the page's combat cover, so its accept refuses too, through the
-- library (options-ui-§2, A host confirmation is refused in combat too; LibKa0s v1.130.0, Options 41). The
-- slash verb shows the same popup with no data and keeps the addon's own rule (options-ui-§2: a slash verb
-- is not the options surface).
-- red under: the accept resetting in combat (no check), or refusing the slash verb's popup as well.
test("options: Reset all settings' accept refuses in combat through the library; the slash verb's does not", function()
    local H, P = NS.Helpers, NS.db.profile
    local dialog = M.StaticPopupDialogs.CHARACTERLEDGER_RESET_ALL
    assertTrue(dialog ~= nil and type(dialog.OnAccept) == "function", "the dialog accepts")
    local realLock, realRestore, realRefuse = M.InCombatLockdown, H.RestoreAllDefaults, H.RefuseInCombat
    local restored, asked = 0, {}
    local ok, err = pcall(function()
        local before = #M.__popupShows
        local panel = M.__subcategories[NS.L["General"]]
        assertTrue(panel ~= nil and type(panel.defaultsOnClick) == "function", "the General page's Defaults")
        panel.defaultsOnClick()
        local shown = M.__popupShows[before + 1]
        assertTrue(shown ~= nil and shown.name == "CHARACTERLEDGER_RESET_ALL", "the page's press shows the popup")
        rawset(H, "RestoreAllDefaults", function() restored = restored + 1 end)
        rawset(H, "RefuseInCombat", function(kind, ...)
            asked[#asked + 1] = kind
            return realRefuse(kind, ...)
        end)
        M.InCombatLockdown = function() return true end
        dialog.OnAccept(nil, shown.data)
        assertEqual(restored, 0, "accepted in combat from the page: nothing reset")
        assertEqual(asked[#asked], "reset", "the library's refusal asked")
        dialog.OnAccept(nil, nil)
        assertEqual(restored, 1, "the slash verb's popup (no data) keeps its own rule and resets")
        M.InCombatLockdown = function() return false end
        dialog.OnAccept(nil, shown.data)
        assertEqual(restored, 2, "out of combat the page's accept resets")
    end)
    M.InCombatLockdown = realLock
    rawset(H, "RestoreAllDefaults", realRestore)
    rawset(H, "RefuseInCombat", realRefuse)
    P.skin.pickerSeen = true
    if not ok then error(err, 0) end
end)

-- LibKa0s#168 (v1.148.0): a composed row's tooltip says its default, worked out at the hover. The
-- library adds nothing to words that already hold "Default: ", so this addon's own must not.
test("options: a composed row's tooltip says its default once", function()
    -- red under: a default typed into a composed row's words, or a schema that rebuilds rows without defaultAfter
    local H = NS.Helpers
    local ctx = H.CreatePanel("CLDefaultLinePanel", "Default line", {})
    local function hover(path)
        local w = H.RenderField(ctx, rowFor(path), M.LibStub("AceGUI-3.0"):Create("SimpleGroup"), 0.5)
        local tip, said = M.GameTooltip, nil
        local saved = rawget(tip, "AddLine")
        rawset(tip, "AddLine", function(_, text) said = said or text end)
        w:__fire("OnEnter")
        rawset(tip, "AddLine", saved)
        return tostring(said)
    end
    for path, want in pairs({
        ["scale"] = "Default: 1.",
        ["bars.fontSize"] = "Default: 11.",
        ["general.fadeIn"] = "Default: 0.2 seconds.",
        ["general.toolScale"] = "Default: 1.",
    }) do
        local said = hover(path)
        local _, n = said:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. said)
        assertTrue(said:find(want, 1, true) ~= nil, path .. ": " .. said)
    end
end)
