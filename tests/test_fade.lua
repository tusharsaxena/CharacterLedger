-- tests/test_fade.lua — FF-2 of Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER (LibKa0s#98, calls
-- C1-C5 and C8; WowAddonStandards v2.133.0, options-ui's Window tab and standalone-windows' fade): the General
-- page's Window tab (three fade rows under `general`, on by default, 0.2 s each way, and Tool window scale, LibKa0s#167), the owner's fade config
-- registered with the library, and every window and display this addon builds shown and hidden through the
-- fader: the six family windows, the Journal, the trainer popup, the detached block windows and the merged
-- windows. Rows, bars, headers and the secure overlays are not displays and never fade (C8).
--
-- The kit runs fades instantly (LIBKA0S_FADE_MODE); the ramp cases switch to the library's live mode and step
-- it by hand (W.FadeMode("live"), W.FadeStep, W.FadeFinish), and restore it with an explicit nil.
-- The `fade 12-16` case (TS-5 of docs/test-sim/2026-12-16/) pins test mode's main window and Journal fading in and
-- out, and a second `/cl test` inside the fade-out reversing both.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local W = NS.Widgets
local OWNER = "CharacterLedger"

local function near(a, b) return math.abs((tonumber(a) or -1) - b) < 1e-6 end

--- `fn()` with the library's fades live, stepped by hand; instant again after, every fade finished.
local function live(fn)
    W.FadeMode("live")
    local ok, err = pcall(fn)
    W.FadeFinish()
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end

--- `fn()` with the profile's fade settings set to `fade`, `fadeIn`, `fadeOut`; the defaults back after.
local function withFade(on, fin, fout, fn)
    local g = NS.db.profile.general
    local was = { g.fade, g.fadeIn, g.fadeOut }
    g.fade, g.fadeIn, g.fadeOut = on, fin, fout
    local ok, err = pcall(fn)
    g.fade, g.fadeIn, g.fadeOut = was[1], was[2], was[3]
    if not ok then error(err, 0) end
end

--- The family of checks every routed window or display passes: `show()` and `hide()` drive it, `frame()`
--- answers its frame, `shown()` the addon's own (logical) shown read, `rest` its resting alpha.
local function rampChecks(name, s)
    live(function()
        s.show()
        local f = s.frame()
        assertEqual(W.FadeIsFading(f), "in", name .. ": a show fades in")
        assertTrue(f:IsShown() and (f:GetAlpha() or 1) < s.rest, name .. ": shown, below its resting alpha")
        W.FadeStep(1)
        assertTrue(W.FadeIsFading(f) == nil and near(f:GetAlpha(), s.rest), name .. ": at its resting alpha")
        s.hide()
        assertEqual(W.FadeIsFading(f), "out", name .. ": a hide fades out")
        assertTrue(f:IsShown(), name .. ": still on screen while it fades")
        assertFalse(s.shown(), name .. ": but logically hidden (C5)")
        s.show()   -- the second press of a toggle during the fade-out: a reversal, never a re-hide
        assertEqual(W.FadeIsFading(f), "in", name .. ": a show during the fade-out reverses it")
        assertTrue(f:IsShown() and s.shown(), name .. ": shown again, never hidden in between")
        W.FadeStep(1)
        s.hide()
        W.FadeStep(1)
        assertFalse(f:IsShown(), name .. ": hidden once the fade-out ends")
        assertTrue(near(f:GetAlpha(), s.rest), name .. ": its resting alpha put back on the hidden frame")
    end)
end

-- ── the Window tab ───────────────────────────────────────────────────────────────────────────

-- The Window tab after Master controls, before Skin (Appearance), in the General page's tab order `order`.
local function assertWindowTabPlace(order)
    local pos = {}
    for i, g in ipairs(order) do pos[g] = pos[g] or i end
    assertTrue(pos.Window and pos.Appearance and pos.Window < pos.Appearance, "after Master controls, before Skin")
end

