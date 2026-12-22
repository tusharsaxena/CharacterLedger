-- tests/test_perf_loads.lua — the perf audit's fixes (PL-R-CharacterLedger step 3 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS; the audit's fix list F1-F9 in its inputs/audit/CharacterLedger.md). Each
-- case pins the behavior a fix brought; tests/perf_budgets_scale.lua holds its cost.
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
        SD:Finish()   -- F2's stepped read, done now: the F1 cases want every row laid out
        fn(W, spy)
    end)
    W.Frame().scroll.GetVerticalScroll = nil   -- a case's stand-in scroll, never left behind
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

-- ── LibKa0s#162 (IR-R-CharacterLedger, the owner's R17): the band is the library's VirtualBand ─────────────

-- red under: the window keeping its own slot band (W.BindRows walking every slot) instead of one LibKa0s
-- VirtualBand a column over its own scroll frame
test("perf #162: each column's rows are a LibKa0s VirtualBand's entries, the bound rows its painted frames", function()
    withBigStatistics(function(W)
        local bands = W.Bands()
        assertTrue(#bands >= 1, "a band per column")
        local entries, painted = 0, {}
        for _, b in ipairs(bands) do
            assertEqual(type(b.Redraw), "function", "a VirtualBand")
            entries = entries + b:Count()
            for _, f in ipairs(b:Pool("row").active) do painted[f] = true end
        end
        assertEqual(entries, #W.Slots(), "every slot is an entry of its column's band")
        local n = 0
        for _, row in ipairs(W.Rows()) do
            n = n + 1
            assertTrue(painted[row], "a bound row is a frame its band painted")
            assertTrue(row.slot ~= nil and row.layY == row.slot.y, "drawn at its slot's place")
        end
        assertTrue(n > 0, "rows are bound")
        local lo, hi = bands[1]:Band()
        assertTrue(lo ~= nil and hi ~= nil and hi > lo, "a band, not every entry")
    end)
end)

-- ── F2: a big unfold reads SD.STEP_ROWS rows now and steps the rest ──────────────────────────────────

local function loadingSlots(W)
    local n = 0
    for _, s in ipairs(W.Slots()) do if s.r.entry and s.r.entry.loading then n = n + 1 end end
    return n
end

test("perf F2: Expand all over 1000 rows reads a step's rows at once and the rest a step a frame", function()
    withBigStatistics(function(W, spy)
        local store = NS.Tree.Store("statistics")
        for c = 1, 40 do store[tostring(1000 + c)] = true end
        SD:Reset()
        W.Refresh(true)
        M.__fireTimers()
        local before = spy.calls.GetStatistic or 0
        local toggle = W.Frame().toggleAllButton
        toggle:GetScript("OnClick")(toggle, "LeftButton")
        local read = (spy.calls.GetStatistic or 0) - before
        assertTrue(read >= SD.STEP_ROWS and read < SD.STEP_ROWS + 25, "one step's rows read in the click: " .. read)
        local queued = #SD:Pending()
        assertEqual(queued, 30, "the other 30 categories wait")
        assertEqual(loadingSlots(W), 30, "each waiting category shows one loading row")
        local frames = 0
        repeat M.__fireTimers(); frames = frames + 1 until #SD:Pending() == 0 or frames > 10
        assertEqual(frames, 3, "three steps of 250 rows")
        M.__fireTimers()   -- the one repaint after the last step
        assertEqual(loadingSlots(W), 0, "no loading row once every category is read")
        assertTrue(#W.Slots() >= 1040, "every row laid out: " .. #W.Slots())
    end)
end)

test("perf F2: a loading row is never pinnable, and a reset drops the queue", function()
    withBigStatistics(function(W)
        local store = NS.Tree.Store("statistics")
        for c = 1, 40 do store[tostring(1000 + c)] = true end
        SD:Reset()
        W.Refresh(true)
        local toggle = W.Frame().toggleAllButton
        toggle:GetScript("OnClick")(toggle, "LeftButton")
        local loading
        for _, s in ipairs(W.Slots()) do if s.r.entry.loading then loading = s.r.entry break end end
        assertTrue(loading ~= nil, "a loading row is laid")
        assertEqual(NS.Tree.Kind(SD.KIND).pinnable(loading), false)
        SD:Reset()
        assertEqual(#SD:Pending(), 0, "the reset dropped the queue")
        M.__fireTimers()
    end)
end)

-- ── F3: a fold or a collapse re-lays only the window holding it ───────────────────────────────────────

local function withSixSampleWindows(fn)
    NS.State.testMode = true
    NS.Preview.Apply(true)
    local renders, saved = {}, {}
    local ok, err = pcall(function()
        for _, fid in ipairs(NS.FAMILY_ORDER) do
            local W = NS.Windows.Get(fid)
            W.Show()
            saved[fid] = W.Render
            renders[fid] = 0
            W.Render = function(...) renders[fid] = renders[fid] + 1 return saved[fid](...) end
        end
        M.__fireTimers()
        fn(renders)
    end)
    for fid, f in pairs(saved) do NS.Windows.Get(fid).Render = f end
    NS.Windows.HideAll()
    NS.Preview.Apply(false)
    NS.State.testMode = false
    M.__fireTimers()
    if not ok then error(err, 0) end
end

local function rendered(renders)
    local out = {}
    for _, fid in ipairs(NS.FAMILY_ORDER) do if renders[fid] > 0 then out[#out + 1] = fid end end
    for fid in pairs(renders) do renders[fid] = 0 end
    return table.concat(out, ",")
end

test("perf F3: a tree fold, a block collapse and a window's Expand all re-lay only that window", function()
    withSixSampleWindows(function(renders)
        local header
        for _, row in ipairs(NS.Windows.Get("reputations").Rows()) do
            if row.entry and row.entry.nodeKey ~= nil then header = header or row end
        end
        rendered(renders)
        NS.Tree.Toggle(header.family, header.entry.nodeKey)
        assertEqual(rendered(renders), "reputations", "a reputation fold")
        NS.Tree.Toggle(header.family, header.entry.nodeKey)
        rendered(renders)
        NS.Blocks:SetCollapsed("primary", true)
        assertEqual(rendered(renders), "professions", "a block collapse")
        NS.Blocks:SetCollapsed("primary", false)
        rendered(renders)
        local toggle = NS.Windows.Get("stats").Frame().toggleAllButton
        toggle:GetScript("OnClick")(toggle, "LeftButton")
        assertEqual(rendered(renders), "stats", "Collapse all, one bracket")
        toggle:GetScript("OnClick")(toggle, "LeftButton")
        rendered(renders)
    end)
end)

test("perf F3: an unscoped layout change (a dock, a skin write) still re-lays every shown window", function()
    withSixSampleWindows(function(renders)
        rendered(renders)
        NS.bus:SendMessage(NS.MSG.LAYOUT_CHANGED)
        assertEqual(rendered(renders), table.concat(NS.FAMILY_ORDER, ","))
    end)
end)

-- ── F4: a values-only change repaints only what it touches; a re-open lays nothing ────────────────────

test("perf F4: a tree family's update repaints only its window; a skill update still repaints all six", function()
    withSixSampleWindows(function(renders)
        rendered(renders)
        NS.bus:SendMessage(NS.MSG.STATISTICS_UPDATED)
        assertEqual(rendered(renders), "statistics")
        NS.bus:SendMessage(NS.MSG.REPS_UPDATED)
        assertEqual(rendered(renders), "reputations")
        NS.bus:SendMessage(NS.MSG.SKILLS_UPDATED)
        assertEqual(rendered(renders), table.concat(NS.FAMILY_ORDER, ","), "the summary strip reads the skills")
    end)
end)

test("perf F4: a re-open with nothing changed lays no row; a layout change while hidden lays them again", function()
    withSixSampleWindows(function()
        local W = NS.Windows.Get("stats")
        -- A row laid is a row dressed: NS.Rows.Restyle, which an acquire and the VirtualBand's bind both run
        -- (LibKa0s#162: the band hands a pooled row back without an acquire).
        local acquire, n = NS.Rows.Restyle, 0
        NS.Rows.Restyle = function(...) n = n + 1 return acquire(...) end
        local ok, err = pcall(function()
            W.Hide()
            M.__fireTimers()
            W.Show()
            assertEqual(n, 0, "nothing changed: the rows are drawn in place")
            assertTrue(#W.Rows() > 0, "and still shown")
            W.Hide()
            NS.bus:SendMessage(NS.MSG.LAYOUT_CHANGED)   -- the five shown windows re-lay now
            n = 0
            W.Show()
            assertEqual(n, #W.Rows(), "a layout change while hidden: every bound row laid again")
        end)
        NS.Rows.Restyle = acquire
        if not ok then error(err, 0) end
    end)
end)

test("perf F4 review: a look write made while stood down is laid on the next open after the stand-up", function()
    -- red under: NS.StandUp's NS.MainWindow.Refresh() without `true` (NS.ApplyLook returns early while
    -- stood down, and W.Show no longer forces a full layout, so the rows keep the old height's slots).
    -- A fixed skill source, not test mode: test mode's own stand-down repaint re-lays and hides the gap.
    local function skill(key, name, rank)
        return { key = key, name = name, category = "primary", kind = NS.SkillCatalog[key] and NS.SkillCatalog[key].kind,
                 rank = rank, max = 150, tempPoints = 0, modifier = 0, learned = true }
    end
    local skills = { byKey = { tailoring = skill("tailoring", "Tailoring", 146),
                               skinning = skill("skinning", "Skinning", 122), mining = skill("mining", "Mining", 70) },
                     order = { primary = { "tailoring", "skinning", "mining" }, secondary = {}, weapon = {}, other = {} } }
    local stats = { base = {}, spell = {}, defense = {}, utility = {} }
    local savedSource, saved = NS.Blocks.source, NS.GetSetting("bars.rowHeight")
    local acquire, n = NS.Rows.Restyle, 0   -- a row laid is a row dressed (LibKa0s#162)
    local W = NS.Windows.Get("professions")
    NS.Blocks.source = function() return skills, stats end
    local ok, err = pcall(function()
        W.Show()
        M.__fireTimers()
        assertTrue(#W.Rows() >= 3, "the window shows the three rows: " .. #W.Rows())
        W.Hide()
        M.__fireTimers()
        NS.SetByPath("enabled", false)
        NS.SetByPath("bars.rowHeight", saved + 13)
        NS.SetByPath("enabled", true)
        M.__fireTimers()
        NS.Rows.Restyle = function(...) n = n + 1 return acquire(...) end
        W.Show()
        NS.Rows.Restyle = acquire
        assertEqual(n, #W.Rows(), "the stood-down row height write lays every bound row again")
        local rows = W.Rows()
        assertTrue(math.abs(rows[2].layY - rows[1].layY) >= saved + 13,
            "the rows are placed for the new height: " .. math.abs(rows[2].layY - rows[1].layY))
    end)
    NS.Rows.Restyle = acquire
    NS.Windows.HideAll()
    NS.Blocks.source = savedSource
    NS.SetByPath("bars.rowHeight", saved)
    M.__fireTimers()
    if not ok then error(err, 0) end
end)

-- ── F5: the Journal's Alts rows build the columns shown, and grow on a resize ─────────────────────────

test("perf F5: an Alts row builds a cell per column shown, not J.MAX_COLS, and a wider Journal grows them", function()
    local J = NS.Journal
    NS.State.testMode = true
    NS.Preview.Apply(true)
    local ok, err = pcall(function()
        J.Show()
        J.SelectTab("alts")
        local rows = J.Frame().altsPanel.pool.active
        assertTrue(#rows > 0, "the sample draws Alts rows")
        local shown = J.VisibleAltCols()
        assertTrue(shown < J.MAX_COLS, "fewer columns show than a row could hold: " .. shown)
        for _, row in ipairs(rows) do assertEqual(#row.cells, shown, "one cell a shown column") end
        J.Relayout(4000, J.MIN_H)
        J.Render()
        for _, row in ipairs(J.Frame().altsPanel.pool.active) do
            if row:IsShown() then assertEqual(#row.cells, J.MAX_COLS, "grown to the wider count") end
        end
    end)
    J.Relayout()   -- back to the frame's own size
    J.ClearFilters()
    J.SelectTab("log")
    J.Hide()
    NS.Preview.Apply(false)
    NS.State.testMode = false
    M.__fireTimers()
    if not ok then error(err, 0) end
end)

-- ── F6: test mode's surfaces come up over two frames ─────────────────────────────────────────────────

local function testOff()
    if NS.IsTestMode() then NS.ToggleTestMode() end
    M.__fireTimers()
    NS.Windows.HideAll()
    NS.Journal.Hide()
    M.__fireTimers()
end

test("perf F6: test mode on shows the window now, and the Journal and toasts in the next frame", function()
    testOff()
    local ok, err = pcall(function()
        NS.ToggleTestMode()
        assertTrue(NS.MainWindow.IsShown(), "the window in the toggle's frame")
        assertTrue(not NS.Journal.IsShown(), "not the Journal yet")
        assertTrue(not (NS.Alerts.toast:Frame() and NS.Alerts.toast:Frame():IsShown()), "nor the toasts")
        M.__fireTimers()
        assertTrue(NS.Journal.IsShown(), "the Journal in the next frame")
        assertTrue(NS.Alerts.toast:Frame():IsShown(), "and the toasts")
    end)
    testOff()
    if not ok then error(err, 0) end
end)

test("perf F6: test mode turned off before its second frame never shows the Journal", function()
    testOff()
    local ok, err = pcall(function()
        NS.ToggleTestMode()
        NS.ToggleTestMode()
        M.__fireTimers()
        assertTrue(not NS.Journal.IsShown(), "the second frame did nothing")
        assertTrue(not NS.MainWindow.IsShown(), "and the window test mode opened is down")
    end)
    testOff()
    if not ok then error(err, 0) end
end)

-- ── F7: every window's open, the Journal's open and tab switch are timed ─────────────────────────────

local function timing(label)
    for _, t in ipairs(NS.DebugLog:Timings()) do if t.label == label then return t end end
    return nil
end

test("perf F7: a window's show, the Journal's show and its tab switch each count under their open timer", function()
    local W, J = NS.Windows.Get("currencies"), NS.Journal
    local before = timing("currencies window")
    local n0 = before and before.count or 0
    W.Show()
    W.Hide()
    W.Show()
    W.Hide()
    assertEqual(timing("currencies window").count, n0 + 2, "two shows, two timed opens")
    local j0 = timing("journal") and timing("journal").count or 0
    local t0 = timing("journal tab") and timing("journal tab").count or 0
    J.Show()
    J.SelectTab("alts")
    J.SelectTab("log")
    J.Hide()
    assertEqual(timing("journal").count, j0 + 1)
    assertEqual(timing("journal tab").count, t0 + 2)
    M.__fireTimers()
end)

test("perf F7: with logging on, a timed open writes one TIMING line naming it; diagnostics list the counts", function()
    local D = NS.DebugLog
    local was = NS.State.debug
    D:SetEnabled(true)
    local ok, err = pcall(function()
        local n = #D.buffer
        NS.Windows.Get("skills").Show()
        local found
        for i = n + 1, #D.buffer do
            if tostring(D.buffer[i]):find("skills window", 1, true) then found = D.buffer[i] end
        end
        assertTrue(found ~= nil, "a TIMING line for the skills window")
        local names = {}
        for _, sec in ipairs(NS.Diagnostics.Sections()) do names[#names + 1] = sec[1] end
        assertEqual(names[#names], "timing", "the diagnostics end with the timing section")
    end)
    NS.Windows.Get("skills").Hide()
    D:SetEnabled(was)
    M.__fireTimers()
    if not ok then error(err, 0) end
end)

-- ── F8: the Journal's Log re-filters only when the range, the filters or the log moved ──────────────

test("perf F8: SL:ETAs answers, in one walk, what SL:ETA answers key by key", function()
    local entries = {}
    local t0 = 1000000
    local model = { a = { rank = 50, max = 75 }, b = { rank = 10, max = 10 }, c = { rank = 1, max = 300 } }
    local function add(t, key, old, new, kind) entries[#entries + 1] = { t = t, key = key, old = old, new = new, kind = kind } end
    add(t0, "a", 40, 41); add(t0 + 60, "a", 41, 43); add(t0 + 90, "b", 9, 10); add(t0 + 120, "b", 9, 10)
    add(t0 + 150, "c", 1, 1); add(t0 + 200, "a", 43, 50); add(t0 + 210, 77, 5, 9, "reputation")
    local log = NS.SessionLog.View(entries, t0, function(k) return model[k] end)
    local keys = { a = true, b = true, c = true, z = true }
    local all = log:ETAs(keys, t0)
    for k in pairs(keys) do assertEqual(all[k], log:ETA(k, t0), "the same ETA for " .. k) end
end)

test("perf F8: a wheel tick re-filters nothing and redraws no side card; a filter or a new entry does", function()
    local J, JF = NS.Journal, NS.JournalFilters
    NS.State.testMode = true
    NS.Preview.Apply(true)
    local apply, eta = JF.Apply, J.EtaRows
    local applied, etas = 0, 0
    JF.Apply = function(...) applied = applied + 1 return apply(...) end
    J.EtaRows = function(...) etas = etas + 1 return eta(...) end
    local ok, err = pcall(function()
        J.Show()
        J.SelectTab("log")
        applied, etas = 0, 0
        local p = J.Frame().logPanel
        p:GetScript("OnMouseWheel")(p, -1)
        p:GetScript("OnMouseWheel")(p, 1)
        assertEqual(applied, 0, "a wheel tick: no filter pass")
        assertEqual(etas, 0, "and no side card redrawn")
        JF.Set("kind", "skill")
        J.Render()
        assertEqual(applied, 1, "a filter change: one filter pass")
        assertEqual(etas, 1, "and the side cards again")
    end)
    JF.Apply, J.EtaRows = apply, eta
    J.ClearFilters()
    J.Hide()
    NS.Preview.Apply(false)
    NS.State.testMode = false
    M.__fireTimers()
    if not ok then error(err, 0) end
end)

-- ── F9: the LDB panel binds only the rows its view reaches ──────────────────────────────────────────

test("perf F9: the LDB panel over 1000 rows binds only the rows in view, and a scroll binds the new view's", function()
    withBigStatistics(function()
        local B, P = NS.Broker, NS.BrokerPanel
        local tipNodes = B.TipNodeStore("statistics")
        for c = 1, 40 do tipNodes[tostring(1000 + c)] = false end
        local ok, err = pcall(function()
            B.OnEnter(M.UIParent, "statistics")
            assertEqual(B.Tip(), P.Frame(), "the panel style")
            local slots = P.Slots()
            assertTrue(#slots >= 1000, "every row has its place: " .. #slots)
            local bound = #P.Rows()
            assertTrue(bound > 0 and bound <= 60, "about one view and a half bound, not all: " .. bound)
            for _, row in ipairs(P.Rows()) do
                assertEqual(row.baseH, row.slot.h, "a bound row as tall as its slot (no hint on a statistic)")
                assertEqual(row.openFrom, "none", "dressed as the panel's (no click hint)")
            end
            local first = P.Rows()[1]
            P.SetScroll(40)
            assertEqual(P.Rows()[1], first, "a wheel tick inside the band binds nothing new")
            local _, most = P.Scroll()
            P.SetScroll(most)
            local last = false
            for _, row in ipairs(P.Rows()) do last = last or row.slot == slots[#slots] end
            assertTrue(last, "scrolled to the end, the last row is bound")
            assertTrue(#P.Rows() <= 60, "and still only the view's rows")
        end)
        B.HideTooltip()
        for k in pairs(tipNodes) do tipNodes[k] = nil end
        if not ok then error(err, 0) end
    end)
end)
