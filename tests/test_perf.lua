-- tests/test_perf.lua — every declared perf bucket is reached by a real bracket (performance).
local T = _G.CL_TEST
local NS = T.NS
local test, assertTrue, assertEqual = T.test, T.assertTrue, T.assertEqual

test("perf: windowRender is noted while a capture is on, and nothing is noted while off", function()
    local P = NS.Perf
    local realNote, seen = P.Note, {}
    P.Note = function(key) seen[key] = (seen[key] or 0) + 1 end
    P.on = false
    NS.MainWindow.Show()
    NS.MainWindow.Render()
    assertTrue(seen.windowRender == nil, "a bracket noted with capture off")
    P.on = true
    NS.MainWindow.Render()
    P.on = false
    P.Note = realNote
    NS.MainWindow.Hide()
    assertTrue((seen.windowRender or 0) >= 1, "windowRender was never reached")
end)

test("perf: every event-path bucket (detachedRender, skillScan, statScan, bonusRefresh) is reached", function()
    -- red under: a declared bucket with no bracket (performance-§3), or a bracket noting while off
    local P = NS.Perf
    local realNote, seen = P.Note, {}
    P.Note = function(key) seen[key] = (seen[key] or 0) + 1 end
    local function drive()
        NS.Blocks:Detach("other")
        NS.Detached.Render("other")
        NS.SkillData:Scan()
        NS.StatData:Scan()
        NS.Bonuses.Refresh()
        NS.Blocks:Dock("other")
    end
    P.on = false
    local ok, err = pcall(drive)
    local off = next(seen)
    P.on = true
    if ok then ok, err = pcall(drive) end
    P.on = false
    P.Note = realNote
    if not ok then error(err, 0) end
    assertTrue(off == nil, "a bracket noted with capture off: " .. tostring(off))
    for _, key in ipairs({ "detachedRender", "skillScan", "statScan", "bonusRefresh" }) do
        assertTrue((seen[key] or 0) >= 1, key .. " was never reached")
    end
end)

-- ── statisticsRead's observed parent (F-002, performance-§3) ───────────────────────────────

local fxStats = dofile("tests/fixture_statistics.lua")

