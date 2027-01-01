local addonName, NS = ...
-- core/CharacterLedger.lua — AceAddon registration (NS promoted to the addon object), the lifecycle
-- callbacks, the stand-down / stand-up pair and test mode.
--
-- LOAD-BEARING: NewAddon(NS, ...) stamps AceConsole's :Print over NS.Print at FILE SCOPE, so this
-- follows core/CoreSetup.lua and reclaims the printer straight after.

local addon = LibStub("AceAddon-3.0"):NewAddon(NS, addonName, "AceEvent-3.0", "AceTimer-3.0", "AceConsole-3.0")
NS.addon = addon
NS.Print = NS.Util.print   -- the reclaim: the same object every settings file captured (architecture-§2)

-- ---------------------------------------------------------------------------------------------
-- Test mode (preview-mode): session-only, on until turned off, ended by combat. Three surfaces,
-- one handler: the `test` verb, the launcher's Test mode entry and the Master-controls checkbox.
-- On, every display draws the sample character (modules/Preview.lua); off, the live data again.
-- ---------------------------------------------------------------------------------------------

function NS.IsTestMode() return NS.State.testMode == true end

-- Test mode's surfaces (owner feedback round 5, R5-1): turning it on shows the main window, the
-- Journal and test mode's three toasts (NS.Alerts.ShowTestToasts); turning it off takes the toasts
-- down and hides each window test mode opened, leaving one the player had open. Nothing is stored.
local openedForTest   -- { window = bool, journal = bool }: which windows test mode put up

-- Spread over two frames (PL-R-CharacterLedger F6; performance-§13: a test mode start is a transition,
-- 16 ms): the window in the toggle's frame, the Journal, the toasts and the arrow in the next. The second
-- step does nothing when test mode ended (or restarted) before it ran.
local function later(token, fn)
    local function run()
        if openedForTest == token and NS.IsTestMode() then fn() end
    end
    if NS.addon and NS.addon.ScheduleTimer then NS.addon:ScheduleTimer(run, 0) else run() end
end

local function showTestSurfaces()
    local W, J = NS.MainWindow, NS.Journal
    local opened = { window = W and not W.IsShown(), journal = J and not J.IsShown() }
    openedForTest = opened
    if opened.window then W.Show() end
    later(opened, function()
        if opened.journal then J.Show() end
        if NS.Alerts then NS.Alerts.ShowTestToasts() end
        if NS.WaypointArrow then NS.WaypointArrow.ShowTest() end   -- R6-11: the arrow on a sample trainer
    end)
end

local function hideTestSurfaces()
    if NS.Alerts then NS.Alerts.HideTestToasts() end
    if NS.WaypointArrow then NS.WaypointArrow.HideTest() end
    local opened = openedForTest or {}
    openedForTest = nil
    if opened.window then NS.MainWindow.Hide() end
    if opened.journal then NS.Journal.Hide() end
end

-- A held state word (TS-16): `/cl test empty` turns test mode on in that state, or switches a running one to it;
-- `/cl test specs` (TS-3 of docs/test-sim/2026-12-14/) and `/cl test sample` the same.
-- Answers true when the word is dealt with here (a running test mode switched, or an unknown word refused
-- with nothing changed), false when the toggle goes on: no word, or a known word with test mode still off.
local function holdState(state)
    if state == nil then return false end
    if not (NS.Preview and NS.Preview.STATES[state]) then
        NS.Print(NS.L["Test mode takes `sample`, `empty` or `specs`: `/cl test sample` shows the sample, `/cl test empty` the empty views, `/cl test specs` a profession at a specialization's gate."])
        return true
    end
    if not NS.IsTestMode() then return false end   -- not on yet: the toggle turns it on in this state
    NS.Preview.Apply(true, state)
    if NS.Alerts then NS.Alerts.ShowTestToasts() end   -- the toasts the state draws (empty: none)
    if NS.MainWindow then NS.MainWindow.Refresh() end
    return true
end

--- Whether test mode may not START now: in combat, or while a simulation runs (the two modes are
--- exclusive, H5). Says why on a refusal. Stopping is never refused.
local function startRefused()
    if NS.IsTestMode() then return false end
    if InCombatLockdown() then
        NS.Print(NS.L["Test mode cannot start in combat."])
        NS.Debug("Test", "start refused (in combat)")
        return true
    end
    if NS.Sim and NS.Sim:IsActive() then
        NS.Print(NS.L["Test mode cannot start while a simulation runs."])
        NS.Debug("Test", "start refused (simulation running)")
        return true
    end
    return false
