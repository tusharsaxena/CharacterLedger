-- tests/test_disabled.lua — slash-commands-§7's ten steps: disabled means not running.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function regKey(r)
    return ("%s|%s|%s|%s"):format(r.kind, tostring(r.event), tostring(r.unit), tostring(r.target))
end
local function regSet()
    local out = {}
    for i, r in ipairs(M.__registrations()) do out[i] = regKey(r) end
    table.sort(out)
    return out
end
local function joined(list) return table.concat(list, "\n  ") end

--- The addon's own top-level frames on screen: parented to UIParent (or to nothing) and shown.
--- A child's own shown flag outlives its hidden parent, so only the top of each tree is read.
local function shownTop()
    local out = {}
    for _, f in ipairs(M.__shownFrames()) do
        local parent = f.GetParent and f:GetParent()
        if parent == nil or parent == M.UIParent then out[f] = true end
    end
    return out
end
local function count(set)
    local n = 0
    for _ in pairs(set) do n = n + 1 end
    return n
end
--- Frames in `after` that `before` did not have: the shows a step caused.
local function newShows(before, after)
    local out = {}
    for f in pairs(after) do
        if not before[f] then out[#out + 1] = tostring(f.GetName and f:GetName() or f) end
    end
    return out
end
--- Every addon surface that can be on screen while enabled: the window, a detached block, the
--- Journal, the trainer popup, the alert toast (the skin-switch list in tests/run.lua) and an LDB
--- feed's tooltip in `style` ("window", the shipped one, when absent).
local function showEverything(style)
    NS.MainWindow.Show()
    NS.Blocks:Detach("other")
    NS.Journal.Show()
    NS.TrainerPopup.Show("fistWeapons")
    NS.Alerts.toast:Preview({ kind = "cap", name = "Leatherworking",
        title = "Leatherworking 150 / 150", detail = "Train Expert (Lv 20)" })
    NS.db.profile.tooltips.ldb.style = style or "window"
    NS.Broker.OnEnter(M.UIParent)
end
local function hideEverything()
    NS.MainWindow.Hide()
    NS.Blocks:Dock("other")
    NS.Journal.Hide()
    NS.TrainerPopup.Hide()
    NS.Alerts.toast:Clear()
    NS.Broker.HideTooltip()
    NS.db.profile.tooltips.ldb.style = NS.defaults.profile.tooltips.ldb.style
end
local function disable() NS.SetByPath("enabled", false) end
local function enable() NS.SetByPath("enabled", true) end

-- The latch's two holds, for the cases that stand down under each.
local HOLDS = {
    { name = "disabled", down = disable, up = enable },
    { name = "perf", down = function() NS.Lifecycle:Hold(NS.HOLD_PERF) end,
      up = function() NS.Lifecycle:Release(NS.HOLD_PERF) end },
}

--- Run fn(spy, SD) over a Statistics tab of the fixture's `tree` (its small one when nil), on fresh folds and pins.
local fx = dofile("tests/fixture_statistics.lua")
local function withStatistics(tree, fn)
    local SD, char = NS.StatisticsData, NS.db.char
    local savedFold, savedPins = char.fold, char.pins
    char.fold, char.pins = {}, {}
    SD:Reset()
    M.__fireTimers()
    local spy, restore = fx.install(M, tree)
    local ok, err = pcall(fn, spy, SD)
    for _, hold in ipairs(HOLDS) do hold.up() end
    NS.Windows.HideAll()
    restore()
    char.fold, char.pins = savedFold, savedPins
    SD:Reset()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

local function bringUp()
    -- The skin library's EllesmereUI retry frame waits on PLAYER_LOGIN; the client fires it once.
    local skinLib = M.LibStub("LibKa0s-Skin-1.0", true)
    local retry = skinLib and skinLib.__euiEventFrame
    if retry then retry:__fire("OnEvent", "PLAYER_LOGIN") end
    -- The client fires PLAYER_ENTERING_WORLD once at login, before any player can disable the addon.
    -- The addon registers no frame for it; from LibKa0s v1.137.0 the library's load scheduler makes
    -- one at file load for every addon, which lets the event go when it fires. It is the library's,
    -- not this addon's, so it is not a survivor: fire the event at whatever frame still waits on it.
    for _, r in ipairs(M.__registrations()) do
        if r.kind == "frame" and r.event == "PLAYER_ENTERING_WORLD" and r.target.__fire then
            r.target:__fire("OnEvent", "PLAYER_ENTERING_WORLD")
        end
    end
    enable()
    NS.db.profile.skin.pickerSeen = true
    NS.addon:OnEnable()
    -- Timers an earlier suite left queued (a library window's deferred paint) are not this addon's.
    for i = #M.__timers, 1, -1 do M.__timers[i] = nil end
    return regSet()
end

test("disabled 1: the enabled addon registers something to stand down from", function()
    local R_on = bringUp()
    assertTrue(#R_on > 0, "the baseline registration set is empty")
    -- The other two baselines: the armed timers and the frames on screen.
    NS.addon:ScheduleTimer(function() end, 5)
    showEverything()
    local T_on, F_on = #M.__timers(), shownTop()
    assertTrue(T_on > 0, "the baseline armed-timer set is empty")
    assertTrue(count(F_on) >= 6, "the baseline shown-frame set misses an addon surface")
    for i = #M.__timers, 1, -1 do M.__timers[i] = nil end
    hideEverything()
end)

test("disabled 2-3: writing `enabled` through the seam leaves NOTHING registered", function()
    -- red under: drop addon:UnregisterAllEvents() (or NS.BusStandDown()) from NS.StandDown
    -- (core/CharacterLedger.lua): the addon's or a data module's events survive the disable.
    bringUp()
    disable()
    assertEqual(#regSet(), 0, "survivors:\n  " .. joined(regSet()))
    enable()
end)

test("disabled 4: no timer is left armed", function()
    bringUp()
    NS.addon:ScheduleTimer(function() end, 5)
    disable()
    assertEqual(#M.__timers(), 0, "timers left armed on a stood-down addon")
    enable()
end)

test("disabled 4: a stepped Statistics read leaves no timer armed, under either hold", function()
    -- red under: drop stepper:Cancel() from SD:StandDown (modules/StatisticsData.lua): the read runs on the
    -- library's own timer, which addon:CancelAllTimers() cannot reach (SM-35a).
    bringUp()
    withStatistics(fx.large(40, 25), function(_, SD)
        for _, hold in ipairs(HOLDS) do
            SD:Reset()
            for c = 1, 40 do NS.Tree.SetFolded("statistics", 1000 + c, false) end
            NS.Windows.Get("statistics").Show()
            assertTrue(#SD:Pending() > 0, "precondition: a stepped read is queued, " .. hold.name)
            hold.down()
            assertEqual(#M.__timers(), 0, "timers left armed under the hold " .. hold.name)
            hold.up()
            NS.Windows.Get("statistics").Show()
            for _ = 1, 10 do M.__fireTimers() end
            assertEqual(#SD:Pending(), 0, "the next show reads the rest, " .. hold.name)
        end
    end)
end)

--- Every surface up, the feed's tooltip in `style`, then `down()`: nothing of it stays on screen.
local function assertAllHiddenBy(down, style)
    local before = shownTop()
    showEverything(style)
    local tip = NS.Broker.Tip()
    local F_on = {}
    for f in pairs(shownTop()) do if not before[f] then F_on[f] = true end end
    assertTrue(NS.MainWindow.IsShown(), "precondition: the window is up")
    assertTrue(F_on[tip], "precondition: the feed's tooltip is up, style " .. style)
    assertTrue(count(F_on) >= 6, "precondition: every addon surface is up")
    down()
    for f in pairs(F_on) do
        assertFalse(f.__shown, ("%s survived the stand-down, tooltip style %s"):format(
            tostring(f.GetName and f:GetName() or f), style))
    end
end

test("disabled 5: every frame that was on screen is hidden, and Show refuses", function()
    -- red under: drop NS.Broker.HideTooltip() from NS.StandDown (core/CharacterLedger.lua): the feed's
    -- tooltip stays up in either style, and its leave check went with the timers (SM-28).
    bringUp()
    assertAllHiddenBy(disable, "classic")
    enable()
    hideEverything()
    assertAllHiddenBy(disable, "window")
    M.__resetPrinted()
    NS.MainWindow.Show()
    assertFalse(NS.MainWindow.IsShown(), "Show let the window back while disabled")
    enable()
    hideEverything()
end)

test("disabled 5: a performance capture's hold hides every frame too, the feed's tooltip in both styles", function()
    -- red under: the same line dropped from NS.StandDown.
    bringUp()
    for _, style in ipairs({ "window", "classic" }) do
        assertAllHiddenBy(function() NS.Lifecycle:Hold(NS.HOLD_PERF) end, style)
        NS.Lifecycle:Release(NS.HOLD_PERF)
        hideEverything()
    end
end)

test("disabled 5: the stand-down leaves the shared GameTooltip alone once another frame has taken it", function()
    -- red under: NS.Broker.HideTooltip (modules/Broker.lua) hiding its frame without asking whose it is.
    bringUp()
    local tip, now = M.GameTooltip, nil
    local savedSet, savedGet = rawget(tip, "SetOwner"), rawget(tip, "GetOwner")
    rawset(tip, "SetOwner", function(_, f) now = f end)
    rawset(tip, "GetOwner", function() return now end)
    local ldb, look = NS.db.profile.tooltips.ldb, NS.db.profile.broker.tooltip
    ldb.style, look.skin = "classic", false
    local ok, err = pcall(function()
        NS.Broker.OnEnter(M.UIParent)
        assertTrue(tip:IsShown(), "precondition: the feed's lines are on the shared GameTooltip")
        disable()
        assertFalse(tip:IsShown(), "still the feed's: the stand-down hides it")
        enable()
        NS.Broker.OnEnter(M.UIParent)
        tip:SetOwner(M.CreateFrame("Frame"), "ANCHOR_RIGHT")   -- another addon's tooltip now
        disable()
        assertTrue(tip:IsShown(), "another frame's tooltip stays up")
        enable()
    end)
    tip:Hide()
    enable()
    ldb.style, look.skin = NS.defaults.profile.tooltips.ldb.style, NS.defaults.profile.broker.tooltip.skin
    rawset(tip, "SetOwner", savedSet)
    rawset(tip, "GetOwner", savedGet)
    if not ok then error(err, 0) end
end)

test("disabled 6: firing every baseline event writes nothing, says nothing, shows nothing", function()
    bringUp()
    -- event -> every target registered for it: the addon object, and each data module's own
    -- tracked bus target (modules/StatData.lua and the other data modules).
    local events = {}
    for _, r in ipairs(M.__registrations()) do
        if r.kind ~= "message" then
            events[r.event] = events[r.event] or {}
            events[r.event][r.target] = true
        end
    end
    assertTrue(events.PLAYER_REGEN_DISABLED, "the combat-entry event is in the baseline by name")
    -- red under: drop addon:UnregisterAllEvents() from NS.StandDown (core/CharacterLedger.lua):
    -- OnEnterCombat runs on PLAYER_REGEN_DISABLED, ends test mode and prints.
    disable()
    M.__resetSvWrites()
    M.__resetPrinted()
    local shown = shownTop()
    for event in pairs(events) do M.__fire(event) end
    assertEqual(#M.__svWrites(), 0, "SavedVariables writes from a game event")
    assertEqual(#M.__printed(), 0, "lines printed: " .. joined(M.__printed()))
    assertEqual(joined(newShows(shown, shownTop())), "", "frames shown by a game event")
    -- Each fire must be shown to reach a handler, or the silence above is the harness's.
    for event, targets in pairs(events) do
        local reached = 0
        for target in pairs(targets) do reached = reached + M.__fireUnconditional(target, event) end
        assertTrue(reached >= 1, event .. " reached no handler, so step 6 proved nothing")
    end
    assertEqual(#M.__printed(), 0, "lines printed by a handler fired after the stand-down")
    assertEqual(joined(newShows(shown, shownTop())), "", "frames shown by a handler fired after the stand-down")
    enable()
end)

test("disabled 7: every live verb answers, and each feature verb refuses on one line", function()
    local LIVE = {
        help = true, config = true, version = true, enable = true, disable = true, debug = true,
        perf = true, get = true, set = true, list = true, reset = true, resetall = true,
        diagnostics = true,
    }
    local realOpen, opened = NS.OpenOptionsPanel, 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    bringUp()
    local refusal = NS.Slash:DisabledLine()
    for _, entry in ipairs(NS.COMMANDS) do
        local verb = entry[1]
        disable()
        M.__resetPrinted()
        NS.Slash:OnSlash(verb)
        local out = M.__printed()
        if verb == "help" then
            -- help prints the whole index while disabled (the library heads it with the notice).
            assertTrue(#out > 2, "/cl help prints the index while disabled: " .. joined(out))
        elseif LIVE[verb] then
            for _, line in ipairs(out) do
                assertFalse(line:find(refusal, 1, true) ~= nil, "/cl " .. verb .. " refused: " .. line)
            end
        else
            assertEqual(#out, 1, "/cl " .. verb .. " refuses on ONE line: " .. joined(out))
            assertTrue(out[1]:find(refusal, 1, true) ~= nil, "/cl " .. verb .. ": " .. tostring(out[1]))
        end
    end
    -- The reserved verbs' other forms: `debug diagnostics` answers as `diagnostics` does.
    for _, line in ipairs({ "debug diagnostics", "diagnostics" }) do
        disable()
        M.__resetPrinted()
        NS.Slash:OnSlash(line)
        local out = M.__printed()
        assertTrue(#out >= 1, "/cl " .. line .. " printed nothing while disabled")
        for _, l in ipairs(out) do
            assertFalse(l:find(refusal, 1, true) ~= nil, "/cl " .. line .. " refused: " .. l)
        end
    end
    NS.DebugLog:Hide()
    disable()
    opened = 0
    NS.Slash:OnSlash("")
    assertEqual(opened, 1, "a bare /cl opens the settings panel while disabled")
    NS.OpenOptionsPanel = realOpen
    enable()
    -- Under the perf hold alone, a feature verb answers the capture line, never the disabled one.
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    M.__resetPrinted()
    NS.Slash:OnSlash("show")
    NS.Lifecycle:Release(NS.HOLD_PERF)
    local out = M.__printed()
    assertEqual(#out, 1, joined(out))
    assertTrue(out[1]:find("Not available during a performance capture.", 1, true) ~= nil, out[1])
    assertFalse(out[1]:find(refusal, 1, true) ~= nil, "the perf hold answered the disabled line")
    NS.MainWindow.Hide()
end)

--- A headless MenuUtil: CreateContextMenu runs the generator on a recording root and answers it.
local function menuMock()
    local root = { rows = {} }
    local function entry(kind, label)
        local e = { kind = kind, label = label, enabled = true }
        function e.SetEnabled(_, on) e.enabled = on and true or false end
        root.rows[#root.rows + 1] = e
        return e
    end
    function root.CreateTitle(_, label) return entry("title", label) end
    function root.CreateCheckbox(_, label) return entry("checkbox", label) end
    function root.CreateButton(_, label) return entry("button", label) end
    return { CreateContextMenu = function(owner, gen) gen(owner, root) end }, root
end

--- Every key binding Bindings.xml ships, in its order: { name, button } for each CLICK line (SM-02).
local function bindingButtons()
    local byName = { [NS.MainWindow.TOGGLE_BUTTON] = NS.MainWindow.__toggleButton,
                     [NS.MainWindow.JOURNAL_BUTTON] = NS.MainWindow.__journalButton }
    for fid, name in pairs(NS.MainWindow.FAMILY_BUTTONS) do byName[name] = NS.MainWindow.__familyButtons[fid] end
    local fh = assert(io.open("Bindings.xml", "rb"))
    local xml = fh:read("*a")
    fh:close()
    local out = {}
    for name in xml:gmatch('<Binding name="CLICK ([%w_]+):LeftButton"') do
        out[#out + 1] = { name = name, button = assert(byName[name], "no binding button for " .. name) }
    end
    assertEqual(#out, 7, "Bindings.xml ships seven bindings")
    return out
end

test("disabled 8: the launcher's clicks and the key bindings while disabled", function()
    -- red under: a launcher whose isEnabled accessor reads the stand-down instead of the stored
    -- `enabled` (Enabled grays too), or a binding handler that toggles without the stand-down check:
    -- any of the seven Bindings.xml ships (SM-02), e.g. a family window's W.Toggle skipping W.Show's
    -- refusal (modules/Window.lua).
    bringUp()
    disable()
    local realOpen, opened = NS.OpenOptionsPanel, 0
    NS.OpenOptionsPanel = function() opened = opened + 1 end
    M.__resetSvWrites()
    local shown = shownTop()
    NS.Launcher:Object().OnClick(nil, "LeftButton")
    assertEqual(opened, 1, "left-click opens the panel while disabled")
    assertEqual(joined(newShows(shown, shownTop())), "", "the left-click showed a frame")
    -- Right: the options menu, Enabled clickable and every other entry grayed.
    local realMU = M.MenuUtil
    local mu, root = menuMock()
    M.MenuUtil = mu
    opened = 0
    NS.Launcher:Object().OnClick(nil, "RightButton")
    M.MenuUtil = realMU
    NS.OpenOptionsPanel = realOpen
    assertEqual(opened, 0, "right-click opens the menu, not the panel")
    local checks = 0
    for _, e in ipairs(root.rows) do
        if e.kind == "checkbox" then
            checks = checks + 1
            if e.label == "Enabled" then
                assertTrue(e.enabled, "Enabled is clickable while disabled: " .. e.label)
            else
                assertFalse(e.enabled, "grayed while disabled: " .. e.label)
            end
        end
    end
    assertTrue(checks >= 5, "the menu lists Enabled, Locked, Test mode, Sim mode and Show window")
    assertEqual(#M.__svWrites(), 0, "opening the menu wrote SavedVariables")
    assertEqual(joined(newShows(shown, shownTop())), "", "opening the menu showed a frame")
    -- Every binding refuses on one line, toggles nothing, writes nothing.
    for _, b in ipairs(bindingButtons()) do
        local button = b.button
        M.__resetPrinted()
        button:GetScript("OnClick")(button, "LeftButton")
        assertFalse(NS.Windows.AnyShown(), "a binding showed a window while disabled: " .. b.name)
        assertFalse(NS.Journal.IsShown(), "a binding showed the Journal while disabled")
        assertEqual(#M.__printed(), 1, "the binding refuses on one line")
        assertTrue(M.__printed()[1]:find(NS.Slash:DisabledLine(), 1, true) ~= nil, M.__printed()[1])
    end
    assertEqual(#M.__svWrites(), 0, "a SavedVariables write while disabled")
    assertEqual(joined(newShows(shown, shownTop())), "", "a binding showed a frame")
    -- Enabled, under the perf hold alone: no toggle, the capture line, never the disabled one.
    enable()
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    for _, b in ipairs(bindingButtons()) do
        local button = b.button
        M.__resetPrinted()
        button:GetScript("OnClick")(button, "LeftButton")
        local out = M.__printed()
        assertFalse(NS.Windows.AnyShown() or NS.Journal.IsShown(), "a binding toggled under the perf hold: " .. b.name)
        assertEqual(#out, 1, "one line under the perf hold: " .. joined(out))
        assertTrue(out[1]:find("Not available during a performance capture.", 1, true) ~= nil, out[1])
        assertFalse(out[1]:find(NS.Slash:DisabledLine(), 1, true) ~= nil, "the perf hold answered the disabled line")
    end
    NS.Lifecycle:Release(NS.HOLD_PERF)
end)

test("disabled 9: re-enabling restores the registration set from current state", function()
    local R_on = bringUp()
    disable()
    NS.SetByPath("scale", 1.25)   -- one setting changed while disabled
    local f = NS.MainWindow.Frame()
    local realScale, scale = f.SetScale, nil
    f.SetScale = function(_, s) scale = s end
    -- red under: an NS.StandUp that skips NS.MainWindow.ApplySettings (the window keeps the scale
    -- it had when it stood down); nothing here calls OnEnable, so only the stand-up can apply it.
    enable()
    assertEqual(joined(regSet()), joined(R_on))
    NS.MainWindow.Show()
    f.SetScale = realScale
    assertEqual(scale, 1.25, "the rebuilt window reads the setting changed while disabled")
    NS.MainWindow.Hide()
    NS.SetByPath("scale", 1)
end)

test("disabled 9: a pinned statistic moves again after a stand-down that dropped its waiting re-read", function()
    -- red under: drop NS.StatisticsData.OnCriteria() from NS.StandUp (core/CharacterLedger.lua): a counter that
    -- moved while down waits for the next one. Red too with SD:StandDown's call dropped from NS.StandDown and
    -- onCriteria asking only for a handle, as it shipped: the canceled timer's handle drops every later event.
    bringUp()
    withStatistics(nil, function(spy, SD)
        local KEY = "130:9001"
        NS.Pins.Toggle("statistics", KEY)
        SD:Use()
        local W = NS.Windows.Get("statistics")
        local realDown = W.StandDown
        W.StandDown = function() end   -- a window not opened this session has no frame, so its hide says nothing
        local ok, err = pcall(function()
            for i, hold in ipairs(HOLDS) do
                assertTrue(SD:Watch(), "precondition: the pin is watched")
                M.__fire(SD.EVENT)   -- a re-read is waiting when the addon goes down
                hold.down()
                assertFalse(SD:IsWatching(), "nothing is watched while down, " .. hold.name)
                spy.stat[9001] = 100 * i
                hold.up()
                M.__fireTimers()
                assertEqual(SD.ValueText(SD:Get(KEY)), tostring(100 * i), "the count moved while down, " .. hold.name)
                spy.stat[9001] = 100 * i + 1
                M.__fire(SD.EVENT)
                M.__fireTimers()
                assertEqual(SD.ValueText(SD:Get(KEY)), tostring(100 * i + 1), "and moves again, " .. hold.name)
            end
        end)
        W.StandDown = realDown
        if not ok then error(err, 0) end
    end)
end)

test("disabled 9: a row tooltip switch written while stood down reads as it is after the stand-up", function()
    -- red under: drop NS.RowTooltip.ForgetLook() from NS.StandUp (core/CharacterLedger.lua): the write's
    -- LAYOUT_CHANGED is neither sent nor heard while down, so the kept switches outlive it (SM-37).
    bringUp()
    local RT, tooltip, owned = NS.RowTooltip, M.GameTooltip, 0
    M.GameTooltip = setmetatable({ SetOwner = function(_, ...) owned = owned + 1 return tooltip:SetOwner(...) end },
        { __index = tooltip })
    local host = M.CreateFrame("Frame", nil, M.UIParent)
    local entry = { key = "mining", name = "Mining", category = "primary", rank = 80, max = 150, modifier = 0,
                    tempPoints = 0, learned = true }
    local function opens()
        local before = owned
        RT.ShowEntry(host, entry, "skill")
        return owned > before
    end
    local function hinted()
        for _, l in ipairs(RT.Lines(entry, "skill", "row")) do if l.hints then return true end end
        return false
    end
    local ok, err = pcall(function()
        for _, hold in ipairs(HOLDS) do
            assertTrue(opens() and hinted(), "precondition: both switches on and kept, " .. hold.name)
            hold.down()
            NS.SetByPath("tooltips.row.show", false)
            NS.SetByPath("tooltips.row.hints", false)
            hold.up()
            assertFalse(opens(), "Show row tooltips off opens none, " .. hold.name)
            assertFalse(hinted(), "Show click hints off draws none, " .. hold.name)
            NS.SetByPath("tooltips.row.show", true)
            NS.SetByPath("tooltips.row.hints", true)
        end
    end)
    for _, hold in ipairs(HOLDS) do hold.up() end
    NS.SetByPath("tooltips.row.show", true)
    NS.SetByPath("tooltips.row.hints", true)
    M.GameTooltip = tooltip
    if not ok then error(err, 0) end
end)

test("disabled 10: releasing ONE hold does not resurrect an addon the other holds down", function()
    -- red under: an enable path, or a perf resume, that calls NS.StandUp() directly instead of
    -- releasing its hold - the registration set comes back non-empty under the other hold.
    bringUp()
    T.assertLatchHoldOrder{
        lifecycle = NS.Lifecycle, perfHold = NS.HOLD_PERF,
        setEnabled = function(on) NS.SetByPath("enabled", on) end,
        regSet = regSet, label = "CharacterLedger",
    }
end)
