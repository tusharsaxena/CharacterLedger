-- tests/test_hb_bands.lua — HB-CL (Ka0sAddonsCommonTasks docs/2026-12-01-REVENDOR_LIBKA0S_V1_124,
-- LibKa0s#114, WidgetsHeader minor 3): a detached block's band (dock, collapse, sort, filter, restore)
-- and a merged window's band (dock all, collapse all).
--
-- The first half pins what those marks draw, whoever builds them: the art and its ink-box crop (the
-- dock and dock-all marks turned 180 degrees), the collapse chevrons, the filter's filled badge (a 16 px
-- square in icon.tint, the funnel at 10 px in win.bg, the square text.link under the pointer), the
-- restore mark shown only while the block hides rows, its words, and the strip's order from the corner.
-- The window header's block-header marks keep this addon's mark (they are no HeaderButtons strip), so
-- the same states are painted by two paths; the last characterization case holds them to one look.
--
-- The second half is the adoption: the band marks are the library strip's own extras (`badge`,
-- `texCoord`, `shown`, `onLayout`), a hidden restore mark takes no slot, and the host's PlaceInward is
-- gone. Without the Widgets library (a real library-absent load, tests/degraded_env.lua) the strip is
-- this addon's own marks, as the repo degrades elsewhere.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local B, W, D, G, C = NS.Blocks, NS.MainWindow, NS.Detached, NS.Groups, NS.Chrome
local Widgets = M.LibStub("LibKa0s-Widgets-1.0")

local function near(a, b) return type(a) == "number" and math.abs(a - b) < 1e-6 end

local function color(token)
    local r, g, b = NS.Skin.Color(token)
    return ("%.3f,%.3f,%.3f"):format(r or -1, g or -1, b or -1)
end

local function tintOf(tex)
    local r, g, b = tex:GetVertexColor()
    return ("%.3f,%.3f,%.3f"):format(r or -1, g or -1, b or -1)
end

local function fillOf(tex)
    local c = tex.__color or {}
    return ("%.3f,%.3f,%.3f"):format(c[1] or -1, c[2] or -1, c[3] or -1)
end

local function longSide(tex)
    local w, h = tex:GetSize()
    return math.max(w or 0, h or 0)
end

--- Whether `tex` is cropped to `icon`'s ink box (C.INK), upright or (`turned`) a half turn.
local function cropped(tex, icon, turned)
    local box = C.INK[icon] or { 0, 0, 64, 64 }
    local l, t, r, btm = box[1] / 64, box[2] / 64, box[3] / 64, box[4] / 64
    local c = { tex:GetTexCoord() }   -- UL, LL, UR, LR, each x then y
    if turned then return near(c[1], r) and near(c[2], btm) and near(c[5], l) and near(c[4], t) end
    return near(c[1], l) and near(c[2], t) and near(c[5], r) and near(c[4], btm)
end

local function badgeShown(b) return b.badge ~= nil and b.badge:IsShown() end

--- The weapon block detached and, in the preview's data, primary and other merged: fn(band, merged).
local function withBands(fn)
    local layout = NS.db.profile.layout
    NS.Preview.Apply(true)
    M.__fireTimers()
    layout.blocks.weapon.docked = false
    layout.blocks.primary.docked, layout.blocks.other.docked = false, false
    D.Refresh()
    local gid = G.Merge("primary", "other", "bottom")
    M.__fireTimers()
    local ok, err = pcall(fn, D.Frame("weapon"), G.Frame(gid))
    NS.db.profile.skills.hidden = NS.db.profile.skills.hidden or {}
    NS.db.profile.skills.hidden.daggers = nil
    for _, id in ipairs(NS.BLOCKS) do
        local s = layout.blocks[id]
        s.filter, s.docked, s.collapsed = "all", true, false
    end
    layout.groups = {}
    D.Refresh()
    W.Hide()
    NS.Preview.Apply(false)
    M.__fireTimers()
    if not ok then error(err, 0) end
end

local function hideDaggers(on)
    NS.SetByPath("skills.hidden.daggers", on or nil)
    M.__fireTimers()
