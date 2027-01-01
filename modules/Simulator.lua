local addonName, NS = ...
-- modules/Simulator.lua — the in-game simulator (preview-mode, plan Task 5.2) on LibKa0s-Sim-1.0: one
-- scripted session that plays test mode's sample character (defaults/Preview_Forever.lua) through
-- the addon's real engine. Every 3 s a step changes the simulated world and fires the events the
-- client would: skill-ups (CHAT_MSG_SKILL, so SkillData scans and sends SKILL_UP: the broker flashes,
-- the session log records it, the alerts check it), a fishing lure on and off (the bonus segment and
-- its timer) and a mount's speed change (the Speed stats). The tree families too (SMW-11): the sample's
-- reputations, currencies and Statistics tab are the world's, read through the seam as the live client is read,
-- and a step raises a reputation (UPDATE_FACTION) and a currency (CURRENCY_DISPLAY_UPDATE). The 2026-12-09 re-look
-- (docs/test-sim/2026-12-09/) added a skill-up to Cooking's cap (the cap toast and its chat line, TS-15), a
-- reputation gain that crosses into Revered and a currency gain to its cap (TS-17). The 2026-12-31 re-look
-- (docs/test-sim/2026-12-31/) added a level-up (the weapon gap toasts), a trained weapon skill and a statistic.
--
-- The world answers through the seam (core/SimSetup.lua): the skill list, the player's level, class
-- and race, the weapon enchant, the main hand's tooltip, the speed and a known spell (no specialization's
-- passive, TS-1 of docs/test-sim/2026-12-14/), each an NS.Compat member.
-- Nothing a simulation does is saved (H4): the session log writes into the session's own list
-- (NS.SessionLog:Override), alt snapshots stand aside while a session runs, and the stop puts the
-- skills model, the alerts' and the broker's session state back as they were.
--
-- Three surfaces, one handler (preview-mode, options-ui-§15, launcher-§2): `/cl sim …`, the
-- launcher's Sim mode entry and the Master-controls Sim mode checkbox, the last two through
-- NS.IsSimMode / NS.ToggleSim. NS.Sim is the library instance (or the reference stub); this file's
-- own fields are on NS.SimHost (C.4).

NS.SimHost = {}
local H = NS.SimHost
local L = NS.L

local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)

H.SCENARIO   = "fishingTrip"
H.STEP_DELAY = 3       -- seconds between steps (a host constant, never a setting: C.11)
H.LURE_SECONDS = 600   -- the lure the "lure on" step applies
H.MOUNT_YARDS = 11.2   -- 160% of the 7 yards/s run speed
H.RUN_YARDS, H.SWIM_YARDS = 7, 4.69
H.MAIN_HAND = 16
H.REP_STEP = { faction = 72, amount = 8500 }       -- Stormwind, the sample's pinned faction: Honored into Revered
H.CURRENCY_STEP = { currency = 1792, amount = 150 } -- Honor Points (Forever's 1792), the sample's pinned currency
H.CAP_STEP = { currency = 3469, amount = 15, from = 150 }   -- Tarnished Undermine Real from 150 to its 165 cap
H.CAP_SKILL = { skill = "cooking", rank = 149 }    -- one point below its 150 cap: the trip's skill-up reaches it

H.LEVEL_STEP = 23                                   -- the level-up: every weapon cap 5 higher, Bows and Daggers behind it
H.TRAIN_SKILL = "fistWeapons"                       -- a weapon the sample Hunter has not trained
H.STAT_STEP = { category = 128, stat = 1197, amount = 1 }   -- Total kills, under Kills

-- ── the simulated world ───────────────────────────────────────────────────────────────────────

local function session() return NS.Sim and NS.Sim:Session() or nil end
local function world() local s = session() return s and s.world or nil end

--- The world a session starts from: the sample character, lure off, on foot.
function H.NewWorld()
    local c = NS.Preview.SampleCharacter()
    local w = { lines = NS.Preview.SkillLines(), level = c.level, classFile = c.classFile, name = c.name,
                className = L[c.class], raceFile = c.raceFile, raceName = L[c.race],
                lure = nil, run = H.RUN_YARDS, swim = H.SWIM_YARDS,
                factions = NS.Preview.FactionRows(), currencies = NS.Preview.CurrencyRows(),
                statistics = NS.Preview.StatisticsList() }
    H.SetModifier(w, "fishing", 0)   -- the fixture's lure is the step's to put on
    -- The fixture's enchanted gloves have no tooltip in the world (InventoryTooltipData answers the main hand
    -- only), so the world starts without their bonus rather than drawing it as Other (TS-11).
    for _, p in ipairs(NS.Preview_Forever.perm or {}) do H.SetModifier(w, NS.SkillNameToKey[L[p.skill]], 0) end
    H.SetRank(w, H.CAP_SKILL.skill, H.CAP_SKILL.rank)
    for _, r in ipairs(w.currencies) do
        if r.currencyID == H.CAP_STEP.currency then r.quantity = H.CAP_STEP.from end
    end
    return w
