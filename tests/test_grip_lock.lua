-- tests/test_grip_lock.lua — R8B-GRIP of Ka0sAddonsCommonTasks docs/2026-12-15-OWNER_FEEDBACK_ROUND8/ (the
-- owner's ruling of 2026-12-16; WowAddonStandards v2.134.0, standalone-windows *Locking*, anti-pattern #135;
-- LibKa0s v1.135.0, Core 22 and WidgetsHeader 7): a locked window hides its resize grip and refuses a press on
-- its corner, through the library's `isLocked` (NS.Chrome.MakeResizable passes it), never by hand.
--
-- Four window families carry a lockable grip: the six family windows (the one `locked` setting), the Journal
-- (the same setting), a detached block (the global lock or the block's own) and a merged window (the global
-- lock or any member's own). The family windows, detached blocks and merged windows hid it by hand before this
-- change: their cases pin the same behavior through the library (`grip:IsLocked()`). The Journal's grip stayed
-- shown and inert while locked: its cases characterize the change.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertTrue, assertFalse = T.test, T.assertTrue, T.assertFalse

local D, G, J = NS.Detached, NS.Groups, NS.Journal

local function click(b) b:GetScript("OnClick")(b, "LeftButton") end

local function setLocked(on)
    NS.SetByPath("locked", on)
    M.__fireTimers()
end

--- A press on the grip: answers whether it started sizing the window.
local function pressSizes(f)
    local before = f.__sizingCount or 0
    f.resizeGrip:__fire("OnMouseDown", "LeftButton")
    local sized = (f.__sizingCount or 0) > before
    f.resizeGrip:__fire("OnMouseUp", "LeftButton")
    M.__fireTimers()
    return sized
end

-- ── the family windows (migration) ─────────────────────────────────────────────────────────────

test("grip lock: a family window's grip is the library's lock-aware grip, hidden and refusing while locked", function()
    -- red under: a grip built without isLocked (grip:IsLocked() answers false), its hiding the host's own.
    local W = NS.Windows.Get("professions")
    W.Show()
    local f = W.Frame()
    local grip = f.resizeGrip
    local ok, err = pcall(function()
        assertTrue(grip:IsShown(), "unlocked: shown")
        assertFalse(grip:IsLocked(), "unlocked: the library reads it unlocked")
        setLocked(true)
        assertTrue(grip:IsLocked(), "locked: the library reads the lock")
        assertFalse(grip:IsShown(), "locked: hidden")
        assertFalse(pressSizes(f), "locked: a press does not size the window")
        setLocked(false)
        assertTrue(grip:IsShown(), "unlocked: shown again")
        assertTrue(pressSizes(f), "unlocked: a press sizes it")
    end)
    setLocked(false)
    W.Hide()
    if not ok then error(err, 0) end
end)

test("grip lock: a family window folded and expanded while locked keeps its grip hidden, with no gripShown", function()
    -- red under: the fold's host gripShown that mirrored the lock (WidgetsHeader 7 reads the grip's own lock).
    local W = NS.Windows.Get("professions")
    W.Show()
    local f = W.Frame()
    local ok, err = pcall(function()
        assertTrue(W.Fold().spec.gripShown == nil, "no host gripShown: the fold reads the grip's own lock")
        setLocked(true)
        click(f.minimizeButton)
        assertTrue(W.IsFolded(), "folded")
        assertFalse(f.resizeGrip:IsShown(), "folded: hidden")
        click(f.minimizeButton)
        assertFalse(W.IsFolded(), "expanded")
        assertFalse(f.resizeGrip:IsShown(), "expanded while locked: still hidden")
        setLocked(false)
        assertTrue(f.resizeGrip:IsShown(), "unlocked: shown")
        click(f.minimizeButton)
        setLocked(true)
        setLocked(false)
        assertFalse(f.resizeGrip:IsShown(), "folded and unlocked: the fold keeps it hidden")
        click(f.minimizeButton)
        assertTrue(f.resizeGrip:IsShown(), "expanded and unlocked: shown")
    end)
    setLocked(false)
    if W.IsFolded() then click(f.minimizeButton) end
    W.Hide()
    if not ok then error(err, 0) end
end)

test("grip lock: a family window locked while closed opens with its grip hidden; unlocked while closed, shown", function()
    -- red under: a grip whose visibility only the lock reaction writes (the library re-reads it on the window's
    -- OnShow, so a lock no reaction heard, a raw profile write here, is honored at the next open).
    local W = NS.Windows.Get("skills")
    W.Show()
    W.Hide()
    local ok, err = pcall(function()
        setLocked(true)
        W.Show()
        assertFalse(W.Frame().resizeGrip:IsShown(), "opened locked: hidden")
        W.Hide()
        setLocked(false)
        W.Show()
        assertTrue(W.Frame().resizeGrip:IsShown(), "opened unlocked: shown")
        W.Hide()
        NS.db.profile.locked = true   -- no reaction runs
        W.Show()
        W.Frame():__fire("OnShow")    -- the client fires it on the show; the mock's Show does not
        assertFalse(W.Frame().resizeGrip:IsShown(), "a raw lock, then open: hidden")
        W.Hide()
        NS.db.profile.locked = false
        W.Show()
        W.Frame():__fire("OnShow")
        assertTrue(W.Frame().resizeGrip:IsShown(), "a raw unlock, then open: shown")
    end)
    setLocked(false)
    W.Hide()
    if not ok then error(err, 0) end
end)

