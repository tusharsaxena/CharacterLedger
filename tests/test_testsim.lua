-- tests/test_testsim.lua — the 2026-12-09 test and sim mode re-look (docs/test-sim/2026-12-09/): each case pins
-- one fix of its 03_FIX_LIST.md by ID, with the change that turns it red. Test mode's lifetime (preview-mode:
-- ended by its own switch, by combat or by Reset all settings), the step panel pinned while a session runs,
-- the markers on every window and HUD display that draws sample or simulated data, the sample's Forever
-- content and the trip's steps. The `testsim 12-14` cases at the end pin the 2026-12-14 re-look
-- (docs/test-sim/2026-12-14/) of the 2026-12-13 batch: no live specialization in a session (TS-1), the sample alts'
-- specializations and weapon skills (TS-2, TS-4) and the held state word `/cl test specs` (TS-3).
-- The `testsim 12-16` cases pin the 2026-12-16 re-look (docs/test-sim/2026-12-16/) before the release: the tree
-- tooltips' session line on the sample's log (TS-1), the weapon table's crit row on the sample's crit (TS-2) and
-- the Warrior alt's stats (TS-3) and Bloodsail Buccaneers at war (TS-4).
-- The `testsim 12-31` cases pin the 2026-12-31 re-look (docs/test-sim/2026-12-31/): the trip's level-up (TS-1),
-- trained weapon skill (TS-2) and statistic (TS-3), and the alert toasts' own settings on sample and simulated
-- toasts (TS-4). The `testsim 12-31b` case pins that day's second run (docs/test-sim/2026-12-31-2/): the Rogue alt.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local H = NS.SimHost

local function stopAll()
    if NS.Sim:IsActive() then NS.Sim:Stop("stop") end
    NS.Sim:HidePanel()
    if NS.IsTestMode() then NS.ToggleTestMode() end
    M.__fireTimers()
end

local function start()
    local ok = NS.Sim:Start({ scenario = H.SCENARIO })
    M.__fireTimers()
    return ok
end

--- Reset all settings, then close the first-run skin picker it re-arms (its preview is test mode).
local function resetAll()
    NS.Helpers.RestoreAllDefaults()
    NS.db.profile.skin.pickerSeen = true
    NS.HideSkinPicker()
    M.__fireTimers()
end

-- ── TS-1: Reset all settings ends test mode, and a session ───────────────────────────────────────

-- red under: the composed Test mode row without `default = false` (NS.ApplyDefault skips it): LibKa0s
-- OptionsComposeMaster minor 1, which the addon patched in settings/General.lua until v1.130.0's minor 2
test("testsim TS-1: Reset all settings ends test mode (options-ui-§15)", function()
    stopAll()
    assertTrue(NS.ToggleTestMode(), "test mode on")
    resetAll()
    assertFalse(NS.IsTestMode(), "Reset all settings ended test mode")
    assertFalse(NS.Preview.IsOn(), "the sample is gone")
    stopAll()
end)

-- red under: the Sim mode row losing its `default = false` (pinned: green before the fix)
test("testsim TS-1: Reset all settings stops a session and hides the step panel", function()
    stopAll()
    start()
    assertTrue(NS.Sim:IsActive(), "a session runs")
    resetAll()
    assertFalse(NS.Sim:IsActive(), "the session stopped")
    assertFalse(NS.Sim:IsPanelShown(), "the panel hid")
    stopAll()
end)

-- ── TS-6: the step panel stays for the whole session ─────────────────────────────────────────────

-- red under: `close = false` dropped from the descriptor's panel (modules/Simulator.lua). The library draws
-- no close mark and keeps the frame off UISpecialFrames under it (SimPanel minor 12, SimPanelRender minor 5,
-- its own suite); the mock keeps no frame by name, so the case pins what the host hands it.
test("testsim TS-6: the step panel is pinned, with no close mark (preview-mode, the simulator's marker)", function()
    stopAll()
    assertEqual(H.Descriptor().panel.close, false, "the descriptor pins the panel")
    NS.Slash:OnSlash("sim start " .. H.SCENARIO)
    assertTrue(NS.Sim:IsActive(), "a session runs")
    assertTrue(NS.Sim:IsPanelShown(), "the panel shows while it runs")
    stopAll()
end)

-- ── TS-2: a detached and a merged window carry the test and sim strips ───────────────────────────

local D, G = NS.Detached, NS.Groups
local Widgets = M.LibStub("LibKa0s-Widgets-1.0")

--- Record the points production sets on `region` while `fn` runs (the kit keeps a frame's points only on a
--- texture): { [point] = { rel, relPoint, x, y } }.
local function pointsDuring(region, fn)
    local got = {}
    rawset(region, "SetPoint", function(_, point, rel, relPoint, x, y)
        got[point] = { rel = rel, relPoint = relPoint, x = x, y = y }
    end)
    local ok, err = pcall(fn)
    rawset(region, "SetPoint", nil)
    if not ok then error(err, 0) end
    return got
end

local function assertDockedUnder(strip, bar, what)
    assertTrue(strip ~= nil and type(strip.Place) == "function", what .. ": a strip docked by the library")
    local pts = pointsDuring(strip, function() strip:Place() end)
    assertTrue(pts.TOPLEFT and pts.TOPLEFT.rel == bar and pts.TOPLEFT.relPoint == "BOTTOMLEFT", what .. ": under the bar")
    assertTrue(pts.TOPRIGHT and pts.TOPRIGHT.rel == bar and pts.TOPRIGHT.relPoint == "BOTTOMRIGHT", what .. ": full width")
end

--- `ids` detached (and nothing merged) while `fn(layout)` runs; every block docked again after.
local function withDetached(ids, fn)
    local layout = NS.db.profile.layout
    for _, id in ipairs(ids) do layout.blocks[id].docked = false end
    layout.groups = {}
    D.Refresh()
    local ok, err = pcall(fn, layout)
    layout.groups = {}
    for _, id in ipairs(ids) do layout.blocks[id].docked, layout.blocks[id].point = true, false end
    stopAll()
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

-- red under: modules/Detached.lua building no NS.Chrome.ModeStrips (no f.strip, no f.simStrip)
test("testsim TS-2: a detached window shows the test strip under its top area, one marker at a time", function()
    stopAll()
    withDetached({ "primary" }, function()
        NS.ToggleTestMode()
        local f = D.Frame("primary")
        assertTrue(f ~= nil and f:IsShown(), "the detached window shows")
        assertTrue(f.strip ~= nil and f.strip:IsShown(), "the amber strip")
        assertTrue(f.simStrip ~= nil and not f.simStrip:IsShown(), "no cyan strip in test mode")
        assertDockedUnder(f.strip, f.stripBar, "detached test strip")
        assertDockedUnder(f.simStrip, f.stripBar, "detached sim strip")
        NS.ToggleTestMode()
        assertFalse(f.strip:IsShown(), "the strip goes with test mode")
    end)
end)

-- red under: Groups' build without NS.Chrome.ModeStrips
test("testsim TS-2: a merged window shows the test strip under its band", function()
    stopAll()
    withDetached({ "primary", "secondary" }, function()
        local gid = G.Merge("secondary", "primary", "bottom")
        NS.ToggleTestMode()
        local f = G.Frame(gid)
        assertTrue(f ~= nil and f:IsShown(), "the merged window shows")
        assertTrue(f.strip ~= nil and f.strip:IsShown(), "the amber strip")
        assertDockedUnder(f.strip, f.band, "merged test strip")
        NS.ToggleTestMode()
        assertFalse(f.strip:IsShown(), "the strip goes with test mode")
    end)
end)

