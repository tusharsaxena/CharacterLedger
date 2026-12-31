-- tests/wow_mock.lua — Ka0s Character Ledger's WoW-API mock: the kit's shared base
-- (tests/_kit/mock_base.lua) plus the handful of APIs that are this addon's own.
--
-- Returns a builder, so each run gets a fresh, isolated environment.

local base = dofile("tests/_kit/mock_base.lua")
local installBindings = dofile("tests/_kit/mock_bindings.lua")
local installLayers   = dofile("tests/_kit/mock_layers.lua")
local installPaint    = dofile("tests/_kit/mock_paint.lua")

return function()
    local M = base()
    M.STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
    M.UISpecialFrames = {}
    -- The machine's clock, never going back: a virtual machine setting its time steps it back a second or two in the
    -- middle of a run, and a log row stamped then reads as older than the session it belongs to (tests/test_sim.lua).
    local latest = 0
    M.time = function(t)
        if t then return os.time(t) end
        latest = math.max(latest, os.time())
        return latest
    end
    M.YES, M.NO, M.CANCEL = "Yes", "No", "Cancel"
    M.StaticPopupDialogs = {}
    -- The player's race and faction, which every client answers: a render of a model with a racial
    -- bonus (Guns, a Dwarf's) reads them, whichever suite published the model (suites swap these).
    M.UnitRace = function() return "Human", "Human" end
    M.UnitFactionGroup = function() return "Alliance", "Alliance" end
    -- The pointer in screen px (round 5, R5-6b: a section dragged out of a merged window).
    M.__cursor = { 0, 0 }
    M.GetCursorPosition = function() return M.__cursor[1], M.__cursor[2] end
    -- StaticPopup_Show(name, text_arg1, text_arg2, data), as the client takes it: the dialog's text is
    -- formatted with the two text arguments exactly (a third placeholder raises, as on the client), and
    -- each show is recorded in M.__popupShows as { name, text_arg1, text_arg2, data, text }.
    M.__popups = {}
    M.__popupShows = {}
    M.StaticPopup_Show = function(name, textArg1, textArg2, data)
        M.__popups[#M.__popups + 1] = name
        local info = M.StaticPopupDialogs[name]
        local text = info and info.text
        if type(text) == "string" then text = text:format(textArg1, textArg2) end
        M.__popupShows[#M.__popupShows + 1] = { name = name, text_arg1 = textArg1, text_arg2 = textArg2,
                                                data = data, text = text }
    end
    -- The TOC fields the addon reads through NS.Meta.
    M.__metadata = {
        Version = "2.2.0",
        Notes   = "Weapon skills, professions and character stats as customizable bars, for WoW Forever.",
    }
    M.C_AddOns = M.C_AddOns or {}
    M.C_AddOns.GetAddOnMetadata = function(_, field) return M.__metadata[field] end
    -- The launcher's two libraries, as fakes that record what the addon hands them.
    M.__ldbObjects = {}
    M.__libs["LibDataBroker-1.1"] = {
        NewDataObject = function(_, name, tbl)
            if M.__ldbObjects[name] then return nil end
            M.__ldbObjects[name] = tbl
            return tbl
        end,
        GetDataObjectByName = function(_, name) return M.__ldbObjects[name] end,
    }
    M.__minimapButtons = {}
    M.__libs["LibDBIcon-1.0"] = {
        Register = function(_, name, object, db)
            M.__minimapButtons[name] = { object = object, db = db, shown = not (db and db.hide) }
        end,
        IsRegistered = function(_, name) return M.__minimapButtons[name] ~= nil end,
        Show = function(_, name) local b = M.__minimapButtons[name] if b then b.shown = true end end,
        Hide = function(_, name) local b = M.__minimapButtons[name] if b then b.shown = false end end,
        GetMinimapButton = function(_, name) return M.__minimapButtons[name] end,
    }
    -- AceDB 40's db.keys and db.char, which the kit's AceDB fake leaves out (the session log keeps
    -- its ring in db.char, the alt snapshots key by db.keys). Built as the real library builds them
    -- off a client without regional names: char "Name - Realm", realm the realm; db.char is
    -- sv.char[that key] with the defaults' char section merged in.
    local aceDB = M.__libs["AceDB-3.0"]
    local kitNew = aceDB.New
    aceDB.New = function(self, tbl, defaults, ...)
        local db = kitNew(self, tbl, defaults, ...)
        local ctx = M.__context
        db.keys = db.keys or { char = ctx.name .. " - " .. ctx.realm, realm = ctx.realm }
        if db.char == nil and type(db.sv) == "table" then
            db.sv.char = db.sv.char or {}
            local section = db.sv.char[db.keys.char] or {}
            for k, v in pairs(defaults and defaults.char or {}) do
                if section[k] == nil then section[k] = type(v) == "table" and {} or v end
            end
            db.sv.char[db.keys.char] = section
            db.char = section
        end
        return db
    end
    -- Round 5, R5-15: the map reads behind the trainer popup's distances. CreateVector2D answers a
    -- vector with GetXY; C_Map reads a model a suite fills in, `M.__map`: `player` = { mapID, x, y }
    -- (0..1; nil: the client knows no map, as inside an instance) and `worlds[mapID]` = { instance,
    -- ox, oy, w, h }, the map's world rect in yards. A map with no world rect answers nil.
    -- `M.__newMapApi()` hands back a fresh C_Map over the model, for a suite that replaced it.
    M.CreateVector2D = function(x, y)
        return { x = x, y = y, GetXY = function(self) return self.x, self.y end }
    end
    M.__map = { player = nil, worlds = {} }
    M.__newMapApi = function()
        return {
            GetBestMapForUnit = function(unit)
                local p = M.__map.player
                return unit == "player" and p and p.mapID or nil
            end,
            GetPlayerMapPosition = function(mapID, unit)
                local p = M.__map.player
                if unit ~= "player" or not p or p.mapID ~= mapID then return nil end
                return M.CreateVector2D(p.x, p.y)
            end,
            GetWorldPosFromMapPos = function(mapID, pos)
                local w = M.__map.worlds[mapID]
                if not w then return nil end
                local x, y = pos:GetXY()
                return w.instance, M.CreateVector2D(w.ox + x * w.w, w.oy + y * w.h)
            end,
        }
    end
    M.C_Map = M.__newMapApi()
    -- Round 6, R6-11: the player's facing, radians counter-clockwise from north (the arrow's turn).
    M.__facing = 0
    M.GetPlayerFacing = function() return M.__facing end
    installBindings(M)
    -- Frames answer strata and level (frame-layering-§5): the window sets both.
    installLayers(M)
    -- Distinct, recording regions: the window's title and the test strip's line are read back.
    installPaint(M)
    return M
end