-- ── the Journal (behavior change) ─────────────────────────────────────────────────────────────

test("grip lock: the Journal's grip hides while locked and a press is refused; unlocked, it is back", function()
    -- red under: the Journal's grip shown (and inert) while locked, its lock reaction repainting the mark only.
    J.Show()
    local f = J.Frame()
    local ok, err = pcall(function()
        assertTrue(f.resizeGrip:IsShown(), "unlocked: shown")
        setLocked(true)
        assertFalse(f.resizeGrip:IsShown(), "locked: hidden")
        assertTrue(f.resizeGrip:IsLocked(), "through the library's lock")
        assertFalse(pressSizes(f), "locked: a press does not size the Journal")
        setLocked(false)
        assertTrue(f.resizeGrip:IsShown(), "unlocked: shown again")
        f.lockButton:GetScript("OnClick")(f.lockButton, "LeftButton")
        M.__fireTimers()
        assertFalse(f.resizeGrip:IsShown(), "the Journal's own lock mark hides it")
        NS.Slash:OnSlash("unlock")
        M.__fireTimers()
        assertTrue(f.resizeGrip:IsShown(), "/cl unlock shows it")
    end)
    setLocked(false)
    J.Hide()
    if not ok then error(err, 0) end
end)

test("grip lock: the Journal folded and expanded while locked keeps its grip hidden", function()
    -- red under: the fold showing the grip on expand whatever the lock.
    J.Show()
    local f = J.Frame()
    local ok, err = pcall(function()
        setLocked(true)
        click(f.minimizeButton)
        assertTrue(J.IsFolded(), "folded")
        assertFalse(f.resizeGrip:IsShown(), "folded: hidden")
        click(f.minimizeButton)
        assertFalse(J.IsFolded(), "expanded")
        assertFalse(f.resizeGrip:IsShown(), "expanded while locked: still hidden")
        setLocked(false)
        assertTrue(f.resizeGrip:IsShown(), "unlocked: shown")
    end)
    setLocked(false)
    if J.IsFolded() then click(f.minimizeButton) end
    NS.db.profile.journal.minimized = false
    J.Hide()
    if not ok then error(err, 0) end
end)

test("grip lock: the Journal locked while closed opens with its grip hidden", function()
    -- red under: a grip shown at every open whatever the lock.
    J.Show()
    J.Hide()
    local ok, err = pcall(function()
        setLocked(true)
        J.Show()
        assertFalse(J.Frame().resizeGrip:IsShown(), "opened locked: hidden")
        J.Hide()
        setLocked(false)
        J.Show()
        assertTrue(J.Frame().resizeGrip:IsShown(), "opened unlocked: shown")
    end)
    setLocked(false)
    J.Hide()
    if not ok then error(err, 0) end
end)

-- ── a detached block and a merged window (migration) ───────────────────────────────────────────

test("grip lock: a detached block's grip follows the global lock and its own through the library", function()
    -- red under: a grip built without isLocked (grip:IsLocked() false), its hiding the host's own SetShown.
    local s = NS.db.profile.layout.blocks.weapon
    local savedLock = s.locked
    s.docked = false
    D.Refresh()
    local f = D.Frame("weapon")
    local ok, err = pcall(function()
        assertTrue(f.resizeGrip:IsShown() and not f.resizeGrip:IsLocked(), "unlocked: shown")
        setLocked(true)
        assertTrue(f.resizeGrip:IsLocked(), "the global lock: the library reads it")
        assertFalse(f.resizeGrip:IsShown(), "the global lock: hidden")
        assertFalse(pressSizes(f), "and a press does not size the window")
        setLocked(false)
        assertTrue(f.resizeGrip:IsShown(), "unlocked: shown again")
        NS.SetByPath("layout.blocks.weapon.locked", true)
        M.__fireTimers()
        local g = D.Frame("weapon").resizeGrip
        assertTrue(g:IsLocked() and not g:IsShown(), "the block's own lock: locked and hidden")
    end)
    s.locked, s.docked = savedLock, true
    setLocked(false)
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end)

test("grip lock: a merged window's grip follows the global lock and a member's own through the library", function()
    -- red under: a grip built without isLocked (grip:IsLocked() false), its hiding the host's own SetShown.
    local b = NS.db.profile.layout.blocks
    b.primary.docked, b.reputations.docked = false, false
    D.Refresh()
    local gid = G.Merge("reputations", "primary", "bottom")
    M.__fireTimers()
    local f = G.Frame(gid)
    local ok, err = pcall(function()
        local grip = f.resizeGrip
        assertTrue(grip:IsShown() and not grip:IsLocked(), "unlocked: shown")
        setLocked(true)
        assertTrue(grip:IsLocked(), "the global lock: the library reads it")
        assertFalse(grip:IsShown(), "the global lock: hidden")
        assertFalse(pressSizes(f), "and a press does not size the window")
        setLocked(false)
        assertTrue(grip:IsShown(), "unlocked: shown again")
        b.primary.locked = true
        G.Render(gid)
        assertTrue(grip:IsLocked() and not grip:IsShown(), "a member's own lock: locked and hidden")
        b.primary.locked = nil
        G.Render(gid)
        assertTrue(grip:IsShown(), "the member unlocked: shown")
    end)
    b.primary.locked = nil
    b.primary.docked, b.reputations.docked = true, true
    NS.db.profile.layout.groups = {}
    setLocked(false)
    D.Refresh()
    M.__fireTimers()
    if not ok then error(err, 0) end
end)
