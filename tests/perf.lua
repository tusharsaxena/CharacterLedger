-- tests/perf.lua — offline perf scenarios (performance-§9). OUTSIDE the green gate: timings are for
-- orientation within one run, never across machines. Run: KA0S_KIT_CLIENT=forever lua tests/perf.lua
--   [--out path.json] [--label text]

local Loader     = dofile("tests/_kit/loader.lua")
dofile("tests/client_pin.lua")(Loader)   -- Forever-only: every run is the Forever profile (clients-§9)
local buildMocks = dofile("tests/wow_mock.lua")
Loader.addonName = "CharacterLedger"

local opts = { out = nil, label = "offline" }
do
    local i = 1
    while arg and arg[i] do
        if arg[i] == "--out" then opts.out = arg[i + 1]; i = i + 2
        elseif arg[i] == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
        else
            io.stderr:write("usage: lua tests/perf.lua [--out path] [--label text]\n")
            os.exit(2)
        end
    end
end

local mocks, NS = buildMocks(), {}
-- Frames created, counted at the source: wrapped BEFORE the load, so a file that caches
-- `local CreateFrame = CreateFrame` caches the counted one (the frame-budget checks' `frames`).
local framesMade = 0
do
    local create = mocks.CreateFrame
    mocks.CreateFrame = function(...)
        framesMade = framesMade + 1
        return create(...)
    end
end
Loader.loadAll(Loader.xmlFiles("libs/LibKa0s/LibKa0s.xml"), NS, mocks)
Loader.loadAll(Loader.tocFiles("CharacterLedger.toc"), NS, mocks)
NS.addon:OnInitialize()
NS.db.profile.skin.pickerSeen = true
NS.addon:OnEnable()
mocks.__fireTimers()

-- The frame budgets (performance-§13) run first, on a session where no window has been built yet, so
-- each first open is a first open. They leave every surface hidden; the scenarios below then show the
-- Professions window as before.
local budgets = dofile("tests/perf_budgets.lua")(NS, mocks, function() return framesMade end)
NS.MainWindow.Show()

-- api/iter: calls of the client's global functions (and C_* namespace members) per iteration,
-- counted by wrapping each one the mocks publish. Frame methods are not counted.
local apiCalls = 0
local function counted(fn) return function(...) apiCalls = apiCalls + 1 return fn(...) end end
for k, v in pairs(mocks) do
    if type(k) == "string" and k:sub(1, 2) ~= "__" and k ~= "LibStub" then
        if type(v) == "function" then
            mocks[k] = counted(v)
        elseif type(v) == "table" and k:sub(1, 2) == "C_" then
            for m, f in pairs(v) do if type(f) == "function" then v[m] = counted(f) end end
        end
    end
end

-- One uncounted call first: what a path allocates once (a capture's bucket record on its first Note, a
-- cache filled on first use) is not a per-iteration cost, and left in it shows as a fraction of a byte
-- per iteration that hides whether the gated bracket allocates (review F-002, M2).
-- bytes/iter is GROSS, the collector stopped for the loop (PL-R-CharacterLedger, 2026-12-20): a net heap
-- move depends on how often the incremental collector runs, which depends on the heap the run already holds,
-- so the same path read 209 KB with nothing built and 956 KB after the frame-budget run had built every
-- surface. Stopped, the figure is what the path allocates, whatever ran before it.
local function measure(name, iters, fn)
    fn()
    collectgarbage("collect")
    collectgarbage("stop")
    local kb0, t0 = collectgarbage("count"), os.clock()
    apiCalls = 0
    for _ = 1, iters do fn() end
    local ms = (os.clock() - t0) * 1000 / iters
    local bytes = math.max(0, (collectgarbage("count") - kb0) * 1024 / iters)
    collectgarbage("restart")
    return { name = name, iters = iters, ms = ms, api = apiCalls / iters, bytes = bytes }
end

NS.Blocks:Detach("other")   -- one detached block for the detached scenario

local rows = {
    -- The window body with capture off: the gated bracket must cost one boolean test.
    measure("windowRenderOff", 1000, function() NS.Perf.on = false; NS.MainWindow.Render() end),
    -- The same pass with capture on: the bracket's clock reads and note.
    measure("windowRenderOn", 1000, function() NS.Perf.on = true; NS.MainWindow.Render() end),
    -- A settings read through the seam, the shape every per-pass read takes.
    measure("settingsRead", 10000, function() return NS.GetSetting("scale") end),
    -- The event paths (performance-§2's buckets): a bonus refresh, a stat pass, a skill scan, and
    -- one detached block's rows.
    measure("bonusRefresh", 1000, function() NS.Bonuses.Refresh() end),
    measure("statScan", 1000, function() NS.StatData:Scan() end),
    measure("skillScan", 1000, function() NS.SkillData:Scan() end),
    measure("detachedRender", 1000, function() NS.Detached.Render("other") end),
    -- The reputation and currency reads (repRead, currencyRead; SM-06): each module's full read, then
    -- the refresh every later event takes.
    measure("repRead", 1000, function() NS.RepData:Read() end),
    measure("repRefresh", 1000, function() NS.RepData:Refresh() end),
    measure("currencyRead", 1000, function() NS.CurrencyData:Read() end),
    measure("currencyRefresh", 1000, function() NS.CurrencyData:Refresh() end),
}

-- The Statistics tab at about 1000 rows (SMW-10; tests/fixture_statistics.lua, 40 categories of 25): the
-- category tree and every row read with every category unfolded (a cold session's Expand all), then the
-- debounced re-read CRITERIA_UPDATE starts while the window shows (the names cached, one GetStatistic a row;
-- hidden, it reads only the pinned rows).
do
    local SD = NS.StatisticsData
    local fx = dofile("tests/fixture_statistics.lua")
    local _, restore = fx.install(mocks, fx.large(40, 25))
    for _, n in ipairs({ "GetStatisticsCategoryList", "GetCategoryInfo", "GetCategoryNumAchievements", "GetStatistic",
                         "GetAchievementInfo" }) do mocks[n] = counted(mocks[n]) end   -- installed after the wrap
    local open = {}
    for c = 1, 40 do open[tostring(1000 + c)] = false end
    NS.db.char.fold = { statistics = open }
    rows[#rows + 1] = measure("statisticsFullRead", 50, function() SD:Reset(); SD:Open(); SD:Finish() end)
    -- As if the window showed (SD.OnScreen), without its redraw on each STATISTICS_UPDATED in the measure.
    local onScreen = SD.OnScreen
    SD.OnScreen = function() return true end
    rows[#rows + 1] = measure("statisticsRefresh", 50, function() SD:Refresh() end)
    SD.OnScreen = onScreen
    restore()
    SD:Reset()
end
NS.Perf.on = false

-- The schema and the Bars page (#1 per-surface looks, slice S1): the baseline taken BEFORE the schema grows
-- with the four surface tabs, so slice S7b compares within one machine (spec 2026-11-29-surface-looks-design
-- §6: validateSchema at most 1.6x this figure and under 2 ms a call; barsPageRender at most 1.3x).
rows[#rows + 1] = measure("validateSchema", 200, function() NS.ValidateSchema() end)
local tabInstructions   -- the Detached-against-Main line under the table (S7b)
do
    local panel = mocks.__subcategories["Bars"]
    assert(panel, "the Bars page is registered")
    -- One show and hide draws the page's active tab (the Main window tab once S7a lands; today's first tab).
    -- The library renders a page on its first show and again only when a refresh marked it dirty while it
    -- was hidden (Options.lua SetRenderer), so each iteration marks the hidden pages dirty first: without
    -- that, every show after the first is a no-op and the figure measures nothing.
    rows[#rows + 1] = measure("barsPageRender", 50, function()
        NS.Helpers.RefreshAllPanels()
        panel:Show(); panel:__fire("OnShow"); panel:Hide(); panel:__fire("OnHide")
    end)
    mocks.__fireTimers()   -- the library's deferred repaints, so no timer outlives the scenario
    -- barsDetachedTabRender: the same pass with the Detached windows tab active (slice S7b): the gated
    -- mirror rows and the hint. It must not exceed the Main figure (spec §6). One 50-pass run sits
    -- within about 5% of the next run of the SAME tab, and a later run reads slower than an earlier one
    -- (barsPageRender measured again after the Detached run came out above it), so one sequential run
    -- of each cannot show that. Instead both tabs run in alternating rounds (ABBA, so neither always
    -- goes first) and each reports its fastest round: barsMainPaired is the Main figure the Detached
    -- one is compared against. Even so the two land within that noise of each other, either way round,
    -- so the line under the table also gives a figure with no noise: the Lua VM instructions one pass
    -- of each tab executes (a debug count hook), which the same code on the same state repeats exactly.
    -- It shows the Detached tab doing about 6% more than Main, and that is by design: the tab draws
    -- every look row Main draws (APPLIES.detached equals APPLIES.main), the switch and the hint stand
    -- in for Main's two Size sliders, and each of its 59 mirror rows runs the §4.4 gate predicate (one
    -- NS.GetSetting of the switch). The predicate is most of the 6%, so §6's "must not exceed" cannot
    -- hold for a tab that is Main's rows plus a predicate on each (reported as a spec error at S7b).
    -- barsPageRender above stays as S1 measured it, for S1's 1.3x budget.
    local function selectTab(label)
        panel:Show(); panel:__fire("OnShow")
        assert(NS.Helpers.SelectTab("bars", label), label)
        panel:Hide(); panel:__fire("OnHide")
    end
    local function pass()
        NS.Helpers.RefreshAllPanels()
        panel:Show(); panel:__fire("OnShow"); panel:Hide(); panel:__fire("OnHide")
    end
    local best = {}
    local function round(name, label)
        selectTab(label)
        local r = measure(name, 50, pass)
        mocks.__fireTimers()
        if not best[name] or r.ms < best[name].ms then best[name] = r end
    end
    local MAIN_TAB, DETACHED_TAB = NS.L["Main window"], NS.L["Detached windows"]
    for k = 1, 6 do
        if k % 2 == 1 then
            round("barsMainPaired", MAIN_TAB); round("barsDetachedTabRender", DETACHED_TAB)
        else
            round("barsDetachedTabRender", DETACHED_TAB); round("barsMainPaired", MAIN_TAB)
        end
    end
    rows[#rows + 1] = best.barsMainPaired
    rows[#rows + 1] = best.barsDetachedTabRender
    --- The VM instructions of one pass of `label`'s tab, in thousands (the hook fires every 1000).
    local function kInstructions(label)
        selectTab(label)
        pass()                                   -- warm, as measure's first uncounted call
        mocks.__fireTimers()
        local n, saved = 0, { debug.gethook() }   -- a bounding hook already set is put back after
        debug.sethook(function() n = n + 1 end, "", 1000)
        pass()
        if saved[1] then debug.sethook(saved[1], saved[2], saved[3]) else debug.sethook() end
        mocks.__fireTimers()
        return n
    end
    local mainK, detachedK = kInstructions(MAIN_TAB), kInstructions(DETACHED_TAB)
    tabInstructions = ("VM instructions a pass: barsMainPaired %d k, barsDetachedTabRender %d k (%+.1f%%)")
        :format(mainK, detachedK, (detachedK - mainK) * 100 / mainK)
    selectTab(MAIN_TAB)
end
local skipped = {}

print(("Ka0s Character Ledger — offline perf  (v%s, label '%s')"):format(NS.Version(), opts.label))
print("")
print(("%-22s %8s %12s %12s %12s"):format("scenario", "iters", "ms/iter", "api/iter", "bytes/iter"))
for _, r in ipairs(rows) do
    print(("%-22s %8d %12.5f %12.1f %12.1f"):format(r.name, r.iters, r.ms, r.api, r.bytes))
end
for _, k in ipairs(skipped) do print(("%-22s %s"):format(k.name, k.why)) end
print("")
if tabInstructions then print(tabInstructions); print("") end
print("timings are for orientation only — compare scenarios within a run, never across machines")

-- The frame-budget run's summary line; any breach exits 1 here, after the table above printed.
budgets:finish()

if opts.out then
    local parts = {}
    for i, r in ipairs(rows) do
        parts[i] = ('{"scenario":"%s","iters":%d,"msPerIter":%.6f,"apiPerIter":%.1f,"bytesPerIter":%.1f}')
            :format(r.name, r.iters, r.ms, r.api, r.bytes)
    end
    local f = assert(io.open(opts.out, "w"))
    f:write('{"label":"' .. opts.label .. '","scenarios":[' .. table.concat(parts, ",") .. "]}\n")
    f:close()
end
