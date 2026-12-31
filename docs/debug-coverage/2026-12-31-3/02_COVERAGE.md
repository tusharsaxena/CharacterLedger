# Ka0s Character Ledger: debug coverage, coverage and counts, 2026-12-31, third run

## Could I say what happened, and why?

| Flow | From the log and the report today |
|---|---|
| Login, migration, profile, enable and disable | Yes |
| Setting changed | Yes, with its value |
| Skill-up, and whether the Journal has it | Yes |
| Reputation and currency changes, and a read that waits | Yes |
| Alts tab | Yes |
| Data removed | Yes |
| Pins and specializations | Yes, refusals too |
| What a window or the Journal shows | Yes: rows, sections, and what is hidden, filtered out or folded |
| Alerts | Yes, shown or not |
| Clicks on marks, work held for combat | Yes |
| Waypoints and the trainer popup | Yes |
| Stats and bonuses | Yes, a stat whose game function raises an error too |
| Layout, test mode, simulation | Yes |

## Five likely bug reports

GitHub has no issue with the bug label for this addon, and the CurseForge journal holds no comments for it. These are the five of
the first run.

| Report | Can the log explain it? |
|---|---|
| "My skill went up and the Journal does not show it" | Yes: `[Skills] up:` ends with "in the Journal" or "not stored", and `[Journal]` says how many rows the filter leaves |
| "A reputation is missing from the window" | Yes: a waiting read gives its reason, and `[Window]` counts the hidden, filtered and folded |
| "I reached the cap and got no alert" | Yes: `[Alerts] no cap alert for` names the reason |
| "My alt shows old numbers" | Yes: `[Alts]` says when the record was saved, or why not |
| "Set waypoint did nothing" or "the arrow disappeared" | Yes: `[Waypoint]` for both |

## Counts

Counts come from fakes, not from the game. They were made with the addon's own mocks under the Forever profile, one session on an
invented character, by the script below, which is the second run's, unchanged.

| Logging on | First run | Second run | Now |
|---|---|---|---|
| Normal session (steps 1 to 3) | 127 | 165 | 165 |
| Steady state (step 4, 100 passes of each) | 700 | 3 | 3 |
| Diagnostics report, at most 1200 | 84; 85 while disabled | 91; 92 while disabled | 91; 92 while disabled |

Every step has the same count as in the second run.

| Step | Lines |
|---|---|
| 1 login, enable, debug on | 8 |
| 2a a skill-up: Mining 61 | 5 |
| 2b a skill reaches its cap: Blacksmithing 75 | 9 |
| 2c a skill-up while alerts for it are off | 2 |
| 2d a skill event with nothing changed | 0 |
| 2e the skill list answers empty | 1 |
| 2f and is back | 1 |
| 2g a level-up | 1 |
| 2h a reputation gain | 1 |
| 2i a new faction met in combat (read held) | 1 |
| 2j combat ends (read in full) | 2 |
| 2k a currency gain | 1 |
| 2l gear changed (stats, bonuses) | 0 |
| 2m Statistics: opened, read | 3 |
| 2n a statistic moved | 0 |
| 2o a broker pin set, moved, removed on the page | 5 |
| 2p a sixth pin (refused) | 6 |
| 2q the trainer popup | 1 |
| 2r a waypoint, no pin on this client: chat | 1 |
| 2s a waypoint, pin and arrow | 1 |
| 2t the pin is cleared elsewhere: the arrow goes | 1 |
| 2u a click with no secure button (refused) | 1 |
| 2v the same in combat (refused) | 1 |
| 2w /cl spec: set, unknown, clear | 3 |
| 3a the six windows open (/cl toggle) | 12 |
| 3b a section folded | 3 |
| 3c a section detached, docked | 6 |
| 3d a row hidden | 3 |
| 3e rows hidden as one set | 3 |
| 3f a color changed | 1 |
| 3g the Journal: opened, Alts tab, filter, closed | 6 |
| 3h the Journal's log cleared | 2 |
| 3i a new session | 1 |
| 3j a character forgotten | 1 |
| 3k the windows closed | 0 |
| 3l combat entered with test mode on, left | 13 |
| 3m combat entered and left | 0 |
| 3n /cl disable, /cl show (refused), /cl enable | 5 |
| 3o profile switched and back | 16 |
| 3p a crafting mark clicked, its secure button armed | 25 |
| 3q the same mark, no button armed | 4 |
| 3r the same in combat (refused) | 1 |
| 3s a section docked in combat, combat ends | 8 |
| **steps 1 to 3** | 165 |
| 4a 100 skill events, nothing changed | 0 |
| 4b 100 chat skill lines, nothing changed | 0 |
| 4c 100 faction updates | 0 |
| 4d 100 currency updates | 0 |
| 4e 100 stat and aura events | 0 |
| 4f 100 statistics updates | 0 |
| 4g 100 loading screens | 0 |
| 4h 100 bonus ticks | 0 |
| 4i 100 layout messages | 0 |
| 4j 100 combats | 0 |
| 4k 100 UPDATE_FACTION with no expandable header | 2 |
| 4l 100 pointer passes over a row | 0 |
| 4m 100 breakdowns of a bonus past its modifier | 1 |
| **step 4** | 3 |
| test mode on and off (apart) | 22 |
| a simulation started and stopped (apart) | 19 |
| a list read cut short (partial) | 1 |