end

local function lineOf(w, key)
    local cat = NS.SkillCatalog[key]
    local name = cat and L[cat.name]
    for _, r in ipairs(w.lines) do
        if not r.isHeader and r.name == name then return r end
    end
    return nil
end

function H.SetModifier(w, key, amount)
    local r = lineOf(w, key)
    if r then r.modifier = amount end
end

function H.SetRank(w, key, rank)
    local r = lineOf(w, key)
    if r then r.rank = rank end
end

local function copy(r)
    local out = {}
    for k, v in pairs(r) do out[k] = v end
    return out
end

local function byField(list, field, value)
    for _, r in ipairs(list or {}) do
        if r[field] == value then return r end
    end
    return nil
end

local function category(w, id) return byField(w.statistics, "id", id) end

-- The tree families' reads (SMW-11): the world's faction and currency lists (every header open, so the full
-- read toggles nothing; the toggles are guarded anyway) and its Statistics tab, in Forever's shapes.
local TREE_PROVIDERS = {
    NumFactions = function(w) return #w.factions end,
    FactionDataByIndex = function(w, i) local r = w.factions[i] return r and copy(r) or nil end,
    FactionDataByID = function(w, id) local r = byField(w.factions, "factionID", tonumber(id)) return r and copy(r) or nil end,
    NumCurrencies = function(w) return #w.currencies end,
    CurrencyListInfo = function(w, i) local r = w.currencies[i] return r and copy(r) or nil end,
    CurrencyInfo = function(w, id) local r = byField(w.currencies, "currencyID", tonumber(id)) return r and copy(r) or nil end,
    StatisticsCategories = function(w)
        local out = {}
        for i, c in ipairs(w.statistics) do out[i] = c.id end
        return out
    end,
    StatisticsCategoryInfo = function(w, id)
        local c = category(w, id)
        if c then return c.name, c.parent end
        return nil
    end,
    NumStatistics = function(w, id) local c = category(w, id) return c and #c.rows or 0 end,
    Statistic = function(w, id, i)
        local c = category(w, id)
        local r = c and c.rows[i]
        if r then return r.quantity, false, r.statID end
        return nil
    end,
    StatisticName = function(w, statID)
        for _, c in ipairs(w.statistics) do
            local r = byField(c.rows, "statID", statID)
            if r then return r.name end
        end
        return nil
    end,
}