-- The General page's rows by path, and its tab groups in order.
local function generalRows()
    local byPath, order = {}, {}
    for _, row in ipairs(NS.Schema) do
        if row.page == "general" then
            byPath[row.path] = row
            if row.group and order[#order] ~= row.group then order[#order + 1] = row.group end
        end
    end
    return byPath, order
end

-- red under: no Window tab rows on the General page (settings/General.lua), or no defaults under `general`
test("fade: the General page carries a Window tab with the three fade rows, on and 0.2 s by default", function()
    local byPath, order = generalRows()
    local fade, fin, fout = byPath["general.fade"], byPath["general.fadeIn"], byPath["general.fadeOut"]
    assertTrue(fade and fin and fout, "the three rows")
    assertTrue(fade.group == "Window" and fin.group == "Window" and fout.group == "Window", "on the Window tab")
    assertEqual(fade.label, "Fade windows and displays")
    assertEqual(fin.label, "Fade-in duration (s)")
    assertEqual(fout.label, "Fade-out duration (s)")
    assertTrue(fade.default == true and fin.default == 0.2 and fout.default == 0.2, "on, 0.2 s, 0.2 s")
    assertTrue(fin.min == 0 and fin.max == 1 and fin.step == 0.05, "0 to 1 s in 0.05 s steps")
    local P = NS.defaults.profile.general
    assertTrue(P.fade == true and P.fadeIn == 0.2 and P.fadeOut == 0.2, "the defaults, profile-scoped")
    assertWindowTabPlace(order)
end)

-- LK-167 (LibKa0s#167, v1.148.0): FadeRows' opt-in fourth row, the size of the library's own windows.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale = true` (three rows), or a profile default without the key
    local rows = {}
    for _, r in ipairs(NS.Schema) do
        if r.page == "general" and r.group == "Window" then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4, "the Window tab holds four rows")
    local row = rows[4]
    assertEqual(row.path, "general.toolScale"); assertEqual(row.type, "number")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1); assertEqual(row.min, 0.5); assertEqual(row.max, 2); assertEqual(row.step, 0.05)
    assertNil(row.disabledIf, "the fade switch does not dim it")
    assertEqual(NS.db.profile.general.toolScale, 1, "stored in the profile")
    assertEqual(W.ToolScale(OWNER), 1, "the fade source answers it")
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(W.ToolScale(OWNER), 1.5, "a write reaches the library")
    NS.SetByPath("general.toolScale", 1)
end)