end

-- ── characterization: what the band marks draw ───────────────────────────────────────────────

test("HB-CL bands draw: the dock marks turned, the chevrons per state, every mark fitted at rest in icon.tint", function()
    -- red under: a dock or dock-all mark drawn upright (the detach art, not the attach mark), a collapse
    -- chevron that does not swap with the block's state, or a band mark tinted off icon.tint at rest.
    withBands(function(band, merged)
        for _, m in ipairs({ { "band dock", band.dock }, { "merged dock all", merged.dockAll } }) do
            local what, b = m[1], m[2]
            assertEqual(b.icon:GetTexture(), NS.Icon("external-link"), what .. ": the detach art")
            assertTrue(cropped(b.icon, "external-link", true), what .. ": turned 180 degrees (the attach mark)")
            assertTrue(near(longSide(b.icon), C.INK_SIZE), what .. ": the header marks' size")
        end
        for _, k in ipairs({ "dock", "collapse", "sort", "filter" }) do
            assertEqual(tintOf(band[k].icon), color("icon.tint"), "band " .. k .. ": at rest in icon.tint")
        end
        assertEqual(band.collapse.icon:GetTexture(), NS.Icon("chevron-down"), "expanded: the down chevron")
        assertTrue(cropped(band.collapse.icon, "chevron-down"), "cropped to its ink")
        B:ToggleCollapsed("weapon")
        M.__fireTimers()
        assertEqual(band.collapse.icon:GetTexture(), NS.Icon("chevron-right"), "collapsed: the right chevron")
        assertTrue(cropped(band.collapse.icon, "chevron-right"), "cropped to its ink")
        assertTrue(near(longSide(band.collapse.icon), C.INK_SIZE), "at the marks' size")
        assertEqual(tintOf(band.collapse.icon), color("icon.tint"), "in the same color")
        B:ToggleCollapsed("weapon")
        M.__fireTimers()
        assertEqual(merged.collapseAll.icon:GetTexture(), NS.Icon("chevron-down"), "a section open: collapse all")
        G.CollapseAll(merged.gid)
        M.__fireTimers()
        assertEqual(merged.collapseAll.icon:GetTexture(), NS.Icon("chevron-right"), "every section closed: expand all")
        assertTrue(cropped(merged.collapseAll.icon, "chevron-right"), "cropped to its ink")
        assertEqual(band.sort.icon:GetTexture(), NS.Icon(B.SORT_ICON[B.SortOf("weapon")]), "the sort mark per order")
        assertTrue(band.sort.tip ~= nil and band.sort.tip:find("Sorted:", 1, true) == 1, "its words name the order")
    end)
end)

test("HB-CL bands draw: the filter's filled badge while it narrows, hot under the pointer, plain on All", function()
    -- red under: no badge while the filter narrows, a badge left up on All, the funnel not inset to
    -- 10 px in win.bg on the square, or the square not turning text.link under the pointer.
    withBands(function(band)
        local f = band.filter
        assertFalse(badgeShown(f), "All: no badge")
        assertTrue(near(longSide(f.icon), C.INK_SIZE), "the funnel at the marks' size")
        assertTrue(NS.SetByPath("layout.blocks.weapon.filter", "learned"))
        M.__fireTimers()
        assertTrue(badgeShown(f), "narrowing: the badge")
        local w, h = f.badge:GetSize()
        assertTrue(w == C.BADGE_SIZE and h == C.BADGE_SIZE, "a 16 px square")
        assertEqual(fillOf(f.badge), color("icon.tint"), "in the marks' rest color")
        assertEqual(tintOf(f.icon), color("win.bg"), "the funnel in the window's background")
        assertTrue(near(longSide(f.icon), C.BADGE_INK), "the funnel inset at 10 px")
        assertTrue(cropped(f.icon, B.FILTER_ICON), "still cropped to its ink")
        assertTrue(f.badge:GetDrawLayer() == "ARTWORK" and f.icon:GetDrawLayer() == "OVERLAY", "the square under the funnel")
        f:__fire("OnEnter")
        assertEqual(fillOf(f.badge), color("text.link"), "the square hot under the pointer")
        assertEqual(tintOf(f.icon), color("win.bg"), "the funnel still dark on it")
        f:__fire("OnLeave")
        assertEqual(fillOf(f.badge), color("icon.tint"), "at rest again")
        assertTrue(f.tip:find("Showing:", 1, true) == 1, "its words name the filter")
        assertTrue(NS.SetByPath("layout.blocks.weapon.filter", "all"))
        M.__fireTimers()
        assertFalse(badgeShown(f), "back on All: no badge")
        assertTrue(near(longSide(f.icon), C.INK_SIZE), "the funnel at its own size again")
        assertEqual(tintOf(f.icon), color("icon.tint"), "in icon.tint again")
    end)
end)

