local _, NS = ...
-- modules/OpenTimers.lua — the open and transition timers (PL-R-CharacterLedger F7; performance-§13, LibKa0s#149):
-- each family window's Show, the Journal's Show and tab switch and the trainer popup's Show run inside a
-- LibKa0s-DebugLog-1.0 open timer, so `/cl debug` writes one [TIMING] line per open or switch and
-- `/cl diagnostics` lists the counts (its "timing" section, modules/Diagnostics.lua). An open is judged against
-- the 50 ms first-open budget the first time its surface is built, and against the 16 ms transition budget
-- after; the console's line says when one went over. The counts are kept with logging off (a clock read and a
-- heap read per open); the line is written only with it on.
--
-- The timers wrap the surfaces' own Show functions from outside, so modules/Journal.lua (near the file cap)
-- carries none of it. Every caller reaches a Show through its table (W.Toggle, J.Toggle, the slash verbs, the
-- launcher, the key bindings), so the wrapped one is the one that runs.
--
-- NS.OpenTimers.Wrap(owner, key, label, built) (the suites)

NS.OpenTimers = {}
local OT = NS.OpenTimers

local function console()
    local D = NS.DebugLog
    return D and type(D.OpenTimer) == "function" and D or nil
end

--- Wrap `owner[key]` so each call runs inside an open timer labeled `label`: kind "open" while `built()`
--- answers false before the call (the surface's first build), else "transition". Answers the original.
function OT.Wrap(owner, key, label, built)
    local inner = owner[key]
    if type(inner) ~= "function" then return nil end
    owner[key] = function(...)
        local D = console()
        if not D then return inner(...) end
        local t = D:OpenTimer(label, built() and "transition" or "open")
        local a, b = inner(...)
        t:Done()
        return a, b
    end
    return inner
end

for fid, W in NS.Windows.Each() do
    OT.Wrap(W, "Show", fid .. " window", function() return W.Frame() ~= nil end)
end
-- NS.MainWindow copied the Professions window's members at its load (modules/MainWindow.lua), the unwrapped Show
-- among them: its callers (`/cl show`, the launcher) are timed under the same label.
if NS.MainWindow then
    local main = NS.Windows.Get("professions")
    OT.Wrap(NS.MainWindow, "Show", "professions window", function() return main.Frame() ~= nil end)
end
OT.Wrap(NS.Journal, "Show", "journal", function() return NS.Journal.Frame() ~= nil end)
OT.Wrap(NS.Journal, "SelectTab", "journal tab", function() return true end)
if NS.TrainerPopup then
    OT.Wrap(NS.TrainerPopup, "Show", "trainer popup", function()
        local F = NS.TrainerPopup.Frame
        return type(F) ~= "function" or F() ~= nil
    end)
end