-- LK-179 (LibKa0s#179, v1.149.0): the tooltip is composed from the windows settings/General.lua names. This addon
-- opens five of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it opens
    -- left out, or masterScale left out
    local tip = NS.FindSchemaRow("general.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, simulator = true, performance = true,
        ["skin picker"] = true, export = false, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(NS.FindSchemaRow("scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, simulator, performance and skin picker windows. " ..
        "Separate from Master scale.")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange in place of the library's (the console keeps its size until reopened)
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got, setScale, getScale = {}, rawget(f, "SetScale"), rawget(f, "GetScale")
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.SetByPath("general.toolScale", 1.5)
    assertEqual(#got, 1, "resized while open"); assertEqual(got[1], 1.5, "the new scale")
    NS.SetByPath("general.toolScale", 1)
    assertEqual(#got, 2, "and back"); assertEqual(got[2], 1, "the default")
    f.SetScale, f.GetScale = setScale, getScale
    NS.DebugLog:Hide()
end)

-- red under: no W.RegisterFade for the owner (the library's defaults answer whatever the profile says)
test("fade: the owner's config is the profile's, read at every fade", function()
    withFade(false, 0.5, 0.35, function()
        local on, fin, fout = W.FadeConfig(OWNER)
        assertFalse(on, "off follows the profile")
        assertTrue(near(fin, 0.5) and near(fout, 0.35), "both durations")
    end)
    local on, fin, fout = W.FadeConfig(OWNER)
    assertTrue(on == true and near(fin, 0.2) and near(fout, 0.2), "the defaults again")
end)

-- red under: the Window tab's sliders not disabled while the fade is off (owner not passed to FadeRows)
test("fade: the duration sliders are disabled while the fade is off", function()
    local fin
    for _, row in ipairs(NS.Schema) do if row.path == "general.fadeIn" then fin = row end end
    assertTrue(type(fin.disabledIf) == "function", "a disabled test")
    withFade(false, 0.2, 0.2, function() assertTrue(fin.disabledIf() == true, "off: disabled") end)
    assertFalse(fin.disabledIf() == true, "on: enabled")
end)

-- ── the windows ──────────────────────────────────────────────────────────────────────────────

-- red under: W.Show / W.Hide / W.IsShown calling the frame's own Show, Hide and IsShown (modules/Window.lua)
test("fade: each family window fades in to its Master opacity, out on hide, and reverses", function()
    local was = NS.db.profile.alpha
    NS.db.profile.alpha = 0.8
    local ok, err = pcall(function()
        for _, fid in ipairs(NS.FAMILY_ORDER) do
            local Win = NS.Windows.Get(fid)
            Win.Show()
            Win.ApplySettings()
            Win.Hide()
            rampChecks(fid, { show = Win.Show, hide = Win.Hide, frame = Win.Frame, shown = Win.IsShown, rest = 0.8 })
        end
    end)
    NS.db.profile.alpha = was
    for _, Win in NS.Windows.Each() do Win.Hide() Win.ApplySettings() end
    if not ok then error(err, 0) end
end)

-- red under: Toggle reading the frame's own IsShown, so the second press re-hides a fading-out window
test("fade: a family window's toggle during its fade-out reverses it (the logical state)", function()
    local Win = NS.Windows.Get("professions")
    live(function()
        Win.Show()
        W.FadeStep(1)
        assertFalse(Win.Toggle(), "the first press hides")
        assertEqual(W.FadeIsFading(Win.Frame()), "out", "fading out")
        assertTrue(Win.Toggle(), "the second press shows")
        assertEqual(W.FadeIsFading(Win.Frame()), "in", "reversed")
    end)
    Win.Hide()
    assertFalse(Win.Frame():IsShown(), "hidden at the end")
end)

-- red under: the Master opacity written with a bare SetAlpha, lost at the next fade
test("fade: a Master opacity change while a window is shown is its new resting alpha", function()
    local Win = NS.Windows.Get("skills")
    local was = NS.db.profile.alpha
    local ok, err = pcall(function()
        Win.Show()
        NS.db.profile.alpha = 0.6
        Win.ApplySettings()
        assertTrue(near(Win.Frame():GetAlpha(), 0.6), "applied at once")
        Win.Hide()
        live(function()
            Win.Show()
            W.FadeStep(1)
            assertTrue(near(Win.Frame():GetAlpha(), 0.6), "the fade-in ends at the new opacity")
        end)
    end)
    NS.db.profile.alpha = was
    Win.ApplySettings()
    Win.Hide()
    if not ok then error(err, 0) end
end)

-- red under: J.Show / J.Hide / J.IsShown calling the frame's own (modules/Journal.lua)
test("fade: the Journal fades in, out, and reverses", function()
    local J = NS.Journal
    rampChecks("journal", { show = J.Show, hide = J.Hide, frame = J.Frame, shown = J.IsShown, rest = 1 })
    J.Hide()
end)

-- red under: P.Show / P.Hide / P.IsShown calling the frame's own (modules/TrainerPopup.lua)
test("fade: the trainer popup fades in, out, and reverses", function()
    local P = NS.TrainerPopup
    rampChecks("trainer popup", {
        show = function() P.Show("fistWeapons") end, hide = P.Hide, frame = P.Frame, shown = P.IsShown, rest = 1,
    })
    P.Hide()
end)

-- ── the detached and merged windows (HUD displays) ───────────────────────────────────────────

local function dockAll()
    for _, id in ipairs(NS.BLOCKS) do
        local s = NS.db.profile.layout.blocks[id]
        s.filter, s.docked, s.collapsed = "all", true, false
    end
    NS.db.profile.layout.groups = {}
    NS.Detached.Refresh()
    M.__fireTimers()
end

-- red under: modules/Detached.lua's showFrame / hideFrame calling the frame's own Show and Hide, or the
-- Detached windows opacity written with a bare SetAlpha
test("fade: a detached block's window fades in at the Detached windows opacity, out when docked", function()
    local D = NS.Detached
    local st = NS.db.profile.layout.detached
    local was = st.alpha
    st.alpha = 0.7
    if not NS.IsTestMode() then NS.ToggleTestMode() end   -- the sample's rows
    M.__fireTimers()
    local ok, err = pcall(live, function()
        NS.Blocks:Detach("primary")
        M.__fireTimers()
        local f = D.Frame("primary")
        assertTrue(f:IsShown() and W.FadeIsFading(f) == "in", "detached: it fades in")
        W.FadeStep(1)
        assertTrue(near(f:GetAlpha(), 0.7), "at the Detached windows opacity")
        local n = #D.Rows("primary")
        assertTrue(n > 0, "it draws its rows")
        NS.Blocks:Dock("primary")
        M.__fireTimers()
        assertEqual(W.FadeIsFading(f), "out", "docked: it fades out")
        assertEqual(#D.Rows("primary"), n, "its rows stay drawn while it fades")
        W.FadeStep(1)
        assertFalse(f:IsShown(), "then it hides")
        D.Refresh()
        assertEqual(#D.Rows("primary"), 0, "and its rows are parked")
        assertTrue(near(f:GetAlpha(), 0.7), "its resting alpha kept")
    end)
    st.alpha = was
    if NS.IsTestMode() then NS.ToggleTestMode() end
    dockAll()
    if not ok then error(err, 0) end
end)

-- red under: modules/Detached.lua's hideUnlisted skipping a hidden frame whose fade-out left its rows drawn
test("fade: an unlisted detached frame's rows are parked on the refresh after its fade-out ends", function()
    local D = NS.Detached
    local ids = D.Ids
    if not NS.IsTestMode() then NS.ToggleTestMode() end   -- the sample's rows
    M.__fireTimers()
    local ok, err = pcall(live, function()
        NS.Blocks:Detach("primary")
        M.__fireTimers()
        W.FadeStep(1)
        local f = D.Frame("primary")
        assertTrue(#D.Rows("primary") > 0, "it draws its rows")
        D.Ids = function()
            local out = {}
            for _, id in ipairs(ids()) do if id ~= "primary" then out[#out + 1] = id end end
            return out
        end
        D.Refresh()
        assertEqual(W.FadeIsFading(f), "out", "unlisted: it fades out, rows still drawn")
        W.FadeStep(1)
        assertFalse(f:IsShown(), "then it hides")
        D.Refresh()
        assertEqual(#D.Rows("primary"), 0, "the next refresh parks its rows")
    end)
    D.Ids = ids
    if NS.IsTestMode() then NS.ToggleTestMode() end
    dockAll()
    if not ok then error(err, 0) end
end)

-- red under: modules/Groups.lua's G.Refresh / hideFrame calling the frame's own Show and Hide
test("fade: a merged window fades in, and out when its blocks dock back", function()
    local G = NS.Groups
    local ok, err = pcall(function()
        local b = NS.db.profile.layout.blocks
        b.primary.docked, b.other.docked = false, false
        NS.Detached.Refresh()
        live(function()
            local gid = G.Merge("primary", "other", "bottom")
            M.__fireTimers()
            local f = G.Frame(gid)
            assertTrue(f:IsShown() and W.FadeIsFading(f) == "in", "merged: it fades in")
            W.FadeStep(1)
            G.DockAll(gid)
            M.__fireTimers()
            assertEqual(W.FadeIsFading(f), "out", "docked back: it fades out")
            assertFalse(G.Shown()[1] == gid, "no longer a shown merged window (the overlays skip it)")
            W.FadeStep(1)
            assertFalse(f:IsShown(), "then it hides")
        end)
    end)
    dockAll()
    if not ok then error(err, 0) end
end)

-- ── the settings ─────────────────────────────────────────────────────────────────────────────

-- red under: the owner's config not registered (the defaults fade whatever the profile says)
test("fade: off, or a 0 s duration, shows and hides at once even with the fades live", function()
    local Win = NS.Windows.Get("currencies")
    for _, case in ipairs({ { false, 0.2, 0.2, "off" }, { true, 0, 0, "0 s" } }) do
        withFade(case[1], case[2], case[3], function()
            live(function()
                Win.Show()
                assertTrue(Win.Frame():IsShown() and W.FadeIsFading(Win.Frame()) == nil, case[4] .. ": shown at once")
                Win.Hide()
                assertFalse(Win.Frame():IsShown(), case[4] .. ": hidden at once")
            end)
        end)
    end
end)

-- red under: no W.RegisterFade (a library window then fades with the library's defaults)
test("fade: a library window (the debug console) follows the owner's setting", function()
    local D = NS.DebugLog
    if not (D and D.Show and D.Hide) then return end
    withFade(false, 0.2, 0.2, function()
        live(function()
            D:Show()
            assertEqual(W.FadeActive(), 0, "off: the console shows at once")
            D:Hide()
        end)
    end)
end)

-- ── test mode's windows (TS-5 of docs/test-sim/2026-12-16/) ──────────────────────────────────

-- Test mode shows the main window and the Journal (R5-1) through the fader, and its toggle reads their logical
-- shown state, so a second toggle inside the fade-out is a reversal.
-- red under: showTestSurfaces reading frame:IsShown(), which stays true through a fade-out, so a toggle inside it
-- never shows the window again
test("fade 12-16 TS-5: /cl test fades the main window and the Journal in and out; a toggle inside the fade-out reverses both", function()
    local MW, J = NS.MainWindow, NS.Journal
    if NS.IsTestMode() then NS.ToggleTestMode() end
    MW.Hide()
    J.Hide()
    local ok, err = pcall(live, function()
        W.FadeFinish()
        local wins = { { "the main window", MW }, { "the Journal", J } }
        NS.Slash:OnSlash("test")
        M.__fireTimers()   -- its second frame: the Journal, toasts and arrow (F6)
        assertTrue(NS.IsTestMode(), "test mode on")
        local alpha = {}
        for i, w in ipairs(wins) do
            local f = w[2].Frame()
            assertEqual(W.FadeIsFading(f), "in", w[1] .. ": fades in")
            assertTrue(f:IsShown() and w[2].IsShown(), w[1] .. ": shown at once")
            alpha[i] = f:GetAlpha() or 1
        end
        assertTrue(MW.Frame().strip ~= nil and MW.Frame().strip:IsShown(), "the amber strip shows with the window")
        W.FadeStep(1)
        for i, w in ipairs(wins) do
            local f = w[2].Frame()
            assertTrue(W.FadeIsFading(f) == nil and (f:GetAlpha() or 1) > alpha[i], w[1] .. ": its alpha rose")
        end
        NS.Slash:OnSlash("test")
        assertFalse(NS.IsTestMode(), "test mode off")
        for _, w in ipairs(wins) do
            local f = w[2].Frame()
            assertEqual(W.FadeIsFading(f), "out", w[1] .. ": fades out")
            assertTrue(f:IsShown() and not w[2].IsShown(), w[1] .. ": on screen, logically hidden")
        end
        NS.Slash:OnSlash("test")   -- inside the fade-out
        M.__fireTimers()   -- the Journal turns back in the second frame (F6)
        for _, w in ipairs(wins) do
            local f = w[2].Frame()
            assertEqual(W.FadeIsFading(f), "in", w[1] .. ": the fade-out reverses")
            assertTrue(f:IsShown() and w[2].IsShown(), w[1] .. ": shown again, never hidden in between")
        end
        W.FadeStep(1)
        NS.Slash:OnSlash("test")   -- still test mode's: the next off hides them
        W.FadeStep(1)
        for _, w in ipairs(wins) do
            assertFalse(w[2].Frame():IsShown(), w[1] .. ": hidden once the fade-out ends")
        end
    end)
    if NS.IsTestMode() then NS.ToggleTestMode() end
    MW.Hide()
    J.Hide()
    if not ok then error(err, 0) end
end)
