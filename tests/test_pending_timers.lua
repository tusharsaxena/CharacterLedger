-- tests/test_pending_timers.lua — review 2026-12-08 F-005 (collection sweep CL-10). Three next-frame
-- coalescers (SecureOverlay's re-level after a raise, NS.ApplyLook's bulk LAYOUT_CHANGED, the Rows
-- page's bulk render) guard their 0-delay timer. A stand-down's CancelAllTimers drops the timer, so a
-- guard that only its callback clears would latch the path off for the session. Each guard is the
-- timer's handle with time left (the Alts and StatData idiom): a dropped timer has none.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local function countLayoutChanged(fn)
    local seen = 0
    local target = NS.NewBusTarget()
    target:RegisterMessage(NS.MSG.LAYOUT_CHANGED, function() seen = seen + 1 end)
    local ok, err = pcall(fn)
    target:UnregisterMessage(NS.MSG.LAYOUT_CHANGED)
    if not ok then error(err, 0) end
    return seen
end

test("pending timers: SecureOverlay's next-frame re-level arms again after CancelAllTimers dropped it", function()
    -- red under: a boolean raisePending that only afterRaise clears
    M.__fireTimers()
    local SO = NS.SecureOverlay
    local real, synced = SO.Sync, 0
    SO.Sync = function(...) synced = synced + 1; return real(...) end
    local ok, err = pcall(function()
        SO:OnRaise()                    -- arms the next-frame re-level
        NS.addon:CancelAllTimers()      -- a stand-down drops it before it runs
        SO:OnRaise()
        synced = 0
        M.__fireTimers()
        assertEqual(synced, 1, "the second raise's next-frame re-level ran")
    end)
    SO.Sync = real
    if not ok then error(err, 0) end
end)

test("pending timers: a bulk's LAYOUT_CHANGED still lands after CancelAllTimers dropped the last one", function()
    -- red under: a boolean `pending` in settings/OptionsSetup.lua that only sendLayout clears
    M.__fireTimers()
    local S = NS.SchemaRuntime
    local seen = countLayoutChanged(function()
        S.BulkRun("reset", "all", function() NS.ApplyLook() end)
        NS.addon:CancelAllTimers()
        M.__fireTimers()
    end)
    assertEqual(seen, 0, "the dropped timer sent nothing")
    seen = countLayoutChanged(function()
        S.BulkRun("reset", "all", function() NS.ApplyLook() end)
        M.__fireTimers()
    end)
    assertEqual(seen, 1, "the next bulk's one LAYOUT_CHANGED")
end)

test("pending timers: a statistic's re-read arms again after CancelAllTimers dropped the last one", function()
    -- red under: onCriteria (modules/StatisticsData.lua) asking only whether it holds a handle, which its
    -- callback alone clears (SM-35)
    M.__fireTimers()
    local SD = NS.StatisticsData
    local real, watched = SD.Watch, 0
    SD.Watch = function() watched = watched + 1 end   -- the re-read's first step; nothing is shown here
    local ok, err = pcall(function()
        SD.OnCriteria()
        NS.addon:CancelAllTimers()
        SD.OnCriteria()
        watched = 0
        M.__fireTimers()
        assertEqual(watched, 1, "the second event's re-read ran")
    end)
    SD.Watch = real
    SD:Reset()
    if not ok then error(err, 0) end
end)

test("pending timers: the Rows page's bulk render still lands after CancelAllTimers dropped the last one", function()
    -- red under: a boolean `pending` in settings/Rows.lua that only render clears
    M.__fireTimers()
    local Rows, H, S = NS.OptionsRows, NS.Helpers, NS.SchemaRuntime
    local hidden = NS.db.profile.skills.hidden
    local realCtx, realRefresh, rendered = Rows.ctx, H.RefreshPanel, 0
    Rows.ctx = { stub = true }
    H.RefreshPanel = function(ctx) if ctx == Rows.ctx then rendered = rendered + 1 end end
    local ok, err = pcall(function()
        S.BulkRun("reset", "skills.hidden", function() NS.SetByPath("skills.hidden.axes", true) end)
        NS.addon:CancelAllTimers()
        S.BulkRun("reset", "skills.hidden", function() NS.SetByPath("skills.hidden.bows", true) end)
        rendered = 0
        M.__fireTimers()
        assertTrue(rendered >= 1, "the second bulk rendered the page")
    end)
    Rows.ctx, H.RefreshPanel = realCtx, realRefresh
    NS.db.profile.skills.hidden = hidden
    hidden.axes, hidden.bows = nil, nil
    M.__fireTimers()
    if not ok then error(err, 0) end
end)
