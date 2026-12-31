-- tests/perf_budgets_scale.lua — the frame-budget checks at scale (PL-R-CharacterLedger step 3, the audit's
-- over-budget rows; Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/inputs/audit/CharacterLedger.md).
-- tests/perf_budgets.lua calls it at its end with its own budget run, so every check here prints its one
-- `budget:` line in the same run and the same summary. Every surface is hidden when it is called and when it
-- returns.
--
-- THE DATA. Invented fixtures only: the Statistics tab at about 1000 rows is tests/fixture_statistics.lua's
-- fx.large(40, 25) (40 categories of 25 rows), the fixture the statisticsFullRead row of tests/perf.lua reads.
-- Nothing from a player's SavedVariables, ForeverDB or QuestieDB.
--
-- The ceilings are the figures measured with each fix in (2026-12-20, KA0S_KIT_CLIENT=forever) plus about 2%,
-- as tests/perf_budgets.lua's: bytes and API calls rounded up, the work counts rounded down. `statApi` counts the
-- five Statistics API calls (the fixture installs them after the kit's call counter wrapped the mocks). The
-- commit that brought each fix gives the figures before it.

local CEIL = {
    hoverStats1000Wheel = { bytes = 1000, api = 5, statApi = 0, frames = 0, widgets = 0, rows = 0 },
    hoverStats1000Again = { bytes = 1765400, api = 1323, statApi = 266, frames = 0, widgets = 0, rows = 41 },
    hoverStats1000 = { bytes = 3466900, api = 2012, statApi = 266, frames = 108, widgets = 0, rows = 41 },
    journalWheel2000 = { bytes = 32800, api = 186, frames = 0, widgets = 0, rows = 0 },
    journalFilter2000 = { bytes = 271600, api = 189, frames = 0, widgets = 0, rows = 0 },
    -- bytes pinned again on 2026-12-31 (docs/test-sim/2026-12-31-2/, TS-1): the sample's Rogue is drawn from the
    -- library's crowd, which is shuffled each time test mode turns on (measured 321144, about 2% over it).
    testModeOn = { bytes = 327600, api = 303, frames = 0, widgets = 0, rows = 5 },
    testModeOnNext = { bytes = 474200, api = 351, frames = 24, widgets = 0, rows = 0 },
    statsUpdated = { bytes = 1136100, api = 193, statApi = 0, frames = 0, widgets = 0, rows = 0 },
    fanoutTreeFold = { bytes = 183800, api = 469, frames = 0, widgets = 0, rows = 11 },
    fanoutCollapse = { bytes = 131700, api = 317, frames = 0, widgets = 0, rows = 5 },
    statsExpandSteps = { bytes = 938300, api = 17, statApi = 1561, frames = 0, widgets = 0, rows = 0, steps = 3 },
    statsExpandRepaint = { bytes = 1885000, api = 955, statApi = 0, frames = 0, widgets = 0, rows = 41 },
    statsExpandAll = { bytes = 4525400, api = 2371, statApi = 521, frames = 201, widgets = 0, rows = 41 },
    statsFold = { bytes = 1872400, api = 963, statApi = 0, frames = 0, widgets = 0, rows = 41 },
    statsRelayout = { bytes = 1848700, api = 954, statApi = 0, frames = 0, widgets = 0, rows = 41 },
    statsRepaint = { bytes = 1107200, api = 192, statApi = 0, frames = 0, widgets = 0, rows = 0 },
}

return function(NS, mocks, Bud)
    local function spec(name, extra)
        local s = extra or {}
        s.ceilings = assert(CEIL[name], "no ceilings for " .. name)
        return s
    end

    -- ── The Statistics window at about 1000 rows (ranks 1-4) ─────────────────────────────────────
    local fx = dofile("tests/fixture_statistics.lua")
    local spy, restore = fx.install(mocks, fx.large(40, 25))
    local function statApi()
        local n = 0
        for _, c in pairs(spy.calls) do n = n + c end
        return n
    end
    local counters = { statApi = statApi }
    local SD, Tree = NS.StatisticsData, NS.Tree
    local win = NS.Windows.Get("statistics")
    local function foldAll(folded)
        local store = Tree.Store("statistics")
        for c = 1, 40 do store[tostring(1000 + c)] = folded end
    end
    foldAll(true)
    SD:Reset()
    assert(win.Show(), "the Statistics window showed")
    mocks.__fireTimers()
    local toggleAll = win.Frame().toggleAllButton
    local click = toggleAll:GetScript("OnClick")
    -- Expand all, cold (rank 1): every category folded and never read, then the one control clicked. The click's
    -- frame reads SD.STEP_ROWS rows (F2) and queues the rest; statsExpandSteps is the stepped read of the rest,
    -- one __fireTimers a frame, each step's STATISTICS_UPDATED repaint included.
    local function cold() foldAll(true); SD:Reset(); win.Refresh(true); mocks.__fireTimers() end
    Bud:transition("statsExpandAll", function() click(toggleAll, "LeftButton") end, spec("statsExpandAll", {
        iters = 3, counters = counters, setup = function() cold(); SD:Finish() end }))
    SD:Finish()
    local function steps()
        repeat mocks.__fireTimers() until #SD:Pending() == 0
    end
    Bud:stepped("statsExpandSteps", function()
        mocks.__fireTimers()
        return #SD:Pending() == 0
    end, spec("statsExpandSteps", { counters = counters,
        start = function() cold(); click(toggleAll, "LeftButton") end }))
    -- The one repaint that draws the rows the steps read, in the frame after the last step.
    Bud:repaint("statsExpandRepaint", function() mocks.__fireTimers() end, spec("statsExpandRepaint", {
        iters = 3, counters = counters, setup = function() cold(); click(toggleAll, "LeftButton"); steps() end }))
    mocks.__fireTimers()
    -- One category's fold and unfold with the other 39 open (rank 2).
    local folded = false
    Bud:transition("statsFold", function()
        folded = not folded
        Tree.SetFolded("statistics", "1002", folded)
    end, spec("statsFold", { iters = 6, counters = counters }))
    -- A full relayout (rank 3: re-open, a skin switch) and the same-shape repaint (rank 4: STATISTICS_UPDATED).
    Bud:repaint("statsRelayout", function() win.Refresh(true) end, spec("statsRelayout", { iters = 5, counters = counters }))
    Bud:repaint("statsRepaint", function() win.Refresh() end, spec("statsRepaint", { iters = 5, counters = counters }))
    -- A Statistics update (the debounced CRITERIA_UPDATE re-read's message) with the Professions window shown
    -- too: only the window docking the Statistics repaints (F4).
    NS.Windows.Get("professions").Show()
    mocks.__fireTimers()
    Bud:repaint("statsUpdated", function() NS.bus:SendMessage(NS.MSG.STATISTICS_UPDATED) end,
        spec("statsUpdated", { iters = 5, counters = counters }))
    NS.Windows.Get("professions").Hide()
    win.Hide()
    mocks.__fireTimers()
    -- The LDB panel ("window" style) over the Statistics feed with every category open in the tooltip's own
    -- folds (rank 10): a hover, the same hover again with nothing changed in between (the pointer left and came
    -- back), and a wheel tick in its body (F9).
    local tipNodes = NS.Broker.TipNodeStore("statistics")
    for c = 1, 40 do tipNodes[tostring(1000 + c)] = false end
    local Br = NS.Broker
    Bud:frame("hoverStats1000", function() Br.OnEnter(mocks.UIParent, "statistics") end, spec("hoverStats1000", {
        iters = 3, counters = counters, setup = function() Br.HideTooltip(); NS.bus:SendMessage(NS.MSG.STATISTICS_UPDATED) end }))
    Bud:frame("hoverStats1000Again", function() Br.OnEnter(mocks.UIParent, "statistics") end, spec("hoverStats1000Again", {
        iters = 3, counters = counters, setup = function() Br.HideTooltip() end }))
    Br.OnEnter(mocks.UIParent, "statistics")
    local list = NS.BrokerPanel.Frame().list
    local tipWheel, tipDown = list:GetScript("OnMouseWheel"), false
    Bud:frame("hoverStats1000Wheel", function()
        tipDown = not tipDown
        tipWheel(list, tipDown and -1 or 1)
    end, spec("hoverStats1000Wheel", { iters = 6, counters = counters }))
    Br.HideTooltip()
    for k in pairs(tipNodes) do tipNodes[k] = nil end
    foldAll(true)
    restore()
    SD:Reset()

    -- ── The LAYOUT_CHANGED fan-out: a fold or a collapse with all six sample windows shown (rank 5) ───
    NS.State.testMode = true
    NS.Preview.Apply(true)
    for _, fid in ipairs(NS.FAMILY_ORDER) do NS.Windows.Get(fid).Show() end
    mocks.__fireTimers()
    local header
    for _, row in ipairs(NS.Windows.Get("reputations").Rows()) do
        if row.entry and row.entry.nodeKey ~= nil then header = header or row end
    end
    assert(header, "the sample's Reputations window has a tree header")
    local family, nodeKey = header.family, header.entry.nodeKey
    Bud:transition("fanoutTreeFold", function() Tree.Toggle(family, nodeKey) end, spec("fanoutTreeFold", { iters = 6 }))
    local collapsed = false
    Bud:transition("fanoutCollapse", function()
        collapsed = not collapsed
        NS.Blocks:SetCollapsed("primary", collapsed)
    end, spec("fanoutCollapse", { iters = 6 }))
    NS.Blocks:SetCollapsed("primary", false)
    NS.Windows.HideAll()
    NS.Preview.Apply(false)
    NS.State.testMode = false
    mocks.__fireTimers()

    -- ── Turning test mode on (rank 7; performance-§13: a test mode start is a transition) ───────────
    -- `/cl test`: the sample applied and the Professions window shown in the toggle's frame (testModeOn), the
    -- Journal, the toasts and the arrow in the next (testModeOnNext, F6). Each iteration starts from off.
    local function off()
        if NS.IsTestMode() then NS.ToggleTestMode() end
        mocks.__fireTimers()
        NS.Windows.HideAll()
        NS.Journal.Hide()
        mocks.__fireTimers()
    end
    Bud:transition("testModeOn", function() NS.ToggleTestMode() end, spec("testModeOn", { iters = 3, setup = off }))
    Bud:transition("testModeOnNext", function() mocks.__fireTimers() end, spec("testModeOnNext", { iters = 3,
        setup = function() off(); NS.ToggleTestMode() end }))
    off()

    -- ── The Journal's Log at keep = 2000 (rank 9): 2000 skill-ups and 2000 reputation changes this session ──
    -- Invented entries, one every 10 s, over ten catalog skills and ten made-up faction ids; the live log, so the
    -- player's char.log is put back after.
    local SL, J = NS.SessionLog, NS.Journal
    local savedLog, savedKeep = NS.db.char.log, NS.db.profile.journal.keep
    local skills = {}
    for key in pairs(NS.SkillCatalog) do skills[#skills + 1] = key end
    table.sort(skills)
    local now = mocks.time()
    local log = {}
    for i = 1, 4000 do
        local t = now - (4000 - i) * 10
        if i % 2 == 0 then
            log[i] = { t = t, kind = "reputation", key = 900 + i % 10, old = i, new = i + 5, zone = "Zone " .. i % 7 }
        else
            log[i] = { t = t, key = skills[i % 10 + 1], old = i % 300, new = i % 300 + 1, zone = "Zone " .. i % 7 }
        end
    end
    NS.db.profile.journal.keep = 2000
    NS.db.char.log = log
    SL:NewSession(now - 40000)
    J.Show()
    J.SelectTab("log")
    J.SelectRange("session")
    local panel = J.Frame().logPanel
    local wheel = panel:GetScript("OnMouseWheel")
    local down = false
    Bud:frame("journalWheel2000", function()
        down = not down
        wheel(panel, down and -1 or 1)
    end, spec("journalWheel2000", { iters = 6 }))
    local typed = false
    Bud:repaint("journalFilter2000", function()
        typed = not typed
        NS.JournalFilters.Set("kind", typed and "skill" or nil)
        J.Render()
    end, spec("journalFilter2000", { iters = 4 }))
    J.ClearFilters()
    J.Hide()
    NS.db.char.log, NS.db.profile.journal.keep = savedLog, savedKeep
    SL:NewSession(mocks.time())
    mocks.__fireTimers()
end
