local addonName, NS = ...
-- modules/WindowFold.lua — the minimize mark's fold for this addon's titled windows (MIN-CL of
-- Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md; WowAddonStandards v2.132.0,
-- standalone-windows, *The minimize mark*). One controller per window, over LibKa0s Widgets' `Fold`
-- (WidgetsHeader minor 5) or, with no Widgets library, a plain fold with the same members. The six
-- family windows (modules/Window.lua) and the Journal (modules/Journal.lua) each build one; the
-- title bar's stock mark (NS.Chrome.TitleMarks' `minimize`) toggles it.
--
-- Folded, a window keeps its title bar where it stands (it is pinned by its top-left first) and takes
-- the title band's height; its body and its resize grip hide. The state is the host's (`get`, `set`: a
-- profile key, like Lock). The height is the host's too (`resize = false`): the fold never writes a
-- size, and on expand the host lays its own height back (`expand`), so a fold never changes the saved
-- size or position. A window with secure children passes `secure`, and the fold is refused in combat
-- with one line in chat.
--
-- NS.WindowFold.New(frame, opts) -> ctl: opts = { get, set, secure, expand = fn(), render = fn(),
--   expandedHeight = fn(), fallbackHeight = fn() } (each callback takes no argument; with no `expand` the
--   controller gives back its ExpandedHeight). ctl.fold is the fold, ctl.body the list the
--   host fills once its body exists, ctl.spec.grip the grip it sets; ctl:Laid() (the state the window is
--   laid out for), ctl:Sync() (lay it out when the stored state moved: a show, a profile switch),
--   ctl:Place(applyPoint) (re-anchor a folded window from its saved point without moving its title bar).
-- NS.WindowFold.HeaderHeight(frame): the folded height, the title band's bottom plus the bottom edge.
--
-- The folded mode marker (FF-3; WidgetsHeader minor 6, `spec.marker`; preview-mode, *A minimized window keeps
-- a marker*): folded in test mode or a session, the fold itself writes "Test mode" or "Simulation" after the
-- window's title in the strip's amber or cyan, and keeps the window's `strip` and `simStrip` hidden; expanded,
-- the word goes and the host's strip logic shows the strip. ctl:RefreshMarker() after a mode change,
-- ctl:Marker() (the FontString, once built) and ctl:MarkerShown(). The plain fold has no marker: without the
-- Widgets library there is no strip either, and the host's title says the mode.