-- The statistics fixture client, a spy on Perf.Note recording each statisticsRead's parent argument (nil kept
-- as the string "nil"), capture on for `drive` only; everything put back. `drive` gets a `forget` function
-- that drops what was recorded so far, so a case can observe one call alone.
local function statisticsParents(drive)
    local P, SD, M = NS.Perf, NS.StatisticsData, T.mocks
    local layout = NS.db.profile.layout
    local savedFold, savedPins = NS.db.char.fold, NS.db.char.pins
    NS.db.char.fold, NS.db.char.pins = {}, {}
    SD:Reset()
    M.__fireTimers()
    local _, restore = fxStats.install(M)
    local realNote, parents = P.Note, {}
    P.Note = function(key, _, parent)
        if key == "statisticsRead" then parents[#parents + 1] = parent == nil and "nil" or parent end
    end
    P.on = true
    local ok, err = pcall(drive, function() for i = #parents, 1, -1 do parents[i] = nil end end)
    P.on = false
    P.Note = realNote
    layout.groups = {}
    layout.blocks.statistics.docked, layout.blocks.reputations.docked = true, true
    NS.Detached.Refresh()
    NS.Windows.HideAll()
    restore()
    NS.db.char.fold, NS.db.char.pins = savedFold, savedPins
    SD:Reset()
    M.__fireTimers()
    if not ok then error(err, 0) end
    local seen = {}
    for _, p in ipairs(parents) do seen[tostring(p)] = true end
    return seen
end

test("perf: statisticsRead read by the family window's render notes windowRender as its observed parent", function()
    -- red under: SD:Open noting statisticsRead with no third argument (the parent never passed), or
    -- W.Render not setting the render bucket while its bracket is open
    local seen = statisticsParents(function()
        local W = NS.Windows.Get("statistics")
        W.Show()
        W.Render()
        assertTrue(NS.Blocks.RenderBucket() == nil, "the render bucket outlived the window's bracket")
    end)
    assertTrue(seen.windowRender, "no statisticsRead observed inside windowRender")
end)

test("perf: statisticsRead read by a detached or merged render notes detachedRender as its observed parent", function()
    -- red under: SD:Open noting statisticsRead with no third argument, or D.Render / G.Render not setting
    -- the render bucket while their brackets are open (the merged half observes G.Render alone: what the
    -- detaches before it render is forgotten, so D.Render's detachedRender cannot stand in for it)
    local seen = statisticsParents(function()
        NS.Blocks:Detach("statistics")
        NS.Detached.Render("statistics")
        assertTrue(NS.Blocks.RenderBucket() == nil, "the render bucket outlived the detached bracket")
    end)
    assertTrue(seen.detachedRender, "no statisticsRead observed inside a detached render")
    local merged = statisticsParents(function(forget)
        NS.Blocks:Detach("statistics")
        NS.Blocks:Detach("reputations")
        local gid = NS.Groups.Merge("statistics", "reputations", "bottom")
        forget()
        NS.Groups.Render(gid)
        assertTrue(NS.Blocks.RenderBucket() == nil, "the render bucket outlived the merged bracket")
    end)
    assertTrue(merged.detachedRender, "no statisticsRead observed inside a merged render")
    assertTrue(not merged["false"], "a merged render's statisticsRead was noted at top level")
end)

test("perf: statisticsRead read outside any render notes top level (false), not an unstated parent", function()
    -- red under: SD:Open passing NS.Blocks.RenderBucket() without `or false` (nil = not stated), or no
    -- third argument at all
    local seen = statisticsParents(function() NS.StatisticsData:Open() end)
    assertTrue(seen["false"], "statisticsRead at top level was not noted as observed top level")
    assertTrue(not seen.windowRender and not seen.detachedRender, "a top-level read claimed a render parent")
end)

test("perf: SD:Use and SD:Refresh note the parent they observed, top level as false (C-2)", function()
    -- red under: SD:Use or SD:Refresh noting statisticsRead with no third argument (nil = not stated), which
    -- lets the report file a timer's re-read under the declared windowRender
    local SD = NS.StatisticsData
    local use = statisticsParents(function() SD:Use(true) end)
    assertTrue(use["false"], "SD:Use at top level was not noted as observed top level")
    assertTrue(not use["nil"], "SD:Use noted statisticsRead with no parent stated")
    local refresh = statisticsParents(function(forget)
        SD:Use(true)
        forget()
        assertTrue(SD:Refresh() ~= nil, "SD:Refresh did not run")
    end)
    assertTrue(refresh["false"], "SD:Refresh from a timer was not noted as observed top level")
    assertTrue(not refresh["nil"], "SD:Refresh noted statisticsRead with no parent stated")
    local inRender = statisticsParents(function()
        local W = NS.Windows.Get("statistics")
        W.Show()
        W.Render()
    end)
    assertTrue(not inRender["nil"], "a render's statisticsRead was noted with no parent stated")
end)

test("perf: repRead and currencyRead are reached by the full read and the refresh, and nothing while off (SM-06)", function()
    -- red under: RD:Read / RD:Refresh or CD:Read / CD:Refresh carrying no Shape A bracket (a declared bucket
    -- nothing reaches, performance-§3), or a bracket noting with capture off (performance-§2)
    local P = NS.Perf
    local realNote, seen = P.Note, {}
    P.Note = function(key) seen[key] = (seen[key] or 0) + 1 end
    local function drive()
        NS.RepData:Read()
        NS.RepData:Refresh()
        NS.CurrencyData:Read()
        NS.CurrencyData:Refresh()
    end
    P.on = false
    local ok, err = pcall(drive)
    local off = next(seen)
    P.on = true
    if ok then ok, err = pcall(drive) end
    P.on = false
    P.Note = realNote
    if not ok then error(err, 0) end
    assertTrue(off == nil, "a bracket noted with capture off: " .. tostring(off))
    for _, key in ipairs({ "repRead", "currencyRead" }) do
        assertTrue((seen[key] or 0) >= 2, key .. " was not reached by both the full read and the refresh")
    end
end)

test("perf: a bonus value redraw (BONUSES_UPDATED) is timed under the shown display's render bucket (PF-CL-01)", function()
    -- red under: the revalue path (W.RefreshValues, D.RefreshValues) carrying no bracket, which leaves the
    -- first Breakdown (the 19-slot gear read after an items invalidation) outside every bucket (review, PF-CL-01).
    -- Test mode supplies the rows; a spy over its breakdown source stands for the live read and records
    -- whether a render bucket was open when the redraw asked.
    local P = NS.Perf
    local realNote, seen = P.Note, {}
    P.Note = function(key) seen[key] = (seen[key] or 0) + 1 end
    local function redraw()
        NS.Bonuses.Invalidate("items")
        NS.bus:SendMessage(NS.MSG.BONUSES_UPDATED)
    end
    local asked, outside = 0, 0
    local ok, err = pcall(function()
        P.on = true
        redraw()   -- nothing shown: no value pass ran, so nothing is noted
        assertTrue(next(seen) == nil, "a redraw with nothing shown noted " .. tostring(next(seen)))
        P.on = false
        NS.Preview.Apply(true)
        local breakdown = NS.Bonuses.source
        NS.Bonuses.source = function(key)
            if P.on then
                asked = asked + 1
                if not NS.Blocks.RenderBucket() then outside = outside + 1 end
            end
            return breakdown(key)
        end
        NS.MainWindow.Show()
        NS.Blocks:Detach("other")
        NS.Detached.Render("other")
        redraw()
        assertTrue(next(seen) == nil, "a bracket noted with capture off: " .. tostring(next(seen)))
        P.on = true
        redraw()
        P.on = false
        assertTrue(NS.Blocks.RenderBucket() == nil, "the render bucket outlived the value redraw")
    end)
    P.on = false
    P.Note = realNote
    NS.Blocks:Dock("other")
    NS.MainWindow.Hide()
    NS.Preview.Apply(false)
    if not ok then error(err, 0) end
    assertTrue((seen.windowRender or 0) >= 1, "the window's value redraw was not timed under windowRender")
    assertTrue((seen.detachedRender or 0) >= 1, "the detached value redraw was not timed under detachedRender")
    assertTrue(asked > 0, "the value redraw never asked for a breakdown")
    assertEqual(outside, 0, "a breakdown (the gear read) ran outside every render bucket")
end)
