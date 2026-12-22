-- tests/test_header_buttons.lua — AD-86-SM, LibKa0s#86 (Ka0sAddonsCommonTasks
-- docs/2026-11-17-LIBKA0S_V1_105_ADOPTION, wave B; WowAddonStandards v2.113.0, standalone-windows,
-- *Title-bar controls*): every window this addon owns builds its title-bar marks with LibKa0s
-- Widgets' HeaderButtons, right-aligned, left to right the window's own extras, then settings, then
-- close, one 18 px slot, PAD (6) from the corner and GAP (6) apart, and the settings mark opens this
-- addon's settings through the opener its launcher registered:
--   the main window (lock, journal, expand / collapse all, settings, close),
--   the Journal (lock, settings, close),
--   the trainer popup (close alone: a companion of the skills window, FB-SM-03),
--   a detached block's band and a merged window's band (their block-header marks as the strip's
--     extras, then settings; no close, as before; HB-CL, tests/test_hb_bands.lua).
-- The library-absent rung builds the same strip from this addon's own marks.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local W, J, B, D, G, TP = NS.MainWindow, NS.Journal, NS.Blocks, NS.Detached, NS.Groups, NS.TrainerPopup
local Widgets = M.LibStub("LibKa0s-Widgets-1.0")

--- Count NS.OpenOptionsPanel calls while `fn` runs (the launcher's registered opener calls it).
local function countOpens(fn)
    local saved, n = NS.OpenOptionsPanel, 0
    NS.OpenOptionsPanel = function() n = n + 1 end
    local ok, err = pcall(fn)
    NS.OpenOptionsPanel = saved
    if not ok then error(err, 0) end
    return n
end

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

local function join(list) return table.concat(list, ",") end

--- The strip's offsets from the corner, outermost first, at the library's pitch.
local function pitch(n)
    local H = Widgets.HEADER
    local out, off = {}, H.PAD
    for i = 1, n do out[i] = -off; off = off + H.SIZE + H.GAP end
    return out
end

local function assertStrip(hb, keys, what)
    assertTrue(type(hb) == "table", what .. ": the window carries the library's strip (frame.headerButtons)")
    assertEqual(join(hb.order), join(keys), what .. ": left to right, extras . settings . close")
    local want = pitch(#keys)
    for i = #keys, 1, -1 do
        local key = keys[i]
        assertEqual(hb.offsets[key], want[#keys - i + 1], what .. ": " .. key .. " at the library's pitch")
    end
end

test("AD-86 main window: lock, journal, expand / collapse all, minimize, settings, close on HeaderButtons", function()
    W.Show()
    local f = W.Frame()
    local hb = f.headerButtons
    assertStrip(hb, { "lock", "journal", "toggleAll", "minimize", "settings", "close" }, "the main window")
    assertTrue(hb.settings == f.settingsButton and hb.close == f.close, "the window keeps its names")
    assertTrue(hb.extras.lock == f.lockButton and hb.extras.journal == f.journalButton
        and hb.extras.toggleAll == f.toggleAllButton, "every extra by its old name")
    assertEqual(f.settingsButton.tip, NS.L["Open the settings panel"], "the settings mark keeps its words")
    assertEqual(f.settingsButton.__tip, NS.L["Open the settings panel"], "and the library shows them")
    W.Hide()
end)

test("AD-86 main window: the settings mark opens the settings through the launcher's opener", function()
    W.Show()
    local f = W.Frame()
    assertEqual(countOpens(function() click(f.settingsButton) end), 1, "one click, the settings panel")
    W.Hide()
end)

--- One open block with a row, so a click on Expand / Collapse all has something to fold.
local function withOpenBlock(fn)
    local skills = { byKey = { guns = { key = "guns", name = "Guns", category = "weapon", rank = 105, max = 110,
                                        tempPoints = 0, modifier = 0, learned = true } },
                     order = { weapon = { "guns" } } }
    local stats = { base = {}, spell = {}, defense = {}, utility = {} }
    local saved = B.source
    B.source = function() return skills, stats end
    local ok, err = pcall(fn)
    B.source = saved
    for _, id in ipairs(NS.BLOCKS) do NS.db.profile.layout.blocks[id].collapsed = false end
    W.Hide()
    if not ok then error(err, 0) end
end

test("AD-86 main window: the expand / collapse all mark's tooltip follows what a click does", function()
    -- The library's HeaderButton shows `__tip` on hover, so that is the field pinned through a toggle
    -- (review fix: the mark's own `tip` alone is not what the player reads).
    local SW = NS.Windows.Get("skills")   -- SMW-04: the one open block is a weapon skill, the Skills window's
    withOpenBlock(function()
        SW.Show()
        SW.Render()
        local b = SW.Frame().toggleAllButton
        assertTrue(SW.AnyExpanded(), "a block is open")
        assertEqual(b.__tip, NS.L["Collapse all blocks"], "open: the library shows Collapse all")
        click(b)
        M.__fireTimers()
        SW.Render()
        assertEqual(b.__tip, NS.L["Expand all blocks"], "all collapsed: the library shows Expand all")
        assertEqual(b.tip, b.__tip, "and the mark's own words agree")
        click(b)
        M.__fireTimers()
        SW.Render()
        assertEqual(b.__tip, NS.L["Collapse all blocks"], "expanded again: back to Collapse all")
    end)
end)

test("AD-86 journal: lock, minimize, settings, close on HeaderButtons, and settings opens the settings", function()
    J.Show()
    local f = J.Frame()
    local hb = f.headerButtons
    assertStrip(hb, { "lock", "minimize", "settings", "close" }, "the Journal")
    assertTrue(hb.extras.lock == f.lockButton and hb.close == f.close and hb.settings == f.settingsButton,
        "the window keeps its names")
    assertEqual(f.lockButton.tip, NS.L["Lock or unlock every window"], "the lock keeps its words")
    assertEqual(countOpens(function() click(f.settingsButton) end), 1, "one click, the settings panel")
    J.Hide()
end)

-- FB-SM-03 (WowAddonStandards v2.119.0, standalone-windows, *A companion window carries no settings
-- mark*): the trainer popup opens only from a row of the skills window (or the arrow's menu, which
-- points at that window's trainers), shows only that row's trainers, closes with the window and keeps
-- no saved position, so it is a companion: the close alone, built with HeaderButtons' companion.
test("FB-SM-03 trainer popup: a companion, the close alone on HeaderButtons", function()
    local savedFaction = M.UnitFactionGroup
    M.UnitFactionGroup = function() return "Alliance", "Alliance" end
    local ok, err = pcall(function()
        TP.Show("fistWeapons")
        local f = TP.Frame()
        assertStrip(f.headerButtons, { "close" }, "the trainer popup")
        assertTrue(f.headerButtons.companion == true, "recorded as a companion")
        assertTrue(f.headerButtons.settings == nil and f.settingsButton == nil, "no settings mark")
        assertTrue(f.headerButtons.optOut == nil, "a companion, not a waiver")
        assertTrue(f.headerButtons.close == f.close, "the window keeps its close")
        assertTrue(f:IsShown(), "the popup is open")
    end)
    TP.Hide()
    M.UnitFactionGroup = savedFaction
    if not ok then error(err, 0) end
end)

--- A detached block and a merged window open, `fn(band, merged)`; everything docked again after.
local function withBands(fn)
    B:Detach("weapon")
    M.__fireTimers()
    local b = NS.db.profile.layout.blocks
    b.primary.docked, b.other.docked = false, false
    D.Refresh()
    local gid = G.Merge("primary", "other", "bottom")
    M.__fireTimers()
    local ok, err = pcall(fn, D.Frame("weapon"), G.Frame(gid))
    for _, id in ipairs(NS.BLOCKS) do
        local s = NS.db.profile.layout.blocks[id]
        s.filter, s.docked, s.collapsed = "all", true, false
    end
    NS.db.profile.layout.groups = {}
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

test("AD-86 detached and merged bands: a settings mark in the corner, opening the settings", function()
    withBands(function(band, merged)
        for _, w in ipairs({ { "a detached block's band", band, "restore,filter,sort,dock,minimize,settings" },
                             { "a merged window's band", merged, "dockAll,minimize,settings" } }) do
            local what, f, order = w[1], w[2], w[3]
            local hb = f.headerButtons
            assertTrue(type(hb) == "table", what .. ": the library's strip")
            assertEqual(join(hb.order), order, what .. ": its marks (HB-CL), then settings, no close (it has none)")
            assertTrue(hb.close == nil, what .. ": no close is added")
            assertTrue(hb.settings ~= nil and hb.settings == f.settingsButton, what .. ": the settings mark")
            assertEqual(hb.offsets.settings, -Widgets.HEADER.PAD, what .. ": in the corner")
            assertTrue(f.bandParts == nil, what .. ": no part list: the band always shows (TB-CL)")
            assertEqual(countOpens(function() click(f.settingsButton) end), 1, what .. ": opens the settings")
        end
    end)
end)

--- Record the x of every RIGHT point production sets on each of `regions` while `fn` runs (the kit
--- records a frame's points only on a texture): answers { [region] = x }.
local function rightXDuring(regions, fn)
    local got = {}
    for _, r in ipairs(regions) do
        rawset(r, "SetPoint", function(self, point, _, _, x) if point == "RIGHT" then got[self] = x end end)
    end
    local ok, err = pcall(fn)
    for _, r in ipairs(regions) do rawset(r, "SetPoint", nil) end
    if not ok then error(err, 0) end
    return got
end

test("AD-86 detached and merged bands: the skin's header places settings in the corner, the marks inward at the pitch", function()
    withBands(function(band, merged)
        local H = Widgets.HEADER
        local was = NS.GetSetting("skin.skin")
        local other
        for _, s in ipairs(M.LibStub("LibKa0s-Skin-1.0"):Skins()) do if s.key ~= was then other = s.key break end end
        local regions = { band.settingsButton, band.dock, band.collapse, merged.settingsButton, merged.dockAll, merged.minimize }
        local got = rightXDuring(regions, function()
            NS.SetByPath("skin.skin", other)   -- a switch places every recorded header again
            M.__fireTimers()
        end)
        NS.SetByPath("skin.skin", was or NS.DEFAULT_SKIN)
        M.__fireTimers()
        for _, w in ipairs({ { "a detached block's band", band, band.dock }, { "a merged window's band", merged, merged.dockAll } }) do
            local what, f, inner = w[1], w[2], w[3]
            assertEqual(got[f.settingsButton], -H.PAD, what .. ": settings PAD from the corner")
            assertEqual(got[f.minimize], -(H.PAD + H.SIZE + H.GAP), what .. ": the minimize mark next, GAP inward")
            assertEqual(got[inner], -(H.PAD + 2 * (H.SIZE + H.GAP)), what .. ": then the dock mark")
        end
    end)
end)

-- ── the library-absent rung ──────────────────────────────────────────────────────────────────

local loadDegraded = dofile("tests/degraded_env.lua")

test("AD-86 degraded: without LibKa0s the main window and the Journal still build the strip, settings opening the panel", function()
    local NS2 = loadDegraded()
    NS2.addon:OnInitialize()
    NS2.addon:OnEnable()
    NS2.MainWindow.Show()
    local f = NS2.MainWindow.Frame()
    local hb = f.headerButtons
    assertTrue(type(hb) == "table", "the same strip, this addon's marks")
    assertEqual(join(hb.order), "lock,journal,toggleAll,minimize,settings", "extras . minimize . settings (no close without Core)")
    local n = 0
    NS2.OpenOptionsPanel = function() n = n + 1 end
    click(f.settingsButton)
    assertEqual(n, 1, "the settings mark opens the panel")
    NS2.MainWindow.Hide()
    NS2.Journal.Show()
    assertEqual(join(NS2.Journal.Frame().headerButtons.order), "lock,minimize,settings", "the Journal's strip")
    NS2.Journal.Hide()
end)

test("FB-SM-03 degraded: without LibKa0s a companion's marks carry no settings", function()
    local NS2, M2 = loadDegraded()
    local frame = M2.CreateFrame("Frame", nil, M2.UIParent)
    local hb = NS2.Chrome.TitleMarks(frame, { close = function() end, companion = true,
        extras = { { key = "x", icon = "info", glyph = "?", onClick = function() end } } })
    assertTrue(hb.settings == nil, "no settings mark")
    assertTrue(hb.companion == true, "recorded as a companion")
    for _, key in ipairs(hb.order) do assertTrue(key ~= "settings", "settings is not in the strip") end
end)


-- ── R8-CL1 (owner feedback round 8): a family window's title never runs under its marks ─────────────
-- red under: modules/Window.lua anchoring the title once, by NS.Skin.Header's CENTER (which never bounds
-- the far edge), with word wrap on: a narrow window's title ran under the lock and the journal marks.
-- Since IR-R-CharacterLedger (LibKa0s#140) the bounding is the library's (SkinPaintTitle, laid against
-- the band's width): the mock gives the band no width of its own, so the cases give it the window's.

local bandWidth   -- the title band's width the library lays against (withTitle; a grip drag moves it)

--- Family window `fid` at Window width `w` (one column) with a title `tw` px wide, `fn(W, f, band)`; then as before.
local function withTitle(fid, w, tw, fn)
    local s = NS.db.profile.windows[fid]
    local savedW, savedC = s.width, s.columns
    s.width, s.columns = w, 1
    local Win = NS.Windows.Get(fid)
    Win.Show()
    local f = Win.Frame()
    local _, band = f.title:GetPoint(1)
    bandWidth = w
    rawset(band, "GetWidth", function() return bandWidth end)
    f.title.GetUnboundedStringWidth = function() return tw end
    Win.Refresh(true)
    local ok, err = pcall(fn, Win, f, band)
    rawset(band, "GetWidth", nil)
    f.title.GetUnboundedStringWidth = nil
    if Win.IsFolded() then Win.Fold().fold:Set(false) end
    s.minimized = false
    if NS.IsTestMode() then NS.ToggleTestMode() end
    M.__fireTimers()
    s.width, s.columns = savedW, savedC
    Win.Hide()
    if not ok then error(err, 0) end
end

--- The title's anchor points as { [point] = { rel, relPoint, x, y } }.
local function pointsOf(fs)
    local out = {}
    for i = 1, fs:GetNumPoints() do
        local p, rel, rp, x, y = fs:GetPoint(i)
        out[p] = { rel, rp, x, y }
    end
    return out
end

test("R8-CL1: a narrow family window lays its title from the left, one line, bounded by the leftmost mark", function()
    withTitle("professions", 320, 200, function(Win, f)
        assertEqual(Win.TitleLay(), "left", "laid from the left")
        local pts = pointsOf(f.title)
        assertTrue(pts.LEFT ~= nil or pts.TOPLEFT ~= nil, "a left point")
        assertTrue(pts.RIGHT ~= nil, "and a right point")
        assertTrue(pts.RIGHT[2] == "RIGHT", "on the band's right edge")
        -- Clear of every right mark (lock, journal, toggle all, fold, settings, close), a gap short of them.
        assertTrue(-pts.RIGHT[3] > 6 * NS.Chrome.SIZE, "short of the marks: " .. tostring(pts.RIGHT[3]))
        assertEqual(f.title:GetJustifyH(), "LEFT", "left-justified")
        assertTrue(not f.title:CanWordWrap(), "one line, truncated")
    end)
end)

test("R8-CL1: a wide family window keeps its title centered", function()
    withTitle("professions", 700, 200, function(Win, f)
        assertEqual(Win.TitleLay(), "center", "centered")
        local pts = pointsOf(f.title)
        assertTrue(pts.LEFT ~= nil and pts.RIGHT ~= nil and pts.LEFT[3] == -pts.RIGHT[3], "bounded symmetrically, so centered on the band")
        assertEqual(f.title:GetJustifyH(), "CENTER", "center-justified")
    end)
end)

test("R8-CL1: a window resized narrow by the grip relays its title as it goes, and wide again centers it", function()
    withTitle("skills", 700, 200, function(Win, f)
        assertEqual(Win.TitleLay(), "center", "centered to begin with")
        local grip = f.resizeGrip
        grip:__fire("OnMouseDown", "LeftButton")
        bandWidth = 330
        Win.Relayout(330)
        assertEqual(Win.TitleLay(), "left", "dragged narrow: from the left")
        bandWidth = 710
        Win.Relayout(710)
        assertEqual(Win.TitleLay(), "center", "dragged wide: centered again")
        grip:__fire("OnMouseUp", "LeftButton")
    end)
end)

test("R8-CL1: a skin switch keeps a narrow window's title bounded (Header's replay drops the extra point)", function()
    withTitle("professions", 320, 200, function(Win, f)
        local Skin = M.LibStub("LibKa0s-Skin-1.0")
        local source, current = Skin:GetChoice("CharacterLedger")
        local other
        for _, def in ipairs(Skin:Skins()) do if def.key ~= current then other = def.key break end end
        assertTrue(other ~= nil, "a second skin to switch to")
        local ok, err = pcall(function()
            Skin:SetChoice("CharacterLedger", source, other)
            M.__fireTimers()
            assertEqual(Win.TitleLay(), "left", "still from the left")
            assertTrue(pointsOf(f.title).RIGHT ~= nil, "still bounded by the marks")
        end)
        Skin:SetChoice("CharacterLedger", source, current)
        M.__fireTimers()
        if not ok then error(err, 0) end
    end)
end)

test("R8-CL1: folded in test mode, a bounded title is sized to its text so the mode word follows it", function()
    withTitle("professions", 320, 80, function(Win, f)
        if not NS.IsTestMode() then NS.ToggleTestMode() end
        M.__fireTimers()
        click(f.minimizeButton)
        local word = Win.Fold():Marker()
        assertTrue(Win.Fold():MarkerShown() and word ~= nil, "the fold's mode word shows")
        word.GetUnboundedStringWidth = function() return 60 end
        Win.Render()
        assertEqual(Win.TitleLay(), "left", "title and word together do not clear the marks centered")
        local pts = pointsOf(f.title)
        assertTrue(pts.RIGHT == nil, "no right bound: the word would sit against the marks")
        assertEqual(f.title:GetWidth(), 80, "the title's own width, so the word sits right after its text")
        local wp = pointsOf(word).LEFT
        assertTrue(wp and wp[1] == f.title and wp[2] == "RIGHT", "the word at the title's right")
        f.title.GetUnboundedStringWidth = function() return 400 end
        Win.Render()
        local w = f.title:GetWidth()
        assertTrue(w > 0 and w < 400, "a long title is cut short of the word and the marks")
        word.GetUnboundedStringWidth = nil
    end)
end)