test("HB-CL bands draw: the restore mark only while the block hides rows, with its count", function()
    -- red under: the restore mark shown with nothing hidden, absent while a row is hidden, its words
    -- miscounting, or the mark staying up after its click shows the row again.
    withBands(function(band)
        assertFalse(band.restore:IsShown(), "nothing hidden: no restore mark")
        hideDaggers(true)
        assertTrue(band.restore:IsShown(), "a hidden row: the eye")
        assertEqual(band.restore.icon:GetTexture(), NS.Icon("eye"))
        assertEqual(band.restore.tip, "1 hidden row. Click to show it again.")
        band.restore:GetScript("OnClick")(band.restore, "LeftButton")
        M.__fireTimers()
        assertFalse(band.restore:IsShown(), "shown again: the mark goes")
    end)
end)

test("HB-CL bands draw: the window header's filter badge and the band's are painted alike", function()
    -- red under: the window header's block-header filter mark and the band's painting the same state
    -- in a different square color, ink color, square size or ink size, at rest or hot.
    withBands(function(band)
        assertTrue(NS.SetByPath("layout.blocks.secondary.filter", "belowCap"))
        assertTrue(NS.SetByPath("layout.blocks.weapon.filter", "learned"))
        W.Show()
        W.Refresh(true)
        M.__fireTimers()
        local main
        for _, h in ipairs(W.Headers()) do if h.id == "secondary" then main = h.filter end end
        assertTrue(main ~= nil and badgeShown(main) and badgeShown(band.filter), "both narrow")
        assertEqual(fillOf(band.filter.badge), fillOf(main.badge), "one square color")
        assertEqual(tintOf(band.filter.icon), tintOf(main.icon), "one ink color")
        assertEqual(table.concat({ band.filter.badge:GetSize() }, "x"), table.concat({ main.badge:GetSize() }, "x"), "one square")
        assertTrue(near(longSide(band.filter.icon), longSide(main.icon)), "one ink size")
        for _, b in ipairs({ main, band.filter }) do b:__fire("OnEnter") end
        assertEqual(fillOf(band.filter.badge), fillOf(main.badge), "one hot square")
        for _, b in ipairs({ main, band.filter }) do b:__fire("OnLeave") end
        assertEqual(tintOf(band.sort.icon), tintOf(W.HeaderFor("secondary").sort.icon), "an unbadged mark rests alike")
        NS.SetByPath("layout.blocks.secondary.filter", "all")
    end)
end)

-- ── the adoption: the band marks are the library strip's own (WidgetsHeader 3) ──────────────────

local function join(list) return table.concat(list, ",") end

--- The strip's offsets from the corner for `n` shown marks, outermost first, at the library's pitch.
local function pitch(n)
    local H = Widgets.HEADER
    local out, off = {}, H.PAD
    for i = 1, n do out[i] = -off; off = off + H.SIZE + H.GAP end
    return out
end

