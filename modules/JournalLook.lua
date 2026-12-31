local _, NS = ...
-- modules/JournalLook.lua — the Journal window's scale, opacity, strata and place (the settings review of
-- 2026-12-30, D-2: docs/settings/2026-12-30/; the rows are Journal > Window). modules/Journal.lua calls it at
-- its build and at J.ApplyGeometry, which is also each row's live apply; everything is read at call time.
--
-- The drop point is stored in UIParent's units, never the frame's own (a SetPoint offset is in the frame's
-- scaled units), so a scale change keeps the corner the player placed. At the default scale of 1 the two are
-- the same, so a point stored before the row existed reads as it did.
--
-- Master scale and Master opacity never reach the Journal: they did not before these rows, and a player who
-- has moved either one would have seen the Journal change.

NS.JournalLook = {}
local JL = NS.JournalLook
local LAYERS = NS.Constants.LAYERS
local max, min = math.max, math.min

local function journal() return NS.db and NS.db.profile.journal end

--- The Journal's scale (journal.scale), never zero.
function JL.Scale()
    local s = tonumber(NS.GetSetting("journal.scale"))
    return s and s > 0 and s or 1
end

--- The Journal's strata (journal.strata), one of STRATA_CHOICES; the shared window strata for anything else.
function JL.Strata()
    local s = NS.GetSetting("journal.strata")
    for _, v in ipairs(LAYERS.STRATA_CHOICES) do if v == s then return s end end
    return LAYERS.STRATA.WINDOW
end

--- Paint the stored strata, scale and opacity on `frame`. The caller re-places it after, at the new scale.
function JL.Apply(frame)
    frame:SetFrameStrata(JL.Strata())
    frame:SetScale(JL.Scale())
    NS.Fade.SetAlpha(frame, tonumber(NS.GetSetting("journal.alpha")) or 1)   -- the fader's resting alpha
end

--- The screen's size in the frame's own units (a scale above 1 shrinks the screen in them), or nil unknown.
function JL.ScreenMax()
    local w = UIParent and tonumber(UIParent:GetWidth())
    local h = UIParent and tonumber(UIParent:GetHeight())
    if not (w and h and w > 0 and h > 0) then return nil end
    local s = JL.Scale()
    return w / s, h / s
end

--- The grip's bounds: the window's least size to the screen, both in the frame's units.
function JL.ApplyBounds(frame, minW, minH)
    if not (frame.resizeGrip and type(frame.SetResizeBounds) == "function") then return end
    local sw, sh = JL.ScreenMax()
    if sw then frame:SetResizeBounds(minW, minH, max(sw, minW), max(sh, minH)) end
end

--- `w`, `h` held between the least size and the screen.
function JL.ClampSize(w, h, minW, minH)
    w, h = max(tonumber(w) or minW, minW), max(tonumber(h) or minH, minH)
    local sw, sh = JL.ScreenMax()
    if sw then w, h = max(min(w, sw), minW), max(min(h, sh), minH) end
    return w, h
end

--- Store where `frame` stands. This function and J.ResetPosition are journal.point's writers (docs/schema.md).
function JL.SavePoint(frame)
    local point, _, relPoint, x, y = frame:GetPoint(1)
    if type(point) ~= "string" then return end
    local s = JL.Scale()
    journal().point = { point = point, relPoint = relPoint or point, x = (x or 0) * s, y = (y or 0) * s }
end

--- Anchor `frame` at the stored drop point, or in the middle of the screen with none.
function JL.ApplyPoint(frame)
    local j = journal()
    local p = j and j.point
    frame:ClearAllPoints()
    if type(p) == "table" then
        local s = JL.Scale()
        frame:SetPoint(p.point, UIParent, p.relPoint, (tonumber(p.x) or 0) / s, (tonumber(p.y) or 0) / s)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end