-- The grip and the lock (R8B-GRIP; LibKa0s WidgetsHeader 7, Core 22): the fold passes no `gripShown`. The
-- grip is built lock-aware (NS.Chrome.MakeResizable's `isLocked`), so on expand the fold shows it only while
-- `grip:IsLocked()` answers false, and marks `grip.__folded` so the grip's own Sync never shows it folded.
-- The plain fold does the same.

NS.WindowFold = {}
local WF = NS.WindowFold

--- The mode a folded window's marker names: "test", "sim" (a session running) or nil.
function WF.Mode()
    if NS.IsTestMode and NS.IsTestMode() then return "test" end
    if NS.IsSimRunning and NS.IsSimRunning() then return "sim" end
    return nil
end

--- The height a folded window takes: the title band's bottom below the window's top, plus 1 px of edge.
function WF.HeaderHeight(frame) return NS.Chrome.TitleBottom(frame) + 1 end

local function readable(v)
    v = tonumber(v)
    return (v and v > 0 and v == v) and v or nil
end

-- ── the plain fold: the library's members, with no Widgets library ───────────────────────────
local PLAIN = {}
PLAIN.__index = PLAIN

local function barred(self)
    local s = self.spec.secure
    if type(s) == "function" then s = s(self.host) end
    return s == true and type(InCombatLockdown) == "function" and InCombatLockdown() == true
end

local function lay(self, down)
    local spec = self.spec
    local changed = self.__laid ~= down
    for _, f in ipairs(spec.body) do f:SetShown(not down) end
    local grip = spec.grip
    if grip then
        grip.__folded = down or nil
        grip:SetShown((not down) and not (type(grip.IsLocked) == "function" and grip:IsLocked()))
    end
    self.__laid = down
    if self.mark and self.mark.SetMinimized then self.mark:SetMinimized(down) end
    spec.onFold(self.host, down, changed)
end

function PLAIN:IsFolded() return self.spec.get(self.host) and true or false end
function PLAIN:Apply()
    if barred(self) then return false end
    lay(self, self:IsFolded())
    return true
end
function PLAIN:Set(folded)
    local down = folded and true or false
    if barred(self) then
        self.spec.onRefuse(self.host, self.spec.L.FOLD_COMBAT)
        return false
    end
    self.spec.set(self.host, down)
    lay(self, down)
    return true
end
function PLAIN:Toggle() return self:Set(not self:IsFolded()) end
function PLAIN:Attach(mark)
    self.mark = mark
    if mark and mark.SetMinimized then mark:SetMinimized(self:IsFolded()) end
end
function PLAIN.ExpandedHeight() return nil end

-- ── the controller ───────────────────────────────────────────────────────────────────────────
local CTL = {}
CTL.__index = CTL

function CTL:Laid() return self.laid == true end

--- The window's expanded height: the host's own answer (`expandedHeight`, a window whose height its
--- settings give), else the one the last fold left (or the host set while folded), else the host's saved
--- one (`fallbackHeight`), else the folded height.
function CTL:ExpandedHeight()
    local own = readable(self.opts.expandedHeight and self.opts.expandedHeight())
    return own or self.expanded or readable(self.opts.fallbackHeight and self.opts.fallbackHeight())
        or WF.HeaderHeight(self.frame)
end

--- Lay the window out from its stored state when that moved (a first show, a profile switch).
function CTL:Sync()
    if self.fold:IsFolded() ~= self:Laid() then self.fold:Apply() end
end

--- Anchor the window by `applyPoint` (its saved point): folded, at its expanded height first, then pinned
--- by its top-left and folded again, so the title bar stands where it stands expanded.
function CTL:Place(applyPoint)
    local f = self.frame
    if not self:Laid() then return applyPoint() end
    f:SetHeight(self:ExpandedHeight())
    applyPoint()
    NS.Chrome.PinTopLeft(f)
    f:SetHeight(WF.HeaderHeight(f))
end

--- The window's two strips, for the marker to keep hidden while folded (built after the fold).
local function syncStrips(self)
    self.strips[1], self.strips[2] = self.frame.strip or nil, self.frame.simStrip or nil
end

--- Re-read the mode and show or hide the folded marker (a mode change while folded). The plain fold: nothing.
function CTL:RefreshMarker()
    syncStrips(self)
    if self.fold.RefreshMarker then return self.fold:RefreshMarker() end
    return false
end
function CTL:Marker() return self.fold.Marker and self.fold:Marker() or nil end
function CTL:MarkerShown() return self.fold.MarkerShown ~= nil and self.fold:MarkerShown() == true end

local function onFold(self, down)
    syncStrips(self)
    local f = self.frame
    local was = self.laid
    self.laid = down
    if down then
        if not was then   -- the height it leaves, read before the fold (never the folded one)
            self.expanded = readable(f:GetHeight()) or self.expanded
            NS.Chrome.PinTopLeft(f)   -- the title bar stays where it stands
        end
        f:SetHeight(WF.HeaderHeight(f))
    elseif self.opts.expand then
        self.opts.expand()
    else   -- the height the fold left, else the host's saved one
        f:SetHeight(self:ExpandedHeight())
    end
    if self.opts.render then self.opts.render() end
    if NS.SecureOverlay then NS.SecureOverlay:Sync() end   -- a hidden row's overlay is disarmed
end

function WF.New(frame, opts)
    local L = NS.L
    local self = setmetatable({ frame = frame, opts = opts, body = {}, strips = {}, laid = false }, CTL)
    self.spec = {
        host = self, body = self.body, resize = false, secure = opts.secure,
        get = function() return opts.get() and true or false end,
        set = function(_, down) opts.set(down) end,
        onFold = function(_, down) onFold(self, down) end,
        onRefuse = function(_, words) NS.Print(words) end,
        L = { FOLD_COMBAT = L["Can't minimize or expand this window in combat."] },
        owner = addonName,   -- the marker's color: this addon's skin strip tokens
        marker = {
            mode = function() return WF.Mode() end,
            word = function(_, kind) return kind == "sim" and L["Simulation"] or L["Test mode"] end,
            strips = self.strips,
        },
    }
    local W = NS.Widgets
    if W and type(W.Fold) == "function" then
        self.fold = W.Fold(frame, self.spec)
    else
        self.fold = setmetatable({ frame = frame, spec = self.spec, host = self }, PLAIN)
    end
    return self
end

--- The title bar's `minimize` spec for this window's fold (NS.Chrome.TitleMarks).
function CTL:Mark() return { fold = self.fold } end
