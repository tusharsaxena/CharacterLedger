-- tests/test_perf_loads.lua — the perf audit's fixes (PL-R-CharacterLedger step 3 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS; the audit's fix list F1-F9 in its inputs/audit/CharacterLedger.md). Each
-- case pins the behaviour a fix brought; tests/perf_budgets_scale.lua holds its cost.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local SD = NS.StatisticsData
local fx = dofile("tests/fixture_statistics.lua")

-- The Statistics tab at about 1000 rows (40 categories of 25), every category unfolded, the window shown.
local function withBigStatistics(fn)
    local savedFold, savedPins = NS.db.char.fold, NS.db.char.pins
    local open = {}
    for c = 1, 40 do open[tostring(1000 + c)] = false end
    NS.db.char.fold, NS.db.char.pins = { statistics = open }, {}
    SD:Reset()
    M.__fireTimers()
    local spy, restore = fx.install(M, fx.large(40, 25))
    local W = NS.Windows.Get("statistics")
    local ok, err = pcall(function()
        assertTrue(W.Show(), "the Statistics window showed")
        fn(W, spy)
    end)
    NS.Windows.HideAll()
    restore()
    NS.db.char.fold, NS.db.char.pins = savedFold, savedPins
    SD:Reset()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

-- ── F1: the family window binds only the rows in view ────────────────────────────────────────────────

test("perf F1: a window of 1000 rows binds only the rows its view and margin reach", function()
    withBigStatistics(function(W)
        local slots = #W.Slots()
        assertTrue(slots >= 1000, "every row has its place: " .. slots)
        local bound = #W.Rows()
        assertTrue(bound > 0 and bound <= 60, "about one view and a half of rows bound, not all: " .. bound)
        for _, row in ipairs(W.Rows()) do
            assertTrue(row.layY < 900, "a bound row sits in the band: " .. row.layY)
        end
    end)
end)

test("perf F1: a scroll past the band binds the rows of the new view; one inside it binds none", function()
    withBigStatistics(function(W)
        local scroll = W.Frame().scroll
        local at = 0
        scroll.GetVerticalScroll = function() return at end
        at = 100
        assertEqual(W.BindRows(), nil, "a scroll inside the band binds nothing")
        at = 8000
        local n = W.BindRows()
        assertTrue(n and n > 0, "a scroll out of the band binds the new view's rows")
        for _, row in ipairs(W.Rows()) do
            assertTrue(row.layY > 7000 and row.layY < 9000, "a bound row is near the new view: " .. row.layY)
        end
        scroll.GetVerticalScroll = nil
    end)
end)

test("perf F1: a values-only pass gives the unbound rows their new values, drawn when scrolled to", function()
    withBigStatistics(function(W, spy)
        local last = W.Slots()[#W.Slots()]
        local statID = last.r.entry.statID
        assertTrue(statID ~= nil, "the last slot is a statistic row")
        spy.stat[statID] = 424242
        SD:Refresh()
        M.__fireTimers()
        W.Refresh()
        local slot = W.Slots()[#W.Slots()]
        assertEqual(SD.ValueText(slot.r.entry), "424,242", "the slot took the new value")
        local scroll = W.Frame().scroll
        scroll.GetVerticalScroll = function() return slot.y end
        W.BindRows()
        local drawn
        for _, row in ipairs(W.Rows()) do if row.entry and row.entry.statID == statID then drawn = row end end
        scroll.GetVerticalScroll = nil
        assertTrue(drawn ~= nil, "the row is bound once scrolled to")
        assertEqual(SD.ValueText(drawn.entry), "424,242", "and draws the new value")
    end)
end)