-- red under: the strip docked on the skin's band (NS.Skin.Band), or the body not moved by its offset
test("testsim TS-2: the strip sits under the band and the rows start under both", function()
    stopAll()
    withDetached({ "primary" }, function()
        NS.ToggleTestMode()
        local f = D.Frame("primary")
        f.strip:__setGeom(0, Widgets.TEST_STRIP.HEIGHT)
        assertTrue(f.title:IsShown(), "the band's title shows (TB-CL: always)")
        assertTrue(f.strip:IsShown(), "the strip shows")
        local pts = pointsDuring(f.body, function() D.Render("primary") end)
        assertEqual(pts.TOPLEFT and pts.TOPLEFT.y, -(D.TitleHeight(f) + Widgets.TEST_STRIP.HEIGHT),
            "the rows start under the band and the strip")
        NS.ToggleTestMode()
    end)
end)

-- red under: the Sim listener not repainting the detached windows, or PaintModeStrips ignoring the session
test("testsim TS-2: a session shows the sim strip on a detached and a merged window, and the stop clears it", function()
    stopAll()
    withDetached({ "primary", "secondary", "weapon" }, function()
        local gid = G.Merge("secondary", "primary", "bottom")
        start()
        local f, g = D.Frame("weapon"), G.Frame(gid)
        assertTrue(f.simStrip:IsShown() and not f.strip:IsShown(), "the detached window's cyan strip")
        assertTrue(g.simStrip:IsShown() and not g.strip:IsShown(), "the merged window's cyan strip")
        NS.Sim:Stop("stop")
        M.__fireTimers()
        assertFalse(f.simStrip:IsShown() or g.simStrip:IsShown(), "both go with the session")
    end)
end)

-- ── TS-3, TS-4, TS-19: the Journal, the Main window style tooltip and the Classic tooltip mark a session ──

-- red under: the Journal building only the test strip (no frame.simStrip), or the listener not repainting it
test("testsim TS-3: the Journal shows the sim strip while a session runs, the tabs under it", function()
    stopAll()
    local J = NS.Journal
    J.Show()
    local f = J.Frame()
    local ok, err = pcall(function()
        assertTrue(f.simStrip ~= nil, "the Journal builds a sim strip")
        assertDockedUnder(f.simStrip, f.titleBar, "journal sim strip")
        f.simStrip:__setGeom(0, Widgets.TEST_STRIP.HEIGHT)
        local pts = pointsDuring(f.tabs.log, function() start() end)
        assertTrue(f.simStrip:IsShown() and not f.strip:IsShown(), "the cyan strip, one marker")
        assertEqual(pts.TOPLEFT and pts.TOPLEFT.y, -(NS.Chrome.TITLE_BOTTOM + 2 + Widgets.TEST_STRIP.HEIGHT),
            "the tabs sit under the strip")
        NS.Sim:Stop("stop")
        M.__fireTimers()
        assertFalse(f.simStrip:IsShown(), "it goes with the session")
    end)
    J.Hide()
    stopAll()
    if not ok then error(err, 0) end
end)

-- red under: modules/BrokerPanel.lua building only the test strip
test("testsim TS-4: the Main window style tooltip shows the sim strip, which takes no mouse", function()
    stopAll()
    local p = NS.db.profile.tooltips.ldb
    local saved = p.style
    p.style = "window"
    local ok, err = pcall(function()
        local f = NS.BrokerPanel.Frame()
        assertTrue(f.simStrip ~= nil, "the tooltip builds a sim strip")
        assertDockedUnder(f.simStrip, f.titleBar, "tooltip sim strip")
        start()
        NS.Broker.OnEnter(M.UIParent)
        assertTrue(f.simStrip:IsShown() and not f.strip:IsShown(), "the cyan strip while a session runs")
        assertTrue(f.simStrip:GetScript("OnMouseUp") == nil, "it takes no click (no menu wired)")
        NS.Broker.HideTooltip()
        f:__fire("OnHide")
    end)
    NS.Broker.HideTooltip()
    p.style = saved
    stopAll()
    if not ok then error(err, 0) end
end)