The three steady-state lines are each written once and stay quiet for the other passes. Step 4k makes the reputation list partial,
which costs the list's line and the window's; step 4m feeds the bonus function numbers that do not add up.

Test mode and the simulation were played apart. Neither claims a skill-up, a reputation or a saved character that nobody made: a
simulation writes that the character is not saved while it runs.

| Report section | Calls that write |
|---|---|
| identity | 4 |
| settings | 1 |
| state | 1 |
| skin | 2 |
| model | 6 |
| lists | 7 |
| probe | 3 |
| bonuses | 3 |
| layout | 23 |
| sim | 3 |
| rejected | 1 |
| timing | 9 |

## With logging off

The console stayed empty over the same steps, and no addon file built text on the way to a debug call. The first run counted 101 in
`modules/RepData.lua` and 58 in `modules/SecureOverlay.lua`; both are gone. What is left is the library's `DebugLogTiming.lua:97`,
`:122` and `:145`, 28 times each (LibKa0s#184).

## Secret values

No addon line prints a stat, an aura or another value the game may hide. An error the game hides counts as a hidden stat and is
not quoted. `[Stats]` prints a count and `[Bonus]` a fact. The suite
feeds both the kit's sentinels.

## Not measured

- The real secure buttons, the character panel and the game's own reputation and currency panels.
- The real TomTom; the suite plays it with a stand-in.
- Hidden values in a real fight. The suite plays them with sentinels; SM-DBG-6 asks for the game.
- Sections merged, split and dropped with the pointer.
- A settings page opened through the game's settings window.

## The measuring script

Run from the addon's root, with `on` or `off`: `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua measure.lua on verbose`.

```lua
-- measure.lua: one normal session of Character Ledger with debug logging on, then off (fakes throughout).
-- From the addon's root: KA0S_KIT_CLIENT=forever ka0s-bounded lua <this file> on|off [verbose]
local MODE, VERBOSE = arg[1] or "on", arg[2] == "verbose"
local say = print
arg = {}
-- Count the text built, by the line that built it.
local built, counting = {}, false
local function count(fn)
    return function(...)
        if counting then
            local i = debug.getinfo(2, "Sl")
            local k = i and (i.short_src:gsub("^@", "") .. ":" .. i.currentline) or "?"
            built[k] = (built[k] or 0) + 1
        end
        return fn(...)
    end
end
string.format, table.concat, tostring = count(string.format), count(table.concat), count(tostring)
local f = assert(io.open("tests/run.lua")); local src = f:read("*a"); f:close()
src = src:gsub("\nKit%.run%s*[{(].*$", "")   -- the runner's set-up without its last call
assert(loadstring(src, "@tests/run.lua"))()
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local D = NS.DebugLog
local combat = false
M.InCombatLockdown = function() return combat end
M.__metadata = M.__metadata or {}

-- The client: a skill list (Professions, Secondary Skills collapsed, Weapon Skills), a reputation list and a
-- currency list, each with a collapsed header, and the kit's Statistics fixture.
local function skills()
    return {
        { h = "Professions", open = true, { "Blacksmithing", 74, 75, 164 }, { "Mining", 60, 75, 186 } },
        { h = "Secondary Skills", open = false, { "Fishing", 40, 75, 356 }, { "Cooking", 75, 150, 185 } },
        { h = "Weapon Skills", open = true, { "Swords", 90, 100, 43 }, { "Defense", 95, 100, 95 } },
    }
end
local S = skills()
local function flatSkills()
    local out = {}
    for _, g in ipairs(S) do
        out[#out + 1] = { name = g.h, isHeader = true, isCollapsed = not g.open, rank = 0, maxRank = 0,
            modifier = 0, tempPoints = 0, skillID = 0, parentSkillLineID = 0, g = g }
        if g.open then for _, l in ipairs(g) do
            out[#out + 1] = { name = l[1], isHeader = false, isCollapsed = false, rank = l[2], maxRank = l[3],
                modifier = 0, tempPoints = 0, skillID = l[4], parentSkillLineID = 0 }
        end end
    end
    return out
end
M.C_SkillInfo = {
    GetNumSkillLines = function() return #flatSkills() end,
    GetSkillLineInfo = function(i) return flatSkills()[i] end,
    ExpandSkillHeader = function(i) flatSkills()[i].g.open = true end,
    CollapseSkillHeader = function(i) flatSkills()[i].g.open = false end,
}
M.UnitLevel = function() return 20 end
M.UnitClass = function() return "Warrior", "WARRIOR" end
M.UnitName = function() return "Tester" end
M.GetZoneText = function() return "Stormwind" end
local F = {
    { id = 469, name = "Alliance", header = true, open = true },
    { id = 72, name = "Stormwind", cur = 12672, under = 1 },
    { id = 1169, name = "Other", header = true, open = false },
    { id = 59, name = "Thorium Brotherhood", cur = 9500, under = 3 },
}
local function shownF()
    local out = {}
    for _, n in ipairs(F) do if not n.under or F[n.under].open then out[#out + 1] = n end end
    return out
end
local function fdata(n)
    return n and { factionID = n.id, name = n.name, isHeader = n.header or false, isChild = false, isHeaderWithRep = false,
        isCollapsed = n.header and not n.open or false, reaction = 6, currentReactionThreshold = 9000,
        nextReactionThreshold = 21000, currentStanding = n.cur or 0 }
end
M.C_Reputation = {
    GetNumFactions = function() return #shownF() end,
    GetFactionDataByIndex = function(i) return fdata(shownF()[i]) end,
    GetFactionDataByID = function(id) for _, n in ipairs(F) do if n.id == id then return fdata(n) end end end,
    ExpandFactionHeader = function(i) shownF()[i].open = true end,
    CollapseFactionHeader = function(i) shownF()[i].open = false end,
}
local C = {
    { name = "Player vs. Player", header = true, open = true, depth = 0 },
    { id = 1901, name = "Honor Points", q = 1200, max = 75000, under = 1, depth = 1 },
}
local function shownC()
    local out = {}
    for _, n in ipairs(C) do if not n.under or C[n.under].open then out[#out + 1] = n end end
    return out
end
local function cdata(n)
    return n and { name = n.name, currencyID = n.id or 0, isHeader = n.header or false, isHeaderExpanded = n.open or false,
        currencyListDepth = n.depth, quantity = n.q or 0, maxQuantity = n.max or 0 }
end
M.C_CurrencyInfo = {
    GetCurrencyListSize = function() return #shownC() end,
    GetCurrencyListInfo = function(i) return cdata(shownC()[i]) end,
    ExpandCurrencyList = function(i, open) shownC()[i].open = open end,
    GetCurrencyInfo = function(id) for _, n in ipairs(C) do if n.id == id then return cdata(n) end end end,
}
dofile("tests/fixture_statistics.lua").install(M)

local function run() for _ = 1, 4 do M.__now = (M.__now or 0) + 2; M.__fireTimers() end end
local function fire(e, ...) M.__fire(e, ...); run() end
local before, total, part = 0, 0, {}
local seen = 0
local function lines() return #D.buffer end
local function step(name, fn)
    local a = lines()
    counting = true
    local ok, err = pcall(fn)
    counting = false
    if not ok then say("   ERROR in " .. name .. ": " .. _G.tostring(err)) end
    local n = lines() - a
    part[#part + 1] = { name, n }
    say(("| %s | %d |"):format(name, n))
    if VERBOSE then for i = a + 1, math.min(lines(), a + 16) do say("      " .. D.buffer[i]) end end
    return n
end
local function sum(from) local s = 0; for i = from or 1, #part do s = s + part[i][2] end return s end
local function slash(s) return function() NS.Slash:OnSlash(s); run() end end
local function setOpt(p, v) return function() NS.SetByPath(p, v); run() end end

step("1 login, enable, debug on", function()
    NS.addon:OnEnable()
    if MODE == "on" then D:SetEnabled(true) end
    M.__fire("PLAYER_ENTERING_WORLD"); run()
end)
step("2a a skill-up: Mining 61", function() S[1][2][2] = 61; fire("CHAT_MSG_SKILL", "x") end)
step("2b a skill reaches its cap: Blacksmithing 75", function() S[1][1][2] = 75; fire("CHAT_MSG_SKILL", "x") end)
step("2c a skill-up while alerts for it are off", function()
    NS.db.profile.alerts.skillUp = false; S[1][2][2] = 62; fire("CHAT_MSG_SKILL", "x"); NS.db.profile.alerts.skillUp = true
end)
step("2d a skill event with nothing changed", function() fire("SKILL_LINES_CHANGED") end)
step("2e the skill list answers empty", function()
    local keep = M.C_SkillInfo.GetNumSkillLines; M.C_SkillInfo.GetNumSkillLines = function() return 0 end
    fire("CHAT_MSG_SKILL", "x"); M.C_SkillInfo.GetNumSkillLines = keep
end)
step("2f and is back", function() fire("CHAT_MSG_SKILL", "x") end)
step("2g a level-up", function() fire("PLAYER_LEVEL_UP", 21) end)
step("2h a reputation gain", function() F[2].cur = F[2].cur + 25; fire("UPDATE_FACTION") end)
step("2i a new faction met in combat (read held)", function()
    combat = true; table.insert(F, 3, { id = 47, name = "Ironforge", cur = 10000, under = 1 }); F[5].under = 4
    fire("UPDATE_FACTION")
end)
step("2j combat ends (read in full)", function() combat = false; fire("PLAYER_REGEN_ENABLED") end)
step("2k a currency gain", function() C[2].q = 1250; fire("CURRENCY_DISPLAY_UPDATE", 1901, 1250, 50) end)
step("2l gear changed (stats, bonuses)", function()
    M.__fire("PLAYER_EQUIPMENT_CHANGED", 16); fire("UNIT_INVENTORY_CHANGED", "player") end)
step("2m Statistics: opened, read", slash("statistics"))
step("2n a statistic moved", function() fire("CRITERIA_UPDATE") end)
step("2o a broker pin set, moved, removed on the page", function()
    NS.Pins.Toggle("professions", "mining"); NS.Pins.Toggle("professions", "cooking")
    NS.Pins.Move("professions", 1, 2); NS.Pins.Remove("professions", "mining"); run()
end)
step("2p a sixth pin (refused)", function()
    for _, k in ipairs({ "a", "b", "c", "d", "e" }) do NS.Pins.Toggle("skills", "other:" .. k) end
    NS.Pins.Toggle("skills", "swords"); run()
end)
local trainer
for _, t in ipairs(NS.Trainers_Forever) do if t.mapID and t.x and t.y then trainer = t break end end
step("2q the trainer popup", function() NS.TrainerPopup.Show("mining"); run() end)
step("2r a waypoint, no pin on this client: chat", function() NS.Waypoints:Set(trainer); run() end)
step("2s a waypoint, pin and arrow", function()
    M.UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { uiMapID = m, position = M.CreateVector2D(x, y) } end }
    M.C_Map.SetUserWaypoint = function() end; M.C_Map.CanSetUserWaypointOnMap = function() return true end
    M.C_Map.HasUserWaypoint = function() return true end; M.C_Map.ClearUserWaypoint = function() end
    NS.Waypoints:Set(trainer); run()
end)
step("2t the pin is cleared elsewhere: the arrow goes", function()
    M.C_Map.HasUserWaypoint = function() return false end; fire("USER_WAYPOINT_UPDATED") end)
step("2u a click with no secure button (refused)", function()
    NS.Interact.OnMarkClick({ kind = "skill", entry = NS.SkillData:Get("swords"), frame = M.UIParent }, "LeftButton") end)
step("2v the same in combat (refused)", function()
    combat = true
    NS.Interact.OnMarkClick({ kind = "skill", entry = NS.SkillData:Get("swords"), frame = M.UIParent }, "LeftButton")
    combat = false
end)
step("2w /cl spec: set, unknown, clear", function()
    NS.Slash:OnSlash("spec armorsmith"); NS.Slash:OnSlash("spec nosuch"); NS.Slash:OnSlash("spec clear all"); run() end)
step("3a the six windows open (/cl toggle)", function() NS.Windows.HideAll(); NS.Windows.ToggleAll(); run() end)
step("3b a section folded", setOpt("layout.blocks.secondary.collapsed", true))
step("3c a section detached, docked", function()
    NS.SetByPath("layout.blocks.weapon.docked", false); run(); NS.SetByPath("layout.blocks.weapon.docked", true); run() end)
step("3d a row hidden", setOpt("skills.hidden.mining", true))
step("3e rows hidden as one set", setOpt("skills.hidden", { swords = true }))
step("3f a color changed", function()
    local row; for _, r in ipairs(NS.Schema) do if r.type == "color" then row = r break end end
    NS.SetByPath(row.path, { r = 1, g = 0, b = 0, a = 1 }); run() end)
step("3g the Journal: opened, Alts tab, filter, closed", function()
    NS.Journal.Show(); NS.Journal.SelectTab("alts"); NS.Journal.SelectFilter("primary"); NS.Journal.SelectTab("log")
    run(); NS.Journal.Hide() end)
step("3h the Journal's log cleared", function() NS.Journal.ClearLog(); run() end)
step("3i a new session", function() NS.Journal.NewSession(); run() end)
step("3j a character forgotten", function()
    M.StaticPopupDialogs.CHARACTERLEDGER_FORGET_ALT.OnAccept(nil, NS.Alts:Key()); run() end)
step("3k the windows closed", function() NS.Windows.HideAll(); run() end)
step("3l combat entered with test mode on, left", function()
    NS.ToggleTestMode(); run(); combat = true; fire("PLAYER_REGEN_DISABLED"); combat = false; fire("PLAYER_REGEN_ENABLED") end)
step("3m combat entered and left", function()
    combat = true; fire("PLAYER_REGEN_DISABLED"); combat = false; fire("PLAYER_REGEN_ENABLED") end)
step("3n /cl disable, /cl show (refused), /cl enable", function()
    NS.Slash:OnSlash("disable"); run(); NS.Slash:OnSlash("show"); NS.Slash:OnSlash("enable"); run() end)
step("3o profile switched and back", function() NS.db:SetProfile("Other"); run(); NS.db:SetProfile("Default"); run() end)
local function rowOf(fid, key)
    for _, r in ipairs(NS.Windows.Get(fid).Rows()) do if r.entry and r.entry.key == key then return r end end
end
step("3p a crafting mark clicked, its secure button armed", function()
    if not NS.Windows.Get("professions").IsShown() then NS.Windows.ToggleAll() end
    NS.Windows.HideAll(); NS.Windows.ToggleAll(); run()
    local row = rowOf("professions", "blacksmithing")
    NS.SecureOverlay:Hover(row)
    local b = NS.SecureOverlay.Overlay("blacksmithing")
    local press = b:GetScript("OnMouseDown"); if press then press(b, "LeftButton") end
    for _, down in ipairs({ true, false }) do
        b:GetScript("PreClick")(b, "LeftButton", down); b:GetScript("PostClick")(b, "LeftButton", down)
    end
end)
step("3q the same mark, no button armed", function()
    NS.Interact.OnMarkClick(rowOf("professions", "blacksmithing"), "LeftButton") end)
step("3r the same in combat (refused)", function()
    combat = true; NS.Interact.OnMarkClick(rowOf("professions", "blacksmithing"), "LeftButton"); combat = false end)
step("3s a section docked in combat, combat ends", function()
    combat = true; NS.SetByPath("layout.blocks.weapon.docked", false); run(); combat = false; fire("PLAYER_REGEN_ENABLED")
    NS.SetByPath("layout.blocks.weapon.docked", true); run() end)
say("| **steps 1 to 3** | " .. sum() .. " |")
local mark = #part + 1
-- the steady state
NS.db.profile.skin.pickerSeen = true
NS.HideSkinPicker()
NS.Windows.ToggleAll(); if not NS.Windows.AnyShown() then NS.Windows.ToggleAll() end
run()
local function hundred(name, fn) return step(name, function() for _ = 1, 100 do fn() end end) end
hundred("4a 100 skill events, nothing changed", function() M.__now = M.__now + 1; M.__fire("SKILL_LINES_CHANGED"); run() end)
hundred("4b 100 chat skill lines, nothing changed", function() fire("CHAT_MSG_SKILL", "x") end)
hundred("4c 100 faction updates", function() fire("UPDATE_FACTION") end)
hundred("4d 100 currency updates", function() fire("CURRENCY_DISPLAY_UPDATE") end)
hundred("4e 100 stat and aura events", function() M.__fire("UNIT_STATS", "player"); fire("UNIT_AURA", "player") end)
hundred("4f 100 statistics updates", function() fire("CRITERIA_UPDATE") end)
hundred("4g 100 loading screens", function() fire("PLAYER_ENTERING_WORLD") end)
hundred("4h 100 bonus ticks", function() NS.Bonuses.Refresh() end)
hundred("4i 100 layout messages", function() NS.Blocks.Changed(); run() end)
hundred("4j 100 combats", function()
    combat = true; fire("PLAYER_REGEN_DISABLED"); combat = false; fire("PLAYER_REGEN_ENABLED") end)
hundred("4k 100 UPDATE_FACTION with no expandable header", function()
    local e = M.C_Reputation.ExpandFactionHeader; M.C_Reputation.ExpandFactionHeader = nil
    NS.RepData:Read(); M.C_Reputation.ExpandFactionHeader = e end)
hundred("4l 100 pointer passes over a row", function()
    local row = NS.Windows.Get("skills").Rows()[1]; if row then NS.SecureOverlay:Hover(row); NS.SecureOverlay:Unhover(row) end end)
hundred("4m 100 breakdowns of a bonus past its modifier", function()
    NS.Bonuses.Compute({ key = "mining", name = "Mining", learned = true, modifier = 2 },
        { { name = "mining", amount = 5, label = "Gloves", kind = "perm", source = "gear" } }) end)
say("| **step 4** | " .. sum(mark) .. " |")
step("test mode on and off (apart)", function() NS.ToggleTestMode(); run(); NS.ToggleTestMode(); run() end)
step("a simulation started and stopped (apart)", function() NS.Sim:Start({ scenario = "fishingTrip" }); run(); NS.Sim:Stop(); run() end)
step("a list read cut short (partial)", function() local x = M.C_Reputation.ExpandFactionHeader
    M.C_Reputation.ExpandFactionHeader = nil; NS.RepData:Read(); M.C_Reputation.ExpandFactionHeader = x end)
if MODE == "on" then
    local function report(name)
        local r = D:BuildDiagnostics()
        say(("report %s: %d lines, dropped %s"):format(name, #r.lines, _G.tostring(r.dropped)))
        if VERBOSE then for _, l in ipairs(r.lines) do say("      " .. l[1] .. " " .. l[2]) end end
        for _, s in ipairs(NS.Diagnostics.Sections()) do
            local n = 0
            local o = setmetatable({}, { __index = function() return function() n = n + 1 end end })
            pcall(s[2], o)
            say("   section " .. s[1] .. " calls " .. n)
        end
    end
    NS.Preview.Apply(true); report("with sample data"); NS.Preview.Apply(false)
    NS.SetByPath("enabled", false); report("while disabled"); NS.SetByPath("enabled", true)
else
    say("buffer lines with logging off: " .. #D.buffer)
    local keys = {}
    for k in pairs(built) do if k:find("^core/") or k:find("^modules/") or k:find("^settings/") or k:find("LibKa0s/") then keys[#keys + 1] = k end end
    table.sort(keys)
    for _, k in ipairs(keys) do say("built " .. k .. " x" .. built[k]) end
end
```