-- The providers: each answers from the world while a session has one, else the live fallback.
local PROVIDERS = {
    NumSkillLines = function(fallback)
        local w = world()
        if not w then return fallback() end
        return #w.lines
    end,
    SkillLineInfo = function(fallback, i)
        local w = world()
        if not w then return fallback(i) end
        local r = w.lines[i]
        return r and copy(r) or nil
    end,
    PlayerLevel = function(fallback)
        local w = world()
        if not w then return fallback() end
        return w.level
    end,
    PlayerName = function(fallback)
        local w = world()
        if not w then return fallback() end
        return w.name
    end,
    PlayerClass = function(fallback)
        local w = world()
        if not w then return fallback() end
        return w.className, w.classFile
    end,
    PlayerRace = function(fallback)
        local w = world()
        if not w then return fallback() end
        return w.raceName, w.raceFile
    end,
    WeaponEnchantInfo = function(fallback)
        local w = world()
        if not w then return fallback() end
        if not w.lure then return false end
        return true, math.max(0, (w.lure - GetTime()) * 1000), 0
    end,
    InventoryTooltipData = function(fallback, slot)
        local w = world()
        if not w then return fallback(slot) end
        if slot ~= H.MAIN_HAND then return { lines = {} }, true end
        local lines = { { leftText = L["Strong Fishing Pole"] } }
        if w.lure then lines[2] = { leftText = L["Shiny Bauble (+25 Fishing Skill)"] } end
        return { lines = lines }, true
    end,
    UnitSpeed = function(fallback, unit)
        local w = world()
        if not w then return fallback(unit) end
        return 0, w.run, w.run, w.swim
    end,
    -- A specialization's passive (GitHub issue #12): the level-22 sample holds none (every gate asks level 30 or
    -- 40), so no read in a session reaches the player's spellbook (TS-1 of docs/test-sim/2026-12-14/).
    SpellKnown = function(fallback, spellID)
        local w = world()
        if not w then return fallback(spellID) end
        return false
    end,
}

for key, fn in pairs(TREE_PROVIDERS) do
    PROVIDERS[key] = function(fallback, ...)
        local w = world()
        if not w then return fallback(...) end
        return fn(w, ...)
    end
end

-- ── delivery: the handlers the client's registrations would call (H3) ─────────────────────────

local function skillEvent(event, ...) return NS.SkillData.OnEvent(event, ...) end
local function bonusEvent(event, unit) NS.addon:OnBonusesUnitChanged(event, unit) return 1 end
-- A simulated level-up asks for the two scans the client's event asks for, but not through SkillData's own
-- handler: that one keeps the event's level for the rest of the login, and a simulated 23 would raise a lower
-- character's weapon caps after the stop (H4). The world answers PlayerLevel with the new level instead.
local function levelEvent()
    NS.SkillData:RequestScan()
    NS.StatData:Request()
    return 1
end
-- CRITERIA_UPDATE reaches the Statistics model only while something shows or pins a statistic, as live.
local function statisticEvent()
    if not NS.StatisticsData:IsWatching() then return 0 end
    NS.StatisticsData.OnCriteria()
    return 1
end

H.HANDLERS = {
    CHAT_MSG_SKILL         = { skillEvent },
    SKILL_LINES_CHANGED    = { skillEvent },
    UNIT_INVENTORY_CHANGED = { bonusEvent },
    UNIT_AURA              = { bonusEvent },
    -- The speed ticker's read (modules/StatData.lua, WatchSpeed): the client fires no event for it.
    ["hook:speedTick"]     = { function() NS.StatData:Request() return 1 end },
    UPDATE_FACTION         = { function(event, ...) return NS.RepData.OnEvent(event, ...) end },
    CURRENCY_DISPLAY_UPDATE = { function(event, ...) return NS.CurrencyData.OnEvent(event, ...) end },
    PLAYER_LEVEL_UP        = { levelEvent },
    CRITERIA_UPDATE        = { statisticEvent },
}

local function rejected(event)
    for k, v in pairs(NS.rejectedEvents or {}) do
        if k == event or v == event then return true end
    end
    return false
end

function H.Deliver(event, ...)
    local list = H.HANDLERS[event]
    if not list or rejected(event) then return 0 end
    local ran = 0
    for _, fn in ipairs(list) do ran = ran + (fn(event, ...) or 0) end
    return ran
end

-- ── the scenario ──────────────────────────────────────────────────────────────────────────────

local function skillUp(key) return { kind = "skillUp", skill = key } end