test("HB-CL bands: every band mark is a HeaderButtons extra, left to right, the settings mark outermost", function()
    -- red under: a band mark built outside the library strip (no SetBadge, not in hb.extras by name),
    -- the strip's order changed, or the host's D.PlaceInward export brought back beside the strip.
    assertTrue((Widgets.MODULES.WidgetsHeader or 0) >= 3, "the vendored WidgetsHeader carries the state")
    withBands(function(band, merged)
        local hb = band.headerButtons
        assertEqual(join(hb.order), "restore,filter,sort,collapse,dock,settings", "the detached band's strip")
        for _, k in ipairs({ "restore", "filter", "sort", "collapse", "dock" }) do
            assertTrue(hb.extras[k] ~= nil and hb.extras[k] == band[k], k .. ": the strip's extra, kept by its name")
            assertEqual(type(rawget(band[k], "SetBadge")), "function", k .. ": a library mark (badge, crop, shown)")
            assertTrue(band[k]:GetFrameLevel() > band:GetFrameLevel(), k .. ": over the window, at the chrome level")
        end
        local mh = merged.headerButtons
        assertEqual(join(mh.order), "collapseAll,dockAll,settings", "the merged band's strip")
        assertTrue(mh.extras.dockAll == merged.dockAll and mh.extras.collapseAll == merged.collapseAll, "kept by name")
        assertEqual(band.dock:GetArt(), "external-link", "the dock mark's art")
        assertEqual(merged.dockAll:GetArt(), "external-link", "the dock all mark's art")
        -- negative-only: red if Detached exports PlaceInward again (the host placing marks the strip owns);
        -- the strip-order and extras checks above are its positive pair.
        assertTrue(D.PlaceInward == nil, "the host's placement is retired")
    end)
end)

test("HB-CL bands: the hidden restore mark takes no slot; a hidden row shows it and the strip re-lays through the skin's header", function()
    -- red under: a hidden restore mark that still takes a slot (the settings/dock/filter offsets would
    -- shift one pitch and the hb.offsets.restore == nil checks fail), its slot not reopened when a row
    -- hides, or onLayout not re-placing the band through NS.Skin.Header.
    withBands(function(band)
        local hb = band.headerButtons
        local want = pitch(5)
        assertFalse(band.restore:GetShownState(), "nothing hidden: the restore mark's flag is off")
        -- red if the hidden mark keeps a slot; paired with the settings/dock/filter offsets just below.
        assertTrue(hb.offsets.restore == nil, "and it takes no slot")
        assertEqual(hb.offsets.settings, want[1], "settings in the corner")
        assertEqual(hb.offsets.dock, want[2], "dock next")
        assertEqual(hb.offsets.filter, want[5], "the filter the strip's last shown mark")
        local headers, saved = 0, NS.Skin.Header
        NS.Skin.Header = function(f, spec)
            if f == band then
                headers = headers + 1
                assertTrue(spec.right == hb.right, "the skin's header is handed the strip's own right list")
            end
            return saved(f, spec)
        end
        local ok, err = pcall(function()
            hideDaggers(true)
            assertTrue(band.restore:GetShownState() and band.restore:IsShown(), "a hidden row: shown")
            assertEqual(pitch(6)[6], hb.offsets.restore, "the restore mark takes the next slot")
            assertTrue(headers >= 1, "onLayout placed the strip on the band again")
            local n = headers
            hideDaggers(false)
            assertFalse(band.restore:GetShownState(), "shown again: hidden")
            -- red if the slot stays open once the row shows again; the slot it held is pinned above.
            assertTrue(hb.offsets.restore == nil, "its slot closed")
            assertTrue(headers > n, "and the band placed again")
        end)
        NS.Skin.Header = saved
        if not ok then error(err, 0) end
    end)
end)

