local _, NS = ...
-- modules/Waypoints.lua — a trainer's waypoint (design §2 goal 7, plan Task 3.3): a TomTom waypoint
-- when the real TomTom is loaded, else the client's native user waypoint (C_Map.SetUserWaypoint,
-- feature-detected), else the directions in chat. A trainer without coordinates (most profession
-- trainers: the data never guesses a pin, defaults/Trainers_Forever.lua) always goes to chat. The
-- native pin comes with Character Ledger's own arrow (modules/WaypointArrow.lua, round 6, R6-11) and is
-- not super-tracked, unless Show Character Ledger's arrow is off: then the pin is super-tracked and the
-- client's arrow points.
--
-- TomTom (AF-SM-TOMTOM, owner img-19, 2026-11-19): with TomTom loaded, the native pin left nothing,
-- because TomTom takes the client's user waypoint over and clears it, and Character Ledger's arrow
-- follows the pin away. So the real TomTom, told by its folder name (round 7's R7-7 dropped TomTom over
-- another addon answering TomTom's API, which this still ignores), gets the waypoint and its arrow
-- points; ours stays hidden. A TomTom that raises falls back to the pin.
--
-- Who shows it (LibKa0s#141, the owner's R14; IR-R-CharacterLedger): the shared list of
-- LibKa0s-WaypointArrow-1.0 (WaypointArrowProvider.lua), one setting, `waypoints.provider`: "auto"
-- (the default: TomTom when it is loaded, else the pin), "tomtom", "arrow" (the native pin and Character
-- Ledger's arrow, even with TomTom loaded: TomTom is never called) or "chat". The library tells TomTom by
-- its folder name, hands it the waypoint and writes the one shared chat line; "the arrow" stays this
-- addon's native map pin and its own arrow. schemaVersion 23 folded the old `waypoints.method` and
-- `waypoints.provider` into it (MigrateProvider "CharacterLedger"). Without the library: the pin, else chat.
--
-- NS.Waypoints:Set(trainer) -> "tomtom"|"native"|"chat"; :Method(trainer); :Blocked(trainer);
-- :UsesTomTom(); :Print(trainer); :Directions(trainer)

NS.Waypoints = {}
local Wp = NS.Waypoints
local L = NS.L

local function hasCoords(t)
    return type(t.mapID) == "number" and type(t.x) == "number" and type(t.y) == "number"
end

local function nativeReady(t)
    local ok = type(C_Map) == "table" and type(C_Map.SetUserWaypoint) == "function"
        and type(UiMapPoint) == "table" and type(UiMapPoint.CreateFromCoordinates) == "function"
    if ok and type(C_Map.CanSetUserWaypointOnMap) == "function" then ok = C_Map.CanSetUserWaypointOnMap(t.mapID) end
    return ok and true or false
end

local function setting(path, fallback)
    local v = NS.GetSetting and NS.db and NS.GetSetting(path)
    if v == nil then return fallback end
    return v
end

local function arrowLib()
    local WA = LibStub and LibStub("LibKa0s-WaypointArrow-1.0", true)
    return WA and type(WA.Resolve) == "function" and WA or nil
end

--- The player's choice on the shared list (waypoints.provider), "auto" by default.
function Wp:Provider() return setting("waypoints.provider", "auto") end

--- Who shows the next waypoint, given whether the native pin can draw: "tomtom", "arrow" or "chat"
--- (the library's Resolve; without the library the pin, else chat). Character Ledger's arrow never
--- calls TomTom (R8-CL3, kept through #141): the library's Resolve would hand "arrow" to TomTom where
--- the pin cannot draw, so "arrow" resolves as if TomTom were absent, and that case prints to chat.
local function resolve(pinReady)
    local WA, choice = arrowLib(), Wp:Provider()
    if WA then return WA.Resolve(choice, choice ~= "arrow" and WA.TomTomLoaded(), pinReady) end
    if choice ~= "chat" and pinReady then return "arrow" end
    return "chat"
end

--- Whether a waypoint set now goes to TomTom (the choice resolves to it and the real TomTom is loaded);
--- the arrow's test-mode label reads it.
function Wp:UsesTomTom() return resolve(true) == "tomtom" end

--- Which a Set would use for `t`, without setting anything: "tomtom", "native" (the map pin) or "chat".
function Wp:Method(t)
    if not (t and hasCoords(t)) then return "chat" end
    local how = resolve(nativeReady(t))
    if how == "arrow" then return "native" end
    return how
end

--- Why a Set for `t` could only print to chat (owner feedback round 6, R6-6: the trainer popup's
--- Set waypoint button is disabled then): "nocoords" (the data has no coordinates for it),
--- "chat" (Show waypoints with set to Chat only) or "noprovider" (no native pin on this client, and no
--- TomTom to use); nil when a Set would place a waypoint.
function Wp:Blocked(t)
    if not (t and hasCoords(t)) then return "nocoords" end
    if Wp:Method(t) ~= "chat" then return nil end
    if Wp:Provider() == "chat" then return "chat" end
    return "noprovider"
end

-- No trainer is shown as unverified (the owner, 2026-11-25: "i dont want to ship anything which
-- shows waypoint unverified - if it comes up, or a user reports it, ill fix it then"). The probe's
-- per-record provenance (verified, unverified) stays in the data for the probe and the suites.

--- The one shared chat line (WaypointArrowProvider's SetLine): "Waypoint set: Woo Ping (Stormwind, 50.0,
--- 50.0), shown by TomTom.", when Say where in chat is on. `how` is "tomtom" or "native".
local function announce(t, how)
    if setting("waypoints.announce", true) == false then return end
    local WA = arrowLib()
    local label
    if how == "tomtom" then label = L["TomTom"]
    elseif NS.WaypointArrow and NS.WaypointArrow.Wanted() then label = L["Character Ledger's arrow"]
    else label = L["the map pin"] end
    local where = NS.Rows.Place(t)
    if t.subzone and t.subzone ~= where then where = where .. ", " .. t.subzone end
    local spec = { mapID = t.mapID, x = t.x / 100, y = t.y / 100, title = t.name, zone = where }
    local line = WA and WA.SetLine(spec, label, L["Waypoint set: %s (%s, %.1f, %.1f), shown by %s."])
    NS.Print(line or Wp:Directions(t))
end

--- "Buliwyf Stonehand: Ironforge, The Military Ward (62.2, 89.6)".
function Wp:Directions(t)
    local where = NS.Rows.Place(t)
    if t.subzone and t.subzone ~= where then where = where .. ", " .. t.subzone end
    if hasCoords(t) then where = where .. (" (%.1f, %.1f)"):format(t.x, t.y) end
    local text = L["%s: %s"]:format(t.name, where)
    -- GitHub issue #3: a book or quest after the place, "Shandrina: Ashenvale (49.5, 67.1) · Sells
    -- Expert Cookbook".
    local learn = NS.Trainers.LearnNote(t)
    if learn then text = text .. " \194\183 " .. learn end
    return text
end

function Wp:Print(t) NS.Print(Wp:Directions(t)) end

-- TomTom's waypoint, its own arrow pointing (the library's AddTomTomWaypoint: x, y as 0..1 fractions,
-- under pcall). Answers whether it was placed.
local function viaTomTom(t)
    local WA = arrowLib()
    if not WA then return false end
    return WA.AddTomTomWaypoint({ mapID = t.mapID, x = t.x / 100, y = t.y / 100, title = t.name,
        persistent = false, minimap = true, world = true }, L["Character Ledger"])
end

-- The native pin, super-tracked (the client's own arrow) unless Character Ledger's arrow points the way
-- (round 6, R6-11: NS.WaypointArrow.Wanted); then the pin is set and explicitly not
-- super-tracked, so an earlier pin's client arrow goes away too.
local function viaNative(t, ownArrow)
    return pcall(function()
        C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(t.mapID, t.x / 100, t.y / 100))
        if type(C_SuperTrack) == "table" and type(C_SuperTrack.SetSuperTrackedUserWaypoint) == "function" then
            C_SuperTrack.SetSuperTrackedUserWaypoint(not ownArrow)
        end
    end)
end

local function arrowWanted()
    return NS.WaypointArrow ~= nil and NS.WaypointArrow.Wanted()
end

-- Why `t` went to chat, for the debug line; `tried` when the map pin was asked for and raised.
local function whyChat(t, tried)
    local why = Wp:Blocked(t)
    if why == "nocoords" then return "chat only, no coordinates" end
    if why == "chat" then return "chat only, Show waypoints with is Chat only" end
    return tried and "chat only, the map pin could not be set" or "chat only, this map takes no pin"
end

-- One [Waypoint] line an act: who shows it, and first that TomTom failed when it did.
local function note(t, failed, how)
    NS.Debug("Waypoint", failed and "%s: TomTom failed, %s" or "%s: %s", t and t.name, how)
end

--- Set the waypoint for trainer `t`: TomTom's (its arrow, never ours), the map pin (with Skill
--- Master's arrow while it is wanted), or chat when neither can be set; a TomTom that raises falls
--- to the pin. Answers the method used.
function Wp:Set(t)
    local method, failed = Wp:Method(t), false
    if method == "tomtom" then
        if viaTomTom(t) then
            note(t, false, "TomTom")
            if NS.WaypointArrow then NS.WaypointArrow.Hide() end   -- TomTom's arrow points now
            announce(t, "tomtom")
            return "tomtom"
        end
        method, failed = nativeReady(t) and "native" or "chat", true
    end
    local own = arrowWanted()
    if method == "native" and viaNative(t, own) then
        if own then NS.WaypointArrow.Show(t) end
        note(t, failed, own and "map pin and arrow" or "map pin")
        announce(t, "native")
        return "native"
    end
    if NS.State.debug then note(t, failed, whyChat(t, method == "native")) end
    Wp:Print(t)
    return "chat"
end
