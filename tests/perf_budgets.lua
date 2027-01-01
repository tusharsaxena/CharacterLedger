-- tests/perf_budgets.lua — the frame-budget checks of tests/perf.lua (performance-§13, LibKa0s#149,
-- PL-R-CharacterLedger of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS). tests/perf.lua loads
-- this file right after the client's boot (OnInitialize, OnEnable), before any window is built, so each
-- first open below is the session's first; it answers the kit's budget run, and tests/perf.lua calls its
-- finish() after its own table (one summary line, exit 1 on any breach).
--
-- WHAT IS JUDGED HOW. Every check goes through the kit's tests/_kit/perf_budget.lua and prints one
-- `budget:` line. Wall clock (`ms`, the largest iteration) is held to the owner's budgets times the
-- kit's machine factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The
-- deterministic figures are held strictly to the ceilings in CEIL: bytes allocated (gross, the
-- collector stopped), client API calls, `frames` created, AceGUI `widgets` made, `rows` laid (calls of
-- NS.Rows.Acquire, the family windows', detached frames' and LDB panel's row), and for the report verbs
-- the console `lines` written (the debug console's buffer plus chat). The frames are the kit's MOCK, so
-- the ms is the Lua logic alone; the counts carry the in-client cost, and a count that grows is the
-- regression this file exists to catch.
--
-- THE DATA. Test mode's sample character (defaults/Preview_Forever.lua, the addon's own invented fixture)
-- drawn through the live pipelines: NS.Preview.Apply(true) with the test-mode flag set, the data half of
-- `/cl test` without its surfaces, so the windows' first opens stay first opens. Nothing is copied from a
-- player's SavedVariables, and nothing from ForeverDB or QuestieDB.
--
-- WHAT IS NOT HERE YET. Nothing the audit (inputs/audit/CharacterLedger.md of the bundle) measured over budget.
-- PL-R-CharacterLedger's step 3 brought each over-budget row with its fix, as checks in
-- tests/perf_budgets_scale.lua, called at the end of this file in the same run: the Statistics window at about
-- 1000 rows (ranks 1-4: statsExpandAll, the stepped statsExpandSteps and its statsExpandRepaint, statsFold,
-- statsRelayout, statsRepaint, statsUpdated), the LAYOUT_CHANGED fan-out with all six windows shown (rank 5:
-- fanoutTreeFold, fanoutCollapse), turning test mode on (rank 7: testModeOn, testModeOnNext), the Journal Log at
-- keep = 2000 (rank 9: journalWheel2000, journalFilter2000) and the LDB panel over 1000 open rows (rank 10:
-- hoverStats1000, hoverStats1000Again, hoverStats1000Wheel). The Journal's first switch to Alts (rank 6) is
-- journalFirstAlts below. Still owed, and recorded in docs/performance.md: the audit's one-pass-a-frame coalescing
-- of LAYOUT_CHANGED (F3), per-provider generation counters (F4), an idle pre-warm of the Alts tab (F5) and the
-- LDB panel's dirty flag (F9). Only the Statistics read is stepped (statsExpandSteps).

local PB = dofile("tests/_kit/perf_budget.lua")

-- ── The settings pages of the addon's own building: first draw and a tab switch ───────────────
-- Rows (every tab a host-built boxed list, settings/BoxList.lua), Layout (the Block order list),
-- Broker (the Pins tab's list) and Bars (the bar text's preset and Custom rows, NS.TemplateRows).
-- As the client shows a canvas: the frame shown, then its OnShow (the mock's Show fires none).
-- Split out of the returned function to keep its CCN at or under 15 (automated-tests-§3).
local function pageBudgets(NS, mocks, Bud, spec)
    local PAGES = {
        { title = "Rows",   key = "rows",   tab = NS.OptionsRows.tabs[2].key },
        { title = "Layout", key = "layout", tab = NS.L["Detached windows"] },
        { title = "Broker", key = "broker", tab = NS.OptionsBrokerPins.tab.key },
        { title = "Bars",   key = "bars",   tab = NS.L["Detached windows"] },
    }
    for _, pg in ipairs(PAGES) do
        local panel = assert(mocks.__subcategories[pg.title], pg.title .. " is registered")
        Bud:open("page_" .. pg.key, function() panel:Show(); panel:__fire("OnShow") end, spec("page_" .. pg.key))
        mocks.__fireTimers()
        local first = assert(NS.Helpers.__panelFor(pg.key), pg.key .. " rendered").activeTab
        assert(first and first ~= pg.tab, pg.key .. " opens on another tab than " .. tostring(pg.tab))
        local there = false
        Bud:transition("tab_" .. pg.key, function()
            there = not there
            assert(NS.Helpers.SelectTab(pg.key, there and pg.tab or first), pg.key .. " tab selected")
        end, spec("tab_" .. pg.key, { iters = 4 }))
        mocks.__fireTimers()
        panel:Hide(); panel:__fire("OnHide")
    end
end

return function(NS, mocks, framesMade)
    local AceGUI = mocks.__libs["AceGUI-3.0"]
    local D = NS.DebugLog

    -- Rows laid: every family window, detached frame and LDB panel lays its rows through
    -- NS.Rows.Acquire (NS.Blocks.LayRows reads it at call time).
    local rowsLaid = 0
    do
        local acquire = NS.Rows.Acquire
        NS.Rows.Acquire = function(...)
            rowsLaid = rowsLaid + 1
            return acquire(...)
        end
    end
    -- Console lines: the debug console's buffer (D:Report, the diagnostics) and chat (NS.Print).
    local chatLines = 0
    do
        local chat = mocks.DEFAULT_CHAT_FRAME
        local add = chat.AddMessage
        chat.AddMessage = function(...)
            chatLines = chatLines + 1
            return add(...)
        end
    end
    local function lines() return #D.buffer + chatLines end

    local api = PB.countCalls(mocks)
    local Bud = PB.new{ counters = {
        api     = api.count,
        frames  = framesMade,
        rows    = function() return rowsLaid end,
        widgets = function() return #AceGUI.__created end,
    } }

    -- THE CEILINGS, one row per check: the figures measured when the scenario was added (2026-12-20,
    -- KA0S_KIT_CLIENT=forever, the addon's only profile) plus about 2%: bytes and API calls rounded up,
    -- the work counts (frames, widgets, rows, lines) +2% rounded down, so one more frame, widget or row
    -- laid than measured is a breach. A count that has to grow moves its row in the same commit, and the
    -- commit says why.
    -- RV-CL (2026-12-28, LibKa0s v1.148.0): open_professions 1,053,277 -> 1,054,036 bytes, the library's own (the
    -- same without the Tool window scale row), with no count moved.
    local CEIL = {
    journalFirstAlts = { bytes = 2530100, api = 1687, frames = 107, widgets = 0, rows = 0 },
        open_professions    = { bytes = 1075200, api = 623, frames = 51, widgets = 0, rows = 5 },
        open_skills         = { bytes = 1884800, api = 1349, frames = 91, widgets = 0, rows = 15 },
        open_stats          = { bytes = 3378500, api = 2574, frames = 161, widgets = 0, rows = 29 },
        -- open_currencies, open_statistics and repaint_professions bytes moved at FU-CL-BOX (settings/BoxList.lua on
        -- the pooled list): +144 bytes each (1027762 -> 1027906, 866794 -> 866938, 117407 -> 117551), the same
        -- shift in every scenario that runs before the settings pages, with no API call, row or frame moved; the
        -- windows draw nothing of BoxList's. Ceilings: the new figures rounded up to the next 100.
        open_currencies     = { bytes = 1028000, api = 548, frames = 55, widgets = 0, rows = 5 },
        open_reputations    = { bytes = 1672700, api = 1024, frames = 91, widgets = 0, rows = 11 },
        -- open_statistics and repaint_professions bytes moved at IR-R-CharacterLedger's #162 (the window's rows on
        -- LibKa0s VirtualBand, one a column): 851978 -> 865402 and 114879 -> 117407, the band's own layout
        -- arrays and per-layout bookkeeping; API calls, rows drawn and frames unchanged. The new figures rounded up.
        -- open_currencies, open_statistics, windowFold and treeFold bytes moved at the LibKa0s v1.139.0
        -- re-vendor (FU-RV-CharacterLedger): WidgetsVirtualBand minor 2 lays out or draws under a pass guard and
        -- queues what is asked inside it, +1392, +1392, +144 and +144 bytes (1026370 -> 1027762,
        -- 865402 -> 866794, 118077 -> 118221, 179373 -> 179517); API calls, rows and frames unchanged.
        -- Ceilings: the new figures rounded up to the next 100.
        open_statistics     = { bytes = 867000, api = 435, frames = 48, widgets = 0, rows = 4 },
        repaint_professions = { bytes = 117600, api = 298, frames = 0, widgets = 0, rows = 5 },
        repaint_skills      = { bytes = 274200, api = 724, frames = 0, widgets = 0, rows = 15 },
        repaint_stats       = { bytes = 515400, api = 1494, frames = 0, widgets = 0, rows = 29 },
        repaint_currencies  = { bytes = 86000, api = 213, frames = 0, widgets = 0, rows = 5 },
        repaint_reputations = { bytes = 178300, api = 464, frames = 0, widgets = 0, rows = 11 },
        repaint_statistics  = { bytes = 60800, api = 133, frames = 0, widgets = 0, rows = 4 },
        valuesRepaint       = { bytes = 338600, api = 1140, frames = 0, widgets = 0, rows = 0 },
        reopen_stats        = { bytes = 179700, api = 548, frames = 0, widgets = 0, rows = 0 },
        -- blockCollapse, windowFold and treeFold bytes moved at the LibKa0s v1.138.0 re-vendor
        -- (IR-RV-CharacterLedger): WidgetsHeader minor 8 (LibKa0s#140) keeps the fold's mode word's room
        -- after the bounded title on every lay, +224, +448 and +224 bytes a fold (123433 -> 123657,
        -- 114285 -> 114733, 176093 -> 176317, measured with the old WidgetsHeader swapped back); API calls,
        -- rows and frames unchanged. Ceilings: the new figures rounded up to the next 100.
        -- #162 (IR-R-CharacterLedger, the rows on two VirtualBands) moved them again: 123657 -> 125577,
        -- 114733 -> 118077 and 176317 -> 179373 bytes a fold; API calls and frames unchanged (rows now reads 0:
        -- a band hands a pooled row back without an NS.Rows acquire).
        -- blockCollapse moved again at the LibKa0s v1.140.1 re-vendor (LN-RV2-CharacterLedger, Stepper minor 3;
        -- bisected for the 2.2.0 release run, which found it over): 125769 bytes a fold under the release run's
        -- `tests/perf.lua --out`, with no change to the fold's own code and API calls, rows and frames
        -- unchanged. Ceiling: the new figure rounded up to the next 100.
        blockCollapse       = { bytes = 125800, api = 311, frames = 0, widgets = 0, rows = 5 },
        windowFold          = { bytes = 118300, api = 300, frames = 0, widgets = 0, rows = 5 },
        treeFold            = { bytes = 179600, api = 463, frames = 0, widgets = 0, rows = 11 },
        repsExpandAll       = { bytes = 183600, api = 463, frames = 0, widgets = 0, rows = 11 },
        journalOpen         = { bytes = 1599900, api = 1275, frames = 87, widgets = 0, rows = 0 },
        -- journalTab's api again on 2026-12-31 (docs/test-sim/2026-12-31-2/, TS-1): test mode's fifth sample character,
        -- a Rogue, is one more column to fill, 8 calls (measured 303, about 2% over it).
        journalTab          = { bytes = 178600, api = 309, frames = 0, widgets = 0, rows = 0 },
        journalChip         = { bytes = 311000, api = 622, frames = 1, widgets = 0, rows = 0 },
        journalWheel        = { bytes = 36400, api = 186, frames = 0, widgets = 0, rows = 0 },
        journalRange        = { bytes = 38400, api = 187, frames = 0, widgets = 0, rows = 0 },
        journalColumnFilter = { bytes = 38400, api = 187, frames = 0, widgets = 0, rows = 0 },
        trainerOpen         = { bytes = 240100, api = 108, frames = 13, widgets = 0, rows = 0 },
        trainerReopen       = { bytes = 8800, api = 21, frames = 0, widgets = 0, rows = 0 },
        hover_professions   = { bytes = 1137600, api = 827, frames = 59, widgets = 0, rows = 8 },
        hover_skills        = { bytes = 798800, api = 991, frames = 28, widgets = 0, rows = 15 },
        hover_stats         = { bytes = 1657600, api = 1967, frames = 63, widgets = 0, rows = 29 },
        hover_currencies    = { bytes = 276200, api = 394, frames = 12, widgets = 0, rows = 6 },
        hover_reputations   = { bytes = 400400, api = 631, frames = 12, widgets = 0, rows = 12 },
        hover_statistics    = { bytes = 87000, api = 238, frames = 0, widgets = 0, rows = 5 },
        -- D-4 (the settings review of 2026-12-30): every Skills row's tooltip shown in turn, 15 fills.
        rowTooltip          = { bytes = 505700, api = 1396, frames = 1, widgets = 0, rows = 0 },
        -- The trip's three new steps (docs/test-sim/2026-12-31/): three more rows in the step panel, each with its label.
        -- Measured: simStart 913175 -> 980862 bytes, api 205 -> 220, frames 42 -> 45; simStop 181154 -> 196354 bytes.
        simStart            = { bytes = 1000500, api = 224, frames = 46, widgets = 0, rows = 0 },
        simStop             = { bytes = 200200, api = 12, frames = 0, widgets = 0, rows = 0 },
        -- The settings pages' boxed lists moved onto LibKa0s's pooled reorder list at FU-CL-BOX (the owner's call
        -- C6): each list's rows, their boxes and handles and their AceGUI widgets are made once and bound again.
        -- A first open now makes the pool's frames (a row, its box and its handle each) and fewer widgets; a tab
        -- switch or a repaint makes none of either. Measured: page_rows 1482289 -> 1425815 bytes, api 42 -> 65,
        -- frames 20 -> 41, widgets 70 -> 38; tab_rows 1083706 -> 150562, api 11 -> 2, widgets 68 -> 3;
        -- page_layout 1611707 -> 1474647, api 56 -> 70, frames 31 -> 43, widgets 69 -> 37; tab_layout
        -- 1138162 -> 405643, api 13 -> 2, widgets 67 -> 37; tab_broker (the Pins tab's first draw) 848857 ->
        -- 717242, api 32 -> 53, frames 6 -> 25, widgets 50 -> 42. Ceilings by the rule above.
        page_rows           = { bytes = 1454400, api = 67, frames = 41, widgets = 38, rows = 0 },
        tab_rows            = { bytes = 153600, api = 3, frames = 0, widgets = 3, rows = 0 },
        -- D-4 (the settings review of 2026-12-30) added All windows > Row tooltip, a heading and two check boxes:
        -- page_layout 1474647 -> 1539743 bytes, widgets 37 -> 44; tab_layout 405643 -> 416531 bytes.
        page_layout         = { bytes = 1570600, api = 72, frames = 43, widgets = 44, rows = 0 },
        tab_layout          = { bytes = 424900, api = 3, frames = 0, widgets = 37, rows = 0 },
        page_broker         = { bytes = 517700, api = 8, frames = 4, widgets = 44, rows = 0 },
        tab_broker          = { bytes = 731600, api = 55, frames = 25, widgets = 42, rows = 0 },
        page_bars           = { bytes = 1716100, api = 24, frames = 6, widgets = 158, rows = 0 },
        tab_bars            = { bytes = 1717100, api = 17, frames = 0, widgets = 164, rows = 0 },
        report_probe        = { bytes = 263100, api = 78, frames = 16, widgets = 0, rows = 0, lines = 3 },
        -- SM-34 (the owner's yes, 2026-12-31): the re-vendor of LibKa0s v1.151.0 put the report over its ceiling,
        -- because it names two more library modules. Measured 186797 bytes against 186600; api and lines did not pass.
        -- DC-16 (the owner's yes, 2026-12-31): seven `lists` lines for the shared lists, statistics, pins, alerts,
        -- waypoint and Journal. Measured 196601 bytes against 190600, api 103 against 96, lines 96 against 90.
        report_diagnostics  = { bytes = 200600, api = 106, frames = 1, widgets = 0, rows = 0, lines = 97 },
        -- The owner's yes, 2026-12-31: Poisons' two hide settings (its window's and its LDB tooltip's) are two more
        -- lines of `/cl list`. Measured 636 lines against 634; bytes 382076, their ceiling unchanged.
        report_list         = { bytes = 383100, api = 0, frames = 0, widgets = 0, rows = 0, lines = 648 },
    }
    local function spec(name, extra)
        local s = extra or {}
        s.ceilings = assert(CEIL[name], "no ceilings for " .. name)
        return s
    end

    -- ── The sample character ──────────────────────────────────────────────────────────────────────
    NS.State.testMode = true
    NS.Preview.Apply(true)

    -- ── The six family windows: first open, a full repaint, re-open ───────────────────────────────
    local W = {}
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        W[fid] = NS.Windows.Get(fid)
        Bud:open("open_" .. fid, function() assert(W[fid].Show(), fid .. " showed") end, spec("open_" .. fid))
        mocks.__fireTimers()
    end
    -- A full repaint of each window alone (W.Refresh(true): release every header and row, lay them
    -- again): what a skin switch or a re-open costs one window. All six together, the LAYOUT_CHANGED
    -- fan-out, is step 3's.
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        Bud:repaint("repaint_" .. fid, function() W[fid].Refresh(true) end, spec("repaint_" .. fid, { iters = 5 }))
    end
    -- The same-shape repaint every SKILLS_UPDATED / STATS_UPDATED takes while a window shows.
    Bud:repaint("valuesRepaint", function() NS.Windows.RefreshValuesAll() end, spec("valuesRepaint", { iters = 5 }))
    NS.Windows.HideAll()
    mocks.__fireTimers()
    -- Re-open (W2: lastSig cleared, a full layout): the busiest sample window, Character Stats.
    Bud:open("reopen_stats", function() W.stats.Show() end, spec("reopen_stats", { iters = 5,
        setup = function() W.stats.Hide(); mocks.__fireTimers() end }))
    W.stats.Hide()
    mocks.__fireTimers()

    -- ── Transitions in one shown window ───────────────────────────────────────────────────────────
    local prof = W.professions
    prof.Show()
    -- A block's collapse chevron (W4), then its expand: the Professions block, one window shown.
    local collapsed = false
    Bud:transition("blockCollapse", function()
        collapsed = not collapsed
        NS.Blocks:SetCollapsed("primary", collapsed)
    end, spec("blockCollapse", { iters = 6 }))
    NS.Blocks:SetCollapsed("primary", false)
    -- The window's fold to its title bar and the expand (W6: an expand is a full layout).
    local folded = false
    Bud:transition("windowFold", function()
        folded = not folded
        prof.Fold().fold:Set(folded)
    end, spec("windowFold", { iters = 6 }))
    if prof.IsFolded() then prof.Fold().fold:Set(false) end
    prof.Hide()
    mocks.__fireTimers()

    -- A reputation header's fold chevron (W4 on a tree block), the Reputations window alone shown.
    local reps = W.reputations
    reps.Show()
    local header
    for _, row in ipairs(reps.Rows()) do
        if row.entry and row.entry.nodeKey ~= nil then header = header or row end
    end
    assert(header, "the sample's Reputations window has a tree header")
    local family, nodeKey = header.family, header.entry.nodeKey
    Bud:transition("treeFold", function() NS.Tree.Toggle(family, nodeKey) end, spec("treeFold", { iters = 6 }))
    -- Expand all and Collapse all on the Reputations window (FB-16), one write each way.
    -- The title bar's one Expand / Collapse all control, clicked: it opens every header, then folds them.
    local toggleAll = reps.Frame().toggleAllButton
    assert(toggleAll and toggleAll:GetScript("OnClick"), "the Reputations window has its Expand all control")
    Bud:transition("repsExpandAll", function() toggleAll:GetScript("OnClick")(toggleAll, "LeftButton") end,
        spec("repsExpandAll", { iters = 4 }))
    reps.Hide()
    mocks.__fireTimers()

    -- ── The Journal ───────────────────────────────────────────────────────────────────────────────
    local J = NS.Journal
    Bud:open("journalOpen", function() J.Show() end, spec("journalOpen"))
    -- The session's first switch to Alts (rank 6): its rows and their cells are built here (F5: the columns
    -- shown, not J.MAX_COLS).
    Bud:transition("journalFirstAlts", function() J.SelectTab("alts") end, spec("journalFirstAlts"))
    J.SelectTab("log")
    local onAlts = false
    Bud:transition("journalTab", function()
        onAlts = not onAlts
        J.SelectTab(onAlts and "alts" or "log")
    end, spec("journalTab", { iters = 6 }))
    J.SelectTab("alts")
    local chips, chip = {}, 0
    for id in pairs(J.FILTERS) do chips[#chips + 1] = id end
    table.sort(chips)
    Bud:transition("journalChip", function()
        chip = chip % #chips + 1
        J.SelectFilter(chips[chip])
    end, spec("journalChip", { iters = #chips }))
    J.SelectFilter("primary")
    J.SelectTab("log")
    -- A wheel tick on the Log (J2: the log re-filtered and the visible rows bound).
    local logPanel = J.Frame() and J.Frame().logPanel
    local wheel = logPanel and logPanel:GetScript("OnMouseWheel")
    assert(wheel, "the Log panel takes the wheel")
    local down = false
    Bud:frame("journalWheel", function()
        down = not down
        wheel(logPanel, down and -1 or 1)
    end, spec("journalWheel", { iters = 6 }))
    -- The range picker (the Log's history step) and a column filter (a filter repaint).
    local ri = 0
    Bud:repaint("journalRange", function()
        ri = ri % #J.RANGE_ORDER + 1
        J.SelectRange(J.RANGE_ORDER[ri])
    end, spec("journalRange", { iters = #J.RANGE_ORDER }))
    J.SelectRange("session")
    local typed = false
    Bud:repaint("journalColumnFilter", function()
        typed = not typed
        NS.JournalFilters.Set("kind", typed and "skill" or nil)
        J.Render()
    end, spec("journalColumnFilter", { iters = 6 }))
    J.ClearFilters()
    J.Hide()
    mocks.__fireTimers()

    -- ── The trainer popup ─────────────────────────────────────────────────────────────────────────
    local TP = NS.TrainerPopup
    Bud:open("trainerOpen", function() TP.Show("fistWeapons") end, spec("trainerOpen"))
    Bud:open("trainerReopen", function() TP.Show("fistWeapons") end, spec("trainerReopen", { iters = 5,
        setup = function() TP.Hide(); mocks.__fireTimers() end }))
    TP.Hide()
    mocks.__fireTimers()

    -- ── The LDB feeds: a hover per feed, the panel ("window") style ───────────────────────────────
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        Bud:frame("hover_" .. fid, function() NS.Broker.OnEnter(mocks.UIParent, fid) end,
            spec("hover_" .. fid, { iters = 3, setup = function() NS.Broker.HideTooltip() end }))
    end
    NS.Broker.HideTooltip()

    -- ── A row's tooltip: each of the Skills window's rows hovered in turn (the settings review of 2026-12-30, D-4)
    W.skills.Show()
    mocks.__fireTimers()
    Bud:frame("rowTooltip", function()
        for _, row in ipairs(W.skills.Rows()) do NS.RowTooltip.Show(row) end
    end, spec("rowTooltip", { iters = 4 }))
    mocks.GameTooltip:Hide()
    W.skills.Hide()
    mocks.__fireTimers()

    -- Test mode's data off again: the simulator refuses a start while test mode is on.
    NS.Preview.Apply(false)
    NS.State.testMode = false
    mocks.__fireTimers()

    -- ── The simulator: start and stop (`/cl sim`, its one scenario) ───────────────────────────────
    local SCENARIO = NS.SimHost.SCENARIO
    Bud:transition("simStart", function() assert(NS.Sim:Start({ scenario = SCENARIO }), "the sim started") end,
        spec("simStart"))
    Bud:transition("simStop", function() NS.Sim:Stop("stop") end, spec("simStop"))
    NS.Sim:HidePanel()
    NS.Windows.HideAll()
    J.Hide()
    mocks.__fireTimers()

    pageBudgets(NS, mocks, Bud, spec)

    -- ── The report verbs: the probe's JSON, the diagnostics, the settings list (walks the profile) ─
    for _, verb in ipairs({ "probe", "diagnostics", "list" }) do
        Bud:frame("report_" .. verb, function() NS.Slash:OnSlash(verb) end,
            spec("report_" .. verb, { counters = { lines = lines } }))
        if D:IsShown() then D:Hide() end
    end
    mocks.__fireTimers()

    -- ── At scale: the audit's over-budget rows, each with its fix (tests/perf_budgets_scale.lua) ─────
    dofile("tests/perf_budgets_scale.lua")(NS, mocks, Bud)

    api.restore()
    return Bud
end
