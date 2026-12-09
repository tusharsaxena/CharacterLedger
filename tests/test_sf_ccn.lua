-- tests/test_sf_ccn.lua — characterization cases written before the 2026-12-10 side-findings split of
-- the thirteen functions that sat at exactly CCN 15 (automated-tests-§3, the release gate's ceiling):
-- each pins what a function answers or draws on the paths no other suite reached, so the split into
-- locals, small helpers and table-driven guards is shown to change no behavior.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

-- ── JF.Label ───────────────────────────────────────────────────────────────────────────────

test("sf ccn: JF.Label names the choice in force per column, nil while none is or for a foreign column", function()
    local JF, L = NS.JournalFilters, NS.L
    JF.Clear()
    for _, col in ipairs({ "date", "time", "type", "name", "change", "zone", "nope" }) do
        assertNil(JF.Label(col), "no filter: " .. col)
    end
    JF.Set("date", "today")
    assertEqual(JF.Label("date"), L["Today"])
    JF.Set("date", "yesterday")
    assertEqual(JF.Label("date"), L["Yesterday"])
    JF.Set("date", "2026-12-01")
    assertEqual(JF.Label("date"), "2026-12-01", "a day picked by its date")
    JF.Set("time", "morning")
    assertEqual(JF.Label("time"), L["Morning (6:00 to 12:00)"])
    JF.Set("kind", "currency")
    assertEqual(JF.Label("type"), L["Currency"])
    JF.Set("name", "Mining")
    assertEqual(JF.Label("name"), "Mining")
    JF.Set("change", "loss")
    assertEqual(JF.Label("change"), L["Losses"])
    JF.Set("zone", "Elwynn Forest")
    assertEqual(JF.Label("zone"), "Elwynn Forest")
    assertNil(JF.Label("kind"), "the kind is the Type column's, never a column itself")
    assertNil(JF.Label("nope"))
    JF.Set("time", "dusk")
    assertNil(JF.Label("time"), "an unknown time band has no words")
    JF.Clear()
end)

-- ── C.PaintBorder ──────────────────────────────────────────────────────────────────────────

test("sf ccn: C.PaintBorder draws Solid edges, an LSM backdrop child, or nothing, and sizes the edges", function()
    local C = NS.Chrome
    local f = M.CreateFrame("Frame", nil, M.UIParent)
    f.edges = C.MakeEdges(f)
    local realMedia = C.Media
    C.Media = function(kind, key) return kind == "border" and key == "Fancy" and "Interface\\Fancy" or nil end
    local ok, err = pcall(function()
        C.PaintBorder(f, { border = { 1, 0, 0, 1 }, borderStyle = "Solid", borderSize = 3 })
        assertEqual(f.edges[1]:GetHeight(), 3, "top edge height")
        assertEqual(f.edges[2]:GetHeight(), 3, "bottom edge height")
        assertEqual(f.edges[3]:GetWidth(), 3, "left edge width")
        assertEqual(f.edges[4]:GetWidth(), 3, "right edge width")
        assertTrue(f.edges[1]:IsShown(), "Solid: the edges drawn")
        assertNil(f.edgeFrame, "Solid: no backdrop child made")

        C.PaintBorder(f, { border = { 0, 1, 0, 1 }, borderStyle = "Fancy" })
        assertFalse(f.edges[1]:IsShown(), "an LSM border hides the edges")
        assertEqual(f.edges[1]:GetHeight(), 1, "no borderSize: the default edge")
        local child = f.edgeFrame
        assertTrue(child ~= nil and child:IsShown(), "the backdrop child made and shown")

        C.PaintBorder(f, { border = { 0, 0, 1, 1 }, borderStyle = "Missing", borderSize = 2 })
        assertTrue(f.edges[1]:IsShown(), "an unknown LSM border falls back to Solid edges")
        assertTrue(f.edgeFrame == child and not child:IsShown(), "the child kept, hidden")

        C.PaintBorder(f, { border = false, borderStyle = "Fancy" })
        assertFalse(f.edges[1]:IsShown(), "no border: no edges")
        assertFalse(child:IsShown(), "and no backdrop")

        local g = M.CreateFrame("Frame", nil, M.UIParent)
        g.edges = C.MakeEdges(g)
        C.PaintBorder(g, { border = false })
        assertNil(g.edgeFrame, "nothing to draw: no child made")
    end)
    C.Media = realMedia
    if not ok then error(err, 0) end
end)

-- ── Chrome's mark paint (through C.SetHot / C.SetBadge) ────────────────────────────────────

test("sf ccn: a Chrome mark paints hot and at rest, badged or not, its glyph in step", function()
    local C, Skin = NS.Chrome, NS.Skin
    local calls = {}
    local saved = { Mark = Skin.Mark, Text = Skin.Text, Color = Skin.Color }
    Skin.Mark = function(_, spec) calls[#calls + 1] = "mark:" .. tostring(spec and spec.token) end
    Skin.Text = function(_, token) calls[#calls + 1] = "text:" .. tostring(token) end
    Skin.Color = function(token) calls[#calls + 1] = "color:" .. tostring(token) return 0.1, 0.2, 0.3 end
    local ok, err = pcall(function()
        local b = C.IconButton(M.UIParent, "close", "x")
        rawset(b, "glyph", b.glyph or M.UIParent:CreateFontString())
        calls = {}
        C.SetHot(b, true)
        assertEqual(table.concat(calls, ","), "mark:" .. C.HOT .. ",text:" .. C.HOT, "plain mark, hot")
        calls = {}
        C.SetHot(b, false)
        assertEqual(table.concat(calls, ","), "mark:" .. C.REST .. ",text:" .. C.REST, "plain mark, at rest")
        b.restToken, b.hotToken = "rest.x", "hot.x"
        calls = {}
        C.SetHot(b, true)
        assertEqual(table.concat(calls, ","), "mark:hot.x,text:hot.x", "own hot token")
        calls = {}
        C.SetHot(b, false)
        assertEqual(table.concat(calls, ","), "mark:rest.x,text:rest.x", "own rest token")
        C.SetBadge(b, "badge.x")
        calls = {}
        C.SetHot(b, true)
        assertEqual(table.concat(calls, ","), "color:hot.x,mark:" .. C.BADGE_INK_TOKEN .. ",text:hot.x", "badged, hot")
        calls = {}
        C.SetHot(b, false)
        assertEqual(table.concat(calls, ","), "color:badge.x,mark:" .. C.BADGE_INK_TOKEN .. ",text:rest.x",
            "badged, at rest")
        C.SetBadge(b, nil)
        rawset(b, "glyph", nil)
        calls = {}
        C.SetHot(b, true)
        assertEqual(table.concat(calls, ","), "mark:hot.x", "no glyph: the mark alone")
        local bare = C.IconButton(M.UIParent, nil, nil)
        rawset(bare, "icon", nil)
        rawset(bare, "glyph", nil)
        calls = {}
        C.SetHot(bare, true)
        assertEqual(#calls, 0, "no icon and no glyph: nothing painted")
    end)
    Skin.Mark, Skin.Text, Skin.Color = saved.Mark, saved.Text, saved.Color
    if not ok then error(err, 0) end
end)

-- ── the Journal's Alts tab: the column header's tooltip and the empty states ───────────────

local function forgetAll()
    for key in pairs(NS.db.global.characters) do NS.db.global.characters[key] = nil end
end

test("sf ccn: a Journal column header's tooltip, for this character and for another", function()
    local J, L = NS.Journal, NS.L
    forgetAll()
    NS.db.global.characters["Samplerealm-Mockflame Samplewick"] = { name = "Mockflame Samplewick", level = 17, skills = {} }
    J.Show()
    J.SelectTab("alts")
    local head = J.Frame().altsPanel.heads[1]
    local saved = head.item
    local lines = {}
    rawset(M.GameTooltip, "AddLine", function(_, s, _, _, _, wrap) lines[#lines + 1] = s .. (wrap and " [wrap]" or "") end)
    local ok, err = pcall(function()
        head.item = { key = "Samplerealm-Mockflame Samplewick", isCurrent = true,
                      record = { name = "Mockflame Samplewick", class = "MAGE", className = "Mage", race = "Gnome",
                                 level = 17, faction = "Alliance", updated = 1000 } }
        head:GetScript("OnEnter")(head)
        assertEqual(table.concat(lines, "|"), "Mockflame Samplewick|"
            .. L["%s \194\183 this character"]:format(L["Lv %d %s %s"]:format(17, "Gnome", "Mage"))
            .. "|" .. L["Realm: %s"]:format("Samplerealm") .. "|Alliance", "this character")
        assertTrue(M.GameTooltip:IsShown(), "shown")
        lines = {}
        head.item = { key = "Mockrealm-Other", isCurrent = false, record = { updated = 86400 * 3 } }
        head:GetScript("OnEnter")(head)
        assertEqual(table.concat(lines, "|"), "Mockrealm-Other|" .. L["Lv %d %s %s"]:format(0, "", "")
            .. "|" .. L["Realm: %s"]:format(J.RealmOf("Mockrealm-Other", nil))
            .. "|" .. L["Last seen: %s"]:format(M.date(L["%m/%d %H:%M"], 86400 * 3))
            .. "|" .. L["Right-click to forget this character."] .. " [wrap]", "another, no name or class")
        lines = {}
        head.item = { key = "x", isCurrent = false, record = { name = "Ann", class = "WARRIOR", className = "Warrior",
                                                                race = "Human", level = 5 } }
        head:GetScript("OnEnter")(head)
        assertEqual(lines[1], "Ann", "the class-colored name")
        assertEqual(lines[#lines], L["Right-click to forget this character."] .. " [wrap]", "no last-seen without a time")
        lines = {}
        head.item = nil
        head:GetScript("OnEnter")(head)
        assertEqual(#lines, 0, "no item: no tooltip")
    end)
    rawset(M.GameTooltip, "AddLine", nil)
    M.GameTooltip:Hide()
    head.item = saved
    J.SelectTab("log")
    J.Hide()
    forgetAll()
    if not ok then error(err, 0) end
end)

test("sf ccn: the Alts tab with no character says so, and draws no row", function()
    local J, L = NS.Journal, NS.L
    forgetAll()
    local ok, err = pcall(function()
        J.Show()
        J.SelectTab("alts")
        local p = J.Frame().altsPanel
        assertEqual(#p.list, 0, "no character stored")
        assertTrue(p.empty:IsShown(), "the empty line shown")
        assertEqual(p.empty:GetText(), L["No characters recorded yet."])
        assertEqual(p.shown, 0)
    end)
    J.SelectTab("log")
    J.Hide()
    if not ok then error(err, 0) end
end)

-- ── B.UpdateSpeedWatch ─────────────────────────────────────────────────────────────────────

test("sf ccn: the speed ticker watches only while a shown, expanded surface draws the utility stats", function()
    local B, SD = NS.Blocks, NS.StatData
    local s = B.Settings("stats_utility")
    local saved = { docked = s.docked, collapsed = s.collapsed, watch = SD.WatchSpeed, forBlock = NS.Windows.ForBlock,
                    gOf = NS.Groups.Of, gFrame = NS.Groups.Frame, dFrame = NS.Detached.Frame }
    local got
    SD.WatchSpeed = function(_, on) got = on end
    local winShown, frameShown, gid = true, true, nil
    NS.Windows.ForBlock = function() return { IsShown = function() return winShown end } end
    NS.Groups.Of = function() return gid end
    NS.Groups.Frame = function() return { IsShown = function() return frameShown end } end
    NS.Detached.Frame = function() return { IsShown = function() return frameShown end } end
    local ok, err = pcall(function()
        s.docked, s.collapsed = nil, false
        B.UpdateSpeedWatch()
        assertEqual(got, true, "docked, window shown, expanded")
        s.collapsed = true
        B.UpdateSpeedWatch()
        assertEqual(got, false, "docked, collapsed")
        s.collapsed, winShown = false, false
        B.UpdateSpeedWatch()
        assertEqual(got, false, "docked, window hidden")
        NS.Windows.ForBlock = function() return nil end
        B.UpdateSpeedWatch()
        assertEqual(got, false, "docked, no window")
        s.docked = false
        B.UpdateSpeedWatch()
        assertEqual(got, true, "its own frame, shown")
        frameShown = false
        B.UpdateSpeedWatch()
        assertEqual(got, false, "its own frame, hidden")
        frameShown, gid = true, "g1"
        B.UpdateSpeedWatch()
        assertEqual(got, true, "its merged window's frame")
        s.collapsed = true
        B.UpdateSpeedWatch()
        assertEqual(got, false, "detached, collapsed")
        got = "untouched"
        SD.WatchSpeed = nil
        B.UpdateSpeedWatch()
        assertEqual(got, "untouched", "no speed watch: nothing asked")
    end)
    s.docked, s.collapsed = saved.docked, saved.collapsed
    SD.WatchSpeed, NS.Windows.ForBlock = saved.watch, saved.forBlock
    NS.Groups.Of, NS.Groups.Frame, NS.Detached.Frame = saved.gOf, saved.gFrame, saved.dFrame
    if not ok then error(err, 0) end
end)

-- ── Compat.MapWorldPos's guards ────────────────────────────────────────────────────────────

test("sf ccn: Compat.MapWorldPos answers nil on every malformed answer from the client", function()
    local C = NS.Compat
    local savedMap, savedVec = M.C_Map, M.CreateVector2D
    local answer
    M.C_Map = { GetWorldPosFromMapPos = function() return answer() end }
    local ok, err = pcall(function()
        answer = function() return 7, { GetXY = function() return 10, 20 end } end
        local i, x, y = C.MapWorldPos(1, 0.5, 0.5)
        assertTrue(i == 7 and x == 10 and y == 20, "a well-formed answer")
        assertNil(C.MapWorldPos("1", 0.5, 0.5), "a map that is no number")
        assertNil(C.MapWorldPos(1, 0.5, "y"), "a y that is no number")
        answer = function() error("boom") end
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "the client raised")
        answer = function() return nil, { GetXY = function() return 1, 2 end } end
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "no instance")
        answer = function() return 7, "pos" end
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "a position that is no table")
        answer = function() return 7, {} end
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "a position with no GetXY")
        answer = function() return 7, { GetXY = function() error("xy") end } end
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "GetXY raised")
        answer = function() return 7, { GetXY = function() return 1, nil end } end
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "half a point")
        M.CreateVector2D = nil
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "no CreateVector2D")
        M.CreateVector2D = savedVec
        M.C_Map = { }
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "no GetWorldPosFromMapPos")
        M.C_Map = "map"
        assertNil(C.MapWorldPos(1, 0.5, 0.5), "a C_Map that is no table")
    end)
    M.C_Map, M.CreateVector2D = savedMap, savedVec
    if not ok then error(err, 0) end
end)

-- ── A:Snapshot ─────────────────────────────────────────────────────────────────────────────

test("sf ccn: A:Snapshot keeps the stored race and faction when the client cannot answer them", function()
    local A = NS.Alts
    local key = A:Key()
    local chars = NS.db.global.characters
    local before = chars[key]
    local saved = { race = M.UnitRace, faction = M.UnitFactionGroup, level = M.UnitLevel }
    local ok, err = pcall(function()
        chars[key] = { race = "OldRace", raceFile = "OldFile", faction = "OldFaction", skills = { kept = {} } }
        M.UnitRace, M.UnitFactionGroup = nil, nil
        M.UnitLevel = function() return 12 end
        local realModel = NS.SkillData.Model
        NS.SkillData.Model = function() return nil end
        local rec = A:Snapshot(4242)
        NS.SkillData.Model = realModel
        assertEqual(rec.race, "OldRace")
        assertEqual(rec.raceFile, "OldFile")
        assertEqual(rec.faction, "OldFaction")
        assertEqual(rec.level, 12)
        assertEqual(rec.updated, 4242)
        assertTrue(rec.skills.kept ~= nil, "no model: the stored skills kept")
        assertEqual(rec.name, NS.db.keys.char)
        M.UnitRace, M.UnitFactionGroup = saved.race, saved.faction
        rec = A:Snapshot("not a time")
        assertEqual(rec.race, "Human")
        assertEqual(rec.raceFile, "Human")
        assertEqual(rec.faction, "Alliance")
        assertEqual(type(rec.updated), "number", "a time that is no number: now")
    end)
    M.UnitRace, M.UnitFactionGroup, M.UnitLevel = saved.race, saved.faction, saved.level
    chars[key] = before
    if not ok then error(err, 0) end
end)

-- ── NS.ToggleTestMode's refusals ───────────────────────────────────────────────────────────

test("sf ccn: test mode refuses to start in combat or while a simulation runs, and stops in either", function()
    local savedCombat, savedActive = M.InCombatLockdown, NS.Sim.IsActive
    local printed = {}
    local savedPrint = NS.Print
    NS.Print = function(s) printed[#printed + 1] = s end
    local ok, err = pcall(function()
        if NS.IsTestMode() then NS.ToggleTestMode() end
        M.InCombatLockdown = function() return true end
        assertEqual(NS.ToggleTestMode(), false, "refused in combat")
        assertEqual(printed[#printed], NS.L["Test mode cannot start in combat."])
        assertFalse(NS.IsTestMode())
        M.InCombatLockdown = savedCombat
        NS.Sim.IsActive = function() return true end
        assertEqual(NS.ToggleTestMode(), false, "refused while a simulation runs")
        assertEqual(printed[#printed], NS.L["Test mode cannot start while a simulation runs."])
        NS.Sim.IsActive = savedActive
        assertEqual(NS.ToggleTestMode(), true, "started")
        M.InCombatLockdown = function() return true end
        NS.Sim.IsActive = function() return true end
        assertEqual(NS.ToggleTestMode(), false, "stopping is never refused")
        assertFalse(NS.IsTestMode())
    end)
    M.InCombatLockdown, NS.Sim.IsActive, NS.Print = savedCombat, savedActive, savedPrint
    if NS.IsTestMode() then NS.ToggleTestMode() end
    if not ok then error(err, 0) end
end)

-- ── Trainers.LearnDetail ───────────────────────────────────────────────────────────────────

test("sf ccn: LearnDetail joins the cost and the requirement, and needs both halves of a skill", function()
    local Tr, L = NS.Trainers, NS.L
    local function rec(learn) return { name = "x", learn = learn } end
    local fishing = L[NS.SkillCatalog.fishing.name] or NS.SkillCatalog.fishing.name
    assertEqual(Tr.LearnDetail(rec({ minLevel = 20, skill = "fishing", minSkill = 125, cost = 10000 })),
        L["%s, %s"]:format(NS.Rows.Money(10000), L["requires level %d and %s %d"]:format(20, fishing, 125)))
    assertEqual(Tr.LearnDetail(rec({ minLevel = 20, skill = "fishing" })), L["requires level %d"]:format(20),
        "a skill with no rank is left out")
    assertEqual(Tr.LearnDetail(rec({ skill = "nope", minSkill = 5, cost = 100 })), NS.Rows.Money(100),
        "an unknown skill is left out")
    assertEqual(Tr.LearnDetail(rec({ minLevel = 30, cost = 100 })),
        L["%s, %s"]:format(NS.Rows.Money(100), L["requires level %d"]:format(30)))
    assertNil(Tr.LearnDetail(nil))
    assertNil(Tr.LearnDetail(rec({})))
end)

-- ── the broker tooltip's tree rows (addTreeRow) ────────────────────────────────────────────

--- Every tree row the Statistics feed's Classic tooltip answers on the sample character, one line each:
--- a header's line, node, family and depth, or a leaf's line, kind and key, then the line's own words.
local function treeRowPrint()
    local lines = {}
    local tip = {
        AddLine = function(_, t) lines[#lines + 1] = t end,
        AddDoubleLine = function(_, a, b) lines[#lines + 1] = a .. " | " .. b end,
        NumLines = function() return #lines end,
    }
    local out = {}
    for _, r in ipairs(NS.Broker.FillTooltip(tip, "statistics")) do
        if r.node ~= nil then
            out[#out + 1] = ("H %d %s %s %s :: %s"):format(r.line, tostring(r.node), tostring(r.family),
                tostring(r.depth), lines[r.line])
        elseif r.kind then
            out[#out + 1] = ("L %d %s %s :: %s"):format(r.line, tostring(r.kind), tostring(r.key), lines[r.line])
        end
    end
    return (table.concat(out, "\n"):gsub("|T[^|]-icons\\([%w-]+):0|t", "[%1]"):gsub("|c%x%x%x%x%x%x%x%x", "<"):gsub("|r", ">"))
end

-- What treeRowPrint answered before the split, per Rows show mode (the bar mode writes no value).
local TREE_ROWS = {
    both = [[
L 4 statistic 130:64222 :: <Times camped> | <58>
H 6 130 statistics 0 :: [chevron-down] <Character> | <>
L 7 statistic 130:64222 ::     <Times camped> | <58>
L 8 statistic 130:1149 ::     <Talent tree respecs> | <-->
H 9 140 statistics 1 ::     [chevron-right] <Wealth> | <>
H 10 145 statistics 1 ::     [chevron-right] <Consumables> | <>
H 11 141 statistics 0 :: [chevron-down] <Combat> | <>
L 12 statistic 141:193 ::     <Largest hit dealt> | <412>
H 13 128 statistics 0 :: [chevron-right] <Kills> | <>
H 14 122 statistics 0 :: [chevron-right] <Deaths> | <>]],
    bar = [[
L 4 statistic 130:64222 :: <Times camped> | <>
H 6 130 statistics 0 :: [chevron-down] <Character> | <>
L 7 statistic 130:64222 ::     <Times camped> | <>
L 8 statistic 130:1149 ::     <Talent tree respecs> | <>
H 9 140 statistics 1 ::     [chevron-right] <Wealth> | <>
H 10 145 statistics 1 ::     [chevron-right] <Consumables> | <>
H 11 141 statistics 0 :: [chevron-down] <Combat> | <>
L 12 statistic 141:193 ::     <Largest hit dealt> | <>
H 13 128 statistics 0 :: [chevron-right] <Kills> | <>
H 14 122 statistics 0 :: [chevron-right] <Deaths> | <>]],
    text = [[
L 4 statistic 130:64222 :: <Times camped> | <58>
H 6 130 statistics 0 :: [chevron-down] <Character> | <>
L 7 statistic 130:64222 ::     <Times camped> | <58>
L 8 statistic 130:1149 ::     <Talent tree respecs> | <-->
H 9 140 statistics 1 ::     [chevron-right] <Wealth> | <>
H 10 145 statistics 1 ::     [chevron-right] <Consumables> | <>
H 11 141 statistics 0 :: [chevron-down] <Combat> | <>
L 12 statistic 141:193 ::     <Largest hit dealt> | <412>
H 13 128 statistics 0 :: [chevron-right] <Kills> | <>
H 14 122 statistics 0 :: [chevron-right] <Deaths> | <>]],
}

test("sf ccn: the tree rows of the Statistics feed's tooltip, headers and leaves", function()
    local savedPins = NS.db.char.pins
    NS.db.char.pins = {}
    if not NS.IsTestMode() then NS.ToggleTestMode() end
    local nodes = NS.Broker.TipNodeStore("statistics")
    local savedNodes, savedDisplay = {}, NS.Rows.Display
    for k, v in pairs(nodes) do savedNodes[k] = v end
    local ok, err = pcall(function()
        nodes["130"], nodes["141"] = false, false
        for _, mode in ipairs({ "both", "bar", "text" }) do
            NS.Rows.Display = function() return mode end
            assertEqual(treeRowPrint(), TREE_ROWS[mode], "Rows show: " .. mode)
        end
    end)
    NS.Rows.Display = savedDisplay
    for k in pairs(nodes) do nodes[k] = nil end
    for k, v in pairs(savedNodes) do nodes[k] = v end
    if NS.IsTestMode() then NS.ToggleTestMode() end
    NS.Broker.SetFeed(NS.Broker.DEFAULT_FEED)
    NS.db.char.pins = savedPins
    if not ok then error(err, 0) end
end)