-- red under: B.AddTestModeLine answering only test mode
test("testsim TS-19: the Classic tooltip carries the simulation line while a session runs", function()
    stopAll()
    local lines = {}
    local tip = { AddLine = function(_, text) lines[#lines + 1] = text end }
    assertFalse(NS.Broker.AddTestModeLine(tip), "no line outside either mode")
    start()
    assertTrue(NS.Broker.AddTestModeLine(tip), "a line during a session")
    assertTrue((lines[1] or ""):find(NS.L["Simulation: a sample character plays scripted events."], 1, true) ~= nil,
        "the sim strip's words: " .. tostring(lines[1]))
    stopAll()
end)

-- ── TS-5: the test toasts carry the tag, the sample arrow the HUD strip ──────────────────────────

--- Assert `strip` sits on HUD display `target`'s top edge, outside it, full width (the library's hud dock).
local function assertOnTopEdge(strip, target, what)
    assertTrue(strip ~= nil and type(strip.Place) == "function", what .. ": a strip docked by the library")
    local pts = pointsDuring(strip, function() strip:Place() end)
    local bl = pts.BOTTOMLEFT or pts.TOPLEFT
    assertTrue(bl ~= nil and bl.rel == target, what .. ": anchored to the display")
    assertTrue(pts.BOTTOMLEFT ~= nil and pts.BOTTOMLEFT.relPoint == "TOPLEFT", what .. ": on its top edge, outside")
end

-- The toasts carry the mode's tag in their own text, never a strip (preview-mode, the toast and call-out
-- bullet, standard v2.129.0; LibKa0s v1.130.0's Toast note, G-16): the stack's head changes as toasts come
-- and go, so a strip docked on it lands on the wrong toast.

--- The tag a toast's title line leads with: the word in its color, then " · ".
local function tagged(title, word)
    return type(title) == "string" and title:find("^|c%x%x%x%x%x%x%x%x" .. word .. "|r \194\183 ") ~= nil
end

-- red under: A.ShowTestToasts docking a strip on the stack's head (the old NS.Chrome.HudStrip), or a test toast's
-- title with no tag
test("testsim TS-5: each test toast's title leads with the TEST tag, and the stack carries no strip", function()
    stopAll()
    local A, W = NS.Alerts, NS.Widgets
    -- Every strip the Widgets maker is asked for while test mode starts, by its target.
    local targets = {}
    local realStrip = W.TestStrip
    rawset(W, "TestStrip", function(parent, opts)
        targets[#targets + 1] = type(opts) == "table" and opts.target or parent
        return realStrip(parent, opts)
    end)
    local ok, err = pcall(function()
        NS.ToggleTestMode()
        M.__fireTimers()   -- its second frame: the Journal, toasts and arrow (F6)
        local head = A.toast:Frame()
        assertTrue(head ~= nil and head:IsShown(), "the test toasts show")
        local frames = {}
        for _, t in ipairs(A.TestToasts()) do
            local f = A.toast:FrameFor(t.key)
            assertTrue(f ~= nil, t.key .. " is up")
            frames[f] = true
            assertTrue(tagged(f.clTitle:GetText(), NS.L["TEST"]), t.key .. ": TEST leads the title: " .. tostring(f.clTitle:GetText()))
        end
        for _, target in ipairs(targets) do
            assertFalse(frames[target] == true, "no strip asked for on a toast")
        end
    end)
    rawset(W, "TestStrip", realStrip)
    stopAll()
    if not ok then error(err, 0) end
end)

-- red under: A.Build tagging by test mode rather than by the toast (a real toast shown during test mode tagged)
test("testsim TS-5: a real toast shown while test mode is on carries no tag", function()
    stopAll()
    NS.ToggleTestMode()
    local A = NS.Alerts
    local ok, err = pcall(function()
        assertTrue(NS.IsTestMode(), "test mode on")
        -- Drawn by the toast's own builder on a frame of its own: test mode's sticky stack is full.
        local f = M.CreateFrame("Frame", nil, M.UIParent)
        A.Build(f, A.SkillUpPayload({ { key = "bows", name = "Bows", rank = 81, max = 110, category = "weapon" } }))
        local title = f.clTitle and f.clTitle:GetText()
        assertTrue(type(title) == "string" and title:find("Bows", 1, true) ~= nil, "the real toast drew: " .. tostring(title))
        assertFalse(tagged(title, NS.L["TEST"]), "no TEST tag: " .. tostring(title))
        assertTrue(title:find(NS.L["TEST"], 1, true) == nil, "no TEST anywhere in it")
    end)
    stopAll()
    if not ok then error(err, 0) end
end)

-- red under: A.Build drawing a simulated toast (the sim's Cooking cap, or any toast while a session runs) untagged
test("testsim TS-5: a toast drawn while a simulation runs leads its title with the SIM tag", function()
    stopAll()
    start()
    local A = NS.Alerts
    local ok, err = pcall(function()
        assertTrue(NS.Sim:IsActive(), "a session runs")
        A.toast:Show(A.SkillUpPayload({ { key = "bows", name = "Bows", rank = 81, max = 110, category = "weapon" } }),
            { key = "sim:skillup" })
        local f = A.toast:FrameFor("sim:skillup")
        assertTrue(f ~= nil, "the toast is up")
        assertTrue(tagged(f.clTitle:GetText(), NS.L["SIM"]), "SIM leads the title: " .. tostring(f.clTitle:GetText()))
        A.toast:Remove("sim:skillup")
    end)
    stopAll()
    if not ok then error(err, 0) end
end)

-- The arrow's strip is the library's (WaypointArrow minor 4, `sampleStrip`, LibKa0s v1.130.0; G-20): it shows
-- with the sample and hides with it, on Suspend and when a real target takes the frame, so the host draws none.
-- red under: no `sampleStrip` in the descriptor (no strip), or the host's own strip kept beside it (two strips)
test("testsim TS-5: the sample waypoint arrow carries the amber strip on its top edge, and loses it after", function()
    stopAll()
    local W = NS.Widgets
    local realStrip, onArrow = W.TestStrip, 0
    local ok, err = pcall(function()
        local WA = NS.WaypointArrow
        local inst = WA.Instance and WA.Instance()
        assertTrue(inst ~= nil, "the arrow instance")
        rawset(W, "TestStrip", function(parent, opts)
            if parent == inst:Frame() or (type(opts) == "table" and opts.target == inst:Frame()) then
                onArrow = onArrow + 1
            end
            return realStrip(parent, opts)
        end)
        NS.ToggleTestMode()
        M.__fireTimers()   -- its second frame: the Journal, toasts and arrow (F6)
        assertTrue(inst:SampleShown(), "the sample arrow shows")
        local strip = inst:SampleStrip()
        assertTrue(strip ~= nil and strip:IsShown(), "the arrow's own strip shows")
        assertEqual(strip.text:GetText(), NS.L["Test mode: everything shown is sample data."], "the addon's test-strip line")
        assertTrue(onArrow <= 1, "one strip on the arrow, never a second")
        assertOnTopEdge(strip, inst:Frame(), "arrow strip")
        NS.ToggleTestMode()
        assertFalse(strip:IsShown(), "it goes with test mode")
    end)
    rawset(W, "TestStrip", realStrip)
    stopAll()
    if not ok then error(err, 0) end
end)

-- ── TS-7, TS-8: the sample names Forever's own content ───────────────────────────────────────────

-- Read from WoW Forever's DB2 at 1.60.1.71139 (wago.tools, `Achievement`, `Achievement_Category`, `Faction` and
-- `CurrencyTypes`) for docs/test-sim/2026-12-09/, and again at 1.60.1.71619 for docs/test-sim/2026-12-31/, unchanged: each statistic's category, each faction id the sample may name,
-- each currency's cap. An id the client lacks would draw a row the Statistics or Reputation tab cannot show.
local FOREVER_STAT_CATEGORY = { [64222] = 130, [1149] = 130, [328] = 140, [329] = 140, [346] = 145, [344] = 145,
                                [193] = 141, [1197] = 128, [60] = 122 }
local FOREVER_FACTIONS = { [469] = true, [47] = true, [72] = true, [54] = true, [69] = true, [169] = true, [21] = true,
                           [369] = true, [470] = true, [909] = true, [87] = true }
local FOREVER_CURRENCY_MAX = { [1792] = 25000, [515] = 0, [3469] = 165 }

local function fixture() return NS.Preview_Forever end

-- red under: Honor Points as 1901 (no such currency on Forever), its 75,000 cap or a weekly cap Forever lacks
test("testsim TS-7: Honor Points is Forever's 1792, cap 25,000, no weekly cap, everywhere the sample names it", function()
    local honor
    for _, r in ipairs(NS.Preview.CurrencyRows()) do
        if not r.isHeader then
            assertTrue(FOREVER_CURRENCY_MAX[r.currencyID] ~= nil, "a Forever currency: " .. tostring(r.currencyID))
            assertEqual(r.maxQuantity, FOREVER_CURRENCY_MAX[r.currencyID], r.name .. "'s cap")
            assertFalse(r.canEarnPerWeek, r.name .. ": Forever has no weekly cap")
            if r.name == "Honor Points" then honor = r end
        end
    end
    assertTrue(honor ~= nil and honor.currencyID == 1792, "Honor Points is 1792")
    for _, e in ipairs(fixture().log) do
        if e.currency then assertTrue(FOREVER_CURRENCY_MAX[e.id] ~= nil, "the Log's " .. e.currency) end
    end
    assertEqual(fixture().treePins.currencies, "1792", "the tree feed's pin")
    assertEqual(H.CURRENCY_STEP.currency, 1792, "the trip's currency step")
end)

-- red under: the invented *Other* header (1169), or a statistic id under a category Forever does not give it
test("testsim TS-8: every sample statistic and faction is Forever's own, under Forever's category", function()
    for _, c in ipairs(fixture().statistics) do
        for _, r in ipairs(c.rows) do
            assertEqual(FOREVER_STAT_CATEGORY[r.statID], c.id, r.name .. " (" .. r.statID .. ") sits under its category")
        end
    end
    for _, r in ipairs(NS.Preview.FactionRows()) do
        assertTrue(FOREVER_FACTIONS[r.factionID] == true, "a Forever faction: " .. tostring(r.name))
        assertTrue(r.name ~= "Other", "no invented Other header")
    end
    local key = fixture().treePins.statistics
    local cat, stat = key:match("^(%d+):(%d+)$")
    assertEqual(FOREVER_STAT_CATEGORY[tonumber(stat)], tonumber(cat), "the tree feed's statistic pin")
end)

-- ── TS-10 to TS-14, TS-20, TS-21: the states the sample was missing ──────────────────────────────

local function withTest(fn)
    stopAll()
    NS.ToggleTestMode()
    M.__fireTimers()   -- its second frame: the Journal, toasts and arrow (F6)
    local ok, err = pcall(fn)
    stopAll()
    if not ok then error(err, 0) end
end

-- red under: no sample skill at its cap (First Aid back at 121/150)
test("testsim TS-10: the secondary block's At cap filter lists First Aid at 150/150", function()
    local s = NS.db.profile.layout.blocks.secondary
    local saved = s.filter
    withTest(function()
        local e = NS.Preview.Skill("firstAid")
        assertEqual(e.rank, 150) assertEqual(e.max, 150)
        s.filter = "atCap"
        local keys = {}
        for _, r in ipairs(NS.Blocks.Entries("secondary")) do keys[#keys + 1] = r.entry.key end
        assertEqual(table.concat(keys, ","), "firstAid", "the filter draws the capped row")
    end)
    s.filter = saved
end)

-- red under: every sample bonus built `temp` (modules/Preview.lua's candidates)
test("testsim TS-11: the sample carries a permanent item bonus on Skinning", function()
    withTest(function()
        local b = NS.Bonuses:Breakdown("skinning")
        assertEqual(b.total, 5)
        local src = b.sources[1]
        assertTrue(src ~= nil and src.kind == "perm" and src.source == "item", "a permanent item source")
        assertEqual(src.label, "Enchant Gloves - Skinning")
        assertEqual(src.amount, 5)
    end)
end)

-- red under: reputations only between Neutral and Revered, and no header with its own bar
test("testsim TS-12: the sample's standings reach Hostile and Exalted, and a header carries its own bar", function()
    local m = NS.RepData.Build(NS.Preview.FactionRows())
    local low, exalted = false, false
    for _, e in ipairs(m.order) do
        if not e.header and e.reaction and e.reaction < 4 then low = true end
        if e.reaction == 8 then exalted = true end
    end
    assertTrue(low, "a standing below Neutral")
    assertTrue(exalted, "an Exalted standing")
    local cartel = m.byKey["169"]
    assertTrue(cartel ~= nil and cartel.header and cartel.hasBar, "Steamwheedle Cartel's header draws its own bar")
end)

-- red under: no sample currency at its cap
test("testsim TS-13: a sample currency sits at its cap", function()
    local cur = NS.CurrencyData.Build(NS.Preview.CurrencyRows())
    local e = cur.byKey["3469"]
    assertTrue(e ~= nil and e.hasBar, "Tarnished Undermine Real has a cap")
    assertEqual(NS.CurrencyData.ValueText(e), "165 / 165")
end)

-- red under: one pin per feed (Preview's samplePins)
test("testsim TS-14: the Professions feed draws three sample pins, the first still Fishing", function()
    withTest(function()
        local list = NS.Pins.List("professions")
        assertEqual(table.concat(list, ","), "fishing,leatherworking,skinning")
        assertTrue(NS.Broker.FeedText("professions"):find("^Fishing") ~= nil, NS.Broker.FeedText("professions"))
    end)
end)

-- red under: every sample Log row inside the last two hours
test("testsim TS-20: the Log's ranges draw different rows (entries days old)", function()
    withTest(function()
        local log, now = NS.Preview.Log(), M.time()
        local day, week, month = #log:Since(now - 86400), #log:Since(now - 7 * 86400), #log:Since(now - 30 * 86400)
        assertTrue(day < week and week < month, ("1d %d, 7d %d, 30d %d"):format(day, week, month))
        assertEqual((log:Gains()), 14, "the session's gains count none of them")
    end)
end)

-- red under: A.TestToasts answering three toasts with the currency cap alert on
test("testsim TS-21: with the currency cap alert on, test mode shows the currency cap toast too", function()
    local a = NS.db.profile.alerts
    local saved = a.currencyCap
    withTest(function()
        a.currencyCap = false
        assertEqual(#NS.Alerts.TestToasts(), 3, "off: the three")
        a.currencyCap = true
        local toasts = NS.Alerts.TestToasts()
        assertEqual(#toasts, 4, "on: a fourth")
        assertEqual(toasts[4].payload.kind, "currency")
        assertTrue(toasts[4].payload.title:find("165 / 165", 1, true) ~= nil, toasts[4].payload.title)
    end)
    a.currencyCap = saved
end)

-- ── TS-15, TS-17: the trip drives a cap, a standing crossed and a currency to its cap ─────────────

--- Start the trip and play every step, recording each toast key the alerts show; `fn(keys)` reads the end state
--- before the stop.
local function playTrip(fn)
    stopAll()
    local toast, keys = NS.Alerts.toast, {}
    local orig = toast.Show
    rawset(toast, "Show", function(self, p, o) keys[#keys + 1] = o and o.key or false return orig(self, p, o) end)
    local ok, err = pcall(function()
        start()
        for _ = 1, #NS.Sim:Steps() do
            NS.Sim:Step()
            M.__fireTimers()
        end
        fn(keys)
    end)
    rawset(toast, "Show", orig)   -- the instance carries its methods as its own fields
    stopAll()
    if not ok then error(err, 0) end
end

-- red under: the world's Cooking at the fixture's 133 and no cooking skill-up step
test("testsim TS-15: the trip takes Cooking to its cap, and the cap toast and its chat line arrive", function()
    local before = #M.__printed()
    playTrip(function(keys)
        local labels = {}
        for _, s in ipairs(NS.Sim:Steps()) do labels[#labels + 1] = H.StepLabel(s) end
        assertTrue(table.concat(labels, ";"):find("Skill-up: Cooking", 1, true) ~= nil, "a Cooking step")
        assertEqual(NS.SkillData:Get("cooking").rank, 150, "Cooking reached its cap")
        assertTrue(table.concat(keys, ","):find("cap:cooking:150", 1, true) ~= nil, "the cap toast: " .. table.concat(keys, ","))
        local said = {}
        for i = before + 1, #M.__printed() do said[#said + 1] = tostring(M.__printed()[i]) end
        assertTrue(table.concat(said, "\n"):find("Cooking", 1, true) ~= nil, "its chat line")
    end)
end)

-- red under: the reputation step capped at the next threshold (it never crosses), or no currency step to a cap
test("testsim TS-17: Stormwind crosses into Revered, and Tarnished Undermine Real reaches its cap", function()
    playTrip(function()
        local sw = NS.RepData:Get(72)
        assertEqual(sw.reaction, 7, "Stormwind is Revered")
        local crossed, capped = false, false
        for _, e in ipairs(NS.SessionLog:Since(nil)) do
            if e.kind == "reputation" and e.key == "72" and e.newReaction == 7 then crossed = true end
            if e.kind == "currency" and e.key == "3469" and e.new == 165 then capped = true end
        end
        assertTrue(crossed, "the Log's crossing row")
        assertTrue(capped, "the Log's currency row at the cap")
        assertEqual(NS.CurrencyData:Get(3469).quantity, 165, "the currency at its cap")
    end)
end)

-- ── TS-18: the strip's line names no data kind ───────────────────────────────────────────────────

-- red under: the strip saying "the skills shown" on the Reputations window, the Journal and the arrow
test("testsim TS-18: every test strip says its data is sample data without naming skills", function()
    withTest(function()
        local W = NS.Windows.Get("reputations")
        W.Show()
        local arrow = NS.WaypointArrow.Instance()
        local texts = { W.Frame().strip.text:GetText(), NS.Journal.Frame().strip.text:GetText(),
                        arrow:SampleStrip().text:GetText() }
        W.Hide()
        for _, t in ipairs(texts) do
            assertTrue(t:find("sample data", 1, true) ~= nil, "it says sample data: " .. t)
            assertTrue(t:find("skill", 1, true) == nil, "it names no skills: " .. t)
        end
    end)
end)

-- ── TS-16: the held state word `/cl test empty` ──────────────────────────────────────────────────

-- red under: the `test` verb ignoring its word (the sample draws), or Preview with no empty state
test("testsim TS-16: /cl test empty draws every surface's empty view through the same render path", function()
    stopAll()
    local ok, err = pcall(function()
        NS.Slash:OnSlash("test empty")
        assertTrue(NS.IsTestMode(), "test mode is on")
        assertEqual(NS.Preview.State(), "empty", "in the empty state")
        local _, _, models = NS.Blocks.Data()
        assertEqual(#models.reputations.order + #models.currencies.order + #models.statistics.order, 0, "no tree rows")
        for _, fid in ipairs({ "professions", "skills", "stats", "currencies", "reputations", "statistics" }) do
            local W = NS.Windows.Get(fid)
            W.Show()
            assertTrue(W.Frame().empty:IsShown(), fid .. ": the window draws its empty text")
            assertTrue(W.Frame().strip:IsShown(), fid .. ": and still says it is test mode")
            W.Hide()
        end
        assertEqual(#NS.Preview.Log():Entries(), 0, "an empty Log")
        assertEqual(#NS.Preview.Alts():List(), 0, "no characters recorded")
        assertEqual(#NS.Pins.List("professions"), 0, "nothing pinned")
        assertEqual(#NS.Alerts.TestToasts(), 0, "no toast to sample")
        NS.Slash:OnSlash("test")
        assertFalse(NS.IsTestMode(), "the bare verb turns it off")
        NS.Slash:OnSlash("test")
        assertEqual(NS.Preview.State(), "sample", "and on again draws the sample")
        assertTrue(#NS.Preview.Log():Entries() > 0, "the sample's Log")
        NS.Slash:OnSlash("test empty")
        assertTrue(NS.IsTestMode() and NS.Preview.State() == "empty", "the word switches a running test mode")
    end)
    stopAll()
    if not ok then error(err, 0) end
end)

-- red under: an unknown word turning test mode on
test("testsim TS-16: an unknown test word changes nothing and says which words there are", function()
    stopAll()
    local before = #M.__printed()
    NS.Slash:OnSlash("test bogus")
    assertFalse(NS.IsTestMode(), "nothing turned on")
    assertTrue(#M.__printed() > before, "a usage line")
    assertTrue(tostring(M.__printed()[#M.__printed()]):find("empty", 1, true) ~= nil, "it names the word")
    stopAll()
end)

-- red under: an unknown word answering false while test mode stays on (the "answers the new state" contract)
test("testsim TS-16: an unknown word while test mode is on leaves it on and answers true", function()
    stopAll()
    local ok, err = pcall(function()
        assertTrue(NS.ToggleTestMode() == true, "test mode on")
        assertTrue(NS.ToggleTestMode("bogus") == true, "the answer is the state: still on")
        assertTrue(NS.IsTestMode(), "and test mode is still on")
        assertEqual(NS.Preview.State(), "sample", "still the sample")
        assertTrue(NS.ToggleTestMode("bogus") == true and NS.ToggleTestMode() == false, "the bare toggle still turns it off")
        assertTrue(NS.ToggleTestMode("bogus") == false, "off: an unknown word answers false and turns nothing on")
    end)
    stopAll()
    if not ok then error(err, 0) end
end)

-- ── The 2026-12-14 re-look (docs/test-sim/2026-12-14/): the 2026-12-13 batch's features ────────────────

--- `fn` with the player's stored record holding `specs` and the spellbook answering `known` (spellID -> true).
local function withMySpecs(specs, known, fn)
    local key, chars = NS.Alts:Key(), NS.db.global.characters
    local savedRec, savedBook = chars[key], M.C_SpellBook
    chars[key] = { specs = specs }
    M.C_SpellBook = { IsSpellKnown = function(id) return known[id] == true end }
    local ok, err = pcall(fn)
    chars[key], M.C_SpellBook = savedRec, savedBook
    stopAll()
    if not ok then error(err, 0) end
end

local function tipText(lines)
    local out = {}
    for _, l in ipairs(lines) do   -- option B's table rows (R8-CL2) with both columns
        out[#out + 1] = (l.left or "") .. " | " .. (l.cols and (l.cols[1] .. " | " .. l.cols[2]) or l.right or "")
    end
    return table.concat(out, "\n")
end

-- red under: S.Mine reading the stored record in a session (modules/Specs.lua), or the world answering no
-- SpellKnown (modules/Simulator.lua's providers)
test("testsim 12-14 TS-1: a session draws no live specialization on the sample's rows", function()
    withMySpecs({ dragonscale = "manual" }, { [10656] = true }, function()
        assertEqual(NS.Specs.Mine().dragonscale, "spell", "live: the player's own spec")
        stopAll()
        start()
        assertTrue(NS.Sim:IsActive(), "a session runs")
        local e = NS.SkillData:Get("leatherworking")
        assertEqual(e.rank, 146, "the sample's Leatherworking")
        local text = tipText(NS.RowTooltip.Lines(e, "skill", "none"))
        assertTrue(text:find("Specialization", 1, true) == nil, "no Specialization line: " .. text)
        assertEqual(#NS.Specs.PopupGroups("leatherworking", e, "Alliance", 22), 0, "no popup group")
        assertTrue(NS.Specs.Mine() == nil, "no own specs in a session")
        assertTrue(NS.Compat.SpellKnown(10656) == false, "the world knows no spec passive")
        stopAll()
        assertEqual(NS.Specs.Mine().dragonscale, "spell", "after the stop the player's own spec is back")
        assertTrue(NS.Compat.SpellKnown(10656) == true, "and the spellbook answers live")
    end)
end)

--- The sample alt of class `classFile` in test mode's alt list.
local function sampleAlt(classFile)
    for _, a in ipairs(NS.Preview.Alts():List()) do if a.record.class == classFile then return a end end
    return nil
end

--- The open Journal Alts tab's cell text for alt `a` on row `key` (the filter `filter` selected), and its tooltip text.
local function altCell(a, key, filter)
    local J = NS.Journal
    J.Show()
    J.SelectTab("alts")
    J.SelectFilter(filter)
    local p, col, row = J.Frame().altsPanel, nil, nil
    for c, item in ipairs(p.list) do if item.key == a.key then col = c end end
    for _ = 1, 40 do   -- a row past the visible ones: the wheel scrolls to it, as a player would
        for _, r in ipairs(p.pool.active) do if r.key == key then row = r end end
        if row then break end
        p:GetScript("OnMouseWheel")(p, -1)
    end
    local cell = row and col and row.cells[col]
    local tip = cell and cell.tip
    local text = tip and tipText(NS.RowTooltip.Lines(tip.entry, tip.kind, "none", tip.alt)) or ""
    local value = cell and cell.value:IsShown() and cell.value:GetText() or nil
    J.SelectFilter("primary")
    J.SelectTab("log")
    J.Hide()
    return value, text
end

-- red under: buildAlts dropping an alt's specs (modules/Preview.lua), or the Paladin's fixture row without them
test("testsim 12-14 TS-2: the sample Paladin holds Weaponsmith and Master Hammersmith by hand; the Warrior none", function()
    withTest(function()
        local pal, war = sampleAlt("PALADIN"), sampleAlt("WARRIOR")
        assertEqual(NS.Specs.Suffix(pal.record.specs, "blacksmithing"), " \194\183 Hammer", "the master's suffix")
        local value, text = altCell(pal, "blacksmithing", "primary")
        assertEqual(value, "300/300 \194\183 Hammer", "the Alts cell")
        assertTrue(text:find("Specialization | Weaponsmith \194\183 Master Hammersmith (set by hand)", 1, true) ~= nil, text)
        value, text = altCell(war, "blacksmithing", "primary")
        assertEqual(value, "218/225", "the Warrior's cell carries no suffix")
        assertTrue(text:find("Specialization | available: Armor or Weapon", 1, true) ~= nil, text)
    end)
end)

-- red under: the Warrior's weapon skills removed from the fixture (defaults/Preview_Forever.lua)
test("testsim 12-14 TS-4: the sample Warrior's weapons explain at its level 41, one at its cap and one below", function()
    withTest(function()
        local war = sampleAlt("WARRIOR")
        local value, text = altCell(war, "swords", "weapon")
        assertEqual(value, "205/205", "Swords at the level-41 cap")
        -- R8-CL2: option B's table: the same-level target and the +3 boss
        assertTrue(text:find(" | Lv 41 | Lv 44 boss", 1, true) ~= nil and text:find("target defense | 205 | 220", 1, true) ~= nil,
            "the alt's level: " .. text)
        assertTrue(text:find("At 205 skill", 1, true) == nil, "at its cap: no At line: " .. text)
        value, text = altCell(war, "maces", "weapon")
        assertEqual(value, "188/205", "Maces below the cap")
        assertTrue(text:find("At 205 skill: boss miss", 1, true) ~= nil, "below its cap: the At line: " .. text)
    end)
end)

--- The trainer popup for `key` as an Alliance character: its titled groups { title, note } and its card names.
local function popupFor(key)
    local TP, saved = NS.TrainerPopup, M.UnitFactionGroup
    M.UnitFactionGroup = function() return "Alliance", "Alliance" end
    local ok, err = pcall(TP.Show, key)
    local groups, names = {}, {}
    if ok then
        for _, g in ipairs(TP.Groups()) do if g.title then groups[#groups + 1] = g end end
        for _, c in ipairs(TP.Cards()) do names[c.trainer.name] = true end
    end
    TP.Hide()
    M.UnitFactionGroup = saved
    if not ok then error(err, 0) end
    return groups, names
end

-- red under: P.STATES without specs (modules/Preview.lua): the word is refused and the state stays "sample"
test("testsim 12-14 TS-3: /cl test specs holds Leatherworking at Expert 225/225, at the gate under its level", function()
    stopAll()
    local ok, err = pcall(function()
        NS.Slash:OnSlash("test specs")
        assertTrue(NS.IsTestMode(), "test mode is on")
        assertEqual(NS.Preview.State(), "specs", "in the specs state")
        local e = NS.Preview.Skill("leatherworking")
        assertEqual(("%d/%d"):format(e.rank, e.max), "225/225", "Leatherworking at Expert's cap")
        assertEqual(NS.Preview.Character().level, 22, "the same level-22 character")
        local text = tipText(NS.RowTooltip.Lines(e, "skill", "none"))
        assertTrue(text:find("Specialization | at level 40: Dragonscale, Elemental or Tribal", 1, true) ~= nil, text)
        local groups, names = popupFor("leatherworking")
        local titles = {}
        for i, g in ipairs(groups) do
            titles[i] = g.title
            assertEqual(g.note, "Needs level 40.", g.title .. "'s note")
        end
        assertEqual(table.concat(titles, ","), "Dragonscale Leatherworking,Elemental Leatherworking,Tribal Leatherworking")
        for _, n in ipairs({ "Peter Galen", "Sarah Tanner", "Caryssia Moonhunter" }) do
            assertTrue(names[n] == true, "the quest giver's card: " .. n)
        end
        local top = 0
        for _, r in ipairs(NS.Preview.Log():Entries()) do
            if r.key == "leatherworking" and r.new > top then top = r.new end
        end
        assertEqual(top, 225, "the Log's Leatherworking rows end at 225")
        NS.Slash:OnSlash("test sample")
        assertEqual(NS.Preview.State(), "sample", "the sample word switches back")
        assertEqual(NS.Preview.Skill("leatherworking").rank, 146, "146/150 again")
        assertEqual(#popupFor("leatherworking"), 0, "and no specialization group far from the gate")
    end)
    stopAll()
    if not ok then error(err, 0) end
end)

-- red under: the usage line naming `empty` alone
test("testsim 12-14 TS-3: an unknown test word names all three words", function()
    stopAll()
    NS.Slash:OnSlash("test bogus")
    local line = tostring(M.__printed()[#M.__printed()])
    for _, w in ipairs({ "sample", "empty", "specs" }) do
        assertTrue(line:find("`/cl test " .. w .. "`", 1, true) ~= nil, "it names " .. w .. ": " .. line)
    end
    assertTrue(not NS.IsTestMode(), "nothing turned on")
end)

-- red under: P.Apply(false) keeping the held state, so a simulation's world is built from the specs sample
test("testsim 12-14 TS-3: test mode off puts the held state back, so a simulation plays the plain sample", function()
    stopAll()
    NS.Slash:OnSlash("test specs")
    NS.Slash:OnSlash("test")
    assertTrue(not NS.IsTestMode(), "test mode is off")
    local rank
    for _, r in ipairs(H.NewWorld().lines) do if r.name == "Leatherworking" then rank = r.rank end end
    assertEqual(rank, 146, "the world's Leatherworking is the sample's")
    stopAll()
end)

-- ── The 2026-12-16 re-look (docs/test-sim/2026-12-16/): the release's recolored and new states ─────────

--- `fn` with the live session log holding the player's own gains, Ironforge (47) +300 and Tarnished Undermine Real
--- (3469) -5, on a session-only list (SL:Override, as a simulation logs): db.char.log is never written.
local function withLiveGains(fn)
    stopAll()
    local SL = NS.SessionLog
    SL:Override({}, M.time() - 60)
    SL:AddChange("reputation", "47", "Ironforge", 21000, 21300, M.time(), "Dun Morogh")
    SL:AddChange("currency", "3469", "Tarnished Undermine Real", 165, 160, M.time(), "Dun Morogh")
    local ok, err = pcall(fn)
    stopAll()
    SL:Override(nil)
    if not ok then error(err, 0) end
end

--- The "This session" line of a tree row's tooltip: its right text and its tone, or nil with none.
local function sessionLine(e, kind)
    for _, l in ipairs(NS.RowTooltip.Lines(e, kind, "none")) do
        if l.left == NS.L["This session"] then return l.right, l.rightTone end
    end
    return nil
end

-- red under: a tree tooltip reading NS.SessionLog in test mode (modules/RepData.lua, modules/CurrencyData.lua)
test("testsim 12-16 TS-1: test mode's tree tooltips draw the sample's session gains, never the player's", function()
    withLiveGains(function()
        NS.ToggleTestMode()
        local _, _, models = NS.Blocks.Data()
        local rep, cur = models.reputations.byKey, models.currencies.byKey
        local function check(e, kind, want, tone, what)
            local right, rt = sessionLine(e, kind)
            assertEqual(right, want, what .. ": the session line")
            if want then assertEqual(rt, tone, what .. ": its tone") end
        end
        check(rep["72"], "reputation", "+25", "good", "Stormwind")
        check(rep["47"], "reputation", "+25", "good", "Ironforge (not the player's +300)")
        check(cur["1792"], "currency", "+34", "good", "Honor Points")
        check(cur["515"], "currency", "-8", "bad", "Darkmoon Prize Ticket")
        check(cur["3469"], "currency", nil, nil, "Tarnished Undermine Real (not the player's -5)")
        local ironforge = rep["47"]
        NS.ToggleTestMode()
        assertFalse(NS.IsTestMode(), "test mode off")
        check(ironforge, "reputation", "+300", "good", "live: the player's own gain again")
    end)
end)

--- The weapon table's (option B, R8-CL2) row labeled `label` for entry `e`, or nil; the memo cleared first.
local function tableRow(e, label)
    NS.StatMeaning.__memo.at = -1
    for _, l in ipairs(NS.StatMeaning.WeaponTable(e)) do
        if l.left == NS.L[label] then return l end
    end
    return nil
end

-- red under: ownCrit asking NS.StatData only when live (modules/StatMeaning.lua), so the sample draws "Crit chance lost"
test("testsim 12-16 TS-2: test mode's weapon table reads the sample's own crit, asking no client reader", function()
    local SD, asked = NS.StatData, 0
    local get = SD.Get
    SD.Get = function(...) asked = asked + 1 return get(...) end
    local ok, err = pcall(withTest, function()
        local bows = NS.Preview.Skill("bows")
        local row = tableRow(bows, "Your crit chance")
        assertTrue(row ~= nil, "Bows: the crit row is the sample's own chance")
        assertEqual(row.cols[1] .. " / " .. row.cols[2], "~8.0% / ~6.2%", "9.12 less what Bows 81 loses to defense 110 and 125")
        assertEqual(row.colTones[1], NS.StatMeaning.Heat("better", 7.96), "on the heat scale's better band")
        assertTrue(tableRow(bows, "Crit chance lost") == nil, "no Crit chance lost")
        local daggers = tableRow(NS.Preview.Skill("daggers"), "Your crit chance")
        assertTrue(daggers ~= nil, "Daggers: the crit row too")
        local m = tonumber(daggers.cols[1]:match("([%d%.]+)%%"))
        assertTrue(m and m < 7.42, "Daggers reads the melee crit, 7.42 based: " .. tostring(daggers.cols[1]))
        assertEqual(asked, 0, "no client stat read in test mode")
    end)
    SD.Get = get
    if not ok then error(err, 0) end
end)

-- red under: the sample's crit read while a session runs (D4: a session's weapon rows are the world's, its stats the
-- player's, so the row stays "Crit chance lost"). NS.Preview.Stat answers nil outside test mode, so dropping only
-- ownCrit's ctx.preview gate keeps this green; it goes red once the sample's stat model also answers in a session
-- (P.Stat building the fixture's model with test mode off), measured by the TS2-REV review.
test("testsim 12-16 TS-2: a session's weapon table still says Crit chance lost", function()
    stopAll()
    local ok, err = pcall(function()
        NS.ToggleTestMode()
        assertTrue(tableRow(NS.Preview.Skill("bows"), "Your crit chance") ~= nil, "test mode: the sample's crit")
        NS.ToggleTestMode()
        start()
        assertTrue(NS.Sim:IsActive(), "a session runs")
        local bows = NS.SkillData:Get("bows")
        assertEqual(bows.rank, 81, "the world's Bows is the sample's 81, so only the context tells the two apart")
        local lines = NS.StatMeaning.WeaponTable(bows)   -- the memo kept: the same second's answer is not test mode's
        local lost, mine = false, false
        for _, l in ipairs(lines) do
            if l.left == NS.L["Crit chance lost"] then lost = true end
            if l.left == NS.L["Your crit chance"] then mine = true end
        end
        assertTrue(lost and not mine, "Crit chance lost, not the sample's crit")
    end)
    stopAll()
    if not ok then error(err, 0) end
end)

-- red under: buildAlts dropping an alt's stats (modules/Preview.lua), or the Warrior's fixture row without them
test("testsim 12-16 TS-3: the sample Warrior's Defense stat explains at its level 41; the Mage's cell is a dash", function()
    local SD, asked = NS.StatData, 0
    local get = SD.Get
    SD.Get = function(...) asked = asked + 1 return get(...) end
    local ok, err = pcall(withTest, function()
        local war, mage = sampleAlt("WARRIOR"), sampleAlt("MAGE")
        local stats = war.record.stats
        assertTrue(type(stats) == "table" and stats.defense ~= nil, "the Warrior's record carries its stats")
        assertEqual(stats.defense.group, "defense", "built through StatData.Build and Alts.StatsOf")
        local value, text = altCell(war, "defense", "stats_defense")
        assertEqual(value, "205", "the Warrior's Defense cell")
        assertTrue(text:find("Same-level mob", 1, true) ~= nil, "explained at its level: " .. text)
        assertTrue(text:find("No crits from a +3 boss at 345 defense", 1, true) ~= nil, "level 41's number: " .. text)
        value = altCell(war, "strength", "stats_base")
        assertEqual(value, "128", "a base stat's cell too")
        value, text = altCell(mage, "defense", "stats_defense")
        assertTrue(value == nil and text == "", "the Mage carries no stats: a dash")
        assertEqual(asked, 0, "no client stat read for an alt")
    end)
    SD.Get = get
    if not ok then error(err, 0) end
end)

--- Whether a reputation entry's tooltip says "At war", and the line's tone.
local function atWarLine(e)
    for _, l in ipairs(NS.RowTooltip.Lines(e, "reputation", "none")) do
        if l.left == NS.L["At war"] then return true, l.tone end
    end
    return false
end

-- red under: faction() dropping atWar (modules/Preview.lua), or Bloodsail Buccaneers without it in the fixture
test("testsim 12-16 TS-4: the sample's Bloodsail Buccaneers is at war, in test mode and in a session", function()
    withTest(function()
        local _, _, models = NS.Blocks.Data()
        local at, tone = atWarLine(models.reputations.byKey["87"])
        assertTrue(at, "Bloodsail Buccaneers: At war")
        assertEqual(tone, "bad", "in the bad tone")
        assertEqual(NS.RowTooltip.TONES[tone], "cl.heat5", "the heat scale's red (R9-CL1)")
        assertEqual(models.reputations.byKey["87"].reaction, 2, "still Hostile")
        assertFalse(atWarLine(models.reputations.byKey["909"]), "Darkmoon Faire is not")
    end)
    local ok, err = pcall(function()
        start()
        assertTrue(NS.Sim:IsActive(), "a session runs")
        assertTrue(atWarLine(NS.RepData:Get(87)), "the world's Bloodsail Buccaneers: At war")
        assertFalse(atWarLine(NS.RepData:Get(909)), "the world's Darkmoon Faire is not")
    end)
    stopAll()
    if not ok then error(err, 0) end
end)

-- ── 2026-12-31: the trip's level-up, trained skill and statistic; the toasts' own settings ───────────

--- Start the trip and play it up to and including its first step of `kind`; `fn()` reads the state there. `before`,
--- when given, runs just ahead of that step.
local function playTo(kind, fn, before)
    stopAll()
    local ok, err = pcall(function()
        start()
        for _, s in ipairs(NS.Sim:Steps()) do
            if s.kind == kind and before then before() end
            NS.Sim:Step()
            M.__fireTimers()
            if s.kind == kind then fn() return end
        end
        error("no " .. kind .. " step in the trip", 0)
    end)
    stopAll()
    if not ok then error(err, 0) end
end

--- The Bows cap a live scan reads for a level-10 character, on a skill list of its own; the live model put back.
local function liveBowsCap()
    local info, level = M.C_SkillInfo, M.UnitLevel
    M.C_SkillInfo = { GetNumSkillLines = function() return 1 end,
                      GetSkillLineInfo = function()
                          return { skillName = "Bows", isHeader = false, skillRank = 40, skillMaxRank = 50 }
                      end }
    M.UnitLevel = function() return 10 end
    local ok, cap = pcall(function() return NS.SkillData:Scan().byKey.bows.max end)
    M.C_SkillInfo, M.UnitLevel = info, level
    NS.SkillData:Adopt(nil)
    if not ok then error(cap, 0) end
    return cap
end

-- red under: no level step, or the step delivered through SkillData's own PLAYER_LEVEL_UP handler (its level
-- outlives the session, and a lower character's weapon caps rise with it)
test("testsim 12-31 TS-1: the trip's level-up toasts the two weapons left behind, and its level ends with the session", function()
    NS.SkillData:Reset()
    assertEqual(liveBowsCap(), 50, "precondition: a level-10 character's cap")
    playTrip(function(keys)
        local shown = "," .. table.concat(keys, ",") .. ","
        assertTrue(shown:find(",weapon:bows,", 1, true) ~= nil, "Bows' gap toast: " .. shown)
        assertTrue(shown:find(",weapon:daggers,", 1, true) ~= nil, "Daggers' gap toast: " .. shown)
        assertTrue(shown:find(",weapon:guns,", 1, true) == nil, "Guns is close to its cap: no toast")
        assertEqual(NS.SkillData:Get("bows").max, 115, "the cap at level 23")
        assertEqual(NS.Preview.Character().level, 23, "the level every display reads")
    end)
    assertEqual(liveBowsCap(), 50, "the simulated 23 raises no live cap after the stop")
end)

-- red under: no train step, or a line outside the weapon group
test("testsim 12-31 TS-2: the trip trains Fist Weapons, and its row stops reading as not learned", function()
    playTo("train", function()
        local e = NS.SkillData:Get("fistWeapons")
        assertTrue(e.learned, "learned")
        assertEqual(e.rank .. "/" .. e.max, "1/115")
        assertEqual(e.category, "weapon")
        for _, row in ipairs(NS.SessionLog:Entries()) do
            assertTrue(row.key ~= "fistWeapons", "a trained skill is no skill-up in the Log")
        end
    end, function()
        assertFalse(NS.SkillData:Get("fistWeapons").learned, "not learned before the step")
    end)
end)

-- red under: no statistic step, or a step that never reaches the Statistics model's own debounce
test("testsim 12-31 TS-3: the trip counts a kill where the Statistics window shows it, and reads nothing while it is shut", function()
    assertEqual(FOREVER_STAT_CATEGORY[H.STAT_STEP.stat], H.STAT_STEP.category, "a statistic Forever has, in its category")
    local W, key = NS.Windows.Get("statistics"), H.STAT_STEP.category .. ":" .. H.STAT_STEP.stat
    local ok, err = pcall(function()
        playTo("statistic", function()
            assertEqual(NS.StatisticsData:Get(key).quantity, 1841, "the open window follows")
        end, function()
            W.Show()
            NS.Tree.SetFolded("statistics", H.STAT_STEP.category, false)
            W.Refresh()
            assertEqual(NS.StatisticsData:Get(key).quantity, 1840, "the sample's own first")
        end)
    end)
    W.Hide()
    NS.Tree.SetFolded("statistics", H.STAT_STEP.category, true)
    if not ok then error(err, 0) end
    playTo("statistic", function() end, function()
        assertFalse(NS.StatisticsData:IsWatching(), "shut and unpinned: not watched")
        assertEqual(H.Deliver("CRITERIA_UPDATE"), 0, "no handler runs, as live")
    end)
end)

-- red under: Toast scale missing test mode's toasts, or the trip printing the cap line whatever its row says
test("testsim 12-31 TS-4: Toast scale sizes the test toasts at once; the trip's cap alert keeps its chat line to its row", function()
    local a = NS.db.profile.alerts
    local scale, chat = a.toastScale, a.capChat
    local ok, err = pcall(function()
        withTest(function()
            local f = NS.Alerts.toast:FrameFor("test:cap")
            local got
            rawset(f, "SetScale", function(_, s) got = s end)
            local fine, why = pcall(NS.SetByPath, "alerts.toastScale", 1.5)
            rawset(f, "SetScale", nil)
            if not fine then error(why, 0) end
            assertEqual(got, 1.5, "the sample cap toast")
        end)
        NS.SetByPath("alerts.capChat", false)
        local before = #M.__printed()
        playTrip(function(keys)
            assertTrue(table.concat(keys, ","):find("cap:cooking:150", 1, true) ~= nil, "the toast still shows")
            for i = before + 1, #M.__printed() do
                assertTrue(tostring(M.__printed()[i]):find("Journeyman cap", 1, true) == nil, "no cap line in chat")
            end
        end)
    end)
    NS.SetByPath("alerts.toastScale", scale)
    NS.SetByPath("alerts.capChat", chat)
    if not ok then error(err, 0) end
end)

-- ── 2026-12-31, second run: the class-only Other skills ─────────────────────────────────────────────

-- red under: no Rogue among the sample's alts, or a Rogue without the two skills only that class learns
test("testsim 12-31b TS-1: test mode's Alts tab shows Lockpicking and Poisons on a sample Rogue, and a dash elsewhere", function()
    withTest(function()
        local J, who = NS.Journal, nil
        for _, item in ipairs(NS.Preview.Alts():List()) do
            if item.record.class == "ROGUE" then who = item end
        end
        assertTrue(who ~= nil, "a Rogue among the sample's characters")
        local row = M.LibStub("LibKa0s-Sim-1.0").SampleCrowd("forever", 3, 1)[3]
        assertEqual(who.record.name, row.fullName, "the library's person (preview-mode, rule 6)")
        assertEqual(row.classFile, "ROGUE", "whose class is the library's own")
        J.Show()
        J.SelectTab("alts")
        J.SelectFilter("other")
        local p, rogue, mine = J.Frame().altsPanel, nil, nil
        for c, head in ipairs(p.heads) do
            local item = p.list[c]
            if item and item.key == who.key then rogue = c assertTrue(head:IsShown(), "in view at the default size") end
            if item and item.isCurrent then mine = c end
        end
        local seen = {}
        for i, key in ipairs(p.rows) do seen[key] = p.pool.active[i] end
        assertEqual(table.concat(p.rows, ","), "defense,lockpicking,poisons,riding")
        for key, want in pairs({ lockpicking = "96/140", poisons = "120/140" }) do
            assertEqual(seen[key].cells[rogue].value:GetText(), want, key)
            assertTrue(seen[key].cells[rogue].bar:IsShown(), key .. "'s bar")
            assertTrue(seen[key].cells[mine].dash:IsShown(), "a Hunter cannot learn " .. key)
        end
    end)
end)