end

--- Flip test mode, or with a state word (`empty`) hold it in that state. Refuses while stood down (the one
--- refusal helper), and refuses to START in combat or while a simulation runs (startRefused). Answers the
--- new state.
function NS.ToggleTestMode(state)
    local refusal = NS.StoodDownRefusal()
    if refusal then NS.Print(refusal) return NS.IsTestMode() end
    if holdState(state) then return NS.IsTestMode() end
    if startRefused() then return false end
    NS.State.testMode = not NS.IsTestMode()
    NS.Debug("Test", "test mode %s", NS.State.testMode and "on" or "off")
    if NS.Preview then NS.Preview.Apply(NS.State.testMode, state) end
    if NS.MainWindow then NS.MainWindow.Refresh() end
    if NS.State.testMode then showTestSurfaces() else hideTestSurfaces() end
    if NS.Helpers and NS.Helpers.RefreshScalars then NS.Helpers.RefreshScalars() end
    return NS.State.testMode
end

--- Combat ends test mode (preview-mode) and a running simulation.
function addon:OnEnterCombat()
    if NS.Sim and NS.Sim:IsActive() then NS.Sim:Stop("combat") end
    if not NS.IsTestMode() then return end
    NS.State.testMode = false
    NS.Debug("Test", "test mode ended by combat")
    if NS.Preview then NS.Preview.Apply(false) end
    if NS.MainWindow then NS.MainWindow.Refresh() end
    hideTestSurfaces()
end

-- ---------------------------------------------------------------------------------------------
-- Runtime registrations, and the teardown the stand-down latch drives (slash-commands-§7).
-- ---------------------------------------------------------------------------------------------

--- Every game-event registration the running addon holds, made from CURRENT state.
function NS.RegisterRuntime()
    NS.SafeRegisterEvent(addon, "PLAYER_REGEN_DISABLED", "OnEnterCombat", NS.rejectedEvents)
    if NS.SkillData then NS.SkillData:Enable() end
    if NS.Bonuses then NS.Bonuses.RegisterRuntime() end   -- T2.2
    NS.UnitEvents.StandUp()   -- the player's UNIT_* events (Bonuses, StatData), on one unit frame
end

--- Disabled means not running: frames hidden, every event and message unregistered, every timer
--- canceled. The latch logs the edge; nothing here logs one of its own.
function NS.StandDown()
    -- The simulation stops FIRST (H6), so its cleanup runs before anything below tears down.
    if NS.Sim then NS.Sim:Stop("standDown") NS.Sim:HidePanel() end
    NS.State.testMode = false
    openedForTest = nil   -- every window and toast comes down below
    if NS.Preview then NS.Preview.Apply(false) end
    if NS.MainWindow then NS.MainWindow.StandDown() end
    if NS.Detached then NS.Detached.StandDown() end
    if NS.SecureOverlay then NS.SecureOverlay:StandDown() end
    if NS.TrainerPopup then NS.TrainerPopup.Hide() end
    if NS.WaypointArrow then NS.WaypointArrow.StandDown() end   -- R6-11: no arrow stays up
    if NS.Widgets and NS.Widgets.CloseMenu then NS.Widgets.CloseMenu() end   -- the row menu closes with us
    if NS.Journal then NS.Journal.StandDown() end
    if NS.Alerts then NS.Alerts.StandDown() end   -- T4.2: no toast stays up or waits
    -- The feed's tooltip (SM-28): its leave check is a timer, canceled below, so nothing later would hide it.
    if NS.Broker then NS.Broker.HideTooltip() end
    if NS.StatisticsData then NS.StatisticsData:StandDown() end   -- SM-35: its timers and its watch
    NS.HideSkinPicker()
    addon:UnregisterAllEvents()
    NS.UnitEvents.StandDown()
    addon:CancelAllTimers()
    NS.BusStandDown()
    if NS.Broker then NS.Broker.Refresh() end   -- the feed reads "Off" (T4.1)
end

