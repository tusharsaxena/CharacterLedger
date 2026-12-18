local addonName, NS = ...
-- core/PerfSetup.lua — NS.Perf from LibKa0s-Perf-1.0 (performance): the declared buckets, the
-- capture ring CharacterLedgerPerfDB, and the `perf` verb's act. No `decorate` hook: the library draws
-- the panel's close control from addonName.
--
-- LOAD-BEARING: before any module that takes `local Perf = NS.Perf` as a load-time upvalue.

local lib = LibStub and LibStub("LibKa0s-Perf-1.0", true)
-- The library's JSON encoder for the probe's report (modules/Probe.lua); nil without the library.
NS.PerfEncodeJSON = lib and lib.EncodeJSON or nil
if not lib then
    NS.Perf = {
        on        = false,
        suspended = false,
        Note      = function() end,
        OnCommand = function()
            return { NS.L["%s, so performance measurement is unavailable."]:format(NS.LIBKA0S_MISSING) }
        end,
    }
    return
end

NS.Perf = lib:New({
    name      = addonName,
    addonName = addonName,
    title     = NS.Constants.BRAND_SHORT,   -- the bare name on the title bar (WT-CL)
    slash     = "/cl",
    version   = NS.version,
    sv        = addonName .. "PerfDB",
    -- Declared in report order. Each is reached by a real bracket (tests/test_perf.lua):
    buckets = {
        { key = "windowRender" },   -- modules/Window.lua W.Render, one pass over a family window's body, and
                                    -- W.RefreshValues alone (the BONUSES_UPDATED value redraw)
        { key = "detachedRender" }, -- modules/Detached.lua D.Render, one detached block's rows; modules/Groups.lua
                                    -- G.Render, one merged window; D.RefreshValues alone, the value redraw
        { key = "skillScan" },      -- modules/SkillData.lua Scan: read the list, build the model
        { key = "statScan" },       -- modules/StatData.lua Scan: read every stat
        { key = "bonusRefresh" },   -- modules/Bonuses.lua Refresh: invalidate, the live-temp check
        -- modules/StatisticsData.lua Use / Open / Refresh: the tree, the unfolded rows. Open runs inside a render
        -- (the window's, a detached block's or a merged window's) and passes the parent it observed
        -- (NS.Blocks.RenderBucket(), false at top level); Use and Refresh pass theirs the same way (Refresh is a
        -- timer's, so top level; Use runs first inside Open, so inside a render or at top level).
        { key = "statisticsRead", within = "windowRender" },
        { key = "repRead" },        -- modules/RepData.lua RD:Read / RD:Refresh: the full read, the by-id refresh
        { key = "currencyRead" },   -- modules/CurrencyData.lua CD:Read / CD:Refresh: the full read, the refresh
    },
    -- statisticsRead nests inside the render buckets (SD:Open, reached from a block's entries while a render's
    -- bracket is open): never sum it with its parent (performance-§3). Every other bracket closes before its
    -- module sends its message, so no other bucket runs inside another.
    -- The stand-down latch: a capture holds `perf`, which is the same teardown as `disabled`.
    lifecycle = NS.Lifecycle,
    log = function(line)
        if NS.DebugLog and NS.DebugLog.Add then NS.DebugLog:Add("Perf", line) else NS.Print(line) end
    end,
    print   = function(line) NS.Print(line) end,
    showLog = function()
        if NS.DebugLog and NS.DebugLog.Show and not NS.DebugLog:IsShown() then NS.DebugLog:Show() end
    end,
})
