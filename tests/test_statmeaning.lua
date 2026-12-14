-- tests/test_statmeaning.lua — what a stat or weapon-skill value does in game (GitHub issue #20): the model
-- against the client's own tables (wow-ui-source forever 1.60.1 71346), the row tooltip's lines with this
-- character's numbers, the client readers (absent, secret), the estimate marks, the setting and the memo.
--
-- red under: a miss, dodge or defense formula that leaves the client's table at the cap; a reader answered
-- secret drawn as a number; the setting off still drawing; test mode asking the player's client readers;
-- a two-handed weapon given a dual-wield line or a bow a glancing one; the switch's row gone; a stat row in a
-- session explained at the world's level (TS-5 of docs/test-sim/2026-12-14/). The secret case runs on the kit's
-- secret simulator (TS-7).
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNear = T.test, T.assertEqual, T.assertTrue, T.assertFalse,
    T.assertNear

local SM, RT = NS.StatMeaning, NS.RowTooltip

--- Install client readers on the real global table (modules/StatMeaning.lua looks them up through _G) and
--- the player's class and level while `fn` runs; every one is put back after.
local function withClient(readers, ctx, fn)
    local saved = {}
    for name, f in pairs(readers) do saved[name] = rawget(_G, name) _G[name] = f end
    local c = M.__context
    local level, class, token = c.level, c.class, c.classToken
    c.level, c.class, c.classToken = ctx.level or 60, ctx.class or "Hunter", ctx.token or "HUNTER"
    SM.__memo.at = -1
    local ok, err = pcall(fn)
    for name in pairs(readers) do _G[name] = saved[name] end
    c.level, c.class, c.classToken = level, class, token
    SM.__memo.at = -1
    if not ok then error(err, 0) end
end

--- The lines as "left | right" text, one per line.
local function text(lines)
    local out = {}
    for _, l in ipairs(lines) do
        out[#out + 1] = l.right and (tostring(l.left) .. " | " .. tostring(l.right)) or tostring(l.left)
    end
    return table.concat(out, "\n")
end

local function has(s, needle) return s:find(needle, 1, true) ~= nil end

local function stat(key, value, raw) return { key = key, label = key, value = value, raw = raw, display = "", markers = {} } end

-- ── the model ─────────────────────────────────────────────────────────────────────────────────────

test("statmeaning: the miss and dodge model meets the client's own tables at the weapon cap", function()
    local miss, dodge = { 5.0, 5.2, 5.4, 9.0 }, { 5.0, 5.5, 6.0, 6.5 }
    for o = 0, 3 do
        local a = SM.Attack(300, 60, o)
        assertNear(a.miss, miss[o + 1], 1e-9, "miss at +" .. o)
        assertNear(a.dodge, dodge[o + 1], 1e-9, "dodge at +" .. o)
    end
end)

test("statmeaning: a +3 boss at 300 skill: 40% glancing at 65% damage, 14% parry, 1.8% less crit", function()
    local a = SM.Attack(300, 60, 3)
    assertNear(a.glance, 40, 1e-9, "glancing chance")
    assertNear(a.glanceDamage, 65, 1e-9, "glancing damage")
    assertNear(a.parry, 14, 1e-9, "parry")
    assertNear(a.crit, -1.8, 1e-9, "crit")
    local low = SM.Attack(290, 60, 3)
    assertNear(low.miss, 11, 1e-9, "a 25-point gap: 6 + 25 x 0.2")
    assertNear(low.dualWield, 30, 1e-9, "dual wield adds 19")
    local same = SM.Attack(300, 60, 0)
    assertNear(same.glance, 10, 1e-9, "same level glances 10%")
    assertNear(same.glanceDamage, 95, 1e-9, "at 95% damage")
end)

test("statmeaning: defense follows the client's GetEnemyChanceToMiss, crit and crushing; 440 is boss crit immunity", function()
    local same = SM.Defense(300, 60, 0)
    assertNear(same.missed, 5, 1e-9) assertNear(same.crit, 5, 1e-9) assertEqual(same.crushing, 0)
    local boss = SM.Defense(300, 60, 3)
    assertNear(boss.missed, 4.4, 1e-9) assertNear(boss.crit, 5.6, 1e-9) assertNear(boss.crushing, 15, 1e-9)
    assertNear(SM.Defense(440, 60, 3).crit, 0, 1e-9, "no crit at 440")
    assertEqual(SM.CritImmune(60), 440)
end)

test("statmeaning: resistance is the client's ExpectedSpellResistance, capped at 75%", function()
    assertNear(SM.Resist(150, 60), 37.5, 1e-9)
    assertNear(SM.Resist(600, 60), 75, 1e-9)
    assertNear(SM.ArmorFormula(5755, 63), 50, 1e-9, "armor equal to the constant halves the hit")
end)

-- ── the lines ─────────────────────────────────────────────────────────────────────────────────────

test("statmeaning: Agility on a Hunter draws the client's conversions with this character's numbers", function()
    withClient({
        GetCritChanceFromStat = function(i, v) assertEqual(i, 2) return v / 5300 end,
        GetAttackPowerForStat = function(i, v) return i == 2 and v or 0 end,
        GetRangedAttackPowerForStat = function(_, v) return v * 2 end,
        GetDodgeChanceFromAttribute = function() return 0.151 end,
    }, { level = 60 }, function()
        local s = text(SM.Lines(stat("agility", 400), "stat"))
        assertTrue(has(s, "What it means"), s)
        assertTrue(has(s, "Crit chance from Agility | +7.5% (1% per 53.0)"), s)
        assertTrue(has(s, "Attack power from Agility | +400"), s)
        assertTrue(has(s, "Ranged attack power from Agility | +800"), s)
        assertTrue(has(s, "Armor from Agility | +800"), s)
        assertTrue(has(s, "Dodge from Agility | +15.1%"), s)
        assertFalse(has(s, "~"), "every Agility number is the client's")
    end)
end)

-- red under: M.Api comparing, converting or doing arithmetic on a reader's answer before its isSecret check (TS-7
-- of docs/test-sim/2026-12-14/: the kit's secret simulator traps every such operation; a plain number would not)
test("statmeaning: an absent or secret reader drops its line or falls back to a marked estimate, never the secret", function()
    local restore = T.installSecretValue(M)
    local ok, err = pcall(withClient, { UnitHPPerStamina = function() return T.secret(10) end,
        GetAttackPowerForStat = function() return T.secret(800) end, GetCritChanceFromStat = false }, { level = 60 }, function()
        assertTrue(has(text(SM.Lines(stat("stamina", 200), "stat")), "Health from Stamina | ~+1820"),
            "secret: the vanilla rate, marked an estimate, never the secret")
        local s = text(SM.Lines(stat("agility", 400), "stat"))
        assertFalse(has(s, "Crit chance from Agility"), "absent")
        assertFalse(has(s, "Attack power from Agility"), "secret: the line left out")
        assertTrue(has(s, "Armor from Agility | +800"), "the client constant still draws")
    end)
    restore()
    if not ok then error(err, 0) end
end)

test("statmeaning: Stamina, Intellect and armor read the client; a warrior's Intellect gives no mana", function()
    withClient({
        UnitHPPerStamina = function() return 10 end,
        GetSpellCritChanceFromStat = function(_, v) return v / 6000 end,
        C_PaperDollInfo = { GetArmorEffectiveness = function(a, lvl) return a / (a + 400 + 85 * lvl) end },
    }, { level = 60, class = "Warrior", token = "WARRIOR" }, function()
        assertTrue(has(text(SM.Lines(stat("stamina", 200), "stat")), "Health from Stamina | +1820"), "20 + 180 x 10")
        local int = text(SM.Lines(stat("intellect", 120), "stat"))
        assertFalse(has(int, "Mana from Intellect"), int)
        assertTrue(has(int, "Spell crit from Intellect | +2.0% (1% per 60.0)"), int)
        local armor = text(SM.Lines(stat("armor", 50, 5500), "stat"))
        assertTrue(has(armor, "Physical damage cut, same-level attacker | 50.0%"), armor)
        assertTrue(has(armor, "Physical damage cut, +3 boss | 48.9%"), armor)
        assertFalse(has(armor, "~"), "the API answered, so no estimate")
    end)
end)

test("statmeaning: hit draws the client's miss table less hit; spell miss never under 1% and that is marked", function()
    withClient({ IsDualWielding = function() return true end }, { level = 60 }, function()
        local s = text(SM.Lines(stat("meleeHit", 6), "stat"))
        assertTrue(has(s, "You miss a same-level target | 0.0%"), s)
        assertTrue(has(s, "You miss a +3 boss | 3.0%"), s)
        assertTrue(has(s, "White hits miss a +3 boss, dual wielding | ~22.0%"), s)
        assertTrue(has(s, "~ estimate"), "the footer names the mark")
        local spell = text(SM.Lines(stat("spellHit", 16.5), "stat"))
        assertTrue(has(spell, "Your spells miss a +3 boss | ~1.0%"), spell)
        assertTrue(has(spell, "Your spells miss a same-level target | ~1.0%"), spell)
    end)
end)

test("statmeaning: a weapon skill below cap shows both targets and the cap; kinds pick their lines", function()
    withClient({}, { level = 60 }, function()
        local e = { key = "swords", name = "Swords", category = "weapon", rank = 290, max = 300, modifier = 0, learned = true }
        local s = text(SM.Lines(e, "skill"))
        assertTrue(has(s, "Against a Lv 60 target (defense 300)"), s)
        assertTrue(has(s, "Against a Lv 63 boss (defense 315)"), s)
        assertTrue(has(s, "You miss | ~11.0%"), s)
        assertTrue(has(s, "White hits miss, dual wielding"), "a one-hander")
        assertTrue(has(s, "At 300 against the boss | ~miss 9.0% \194\183 glancing at 65% damage"), s)
        e.key, e.name = "twoHandedSwords", "Two-Handed Swords"
        assertFalse(has(text(SM.Lines(e, "skill")), "dual wielding"), "a two-hander")
        e.key, e.name, e.rank = "bows", "Bows", 300
        local bow = text(SM.Lines(e, "skill"))
        assertFalse(has(bow, "Glancing"), "no glancing at range")
        assertFalse(has(bow, "At 300 against the boss"), "at cap, no cap line")
    end)
end)

test("statmeaning: an alt's weapon lines use its level; test mode asks no client reader", function()
    local asked = 0
    withClient({ GetShieldBlock = function() asked = asked + 1 return 40 end }, { level = 60 }, function()
        local e = { key = "maces", name = "Maces", category = "weapon", rank = 100, max = 110, modifier = 0, learned = true }
        assertTrue(has(text(SM.Lines(e, "skill", { level = 22 })), "Against a Lv 25 boss (defense 125)"), "the alt's level")
        assertTrue(has(text(SM.Lines(stat("block", 5), "stat")), "A block stops | 40 damage"), "live")
        NS.ToggleTestMode()
        local ok, err = pcall(function()
            SM.__memo.at = -1
            local before = asked
            local s = text(SM.Lines(stat("block", 5), "stat"))
            assertEqual(asked, before, "no reader in test mode")
            assertTrue(has(s, "The client's own readings show outside test and sim modes."), s)
        end)
        NS.ToggleTestMode()
        if not ok then error(err, 0) end
    end)
end)

test("statmeaning: test mode's avoidance never reads the player's defense; an alt and test mode memo apart (CL-REV)", function()
    local realGet = NS.StatData.Get
    NS.StatData.Get = function(_, key) if key == "defense" then return { value = 999 } end end
    local ok, err = pcall(function()
        withClient({}, { level = 60 }, function()
            assertTrue(has(text(SM.Lines(stat("dodge", 10), "stat")), "Against a +3 boss | ~10.0%"), "live: own defense")
            NS.ToggleTestMode()
            local inner, ierr = pcall(function()
                SM.__memo.at = -1
                local lv = NS.Preview.Character().level
                local s = text(SM.Lines(stat("dodge", 10), "stat"))
                assertTrue(has(s, ("Against a +3 boss | ~%.1f%%"):format(10 - 15 * 0.04)), "the cap, not 999: " .. s)
                -- An alt at the sample's level asks the memo the same entry: it must not get test mode's footer.
                local altText = text(SM.Lines(stat("dodge", 10), "stat", { level = lv }))
                assertTrue(not has(altText, "outside test and sim modes"), altText)
            end)
            NS.ToggleTestMode()
            if not inner then error(ierr, 0) end
        end)
    end)
    NS.StatData.Get = realGet
    if not ok then error(err, 0) end
end)

test("statmeaning: the row tooltip carries the lines; Explain stats and weapon skills switches them, on by default", function()
    local row
    for _, r in ipairs(NS.Schema) do if r.path == "tooltips.row.explain" then row = r end end
    assertTrue(row ~= nil and row.page == "layout" and row.group == NS.L["Character Stats"]
        and row.subgroup == NS.L["Window"], "its row ends Layout > Character Stats > Window")
    assertTrue(NS.GetSetting("tooltips.row.explain"), "on by default")
    local function shown()
        SM.__memo.at = -1
        return has(text(RT.Lines(stat("fireResist", 60), "stat", "row")), "What it means")
    end
    assertTrue(shown(), "on")
    NS.SetByPath("tooltips.row.explain", false)
    local off = shown()
    NS.SetByPath("tooltips.row.explain", true)
    assertFalse(off, "off")
end)

test("statmeaning: every stat the catalog defines has an explanation and a sourced data row", function()
    for _, def in ipairs(NS.STAT_DEFS) do
        local d = NS.StatMeaning_Forever.STATS[def.key]
        assertTrue(d and d.formula ~= "" and #d.sources > 0 and d.checked == NS.StatMeaning_Forever.BUILD, def.key)
        local e = stat(def.key, 10, 100)
        assertTrue(#SM.Lines(e, "stat") > 0, def.key .. " draws")
    end
end)

test("statmeaning: a hover inside the same second answers the memo", function()
    SM.__memo.at = -1
    local e = stat("frostResist", 30)
    local a = SM.Lines(e, "stat")
    assertTrue(SM.Lines(e, "stat") == a, "the same table")
end)

-- ── TS-5 of docs/test-sim/2026-12-14/: a stat row's explanation during a simulation ─────────────────────────────

--- `fn` while the fishing trip runs (the world: the level-22 sample); the session stopped and its panel hidden after.
local function inSession(fn)
    local ok, err = pcall(function()
        assertTrue(NS.Sim:Start({ scenario = NS.SimHost.SCENARIO }), "a session runs")
        M.__fireTimers()
        SM.__memo.at = -1
        fn()
    end)
    if NS.Sim:IsActive() then NS.Sim:Stop("stop") end
    NS.Sim:HidePanel()
    M.__fireTimers()
    if not ok then error(err, 0) end
end

-- red under: M.Context taking the seam's level (the world's 22) for a stat row in a session, and asking no reader
test("statmeaning TS-5: in a session a stat row explains at your real level with your readers; a weapon row at the world's", function()
    local realGet = NS.StatData.Get
    NS.StatData.Get = function(_, key) if key == "defense" then return { value = 300 } end end
    local ok, err = pcall(withClient, { GetShieldBlock = function() return 40 end }, { level = 60 }, function()
        inSession(function()
            assertEqual(NS.Compat.PlayerLevel(), 22, "the world answers level 22")
            local s = text(SM.Lines(stat("defense", 300), "stat"))
            assertTrue(has(s, "No crits from a +3 boss at | 440"), "the player's level 60: " .. s)
            assertTrue(has(s, "Same-level mob | misses 5.0%"), s)
            assertTrue(not has(s, "outside test and sim modes"), "live readings: no footer: " .. s)
            assertTrue(has(text(SM.Lines(stat("block", 5), "stat")), "A block stops | 40 damage"), "the reader answers")
            local dodge = text(SM.Lines(stat("dodge", 10), "stat"))
            assertTrue(has(dodge, "Against a +3 boss | ~9.4%"), "the player's own defense 300, 15 under 315: " .. dodge)
            local guns = { key = "guns", name = "Guns", category = "weapon", rank = 105, max = 110, modifier = 0, learned = true }
            local w = text(SM.Lines(guns, "skill"))
            assertTrue(has(w, "Against a Lv 22 target (defense 110)"), "a weapon row is the world's: " .. w)
            assertTrue(has(w, "outside test and sim modes"), "and says its readings are not live: " .. w)
            local d = text(SM.Lines({ key = "defense", name = "Defense", category = "defense", rank = 100, max = 110,
                modifier = 0, learned = true }, "skill"))
            assertTrue(has(d, "No crits from a +3 boss at | 250"), "the Defense skill row is the world's: " .. d)
        end)
    end)
    NS.StatData.Get = realGet
    if not ok then error(err, 0) end
end)
