-- tests/test_flow_report.lua — every tab of every settings page renders with no report from the flow
-- engine. From LibKa0s v1.130.0 (OptionsFlow minor 4) the flow reports, through geterrorhandler, a
-- drawn row with no `subgroup` that follows a subsection in the same group: such a row draws under
-- that subsection's heading (options-ui-§7). The kit's mocks define no geterrorhandler, so the report
-- is silent headless unless a suite installs one. This one loads the addon a second time, on mocks of
-- its own carrying a recording handler, and opens every tab of every page; the second load is dropped
-- when the case ends, so the shared environment and the leak gate never see it
-- (docs/revendor/2026-12-09-v1.130.0/01_DELTA.md, 3g).
local T = _G.CL_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- A full load (the library, then the addon, then OnInitialize, as tests/run.lua does) on fresh mocks
--- whose geterrorhandler records into `reports`.
local function load(reports)
    local Loader     = dofile("tests/_kit/loader.lua")
    dofile("tests/client_pin.lua")(Loader)   -- Forever-only (clients-§9)
    local buildMocks = dofile("tests/wow_mock.lua")
    Loader.addonName = "CharacterLedger"
    local M, NS = buildMocks(), {}
    M.geterrorhandler = function()
        return function(msg) reports[#reports + 1] = tostring(msg) end
    end
    M.__quiet = {}
    M.print = function(...) M.__quiet[#M.__quiet + 1] = table.concat({ ... }, " ") end
    Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, M)
    Loader.loadAll(Loader.tocFiles("CharacterLedger.toc"), NS, M)
    NS.addon:OnInitialize()
    NS.db.profile.skin.pickerSeen = true
    NS.HideSkinPicker()
    return NS, M
end

--- Show every page and select each of its tabs; each page's tab keys are read off its own renderer's
--- RenderTabbedSchema call, never a second render.
--- @return table reports  every message the handler was handed
--- @return number tabs    how many tabs were selected
local function openEveryTab()
    local reports, keysOf, tabs = {}, {}, 0
    local NS, M = load(reports)
    local H = NS.Helpers
    local render = H.RenderTabbedSchema
    H.RenderTabbedSchema = function(ctx, ...)
        local groups, keys = render(ctx, ...)
        if keysOf[ctx] == nil then keysOf[ctx] = keys or {} end
        return groups, keys
    end
    for _, panel in pairs(M.__subcategories) do panel:Show() panel:__fire("OnShow") end
    M.__fireTimers()
    for _, page in ipairs(H.__pages()) do
        local ctx = H.__panelFor(page.key)
        if ctx then H.RefreshPanel(ctx, true) end
        M.__fireTimers()
        for _, tab in ipairs(ctx and keysOf[ctx] or {}) do
            if H.SelectTab(page.key, tab) then tabs = tabs + 1 end
            M.__fireTimers()
        end
    end
    return reports, tabs
end

-- red under: a row with no subgroup declared after a subsection on any page (checked 2026-12-09 by
-- planting one on Alerts after the Weapon skills subsection: the flow names the row and the heading)
test("flow report: every tab of every settings page renders with no options-ui-§7 report", function()
    local reports, tabs = openEveryTab()
    assertTrue(tabs >= 30, "tabs selected: " .. tabs)
    assertEqual(#reports, 0, "the flow reported: " .. tostring(reports[1]))
end)
