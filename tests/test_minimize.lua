-- tests/test_minimize.lua — MIN-CL of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md
-- (WowAddonStandards v2.132.0, standalone-windows, *The minimize mark*; LibKa0s#139): every titled window
-- this addon owns folds to its title bar through the library's stock minimize mark. The six family windows
-- and the Journal fold through one Fold each, their folded state in the profile like Lock; the family
-- windows host the crafting rows' secure overlays, so theirs is refused in combat. A detached block's
-- collapse chevron and a merged window's Collapse all take the mark's two faces and keep their own fold
-- (ruling D1, B). The waypoint arrow and the toasts are carved out.
--
-- The first cases characterize the windows before the change: what an expanded window shows, and that
-- showing, rendering and hiding one writes no geometry.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local D, G, J = NS.Detached, NS.Groups, NS.Journal

local function copy(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = copy(v) end
    return out
end

local function same(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for k, v in pairs(a) do if not same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

--- Family window `fid` shown and rendered, `fn(W, frame)`; hidden again after.
local function withWindow(fid, fn)
    local W = NS.Windows.Get(fid)
    W.Show()
    W.Render()
    local ok, err = pcall(fn, W, W.Frame())
    W.Hide()
    if not ok then error(err, 0) end
end

test("min characterization: an expanded family window shows its body, its footer and, unlocked, its grip", function()
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        withWindow(fid, function(_, f)
            assertTrue(f.scroll:IsShown(), fid .. ": the body")
            assertTrue(f.legend:IsShown(), fid .. ": the footer")
            assertTrue(f.resizeGrip:IsShown(), fid .. ": the grip while unlocked")
        end)
    end
end)

test("min characterization: showing, rendering and hiding a family window writes no size or position", function()
    local before = copy(NS.db.profile.windows)
    for _, fid in ipairs(NS.FAMILY_ORDER) do
        withWindow(fid, function(W) W.Refresh(true) end)
    end
    assertTrue(same(before, NS.db.profile.windows), "every window's stored settings as they were")
end)

test("min characterization: an expanded Journal shows its tabs and panel and, unlocked, its grip; no size is written", function()
    local before = copy(NS.db.profile.journal)
    J.Show()
    local f = J.Frame()
    assertTrue(f.tabs.log:IsShown() and f.tabs.alts:IsShown(), "the tabs")
    assertTrue(f.logPanel:IsShown(), "the Log panel")
    assertTrue(f.resizeGrip:IsShown(), "the grip while unlocked")
    J.Render()
    J.Hide()
    assertTrue(same(before, NS.db.profile.journal), "the Journal's stored point and size as they were")
end)

--- A detached block and a merged window open, `fn(band, merged)`; everything docked again after.
local function withBands(fn)
    NS.Blocks:Detach("weapon")
    M.__fireTimers()
    local b = NS.db.profile.layout.blocks
    b.primary.docked, b.other.docked = false, false
    D.Refresh()
    local gid = G.Merge("primary", "other", "bottom")
    M.__fireTimers()
    local ok, err = pcall(fn, D.Frame("weapon"), G.Frame(gid), gid)
    for _, id in ipairs(NS.BLOCKS) do
        local s = NS.db.profile.layout.blocks[id]
        s.filter, s.docked, s.collapsed = "all", true, false
    end
    NS.db.profile.layout.groups = {}
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

test("min characterization: a detached block's collapse control folds the block to its band and back", function()
    withBands(function(band)
        local s = NS.db.profile.layout.blocks.weapon
        assertFalse(s.collapsed == true, "expanded")
        click(band.collapse)
        M.__fireTimers()
        assertTrue(s.collapsed == true, "one click: the block's own collapse is stored")
        assertEqual(#D.Rows("weapon"), 0, "no rows while collapsed")
        click(band.collapse)
        M.__fireTimers()
        assertFalse(s.collapsed == true, "a second click: expanded")
    end)
end)

test("min characterization: a merged window's Collapse all folds every section, then opens them all", function()
    withBands(function(_, merged)
        local b = NS.db.profile.layout.blocks
        click(merged.collapseAll)
        M.__fireTimers()
        assertTrue(b.primary.collapsed == true and b.other.collapsed == true, "every section collapsed")
        click(merged.collapseAll)
        M.__fireTimers()
        assertFalse(b.primary.collapsed == true or b.other.collapsed == true, "every section open again")
    end)
end)
