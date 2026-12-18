-- tests/test_window_titles.lua — every window title bar reads the addon's name without the brand
-- word (WT-CL, Ka0sAddonsCommonTasks docs/2026-12-18-WINDOW_TITLES, owner ruling 2026-12-18): the
-- debug console and the perf panel take NS.Constants.BRAND_SHORT, while NS.Constants.BRAND keeps
-- "Ka0s" for the uses listed beside other addons (settings, key bindings, launcher, diagnostics).
local T = _G.CL_TEST
local NS = T.NS
local test, assertTrue, assertEqual = T.test, T.assertTrue, T.assertEqual

test("window titles: the short name is the brand without Ka0s", function()
    local C = NS.Constants
    assertEqual(C.BRAND_SHORT, "Character Ledger")
    assertEqual(C.BRAND, "Ka0s " .. tostring(C.BRAND_SHORT), "the brand stays the short name with Ka0s")
end)

test("window titles: the debug console reads the bare name", function()
    -- red under: core/DebugLogSetup.lua's `title = NS.Constants.BRAND`
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil, "the console was built")
    assertEqual(f.titleText, "Character Ledger \226\128\148 Debug")
    NS.DebugLog:Hide()
end)

test("window titles: the perf panel reads the bare name", function()
    -- red under: core/PerfSetup.lua's `title = NS.Constants.BRAND`
    assertEqual(NS.Perf.title, "Character Ledger")
end)
