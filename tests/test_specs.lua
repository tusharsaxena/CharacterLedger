-- tests/test_specs.lua — profession specializations (GitHub issue #12): the data, detection by the known passive
-- with a manual override, the snapshot field and its migration, the row tooltip's lines and gate hint, the
-- trainer popup's groups, Melbin Powderfuse's relabel, the Journal's Alts suffix and `/cl spec`.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local S = NS.Specs

-- C_SpellBook answering `known` (spellID -> true) for IsSpellKnown; nil `known` removes the API.
local function withBook(known, fn)
    local saved = M.C_SpellBook
    M.C_SpellBook = known and { IsSpellKnown = function(id) return known[id] == true end } or nil
    local ok, err = pcall(fn)
    M.C_SpellBook = saved
    if not ok then error(err, 0) end
end

local function model(skills)
    local m = { byKey = {}, order = { primary = {}, secondary = {}, weapon = {}, other = {} } }
    for key, rank in pairs(skills) do
        m.byKey[key] = { key = key, name = key, category = "primary", rank = rank, max = 300, learned = true }
        m.order.primary[#m.order.primary + 1] = key
    end
    return m
end

-- Run `fn` as a character with the skills model `m` (modules/Alts.lua's store keyed by the AceDB keys).
local function as(char, m, fn)
    local keys = NS.db.keys
    local savedChar, savedRealm, realModel = keys.char, keys.realm, NS.SkillData.Model
    keys.char, keys.realm = char, "Samplerealm"
    NS.SkillData.Model = function() return m end
    local ok, err = pcall(fn)
    NS.SkillData.Model = realModel
    keys.char, keys.realm = savedChar, savedRealm
    NS.db.global.characters["Samplerealm-" .. char] = nil
    if not ok then error(err, 0) end
end

local function record(char) return NS.db.global.characters["Samplerealm-" .. char] end

local function rights(lines)
    local out = {}
    for _, l in ipairs(lines) do out[#out + 1] = (l.left or "") .. " | " .. (l.right or "") end
    return table.concat(out, "\n")
end

-- ── the data ────────────────────────────────────────────────────────────────────────────────

test("specs data: three professions, unique ids, every spell checked, every NPC placed", function()
    local seen, n = {}, 0
    for key, list in pairs(NS.Specializations_Forever) do
        assertTrue(NS.SkillCatalog[key] ~= nil, key .. " is a catalog key")
        for _, spec in ipairs(list) do
            n = n + 1
            assertTrue(not seen[spec.id], spec.id .. " once")
            seen[spec.id] = true
            assertTrue(type(spec.spellID) == "number" and type(spec.spell) == "string", spec.id .. ": its passive")
            assertEqual(spec.spellVerified, "wowf@1.60.1.71139", spec.id .. ": its SpellName row")
            assertTrue(spec.minSkill >= 200 and spec.minLevel >= 30, spec.id .. ": its gate")
            assertTrue(spec.unlearnable == false and type(spec.unlearnSource) == "string", spec.id .. ": unlearning")
            assertTrue(#spec.npcs >= 1, spec.id .. " has someone to see")
            for _, npc in ipairs(spec.npcs) do
                assertTrue(npc.faction == "Alliance" or npc.faction == "Horde" or npc.faction == "Neutral", npc.name)
                assertTrue(type(npc.mapID) == "number" and type(npc.x) == "number" and type(npc.y) == "number",
                    npc.name .. ": a waypoint")
                assertTrue(npc.verified == false and type(npc.unverified) == "string", npc.name .. ": unverified")
                if npc.quest then assertEqual(npc.quest.verified, "foreverdb@v2026.11.27.57", npc.name) end
            end
        end
    end
    assertEqual(n, 10, "Gnomish, Goblin; Dragonscale, Elemental, Tribal; Armorsmith, Weaponsmith and three masters")
    for _, id in ipairs({ "axesmith", "hammersmith", "swordsmith" }) do
        assertEqual(S.Get(id).requires, "weaponsmith", id .. " needs Weaponsmith")
    end
    assertNil(S.For("tailoring"), "Forever adds no Tailoring specialization")
end)

-- ── detection and the store ───────────────────────────────────────────────────────────────────

test("specs: SpellKnown is nil without C_SpellBook or on an error, else the client's answer", function()
    withBook(nil, function() assertNil(NS.Compat.SpellKnown(20219), "no API: unknown") end)
    withBook({ [20219] = true }, function()
        assertEqual(NS.Compat.SpellKnown(20219), true)
        assertEqual(NS.Compat.SpellKnown(20222), false)
    end)
    local saved = M.C_SpellBook
    M.C_SpellBook = { IsSpellKnown = function() error("boom") end }
    local v = NS.Compat.SpellKnown(20219)
    M.C_SpellBook = saved
    assertNil(v, "an erroring call is unknown")
end)

test("specs: a detected spec wins, a hand-set one stays while its group detects none, no API keeps the store", function()
    withBook({ [20219] = true }, function() assertEqual(S.Detect().gnomish, "spell") end)
    withBook(nil, function() assertNil(S.Detect(), "no answer at all") end)
    local stored = { goblin = "manual", tribal = "manual", gnomish = "spell" }
    local merged = S.Merge({ gnomish = "spell" }, stored)
    assertEqual(merged.gnomish, "spell")
    assertNil(merged.goblin, "Gnomish detected: the hand-set Goblin goes")
    assertEqual(merged.tribal, "manual", "no Leatherworking spec detected: the hand-set Tribal stays")
    merged = S.Merge({}, stored)
    assertNil(merged.gnomish, "a spell no longer known goes")
    assertEqual(merged.goblin, "manual")
    assertTrue(S.Merge(nil, stored) == stored, "nil detection changes nothing")
    assertNil(S.Merge({}, nil), "none")
end)

test("specs: a snapshot records the specializations, and LEARNED_SPELL_IN_SKILL_LINE asks for one", function()
    withBook({ [9787] = true, [17039] = true }, function()
        as("Sampleforge Mockhammer", model({ blacksmithing = 260 }), function()
            NS.Alts:Snapshot(100)
            local rec = record("Sampleforge Mockhammer")
            assertEqual(rec.specs.weaponsmith, "spell")
            assertEqual(rec.specs.swordsmith, "spell")
            assertEqual(S.Suffix(rec.specs, "blacksmithing"), " \194\183 Sword", "the master over its school")
        end)
    end)
    local asked = 0
    local real = NS.Alts.RequestSnapshot
    NS.Alts.RequestSnapshot = function() asked = asked + 1 end
    M.__fireEvent("LEARNED_SPELL_IN_SKILL_LINE", 20219, 3)
    NS.Alts.RequestSnapshot = real
    assertEqual(asked, 1, "the learned spell asks for a snapshot")
end)

test("specs: schemaVersion 21 cleans each record's specs and keeps the rest", function()
    local chars = NS.db.global.characters
    chars["Samplerealm-Junk"] = { name = "Junk", specs = "gnomish" }
    chars["Samplerealm-Mixed"] = { name = "Mixed", specs = { gnomish = "spell", nonsense = "spell", tribal = true } }
    chars["Samplerealm-Gone"] = { name = "Gone", specs = { nonsense = "manual" } }
    chars["Samplerealm-None"] = { name = "None" }
    local saved = NS.db.global.schemaVersion
    NS.db.global.schemaVersion = 20
    NS:RunMigrations()
    assertEqual(NS.db.global.schemaVersion, NS.SCHEMA_VERSION)
    assertNil(chars["Samplerealm-Junk"].specs, "not a table: it goes")
    assertEqual(chars["Samplerealm-Mixed"].specs.gnomish, "spell", "a good entry stays")
    assertNil(chars["Samplerealm-Mixed"].specs.nonsense, "an unknown id goes")
    assertNil(chars["Samplerealm-Mixed"].specs.tribal, "a value neither spell nor manual goes")
    assertNil(chars["Samplerealm-Gone"].specs, "emptied: it goes")
    assertNil(chars["Samplerealm-None"].specs, "absent stays absent")
    NS:RunMigrations()
    assertEqual(chars["Samplerealm-Mixed"].specs.gnomish, "spell", "idempotent")
    for _, k in ipairs({ "Junk", "Mixed", "Gone", "None" }) do chars["Samplerealm-" .. k] = nil end
    NS.db.global.schemaVersion = saved
end)

-- ── the row tooltip and the Journal ───────────────────────────────────────────────────────────

test("specs tooltip: the gate hint, the level it needs, the held spec, the master's hint after Weaponsmith", function()
    local eng = { key = "engineering", rank = 230 }
    assertEqual(rights(S.TooltipLines(nil, eng, 40)), "Specialization | available: Gnomish or Goblin")
    assertEqual(rights(S.TooltipLines(nil, eng, 20)), "Specialization | at level 30: Gnomish or Goblin")
    assertEqual(rights(S.TooltipLines(nil, { key = "engineering", rank = 150 }, 40)), "", "below the gate: nothing")
    assertEqual(rights(S.TooltipLines({ goblin = "spell" }, eng, 40)), "Specialization | Goblin Engineering")
    assertEqual(rights(S.TooltipLines({ goblin = "manual" }, eng, 40)), "Specialization | Goblin Engineering (set by hand)")
    local bs = { key = "blacksmithing", rank = 255 }
    assertEqual(rights(S.TooltipLines({ weaponsmith = "spell" }, bs, 55)),
        "Specialization | Weaponsmith\nSpecialization | available: Axe, Hammer or Sword")
    assertEqual(rights(S.TooltipLines({ armorsmith = "spell" }, bs, 55)), "Specialization | Armorsmith",
        "an Armorsmith has no master to choose")
    assertEqual(rights(S.TooltipLines(nil, { key = "leatherworking", rank = 225 }, 40)),
        "Specialization | available: Dragonscale, Elemental or Tribal")
    assertEqual(rights(S.TooltipLines(nil, { key = "alchemy", rank = 300 }, 60)), "", "no specs, no lines")
end)

test("specs tooltip: an alt's cell reads that character's specs, never the player's", function()
    local r = { level = 45, faction = "Horde", raceFile = "Orc", specs = { gnomish = "spell" } }
    local tip = NS.Journal.AltTip(r, { rank = 230, max = 300, category = "primary" }, "engineering", "Engineering", "skill")
    assertEqual(tip.alt.specs.gnomish, "spell", "the cell's tooltip carries the record's specs")
    local text = rights(NS.RowTooltip.Lines(tip.entry, "skill", "none", tip.alt))
    assertTrue(text:find("Specialization | Gnomish Engineering", 1, true) ~= nil, text)
    r.specs = nil
    withBook({ [20222] = true }, function()
        text = rights(NS.RowTooltip.Lines(tip.entry, "skill", "none", NS.Journal.AltTip(r, { rank = 230, max = 300 },
            "engineering", "Engineering", "skill").alt))
    end)
    assertTrue(text:find("Specialization | available: Gnomish or Goblin", 1, true) ~= nil, text)
    assertTrue(text:find("| Goblin Engineering", 1, true) == nil, "an alt with no specs never wears the player's Goblin")
    assertEqual(S.Suffix({ gnomish = "spell" }, "engineering"), " \194\183 Gnomish")
    assertEqual(S.Suffix(nil, "engineering"), "")
end)

test("specs tooltip: in test mode the gate hint reads the sample's level, never the player's (CL-REV)", function()
    local c = M.__context
    local saved = c.level
    c.level = 60
    NS.ToggleTestMode()
    local ok, err = pcall(function()
        local e = { key = "engineering", name = "Engineering", category = "primary", rank = 230, max = 300, learned = true }
        local text = rights(NS.RowTooltip.Lines(e, "skill", "none"))
        local need = NS.Preview.Character().level
        assertTrue(need < 30, "the sample is under the gate's level 30")
        assertTrue(text:find("Specialization | at level 30: Gnomish or Goblin", 1, true) ~= nil, text)
    end)
    NS.ToggleTestMode()
    c.level = saved
    if not ok then error(err, 0) end
end)

test("specs relabel: Melbin Powderfuse reads as a Goblin Engineering trainer; Norzsh is untouched", function()
    local melbin, norzsh
    for _, t in ipairs(NS.Trainers_Forever) do
        if t.name == "Melbin Powderfuse" then melbin = t elseif t.name == "Norzsh" then norzsh = t end
    end
    assertEqual(S.RoleNote(melbin), "Trains Goblin Engineering")
    assertEqual(S.WithRole(melbin, "Also teaches: x"), "Trains Goblin Engineering \194\183 Also teaches: x")
    assertNil(S.RoleNote(norzsh), "the newest evidence names Norzsh a Junior Mining Trainer: no relabel")
end)

-- ── the trainer popup ────────────────────────────────────────────────────────────────────────

local function withPopup(key, rank, faction, level, fn)
    local TP, Bl = NS.TrainerPopup, NS.Blocks
    local savedSource, savedFaction, savedRace, savedLevel = Bl.source, M.UnitFactionGroup, M.UnitRace, M.UnitLevel
    local skills = { byKey = { [key] = { key = key, rank = rank, max = 300, learned = true, category = "primary" } },
                     order = { primary = { key }, secondary = {}, weapon = {}, other = {} } }
    Bl.source = function() return skills, { base = {}, spell = {}, defense = {}, utility = {} } end
    M.UnitFactionGroup = function() return faction, faction end
    M.UnitRace = function() return faction == "Horde" and "Orc" or "Human" end
    M.UnitLevel = function() return level end
    TP.Show(key)
    local ok, err = pcall(fn)
    TP.Hide()
    Bl.source, M.UnitFactionGroup, M.UnitRace, M.UnitLevel = savedSource, savedFaction, savedRace, savedLevel
    if not ok then error(err, 0) end
end

local function cardsBy()
    local by = {}
    for _, c in ipairs(NS.TrainerPopup.Cards()) do by[c.trainer.name] = c end
    return by
end

local function titles()
    local out = {}
    for _, g in ipairs(NS.TrainerPopup.Groups()) do if g.title then out[#out + 1] = g.title end end
    return table.concat(out, ",")
end

test("specs popup: at the gate each school's quest giver and trainers list under its name", function()
    withBook({}, function()
        withPopup("engineering", 210, "Alliance", 40, function()
            assertEqual(titles(), "Gnomish Engineering,Goblin Engineering")
            local by = cardsBy()
            assertEqual(by["Tinkmaster Overspark"].alsoText, "Quest: Show Your Work (requires level 30 and Engineering 200)")
            assertEqual(by["Oglethorpe Obnoticus"].alsoText, "Trains Gnomish Engineering",
                "his quest is the Horde's: for the Alliance he trains")
            assertTrue(by["Melbin Powderfuse"] ~= nil, "the Forever-only Goblin trainer")
            assertTrue(NS.Waypoints:Blocked(by["Nixx Sprocketspring"].trainer) ~= "nocoords", "a waypoint")
        end)
        withPopup("engineering", 210, "Horde", 25, function()
            local by = cardsBy()
            assertTrue(by["Tinkmaster Overspark"] == nil, "an Alliance NPC is not the Horde's")
            assertEqual(by["Oglethorpe Obnoticus"].alsoText, "Quest: Show Your Work (requires level 30 and Engineering 200)")
            assertEqual(NS.TrainerPopup.Groups()[#NS.TrainerPopup.Groups()].note, "Needs level 30.")
        end)
        withPopup("engineering", 150, "Alliance", 40, function()
            assertEqual(titles(), "", "far from the gate: no specialization group")
        end)
    end)
end)

test("specs popup: a held spec lists alone and says so; a Weaponsmith sees the masters", function()
    withBook({ [20222] = true }, function()
        withPopup("engineering", 250, "Alliance", 40, function()
            assertEqual(titles(), "Goblin Engineering (yours)")
        end)
    end)
    withBook({ [9787] = true }, function()
        withPopup("blacksmithing", 255, "Horde", 55, function()
            assertEqual(titles(), "Weaponsmith (yours),Master Axesmith,Master Hammersmith,Master Swordsmith")
            assertEqual(cardsBy()["Kilram"].alsoText,
                "Quest: Snakestone of the Shadow Huntress (requires level 50 and Blacksmithing 250)")
        end)
    end)
end)

-- ── /cl spec ─────────────────────────────────────────────────────────────────────────────────

test("specs verb: set one by hand, refuse over the spellbook, clear by profession", function()
    withBook({}, function()
        as("Samplewrench Mockgear", model({ engineering = 230 }), function()
            NS.Alts:Snapshot(1)
            local ok = S.SetManual("gnomish")
            assertTrue(ok, "set")
            assertEqual(record("Samplewrench Mockgear").specs.gnomish, "manual")
            assertTrue(S.SetManual("goblin"), "a second school replaces the first")
            assertNil(record("Samplewrench Mockgear").specs.gnomish)
            assertEqual(S.Mine().goblin, "manual", "the player's own read keeps it")
            local lines = S.RunVerb("")
            assertEqual(lines[1], "Goblin Engineering (set by hand)")
            assertEqual(S.RunVerb("clear engineering")[1], "Cleared 1 hand-set specialization(s).")
            assertNil(record("Samplewrench Mockgear").specs, "none left")
            assertEqual(S.RunVerb("nonsense")[1]:sub(1, 26), "Unknown specialization 'no")
        end)
    end)
    withBook({ [20219] = true }, function()
        as("Samplewrench Mockgear", model({ engineering = 230 }), function()
            NS.Alts:Snapshot(1)
            local ok, line = S.SetManual("goblin")
            assertTrue(not ok, "the spellbook names Gnomish")
            assertEqual(line, "Your spellbook already shows your Engineering specialization; nothing to set.")
        end)
    end)
end)
