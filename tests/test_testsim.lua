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
