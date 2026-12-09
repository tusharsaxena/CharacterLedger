-- tests/test_testsim.lua — the 2026-12-09 test and sim mode re-look (docs/test-sim/2026-12-09/): each case pins
-- one fix of its 03_FIX_LIST.md by ID, with the change that turns it red. Test mode's lifetime (preview-mode:
-- ended by its own switch, by combat or by Reset all settings), the step panel pinned while a session runs,
-- the markers on every window and HUD display that draws sample or simulated data, the sample's Forever
-- content and the trip's steps.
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

-- red under: settings/General.lua's Test mode row without `default = false` (NS.ApplyDefault skips it)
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
    local layout, style = NS.db.profile.layout, NS.db.profile.layout.detached
    local band = style.titleBand
    for _, id in ipairs(ids) do layout.blocks[id].docked = false end
    layout.groups = {}
    D.Refresh()
    local ok, err = pcall(fn, layout)
    style.titleBand = band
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
test("testsim TS-2: with Title band Never the strip stays and the rows start under it", function()
    stopAll()
    withDetached({ "primary" }, function()
        NS.SetByPath("layout.detached.titleBand", "never")
        NS.ToggleTestMode()
        local f = D.Frame("primary")
        f.strip:__setGeom(0, Widgets.TEST_STRIP.HEIGHT)
        assertFalse(f.title:IsShown(), "the band's title is hidden")
        assertTrue(f.strip:IsShown(), "the strip is not hidden with the band")
        local pts = pointsDuring(f.body, function() D.Render("primary") end)
        assertEqual(pts.TOPLEFT and pts.TOPLEFT.y, -(D.GRIP_H + Widgets.TEST_STRIP.HEIGHT),
            "the rows start under the drag strip and the strip")
        NS.SetByPath("layout.detached.titleBand", "always")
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

-- ── TS-5: the test toasts and the sample arrow carry the HUD strip ───────────────────────────────

--- Assert `strip` sits on HUD display `target`'s top edge, outside it, full width (the library's hud dock).
local function assertOnTopEdge(strip, target, what)
    assertTrue(strip ~= nil and type(strip.Place) == "function", what .. ": a strip docked by the library")
    local pts = pointsDuring(strip, function() strip:Place() end)
    local bl = pts.BOTTOMLEFT or pts.TOPLEFT
    assertTrue(bl ~= nil and bl.rel == target, what .. ": anchored to the display")
    assertTrue(pts.BOTTOMLEFT ~= nil and pts.BOTTOMLEFT.relPoint == "TOPLEFT", what .. ": on its top edge, outside")
end

-- red under: A.ShowTestToasts showing no NS.Chrome.HudStrip on the stack's head
test("testsim TS-5: test mode's toast stack carries the amber strip on its top edge, and loses it after", function()
    stopAll()
    NS.ToggleTestMode()
    local head = NS.Alerts.toast:Frame()
    assertTrue(head ~= nil and head:IsShown(), "the test toasts show")
    local strip = NS.Chrome.HudStrip(head)
    assertTrue(strip ~= nil and strip:IsShown(), "the stack's strip shows")
    assertOnTopEdge(strip, head, "toast strip")
    NS.ToggleTestMode()
    assertFalse(strip:IsShown(), "it goes with test mode")
    stopAll()
end)

-- red under: WA.ShowTest showing no NS.Chrome.HudStrip on the arrow
test("testsim TS-5: the sample waypoint arrow carries the amber strip on its top edge, and loses it after", function()
    stopAll()
    NS.ToggleTestMode()
    local WA = NS.WaypointArrow
    local inst = WA.Instance and WA.Instance()
    assertTrue(inst ~= nil and inst:SampleShown(), "the sample arrow shows")
    local strip = NS.Chrome.HudStrip(inst:Frame())
    assertTrue(strip ~= nil and strip:IsShown(), "the arrow's strip shows")
    assertOnTopEdge(strip, inst:Frame(), "arrow strip")
    NS.ToggleTestMode()
    assertFalse(strip:IsShown(), "it goes with test mode")
    stopAll()
end)
