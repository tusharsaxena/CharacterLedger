-- tests/test_detached_width.lua — FB-SM-04 (the owner's feedback batch, 2026-11-24, S1: "Add options
-- and top of detached window controls to resize the detached window"). Each detached block keeps a
-- width (layout.blocks.<id>.width, 200 to 600, step 10, default 280) on Layout > Blocks beside Block
-- scale, and its window carries a corner resize grip that writes it, the drop point kept. Locked
-- (the global lock or the block's own) hides the grip and refuses a grab. The height still follows
-- the rows. A merged window's columns take its widest member's width.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local D, G = NS.Detached, NS.Groups
local ID = "weapon"

local function set(path, value)
    local ok, err = NS.SetByPath(path, value)
    assertTrue(ok, "write " .. path .. ": " .. tostring(err))
    M.__fireTimers()
end

-- The base mock records no size a setter gave (fidelity rule 2), so the frame's SetWidth and
-- SetHeight are recorded on it: `f.__w`, `f.__h`.
local function spySize(f)
    rawset(f, "SetWidth", function(self, v) rawset(self, "__w", v) end)
    rawset(f, "SetHeight", function(self, v) rawset(self, "__h", v) end)
    return f
end

-- Detach the weapon block, run `fn(frame)`, then dock it again with its width and lock as they were.
local function withDetached(fn)
    local s = NS.db.profile.layout.blocks[ID]
    local savedW, savedLock, savedPoint = s.width, s.locked, s.point
    s.docked = false
    D.Refresh()
    local f = spySize(D.Frame(ID))
    D.Render(ID)
    local ok, err = pcall(fn, f)
    rawset(f, "SetWidth", nil)
    rawset(f, "SetHeight", nil)
    s.width, s.locked, s.point, s.docked = savedW, savedLock, savedPoint, true
    NS.SetByPath("locked", false)
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

test("FB-SM-04 the width row: on its window's Layout tab, beside Block scale, 200 to 600 in steps of 10, 280 by default", function()
    local row = NS.FindSchemaRow("layout.blocks." .. ID .. ".width")
    assertTrue(row ~= nil, "a width row per block")
    assertEqual(row.page, "layout", "on the Layout page")
    assertEqual(row.group, NS.FindSchemaRow("layout.blocks." .. ID .. ".scale").group, "on the Blocks tab")
    assertEqual(row.subgroup, NS.FindSchemaRow("layout.blocks." .. ID .. ".scale").subgroup, "in the block's subgroup")
    assertEqual(row.min, 200, "min")
    assertEqual(row.max, 600, "max")
    assertEqual(row.step, 10, "step")
    assertEqual(row.default, 280, "the old fixed width")
    assertEqual(NS.defaults.profile.layout.blocks[ID].width, 280, "the profile default")
end)

test("FB-SM-04 a detached window takes its block's width", function()
    withDetached(function(f)
        assertEqual(f.__w, 280, "the default width")
        set("layout.blocks." .. ID .. ".width", 420)
        assertEqual(f.__w, 420, "the stored width")
        assertEqual(D.Width(ID), 420, "D.Width reads it")
        NS.db.profile.layout.blocks[ID].width = 9000
        assertEqual(D.Width(ID), 600, "a stored width out of range is clamped")
    end)
end)

test("FB-SM-04 the grip: shown, its bounds the row's range at the content's height", function()
    withDetached(function(f)
        local grip = f.resizeGrip
        assertTrue(grip ~= nil and grip:IsShown(), "a detached window has a shown resize grip")
        local minW, minH, maxW, maxH = f:GetResizeBounds()
        assertEqual(minW, 200, "the row's minimum")
        assertEqual(maxW, 600, "the row's maximum")
        assertTrue(f.__h ~= nil and f.__h > 0, "the content's height")
        assertEqual(minH, f.__h, "the height is the content's")
        assertEqual(maxH, f.__h, "and the grip never changes it")
    end)
end)

test("FB-SM-04 the grip: a drag writes the width on its step grid and keeps the drop point", function()
    withDetached(function(f)
        local grip = f.resizeGrip
        rawset(f, "GetLeft", function() return 300 end)
        rawset(f, "GetTop", function() return 700 end)
        local pins = {}
        rawset(f, "SetPoint", function(_, ...) pins[#pins + 1] = { ... } end)
        rawset(f, "GetPoint", function() return "TOPLEFT", M.UIParent, "BOTTOMLEFT", 300, 700 end)
        grip:__fire("OnMouseDown", "LeftButton")
        local pin = pins[#pins]
        assertTrue(pin and pin[1] == "TOPLEFT" and pin[4] == 300 and pin[5] == 700, "pinned by its top-left")
        f:__setGeom(347, f.__h)
        f:__fire("OnSizeChanged", 347, f.__h)
        f.resizeDriver:__fire("OnUpdate", 0.016)
        assertEqual(NS.db.profile.layout.blocks[ID].width, 280, "nothing is written while dragging")
        grip:__fire("OnMouseUp", "LeftButton")
        M.__fireTimers()
        for _, k in ipairs({ "GetLeft", "GetTop", "SetPoint", "GetPoint" }) do rawset(f, k, nil) end
        f.__geomLive = nil
        assertEqual(NS.db.profile.layout.blocks[ID].width, 350, "the release writes the width, snapped to 10")
        local p = NS.db.profile.layout.blocks[ID].point
        assertTrue(p and p.point == "TOPLEFT" and p.x == 300 and p.y == 700, "and the pinned point")
    end)
end)

test("FB-SM-04 Locked hides the grip and refuses a grab, the global lock and the block's own", function()
    withDetached(function(f)
        local grip = f.resizeGrip
        set("locked", true)
        assertFalse(grip:IsShown(), "the global lock hides it")
        local before = f.__sizingCount or 0
        grip:__fire("OnMouseDown", "LeftButton")
        assertEqual(f.__sizingCount or 0, before, "and a grab does not size the window")
        grip:__fire("OnMouseUp", "LeftButton")
        set("locked", false)
        assertTrue(grip:IsShown(), "unlocked: shown again")
        set("layout.blocks." .. ID .. ".locked", true)
        assertFalse(D.Frame(ID).resizeGrip:IsShown(), "the block's own lock hides it too")
    end)
end)

test("FB-SM-04 a merged window's columns take its widest member's width", function()
    local b = NS.db.profile.layout.blocks
    local saved = { primary = b.primary.width, other = b.other.width }
    b.primary.docked, b.other.docked = false, false
    b.primary.width, b.other.width = 300, 460
    D.Refresh()
    local gid = G.Merge("primary", "other", "bottom")
    M.__fireTimers()
    local ok, err = pcall(function()
        assertEqual(G.Width(gid), 460, "the widest member")
        local f = spySize(G.Frame(gid))
        G.Render(gid)
        rawset(f, "SetWidth", nil)
        rawset(f, "SetHeight", nil)
        assertEqual(f.__w, 460, "one column, the widest member's width")
    end)
    for _, id in ipairs(NS.BLOCKS) do b[id].docked = true end
    b.primary.width, b.other.width = saved.primary, saved.other
    NS.db.profile.layout.groups = {}
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end)

-- D.Refresh characterized ahead of its CCN refactor (F-003, SM-10, review Theme C): which ids show a
-- window, when a shown one re-anchors, what hides, and the tail calls, each optional module absent too.
local function refreshRig()
    local b = NS.db.profile.layout.blocks
    local rig = { rendered = {}, anchored = {}, released = {}, groups = {}, watch = 0, sync = 0 }
    local saved = {
        render = D.Render, ids = D.Ids, down = NS.IsStoodDown, groups = NS.Groups, gOf = G.Of,
        gRefresh = G.Refresh, subs = NS.SubBlocks, absent = NS.SubBlocks and NS.SubBlocks.Absent,
        watch = NS.Blocks.UpdateSpeedWatch, overlay = NS.SecureOverlay, release = NS.Rows.ReleaseAll,
        settings = NS.Blocks.Settings, sync = NS.SecureOverlay and NS.SecureOverlay.Sync,
    }
    rig.merged, rig.absentId, rig.down, rig.noSettings = {}, {}, false, {}
    D.Render = function(id) rig.rendered[#rig.rendered + 1] = id; return saved.render(id) end
    NS.IsStoodDown = function() return rig.down end
    G.Of = function(id) return rig.merged[id] end
    G.Refresh = function(anchor) rig.groups[#rig.groups + 1] = tostring(anchor) end
    if NS.SubBlocks then NS.SubBlocks.Absent = function(id) return rig.absentId[id] == true end end
    NS.Blocks.UpdateSpeedWatch = function() rig.watch = rig.watch + 1 end
    if NS.SecureOverlay then NS.SecureOverlay.Sync = function() rig.sync = rig.sync + 1 end end
    NS.Rows.ReleaseAll = function(pool) rig.released[pool] = true; return saved.release(pool) end
    NS.Blocks.Settings = function(id) if rig.noSettings[id] then return nil end return saved.settings(id) end
    function rig.spy(id)
        local f = D.Frame(id)
        local clear = f.ClearAllPoints
        rawset(f, "ClearAllPoints", function(self)
            rig.anchored[#rig.anchored + 1] = self.id
            return clear(self)
        end)
        return f
    end
    function rig.reset()
        rig.rendered, rig.anchored, rig.released, rig.groups, rig.watch, rig.sync = {}, {}, {}, {}, 0, 0
    end
    function rig.restore()
        D.Render, D.Ids, NS.IsStoodDown, NS.Groups = saved.render, saved.ids, saved.down, saved.groups
        G.Of, G.Refresh, NS.SubBlocks = saved.gOf, saved.gRefresh, saved.subs
        if saved.subs then saved.subs.Absent = saved.absent end
        NS.Blocks.UpdateSpeedWatch, NS.SecureOverlay = saved.watch, saved.overlay
        if saved.overlay then saved.overlay.Sync = saved.sync end
        NS.Rows.ReleaseAll, NS.Blocks.Settings = saved.release, saved.settings
        for _, id in ipairs(NS.BLOCKS) do
            b[id].docked = true
            local f = D.Frame(id)
            if f then rawset(f, "ClearAllPoints", nil) end
        end
        D.Refresh()
        M.__fireTimers()
    end
    return rig, b
end

test("D.Refresh characterized: who shows, who re-anchors, who hides, and the tail calls", function()
    -- red under: a D.Refresh refactor that shows a docked, merged, absent or settings-less id, shows
    -- anything while stood down, re-anchors a shown frame on a data repaint (anchor false), skips a
    -- hidden one's anchor, leaves a dropped id's frame up, or drops G.Refresh(anchor), the speed watch
    -- or the overlay sync, or trips when NS.Groups, NS.SubBlocks, NS.IsStoodDown or NS.SecureOverlay is nil
    local rig, b = refreshRig()
    local ok, err = pcall(function()
        b.primary.docked, b.weapon.docked, b.other.docked = false, false, false
        D.Refresh()
        local fp, fw, fo = rig.spy("primary"), rig.spy("weapon"), rig.spy("other")
        assertTrue(fp:IsShown() and fw:IsShown() and fo:IsShown(), "three detached: three shown")
        assertFalse(D.Frame("secondary") ~= nil and D.Frame("secondary"):IsShown(), "a docked block shows no frame")
        rig.reset()
        D.Refresh()                                            -- the default anchor re-anchors all
        assertEqual(table.concat(rig.anchored, ","), "primary,weapon,other", "nil anchor: every shown one anchored")
        assertEqual(table.concat(rig.rendered, ","), "primary,weapon,other", "each rendered, in id order")
        assertEqual(table.concat(rig.groups, ","), "nil", "G.Refresh gets the anchor")
        assertEqual(rig.watch, 1, "the speed watch updates once")
        assertEqual(rig.sync, NS.SecureOverlay and 1 or 0, "the overlay syncs once")
        rig.reset()
        fw:Hide()
        D.Refresh(false)                                       -- a data repaint: only the hidden one
        assertEqual(table.concat(rig.anchored, ","), "weapon", "anchor false: only a hidden frame anchors")
        assertEqual(table.concat(rig.groups, ","), "false", "G.Refresh gets false")
        assertTrue(fw:IsShown(), "and shows again")
        rig.reset()
        D.Refresh(true)
        assertEqual(table.concat(rig.anchored, ","), "primary,weapon,other", "anchor true: all anchored")
        -- Each reason a detached id shows no window: merged, absent, settings-less, docked.
        rig.merged.primary, rig.absentId.weapon, rig.noSettings.other = "g1", true, true
        rig.reset()
        D.Refresh()
        assertFalse(fp:IsShown(), "a merged member's own frame hides")
        assertFalse(fw:IsShown(), "an absent id hides")
        assertFalse(fo:IsShown(), "a settings-less id hides")
        assertTrue(rig.released[fp.rowPool] and rig.released[fw.rowPool] and rig.released[fo.rowPool],
            "each hidden frame's rows parked")
        assertEqual(#rig.rendered, 0, "nothing rendered")
        rig.merged.primary, rig.absentId.weapon, rig.noSettings.other = nil, nil, nil
        b.other.docked = true
        rig.reset()
        D.Refresh()
        assertTrue(fp:IsShown() and fw:IsShown(), "back once the reason goes")
        assertFalse(fo:IsShown(), "a docked block with a frame hides it")
        assertTrue(rig.released[fo.rowPool], "its rows parked")
        -- Stood down: nothing shows.
        rig.down = true
        rig.reset()
        D.Refresh()
        assertFalse(fp:IsShown() or fw:IsShown(), "stood down: every frame hides")
        assertEqual(#rig.rendered, 0, "and nothing renders")
        rig.down = false
        -- An id D.Ids no longer lists (a sub-category docked back): its shown frame hides, rows parked.
        D.Refresh()
        D.Ids = function() local out = {} for _, id in ipairs(NS.BLOCKS) do if id ~= "weapon" then out[#out + 1] = id end end return out end
        rig.reset()
        D.Refresh()
        assertTrue(fp:IsShown(), "a listed detached id stays")
        assertFalse(fw:IsShown(), "an unlisted id's frame hides")
        assertTrue(rig.released[fw.rowPool], "its rows parked")
        rig.reset()
        D.Refresh()
        assertTrue(rig.released[fw.rowPool] == nil, "an unlisted frame already hidden is left alone")
        D.Ids = function() local out = {} for _, id in ipairs(NS.BLOCKS) do out[#out + 1] = id end return out end
        -- Every optional module absent: still draws, no error.
        NS.Groups, NS.SubBlocks, NS.IsStoodDown, NS.SecureOverlay = nil, nil, nil, nil
        rig.reset()
        D.Refresh()
        assertTrue(fp:IsShown() and fw:IsShown(), "no Groups, SubBlocks, IsStoodDown or overlay: still shown")
        assertEqual(#rig.groups, 0, "no G.Refresh without NS.Groups")
        assertEqual(rig.sync, 0, "no overlay sync without NS.SecureOverlay")
        assertEqual(rig.watch, 1, "the speed watch still updates")
    end)
    rig.restore()
    if not ok then error(err, 0) end
end)