--- The steps, in order: six skill-ups around a lure on and off and a mount up and down, a seventh to Cooking's cap,
--- then a level-up that leaves two weapons behind their new cap (the gap toasts), a weapon skill trained and a
--- statistic counted (docs/test-sim/2026-12-31/, TS-1 to TS-3), then a reputation gain across a standing and two
--- currency gains, the second to its cap (SMW-11, TS-15, TS-17). The statistic draws only where the Statistics
--- window shows its category unfolded, or a feed pins it. One event-driven feature has no step: E16, a
--- specialization learned (LEARNED_SPELL_IN_SKILL_LINE, GitHub issue #12), cannot draw: the world is the level-22
--- sample, under every specialization's level gate (30 or 40), and a session's snapshot writes nothing (H4);
--- `/cl test specs` draws the gate instead (docs/test-sim/2026-12-14/).
function H.Timeline()
    return {
        skillUp("fishing"),
        { kind = "lure", on = true },
        skillUp("fishing"),
        skillUp("leatherworking"),
        { kind = "speed", yards = H.MOUNT_YARDS },
        skillUp("guns"),
        skillUp("bows"),
        { kind = "speed", yards = H.RUN_YARDS },
        { kind = "lure", on = false },
        skillUp("skinning"),
        skillUp(H.CAP_SKILL.skill),
        { kind = "level", level = H.LEVEL_STEP },
        { kind = "train", skill = H.TRAIN_SKILL },
        { kind = "statistic", category = H.STAT_STEP.category, stat = H.STAT_STEP.stat, amount = H.STAT_STEP.amount },
        { kind = "rep", faction = H.REP_STEP.faction, amount = H.REP_STEP.amount },
        { kind = "currency", currency = H.CURRENCY_STEP.currency, amount = H.CURRENCY_STEP.amount },
        { kind = "currency", currency = H.CAP_STEP.currency, amount = H.CAP_STEP.amount },
    }
end

local function skillName(key)
    local cat = NS.SkillCatalog[key]
    return cat and L[cat.name] or key
end

local function treeName(list, field, id)
    local r = byField(NS.Preview and list(), field, id)
    return r and r.name or tostring(id)
end

local function statisticName(step)
    local c = byField(NS.Preview.StatisticsList(), "id", step.category)
    local r = byField(c and c.rows, "statID", step.stat)
    return r and r.name or tostring(step.stat)
end

local STEP_LABEL = {
    level = function(step) return L["Level up: %d"]:format(step.level) end,
    train = function(step) return L["New skill: %s"]:format(skillName(step.skill)) end,
    statistic = function(step) return L["Statistic: %s +%d"]:format(statisticName(step), step.amount) end,
    rep = function(step)
        return L["Reputation: %s +%d"]:format(treeName(NS.Preview.FactionRows, "factionID", step.faction), step.amount)
    end,
    currency = function(step)
        return L["Currency: %s +%d"]:format(treeName(NS.Preview.CurrencyRows, "currencyID", step.currency), step.amount)
    end,
}

function H.StepLabel(step)
    if STEP_LABEL[step.kind] then return STEP_LABEL[step.kind](step) end
    if step.kind == "skillUp" then return L["Skill-up: %s"]:format(skillName(step.skill)) end
    if step.kind == "lure" then return step.on and L["Fishing lure on"] or L["Fishing lure off"] end
    if step.kind == "speed" then
        return step.yards > H.RUN_YARDS and L["Mount up: speed 160%"] or L["Dismount: speed 100%"]
    end
    return step.kind
end

-- Where a newly trained weapon joins the list: after its last weapon line.
local function afterWeapons(w)
    local at = #w.lines
    for i, r in ipairs(w.lines) do
        local cat = not r.isHeader and NS.SkillCatalog[NS.SkillNameToKey[r.name]]
        if cat and cat.category == "weapon" then at = i end
    end
    return at + 1
end

local PLAY = {
    skillUp = function(step, w, sim)
        local r = lineOf(w, step.skill)
        if not r then return "absent" end
        r.rank = math.min(r.rank + 1, r.max)
        sim:Fire("CHAT_MSG_SKILL", L["Your skill in %s has increased to %d."]:format(r.name, r.rank))
        return ("%s %d"):format(r.name, r.rank)
    end,
    lure = function(step, w, sim)
        w.lure = step.on and (GetTime() + H.LURE_SECONDS) or nil
        H.SetModifier(w, "fishing", step.on and 25 or 0)
        sim:Fire("UNIT_INVENTORY_CHANGED", "player")
        sim:Fire("SKILL_LINES_CHANGED")
        return step.on and "+25" or "0"
    end,
    -- A level-up (E4): the weapon and Defense caps follow the level (5 a level), so a weapon can fall behind.
    level = function(step, w, sim)
        w.level = step.level
        sim:Fire("PLAYER_LEVEL_UP", step.level)
        return tostring(step.level)
    end,
    -- A weapon master's lesson (E8): the skill joins the list at 1, and its row stops reading as not learned.
    train = function(step, w, sim)
        if lineOf(w, step.skill) then return "absent" end
        table.insert(w.lines, afterWeapons(w), { name = skillName(step.skill), isHeader = false, isExpanded = false,
                                                 rank = 1, tempPoints = 0, modifier = 0, max = 5 * w.level })
        sim:Fire("SKILL_LINES_CHANGED")
        return skillName(step.skill)
    end,
    -- A statistic counted (E12): the client says only that some criterion moved.
    statistic = function(step, w, sim)
        local c = category(w, step.category)
        local r = c and byField(c.rows, "statID", step.stat)
        if not r then return "absent" end
        r.quantity = r.quantity + step.amount
        sim:Fire("CRITERIA_UPDATE")
        return ("%s +%d"):format(r.name, step.amount)
    end,
    -- A reputation gain (SMW-11): the faction's standing moves, across a standing's threshold into the next
    -- (TS-17, its bar starting again); the client says so with UPDATE_FACTION.
    rep = function(step, w, sim)
        local r = byField(w.factions, "factionID", step.faction)
        if not r then return "absent" end
        local T = NS.Preview.THRESHOLD
        r.currentStanding = math.min((r.currentStanding or 0) + step.amount, T[#T])
        while r.reaction < #T - 1 and r.currentStanding >= T[r.reaction + 1] do r.reaction = r.reaction + 1 end
        r.currentReactionThreshold, r.nextReactionThreshold = T[r.reaction], T[r.reaction + 1]
        sim:Fire("UPDATE_FACTION")
        return ("%s +%d"):format(r.name, step.amount)
    end,
    -- A currency gain (SMW-11): CURRENCY_DISPLAY_UPDATE names the currency, its amount and the change.
    currency = function(step, w, sim)
        local r = byField(w.currencies, "currencyID", step.currency)
        if not r then return "absent" end
        local max = (r.maxQuantity or 0) > 0 and r.maxQuantity or math.huge
        local before = r.quantity or 0
        r.quantity = math.min(before + step.amount, max)
        sim:Fire("CURRENCY_DISPLAY_UPDATE", r.currencyID, r.quantity, r.quantity - before)
        return ("%s +%d"):format(r.name, r.quantity - before)
    end,
    speed = function(step, w, sim)
        w.run = step.yards
        sim:Fire("UNIT_AURA", "player")
        sim:Fire("hook:speedTick")
        return ("%d%%"):format(math.floor(step.yards / H.RUN_YARDS * 100 + 0.5))
    end,
}

function H.Play(step, s)
    local fn = PLAY[step.kind]
    if not (fn and s and s.world) then return nil end
    local detail = fn(step, s.world, NS.Sim)
    NS.bus:SendMessage(NS.MSG.SIM_TICK, step.kind)
    return detail
end

-- ── start, refusal, stop ─────────────────────────────────────────────────────────────────────

--- The host's every refusal, read inside seam:Live (the real world).
function H.Refusal()
    local stood = NS.StoodDownRefusal()
    if stood then return stood end
    if NS.IsTestMode() then return L["A simulation cannot start while test mode is on."] end
    if InCombatLockdown() then return L["A simulation cannot start in combat."] end
    if type(IsInInstance) == "function" and IsInInstance() then
        return L["A simulation cannot start in an instance."]
    end
    if type(IsInGroup) == "function" and IsInGroup() then return L["A simulation cannot start in a group."] end
    return nil
end

local function repaint()
    if NS.IsStoodDown() then return end
    if NS.MainWindow then NS.MainWindow.Refresh(true) end
    if NS.Detached then NS.Detached.Refresh() end
    if NS.Journal then NS.Journal.Refresh() end
end

--- Build the world and point every store a simulated event reaches at session-only state.
function H.Prepare(s, _, _, ready)
    s.world = H.NewWorld()
    s.log = {}
    s.saved = {
        model  = NS.SkillData:Adopt(nil),   -- from an empty model: the first pass sends no SKILL_UP
        alerts = NS.Alerts.State(),
        broker = NS.Broker.SessionState(),
        gains  = NS.State.sessionGains,
        -- The tree families' live state (SMW-11): the world is read afresh, the stop puts these back.
        reps = NS.RepData:Adopt(nil), currencies = NS.CurrencyData:Adopt(nil),
        statistics = NS.StatisticsData:Adopt(nil),
    }
    NS.Alerts.Reset()                       -- the first simulated model only records the caps
    NS.SessionLog:Override(s.log, time())
    NS.Bonuses.Invalidate()
    NS.SkillData:Scan()
    NS.Bonuses.Refresh()
    NS.StatData:Request()
    NS.RepData:Read()
    NS.CurrencyData:Read()
    repaint()
    ready()
end

--- The stop, seam off: the live state back exactly as it was, then one live repaint.
function H.Restore(s, reason)
    local saved = s and s.saved
    NS.SessionLog:Override(nil)
    if not saved then return end
    NS.SkillData:Adopt(saved.model)
    NS.Alerts.RestoreState(saved.alerts)
    NS.Alerts.StandDown()                   -- a simulated toast does not outlive the session
    NS.State.sessionGains = saved.gains
    NS.Broker.RestoreSessionState(saved.broker)
    NS.Bonuses.Invalidate()
    NS.RepData:Adopt(saved.reps)
    NS.CurrencyData:Adopt(saved.currencies)
    NS.StatisticsData:Adopt(saved.statistics)
    if reason == "standDown" or NS.IsStoodDown() then return end
    NS.bus:SendMessage(NS.MSG.SKILLS_UPDATED, saved.model)
    NS.bus:SendMessage(NS.MSG.REPS_UPDATED, saved.reps)
    NS.bus:SendMessage(NS.MSG.CURRENCIES_UPDATED, saved.currencies)
    NS.bus:SendMessage(NS.MSG.STATISTICS_UPDATED, saved.statistics.model)
    NS.Bonuses.Refresh()
    NS.StatData:Request()
    repaint()
end

-- ── the instance, or the reference stub (H9) ──────────────────────────────────────────────────

local NEEDS_LINE = L["The simulator needs LibKa0s-Sim-1.0."]

local function newSimStub(say)
    local sim = {}
    local function no() return false end
    local function noop() end
    local function absent() return false, "absent" end
    sim.IsActive, sim.IsDelivering, sim.IsPanelShown = no, no, no
    function sim.Fire() return 0 end
    function sim.DeliverForCleanup() return 0 end
    function sim.After() return nil end
    function sim.Start() say(NEEDS_LINE); return false, NEEDS_LINE end
    sim.Stop = no
    sim.OnStop, sim.OnStopGuarded, sim.AddListener = noop, noop, noop
    function sim.Status() return { active = false } end
    function sim.Session() return nil end
    function sim.Steps() return {} end
    function sim.Step() return nil, "absent" end
    sim.Run, sim.Pause, sim.Resume, sim.Restart = absent, absent, absent, absent
    function sim.RunVerb() say(NEEDS_LINE); return false, "absent" end
    sim.ShowPanel, sim.TogglePanel = no, no
    sim.HidePanel, sim.RefreshPanel, sim.ResetPanelPosition = noop, noop, noop
    function sim.PanelRows() return {} end
    return sim
end
H.NewStub = newSimStub   -- the surface-parity case compares it with the live instance

local function mainFrame()
    local W = NS.MainWindow
    if W and W.IsShown() then return W.Frame() end
    return nil
end

local function refreshScalars()
    if NS.Helpers and NS.Helpers.RefreshScalars then NS.Helpers.RefreshScalars() end
end

--- The descriptor (LibKa0s-Sim-1.0, `Sim:New(d)`).
function H.Descriptor()
    return {
        name = addonName, seam = NS.SimSeam, slash = "/cl sim",
        deliver = H.Deliver,
        isStoodDown = function() return NS.IsStoodDown() end,
        scenarios = { names = { H.SCENARIO }, defs = { [H.SCENARIO] = {
            label = L["A fishing trip: skill-ups, a lure and a mount"],
            timeline = function() return H.Timeline() end,
        } } },
        prepare = H.Prepare,
        play = H.Play,
        refusal = H.Refusal,
        stepDelay = H.STEP_DELAY,
        stopText = {
            standDown = L["Simulation stopped: Character Ledger was disabled."],
            combat    = L["Simulation stopped: combat started."],
            profile   = L["Simulation stopped: the profile changed."],
        },
        L = { STARTED = L["Simulation started (%s): a sample character plays scripted events. Nothing is saved."] },
        print = function(line) NS.Print(line) end,
        debug = function(_, fmt, ...) NS.Debug("Sim", fmt, ...) end,
        panel = {
            title = L["Character Ledger - Simulation"],
            stepLabel = function(step) return H.StepLabel(step) end,
            anchorTo = mainFrame,
            check = NS.Icon("confirm"),
            -- Pinned (preview-mode, the simulator's marker): a session runs with every window closed, so the
            -- panel is its one mark and keeps no close mark or Escape close (Sim 7's d.panel.close, TS-6).
            -- It hides by the toggle verb, the Sim mode box, the launcher entry or the stop.
            close = false,
            -- The checkbox and the launcher entry follow every show and hide of the step panel too, which no
            -- session transition reports (options-ui-§15): the library's own notification of it.
            onShown = refreshScalars,
        },
    }
end

if Sim then
    for key, fn in pairs(PROVIDERS) do NS.SimSeam:SetProvider(key, fn) end
    NS.Sim = Sim:New(H.Descriptor())
    NS.Sim:OnStop(function(s, reason) H.Restore(s, reason) end)
else
    NS.Sim = newSimStub(function(line) NS.Print(line) end)
end

-- ── the one handler the launcher entry and the Master-controls checkbox share ─────────────────

NS.Sim:AddListener(function()
    refreshScalars()
    if NS.IsStoodDown() then return end
    if NS.MainWindow then NS.MainWindow.Refresh() end
    -- The windows whose sim strip follows the session's edge (TS-2, TS-3): the detached and merged ones, the Journal.
    if NS.Detached then NS.Detached.Refresh(false) end
    if NS.Journal then NS.Journal.Refresh() end
end)

--- Ticked while the step panel is shown or a session runs (options-ui-§15, v2.100.0).
function NS.IsSimMode() return NS.Sim:IsPanelShown() or NS.Sim:IsActive() end

--- Whether a session is running (the window's simulation strip reads this).
function NS.IsSimRunning() return NS.Sim:IsActive() end

--- The one toggle: on, what the bare `/cl sim` does (the status, the usage and the step panel);
--- off, stop a running session and hide the panel.
function NS.ToggleSim()
    if NS.IsSimMode() then
        if NS.Sim:IsActive() then NS.Sim:Stop("stop") end
        NS.Sim:HidePanel()
    else
        local refusal = NS.StoodDownRefusal()
        if refusal then NS.Print(refusal) return false end
        NS.Sim:RunVerb("")
    end
    refreshScalars()
    return NS.IsSimMode()
end
