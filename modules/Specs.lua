local _, NS = ...
-- modules/Specs.lua — profession specializations (GitHub issue #12) over defaults/Specializations_Forever.lua:
-- which ones a character holds, which are open to it, and the trainer popup's groups, the row tooltip's lines,
-- the Journal's Alts suffix and the `/cl spec` verb that read them.
--
-- THE STORE: each character's record in db.global.characters (modules/Alts.lua) carries
-- `specs = { [specID] = "spell" | "manual" }`. "spell": the client reported the spec's passive as known
-- (NS.Compat.SpellKnown), recorded by every snapshot (login, SKILLS_UPDATED, logout) and on
-- LEARNED_SPELL_IN_SKILL_LINE. "manual": the player set it with `/cl spec` (the owner's ruling, 2026-12-13:
-- detection by known spell, a manual override when detection says unknown). A detected spec wins: a manual
-- entry stays only while no spec of its group is detected. Without the API (or before it answers) nothing
-- stored changes. Absent = unknown (no migration copies anything; schemaVersion 21 only cleans the field).
--
-- S.For(key) / S.Get(id) / S.Detect() / S.Merge(detected, stored) / S.Held(map, key) / S.Suffix(map, key)
-- / S.Open(map, key, rank) / S.TooltipLines(map, entry, level) / S.Mine() / S.NpcsFor(spec, faction)
-- / S.RoleNote(t) / S.WithRole(t, text) / S.PopupGroups(key, entry, faction) / S.SetManual(id) / S.Clear(word)
-- / S.RunVerb(rest)

NS.Specs = {}
local S = NS.Specs
local L = NS.L
local DOT = " \194\183 "

-- id -> { spec, key } and npcID -> spec (a "trainer" NPC also in defaults/Trainers_Forever.lua: Melbin), built
-- once on first use: the data file loads after this module's callers are defined, never before they run.
local byID, byNpc

local function index()
    if byID then return end
    byID, byNpc = {}, {}
    for key, list in pairs(NS.Specializations_Forever or {}) do
        for _, spec in ipairs(list) do
            byID[spec.id] = { spec = spec, key = key }
            for _, n in ipairs(spec.npcs or {}) do byNpc[n.npcID] = spec end
        end
    end
end

--- Profession `key`'s specializations, in the data's order; nil for a skill with none.
function S.For(key)
    local list = NS.Specializations_Forever and NS.Specializations_Forever[key]
    return list and list[1] and list or nil
end

--- The spec with id `id` and its profession key, or nil.
function S.Get(id)
    index()
    local hit = byID[id]
    if hit then return hit.spec, hit.key end
    return nil
end

--- What the client reports now: { [specID] = "spell" } for each spec whose passive it knows, or nil when it
--- cannot say (no API): then nothing stored may change.
function S.Detect()
    local out, answered = {}, false
    for _, list in pairs(NS.Specializations_Forever or {}) do
        for _, spec in ipairs(list) do
            local known = NS.Compat.SpellKnown(spec.spellID)
            if known ~= nil then answered = true end
            if known then out[spec.id] = "spell" end
        end
    end
    return answered and out or nil
end

-- Whether `map` holds a spec of `spec`'s profession and group other than through `how` (nil: any way).
local function groupHeld(map, spec, how)
    local _, key = S.Get(spec.id)
    for _, other in ipairs(S.For(key) or {}) do
        local v = map[other.id]
        if other.group == spec.group and v ~= nil and (how == nil or v == how) then return true end
    end
    return false
end

--- A record's specs from `detected` (S.Detect's answer) over `stored` (the record's): each detected spec, and
--- each stored manual one whose group has none detected. `detected` nil keeps `stored` as it is. Answers a
--- new table, or nil for none.
function S.Merge(detected, stored)
    stored = type(stored) == "table" and stored or nil
    if detected == nil then return stored end
    local out, any = {}, false
    for id, how in pairs(detected) do out[id], any = how, true end
    for id, how in pairs(stored or {}) do
        local spec = how == "manual" and S.Get(id)
        if spec and not groupHeld(detected, spec) then out[id], any = "manual", true end
    end
    return any and out or nil
end

--- The specs `map` holds for profession `key`, in the data's order (a school before its master).
function S.Held(map, key)
    local out = {}
    if type(map) ~= "table" then return out end
    for _, spec in ipairs(S.For(key) or {}) do
        if map[spec.id] then out[#out + 1] = spec end
    end
    return out
end

--- The Journal's Alts cell suffix (the owner's ruling: "Engineering 230 · Gnomish"): the most specific spec
--- held for `key` (a master over its school), " · <short>"; "" for none.
function S.Suffix(map, key)
    local held = S.Held(map, key)
    local last = held[#held]
    return last and DOT .. last.short or ""
end

--- The specs open to a character holding `map` with `key` at `rank`: each one of a group it holds none of,
--- whose required spec it holds (or that needs none) and whose skill gate `rank` meets, in the data's order.
function S.Open(map, key, rank)
    local out = {}
    map = type(map) == "table" and map or {}
    for _, spec in ipairs(S.For(key) or {}) do
        local needs = spec.requires == nil or map[spec.requires] ~= nil
        if needs and not groupHeld(map, spec) and (tonumber(rank) or 0) >= spec.minSkill then
            out[#out + 1] = spec
        end
    end
    return out
end

-- "a", "a or b", "a, b or c".
local function orList(names)
    if #names <= 1 then return names[1] or "" end
    return L["%s or %s"]:format(table.concat(names, ", ", 1, #names - 1), names[#names])
end

--- The row tooltip's lines for skill entry `entry` of a character holding `map` at `level`: its specs
--- ("Specialization: Gnomish Engineering"), else a hint once the skill reaches a gate (the owner's ruling:
--- "Specialization available: Gnomish or Goblin", the level named while it is not reached). { { left, right,
--- tone, rightTone } }; empty for a skill with none.
function S.TooltipLines(map, entry, level)
    local out = {}
    if not (entry and S.For(entry.key)) then return out end
    local held = S.Held(map, entry.key)
    if held[1] then
        local names = {}
        for i, spec in ipairs(held) do
            names[i] = spec.name .. (map[spec.id] == "manual" and " " .. L["(set by hand)"] or "")
        end
        out[1] = { left = L["Specialization"], right = table.concat(names, DOT), tone = "body", rightTone = "value" }
    end
    local open, names, need = S.Open(map, entry.key, entry.rank), {}, 0
    for i, spec in ipairs(open) do
        names[i] = spec.short
        need = math.max(need, spec.minLevel or 0)
    end
    if names[1] then
        local text = (tonumber(level) or 0) >= need and L["available: %s"]:format(orList(names))
            or L["at level %d: %s"]:format(need, orList(names))
        out[#out + 1] = { left = L["Specialization"], right = text, tone = "body", rightTone = "good" }
    end
    return out
end

local function currentRecord()
    local key = NS.Alts and NS.Alts:Key()
    local chars = key and NS.db and NS.db.global and NS.db.global.characters
    return type(chars) == "table" and chars[key] or nil, key
end

--- The player's own specs now: the live detection over the stored record (S.Merge); nil in test mode and while a
--- simulation runs, whose sample character is not the player (TS-1 of docs/test-sim/2026-12-14/: the stored
--- record is the player's, never the world's).
function S.Mine()
    if NS.Preview and NS.Preview.IsOn and NS.Preview.IsOn() then return nil end
    if NS.Sim and NS.Sim:IsActive() then return nil end
    local rec = currentRecord()
    return S.Merge(S.Detect(), rec and rec.specs)
end

-- ---------------------------------------------------------------------------------------------
-- The trainer popup and the trainer cards
-- ---------------------------------------------------------------------------------------------

local cards = setmetatable({}, { __mode = "k" })   -- npc -> faction -> its card record

local function serves(npc, faction)
    return faction == nil or npc.faction == "Neutral" or npc.faction == faction
end

--- Spec `spec`'s NPCs who serve `faction`, as trainer-popup records (the shape defaults/Trainers_Forever.lua's
--- records have, so the cards, the distances and NS.Waypoints read them as they are): a quest giver carries
--- `learn` (NS.Trainers.LearnNote's "Quest: Show Your Work") when the quest is offered to `faction`; every one
--- carries `spec`. Kept, so a card's distance stays keyed on one table.
function S.NpcsFor(spec, faction)
    local out = {}
    local _, key = S.Get(spec.id)
    for _, n in ipairs(spec.npcs or {}) do
        if serves(n, faction) then
            cards[n] = cards[n] or {}
            local slot = faction or "any"
            local rec = cards[n][slot]
            if not rec then
                rec = setmetatable({ teaches = {}, spec = spec }, { __index = n })
                local q = n.quest
                if q and (q.faction == nil or faction == nil or q.faction == faction) then
                    rec.learn = { kind = "quest", questID = q.questID, quest = q.quest, skill = key,
                                  minSkill = spec.minSkill, minLevel = spec.minLevel, verified = q.verified }
                end
                cards[n][slot] = rec
            end
            out[#out + 1] = rec
        end
    end
    return out
end

--- The spec a trainer record trains, by its own `spec` (a popup card) or its npcID (a defaults/Trainers_Forever.lua
--- record such as Melbin Powderfuse's); nil for a plain trainer.
function S.TrainerSpec(t)
    if type(t) ~= "table" then return nil end
    if t.spec then return t.spec end
    index()
    return t.npcID and byNpc[t.npcID] or nil
end

--- What a specialization trainer is (the owner's ruling: Melbin Powderfuse reads as one): "Trains Goblin
--- Engineering"; nil for a plain trainer and for a quest giver, whose quest note says it.
function S.RoleNote(t)
    local spec = S.TrainerSpec(t)
    if not spec or (t and t.learn) then return nil end
    return L["Trains %s"]:format(spec.name)
end

--- `text` with record `t`'s RoleNote before it, joined by a middle dot; `text` alone for a plain trainer.
function S.WithRole(t, text)
    local role = S.RoleNote(t)
    if not role then return text end
    if text == nil or text == "" then return role end
    return role .. DOT .. text
end

-- One popup group for `spec` (shown, with npcs `base`): its title, and the level note while still barred.
local function popupGroup(spec, base, map, level)
    local mine = map[spec.id] ~= nil
    local low = not mine and (tonumber(level) or 0) < (spec.minLevel or 0)
    return { title = mine and L["%s (yours)"]:format(spec.name) or spec.name, base = base,
             note = low and L["Needs level %d."]:format(spec.minLevel) or nil }
end

--- The trainer popup's specialization groups for learned skill `key` (`entry` its model row, `level` the
--- character's), for `faction`: one per spec the player holds ("(yours)") or that is open to it (S.Open: the
--- skill gate reached, the required spec held, no spec of its group held), titled with its name, its quest
--- givers and trainers as cards, and a note while the level still bars it. A skill far from its gate lists
--- none: the hint comes at the gate (the owner's ruling). { { title, note, base } }; empty for a skill with none.
function S.PopupGroups(key, entry, faction, level)
    local out = {}
    if not (S.For(key) and entry and entry.learned ~= false) then return out end
    local map = S.Mine() or {}
    local show = {}
    for _, spec in ipairs(S.Held(map, key)) do show[spec] = true end
    for _, spec in ipairs(S.Open(map, key, entry.rank)) do show[spec] = true end
    for _, spec in ipairs(S.For(key)) do
        local base = show[spec] and S.NpcsFor(spec, faction) or {}
        if base[1] then out[#out + 1] = popupGroup(spec, base, map, level) end
    end
    return out
end

-- ---------------------------------------------------------------------------------------------
-- The manual override: `/cl spec`
-- ---------------------------------------------------------------------------------------------

local function allIDs()
    local out = {}
    for _, key in ipairs({ "engineering", "leatherworking", "blacksmithing" }) do
        for _, spec in ipairs(S.For(key) or {}) do out[#out + 1] = spec.id end
    end
    return out
end

local function blockedBySim()
    return (NS.Sim and NS.Sim:IsActive()) or (NS.Preview and NS.Preview.IsOn and NS.Preview.IsOn())
end

-- This character's record, made by a snapshot when there is none yet; nil without a key.
local function ownRecord()
    local rec = currentRecord()
    if not rec and NS.Alts then rec = NS.Alts:Snapshot() end
    return rec
end

-- S.SetManual's work: ok, the line to print, and (refused) the reason the debug line gives.
local function setManual(id)
    local spec = S.Get(id)
    if not spec then return false, L["Unknown specialization '%s'. Try: %s"]:format(tostring(id), table.concat(allIDs(), ", ")), "unknown" end
    if blockedBySim() then return false, L["Not while test mode or a simulation runs."], "sample data on" end
    local rec = ownRecord()
    if not rec then return false, L["No character record yet; try again after login finishes."], "no character record yet" end
    local map = type(rec.specs) == "table" and rec.specs or {}
    local _, key = S.Get(id)
    if groupHeld(map, spec, "spell") then
        local def = NS.SkillCatalog[key]
        return false, L["Your spellbook already shows your %s specialization; nothing to set."]:format(
            def and L[def.name] or key), "the spellbook already shows one"
    end
    for _, other in ipairs(S.For(key)) do
        if other.group == spec.group and map[other.id] == "manual" then map[other.id] = nil end
    end
    map[id] = "manual"
    rec.specs = map
    return true, L["Specialization set by hand: %s."]:format(spec.name)
end

--- Set spec `id` by hand for this character. Answers ok, and the line to print.
function S.SetManual(id)
    local ok, line, why = setManual(id)
    if ok then
        NS.Debug("Set", "spec %s set by hand", id)
    else
        NS.Debug("Set", "spec %s refused: %s", id, why)
    end
    return ok, line
end

-- Whether hand-set entry `id` (`how` its source) is one `/cl spec clear <word>` removes.
local function clearMatches(id, how, word)
    if how ~= "manual" then return false end
    local _, key = S.Get(id)
    return id == word or key == word or word == "all"
end

--- Clear the hand-set specs of a profession (its key or its skill name) or of one spec id. Answers ok, line.
function S.Clear(word)
    word = tostring(word or ""):lower()
    if blockedBySim() then
        NS.Debug("Set", "spec clear %s refused: sample data on", word)
        return false, L["Not while test mode or a simulation runs."]
    end
    local rec = currentRecord()
    local map = rec and type(rec.specs) == "table" and rec.specs or nil
    local n = 0
    for id, how in pairs(map or {}) do
        if clearMatches(id, how, word) then map[id], n = nil, n + 1 end
    end
    if rec and map and next(map) == nil then rec.specs = nil end
    NS.Debug("Set", "spec cleared: %d (%s)", n, word)
    if n == 0 then return false, L["No hand-set specialization matches '%s'."]:format(word) end
    return true, L["Cleared %d hand-set specialization(s)."]:format(n)
end

-- The list `/cl spec` prints: each held spec and how it is known.
local function listLines()
    local map = S.Mine() or {}
    local out = {}
    for _, key in ipairs({ "engineering", "leatherworking", "blacksmithing" }) do
        for _, spec in ipairs(S.Held(map, key)) do
            out[#out + 1] = map[spec.id] == "manual" and L["%s (set by hand)"]:format(spec.name)
                or L["%s (from your spellbook)"]:format(spec.name)
        end
    end
    if not out[1] then out[1] = L["No specialization recorded."] end
    out[#out + 1] = L["Set one: /cl spec <id> (%s); clear: /cl spec clear <profession|id|all>."]:format(
        table.concat(allIDs(), ", "))
    return out
end

--- `/cl spec` (list), `/cl spec <id>` (set by hand), `/cl spec clear <profession|id|all>`.
function S.RunVerb(rest)
    local a, b = tostring(rest or ""):match("^%s*(%S*)%s*(%S*)")
    a = (a or ""):lower()
    local lines
    if a == "" then
        lines = listLines()
    elseif a == "clear" then
        lines = { select(2, S.Clear(b)) }
    else
        lines = { select(2, S.SetManual(a)) }
    end
    for _, line in ipairs(lines) do NS.Print(line) end
    return lines
end

-- LEARNED_SPELL_IN_SKILL_LINE: a spec's passive is learned (the quest's reward), so a snapshot records it.
S.events = NS.NewBusTarget and NS.NewBusTarget()
if S.events then
    NS.SafeRegisterEvent(S.events, "LEARNED_SPELL_IN_SKILL_LINE", function()
        if NS.Alts then NS.Alts:RequestSnapshot() end
    end, NS.rejectedEvents)
end