--- Rebuild from current state.
function NS.StandUp()
    NS.BusStandUp()
    NS.RegisterRuntime()
    -- A setting written while stood down was stored but not applied (NS.ApplyLook returns early),
    -- and a simulation's stand-down cleanup skips its re-read: both come back from current state.
    if NS.MainWindow then NS.MainWindow.ApplySettings() end
    if NS.RowTooltip then NS.RowTooltip.ForgetLook() end   -- SM-37: its kept switches heard no write while down
    if NS.Bonuses then NS.Bonuses.Refresh() end
    if NS.StatData then NS.StatData:Request() end
    if NS.RepData then NS.RepData:Request(false) end   -- SMW-08: by id, or the first full read
    -- SMW-09: an amount moved while down was never heard (its events were down); read every currency again.
    if NS.CurrencyData then NS.CurrencyData:Request(true) end
    -- SMW-10: a window hidden by the stand-down unregistered CRITERIA_UPDATE (the latch read down), and the Bus
    -- replays only what is still recorded: ask again who shows the Statistics, or holds a pin, now.
    -- Watched, one re-read: a counter that moved while down was never heard (SM-35).
    if NS.StatisticsData and NS.StatisticsData:Watch() then NS.StatisticsData.OnCriteria() end
    -- A full layout on every window, hidden too (the next open lays it): a look or size write made while
    -- stood down was never laid, and W.Show draws in place when the row set is the same (F4).
    if NS.MainWindow then NS.MainWindow.Refresh(true) end
    if NS.Detached then NS.Detached.Refresh() end
    if NS.Broker then NS.Broker.Refresh() end
end

-- ---------------------------------------------------------------------------------------------
-- Profiles: a switch, copy or reset re-reads everything from the new profile.
-- ---------------------------------------------------------------------------------------------

local function reloadProfile()
    if NS.Sim and NS.Sim:IsActive() then NS.Sim:Stop("profile") end
    NS.HideSkinPicker()
    NS:RunMigrations()
    if NS.ForgetCustomTemplates then NS.ForgetCustomTemplates() end   -- a Custom pick was the old profile's
    NS.SyncEnabledHold()
    NS.ApplySkinChoice()
    if NS.MainWindow then NS.MainWindow.ApplySettings() end
    -- A look change like any other: a FULL relayout of the window and the detached blocks (a
    -- values-only pass keeps the old profile's bar styles while the row set is unchanged), and the
    -- Bars page's preview and the Journal restyle on the same message.
    if NS.Blocks then NS.Blocks.Changed() end
    if NS.Broker then NS.Broker.Refresh() end   -- the feed's template is per profile
    if NS.Alerts then NS.Alerts.Refresh() end   -- T4.2: the toast's position from the new profile
    if NS.WaypointArrow then NS.WaypointArrow.ApplySettings() end   -- R6-11: its switch, scale and point
    if NS.Journal then
        NS.Journal.ApplyGeometry()   -- its drop point and size are per profile
        NS.Journal.ApplyLock()       -- and its lock mark (no `locked` reaction fires on a switch)
    end
    if NS.Helpers and NS.Helpers.RefreshAllPanels then NS.Helpers.RefreshAllPanels() end
    NS.MaybeShowSkinPicker()
end

function addon:OnInitialize()
    NS:InitDB()
    NS:RunMigrations()          -- before anything reads NS.db.profile (savedvariables-§1)
    NS.Fade.Register()          -- General > Window's fade, read at every show and hide (FF-2)
    local db = NS.db
    db.RegisterCallback(addon, "OnProfileChanged", function(_, _, key)
        NS.Debug("Set", "switched to profile '%s'", key)
        reloadProfile()
    end)
    db.RegisterCallback(addon, "OnProfileCopied", function(_, _, source)
        NS.Debug("Set", "copied profile '%s' into '%s'", source, db:GetCurrentProfile())
        reloadProfile()
    end)
    db.RegisterCallback(addon, "OnProfileReset", function()
        NS.Debug("Set", "reset profile '%s' to defaults", db:GetCurrentProfile())
        reloadProfile()
    end)
    NS.ApplySkinChoice()
    NS.RegisterSlash()
    NS.CreateOptionsPanel()     -- eager category, lazy body (options-ui-§1, §5)
end

function addon:OnEnable()
    NS.Launcher:Register()
    NS.SyncEnabledHold()
    if not NS.IsStoodDown() then NS.RegisterRuntime() end
    if NS.MainWindow then NS.MainWindow.ApplySettings() end
    if NS.Detached and not NS.IsStoodDown() then NS.Detached.Refresh() end
    NS.MaybeShowSkinPicker()
end