test("HB-CL bands: the filter badge, the chevron and the dock crop are the mark's own state", function()
    -- red under: the filter badge, the collapse chevron or the dock's reversed crop held by host-side
    -- texture writes instead of the library mark's GetBadge/GetArt/texCoord state.
    withBands(function(band, merged)
        assertTrue(band.filter:GetBadge() == nil, "All: no badge")
        assertTrue(NS.SetByPath("layout.blocks.weapon.filter", "learned"))
        M.__fireTimers()
        assertEqual(band.filter:GetBadge(), "icon.tint", "narrowing: badged in the marks' rest token")
        assertEqual(band.filter:GetArt(), B.FILTER_ICON, "the funnel kept")
        assertTrue(NS.SetByPath("layout.blocks.weapon.filter", "all"))
        M.__fireTimers()
        assertTrue(band.filter:GetBadge() == nil, "back on All")
        B:ToggleCollapsed("weapon")
        M.__fireTimers()
        assertEqual(band.collapse:GetArt(), "chevron-right", "collapsed: SetArt swaps the chevron")
        B:ToggleCollapsed("weapon")
        M.__fireTimers()
        assertEqual(band.collapse:GetArt(), "chevron-down", "expanded again")
        G.CollapseAll(merged.gid)
        M.__fireTimers()
        assertEqual(merged.collapseAll:GetArt(), "chevron-right", "every section closed")
        assertTrue(cropped(band.dock.icon, "external-link", true), "the dock crop reversed through texCoord")
    end)
end)

test("HB-CL bands: a skin switch keeps the badge and repaints it in the new skin's tokens", function()
    -- red under: a skin switch that drops the filter badge or leaves the square, the funnel or an
    -- unbadged mark in the old skin's colors.
    local Skin = M.LibStub("LibKa0s-Skin-1.0")
    withBands(function(band)
        assertTrue(NS.SetByPath("layout.blocks.weapon.filter", "learned"))
        M.__fireTimers()
        local was = NS.GetSetting("skin.skin")
        local other
        for _, s in ipairs(Skin:Skins()) do if s.key ~= was then other = s.key break end end
        NS.SetByPath("skin.skin", other)
        M.__fireTimers()
        local ok, err = pcall(function()
            assertTrue(badgeShown(band.filter), other .. ": the badge survives the switch")
            assertEqual(fillOf(band.filter.badge), color("icon.tint"), other .. ": the square in its icon.tint")
            assertEqual(tintOf(band.filter.icon), color("win.bg"), other .. ": the funnel in its win.bg")
            assertEqual(tintOf(band.sort.icon), color("icon.tint"), other .. ": an unbadged mark in its icon.tint")
        end)
        NS.SetByPath("skin.skin", was or NS.DEFAULT_SKIN)
        M.__fireTimers()
        if not ok then error(err, 0) end
    end)
end)

test("HB-CL bands: with no LibKa0s (a real library-absent load) the band is this addon's own marks", function()
    -- red under: C.LibraryMarks answering true with no Widgets (a HeaderButtons call on a stub), or the
    -- fallback marks losing the glyph fallback, the hidden restore mark or the strip order.
    -- A real degraded load through tests/degraded_env.lua (testing-§8), never a hand-stubbed library field.
    local NS2, M2 = dofile("tests/degraded_env.lua")()
    NS2.addon:OnInitialize()
    NS2.addon:OnEnable()
    local C2, D2 = NS2.Chrome, NS2.Detached
    assertFalse(C2.LibraryMarks(true), "no library: a stateful strip is this addon's")
    assertFalse(C2.LibraryMarks(nil), "no library: a plain strip is this addon's too")
    local f = M2.CreateFrame("Frame", nil, M2.UIParent)
    f.title = f:CreateFontString(nil, "OVERLAY")
    local mark = D2.BandMark
    local restore = mark("restore", "eye", "o", nil, nil)
    restore.shown = false
    local hb = D2.BandMarks(f, { restore, mark("filter", NS2.Blocks.FILTER_ICON, "Y"), mark("dock", "external-link", "-", nil, nil, true) })
    assertTrue(rawget(f.dock, "SetBadge") == nil and f.dock.fit == true, "this addon's fitted mark")
    assertTrue(f.dock.icon == nil and f.dock.glyph ~= nil and f.dock.glyph:GetText() == "-",
        "no media library: the dock mark is its glyph")
    assertFalse(f.restore:IsShown(), "the restore mark built hidden")
    assertEqual(join(hb.order), "restore,filter,dock,settings", "the same strip")
    C2.SetBadge(f.filter, "icon.tint")
    assertFalse(badgeShown(f.filter), "a glyph mark wears no badge (C.SetBadge: no art, no square)")
    C2.SetMarkShown(f.restore, true)
    assertTrue(f.restore:IsShown(), "shown")
end)
