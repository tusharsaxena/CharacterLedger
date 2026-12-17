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
        -- CL-TIP: a primary stat's heading, labels without " from Agility", the rate on its own line
        assertTrue(has(s, "What it gives you"), s)
        assertTrue(has(s, "Crit chance | +7.5%\n1% crit per | 53.0 Agility"), s)
        assertTrue(has(s, "\nAttack power | +400"), s)
        assertTrue(has(s, "Ranged attack power | +800"), s)
        assertTrue(has(s, "Armor | +800"), s)
        assertTrue(has(s, "Dodge | +15.1%"), s)
        assertFalse(has(s, "~"), "every Agility number is the client's")
    end)
end)

-- red under: M.Api comparing, converting or doing arithmetic on a reader's answer before its isSecret check (TS-7
-- of docs/test-sim/2026-12-14/: the kit's secret simulator traps every such operation; a plain number would not)
test("statmeaning: an absent or secret reader drops its line or falls back to a marked estimate, never the secret", function()
    local restore = T.installSecretValue(M)
    local ok, err = pcall(withClient, { UnitHPPerStamina = function() return T.secret(10) end,
        GetAttackPowerForStat = function() return T.secret(800) end, GetCritChanceFromStat = false }, { level = 60 }, function()
        assertTrue(has(text(SM.Lines(stat("stamina", 200), "stat")), "Health | ~+1820"),
            "secret: the vanilla rate, marked an estimate, never the secret")
        local s = text(SM.Lines(stat("agility", 400), "stat"))
        assertFalse(has(s, "Crit chance"), "absent")
        assertFalse(has(s, "\nAttack power"), "secret: the line left out")
        assertTrue(has(s, "Armor | +800"), "the client constant still draws")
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
        assertTrue(has(text(SM.Lines(stat("stamina", 200), "stat")), "Health | +1820"), "20 + 180 x 10")
        local int = text(SM.Lines(stat("intellect", 120), "stat"))
        assertFalse(has(int, "Mana |"), int)
        assertTrue(has(int, "Spell crit | +2.0%\n1% spell crit per | 60.0 Intellect"), int)
        local armor = text(SM.Lines(stat("armor", 50, 5500), "stat"))
        assertTrue(has(armor, "Physical damage cut\nSame-level attacker | 50.0%\n+3 boss | 48.9%"), armor)
        assertFalse(has(armor, "~"), "the API answered, so no estimate")
    end)
end)

test("statmeaning: hit draws the client's miss table less hit; spell miss never under 1% and that is marked", function()
    withClient({ IsDualWielding = function() return true end }, { level = 60 }, function()
        local s = text(SM.Lines(stat("meleeHit", 6), "stat"))
        assertTrue(has(s, "You miss\nSame-level target | 0.0%\n+3 boss | 3.0%"), s)
        assertTrue(has(s, "+3 boss, white hits dual wielding | ~22.0%"), s)
        assertTrue(has(s, "~ estimate"), "the footer names the mark")
        local spell = text(SM.Lines(stat("spellHit", 16.5), "stat"))
        assertTrue(has(spell, "Your spells miss\nSame-level target | ~1.0%\n+3 boss | ~1.0%"), spell)
    end)
end)

test("statmeaning: a weapon skill below cap shows both targets and the cap; kinds pick their lines", function()
    withClient({}, { level = 60 }, function()
        local e = { key = "swords", name = "Swords", category = "weapon", rank = 290, max = 300, modifier = 0, learned = true }
        local s = text(SM.Lines(e, "skill"))
        assertTrue(has(s, "Lv 60 target \194\183 defense 300"), s)
        assertTrue(has(s, "Lv 63 boss \194\183 defense 315"), s)
        assertTrue(has(s, "You miss | ~11.0%"), s)
        assertTrue(has(s, "White hits miss, dual wielding"), "a one-hander")
        assertTrue(has(s, "At 300, you miss | ~9.0%\nAt 300, glancing hits deal | ~65%"), s)
        e.key, e.name = "twoHandedSwords", "Two-Handed Swords"
        assertFalse(has(text(SM.Lines(e, "skill")), "dual wielding"), "a two-hander")
        e.key, e.name, e.rank = "bows", "Bows", 300
        local bow = text(SM.Lines(e, "skill"))
        assertFalse(has(bow, "Glancing"), "no glancing at range")
        assertFalse(has(bow, "At 300,"), "at cap, no cap line")
    end)
end)

test("statmeaning: an alt's weapon lines use its level; test mode asks no client reader", function()
    local asked = 0
    withClient({ GetShieldBlock = function() asked = asked + 1 return 40 end }, { level = 60 }, function()
        local e = { key = "maces", name = "Maces", category = "weapon", rank = 100, max = 110, modifier = 0, learned = true }
        assertTrue(has(text(SM.Lines(e, "skill", { level = 22 })), "Lv 25 boss \194\183 defense 125"), "the alt's level")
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
            assertTrue(has(text(SM.Lines(stat("dodge", 10), "stat")), "+3 boss | ~10.0%"), "live: own defense")
            NS.ToggleTestMode()
            local inner, ierr = pcall(function()
                SM.__memo.at = -1
                local lv = NS.Preview.Character().level
                local s = text(SM.Lines(stat("dodge", 10), "stat"))
                assertTrue(has(s, ("+3 boss | ~%.1f%%"):format(10 - 15 * 0.04)), "the cap, not 999: " .. s)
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
            assertTrue(has(s, "No crits from a +3 boss at 440 defense"), "the player's level 60: " .. s)
            assertTrue(has(s, "Same-level mob\nMisses you | 5.0%"), s)
            assertTrue(not has(s, "outside test and sim modes"), "live readings: no footer: " .. s)
            assertTrue(has(text(SM.Lines(stat("block", 5), "stat")), "A block stops | 40 damage"), "the reader answers")
            local dodge = text(SM.Lines(stat("dodge", 10), "stat"))
            assertTrue(has(dodge, "+3 boss | ~9.4%"), "the player's own defense 300, 15 under 315: " .. dodge)
            local guns = { key = "guns", name = "Guns", category = "weapon", rank = 105, max = 110, modifier = 0, learned = true }
            local w = text(SM.Lines(guns, "skill"))
            assertTrue(has(w, "Lv 22 target \194\183 defense 110"), "a weapon row is the world's: " .. w)
            assertTrue(has(w, "outside test and sim modes"), "and says its readings are not live: " .. w)
            local d = text(SM.Lines({ key = "defense", name = "Defense", category = "defense", rank = 100, max = 110,
                modifier = 0, learned = true }, "skill"))
            assertTrue(has(d, "No crits from a +3 boss at 250 defense"), "the Defense skill row is the world's: " .. d)
        end)
    end)
    NS.StatData.Get = realGet
    if not ok then error(err, 0) end
end)

-- ── CL-TIP: option A of the 2026-12-15 tooltip mockup ──────────────────────────────────────────────

--- The row tooltip's lines as the owner reads them: "left | right", "[bar]" and "----" for a divider.
local function drawn(lines)
    local out = {}
    for _, l in ipairs(lines) do
        if l.bar then out[#out + 1] = "[bar]"
        elseif l.divider then out[#out + 1] = "----"
        elseif l.cols then out[#out + 1] = l.left .. " | " .. l.cols[1] .. " | " .. l.cols[2]
        else out[#out + 1] = l.right and (l.left .. " | " .. l.right) or l.left end
    end
    return table.concat(out, "\n")
end

--- `fn` with the session log answering +3 at 2 per hour and 26 minutes to go, no bonus source, and the stat model
--- answering `crit` for the ranged and melee crit (nil: no reading); every one put back after.
local function withSession(crit, fn)
    local SL, B, SD = NS.SessionLog, NS.Bonuses, NS.StatData
    local gains, rate, eta, breakdown, get = SL.GainsFor, SL.Rate, SL.ETA, B.Breakdown, SD.Get
    SL.GainsFor = function() return 3 end
    SL.Rate = function() return 2 end
    SL.ETA = function() return 26 * 60 end
    B.Breakdown = function() return { total = 0, sources = {} } end
    SD.Get = function(_, key)
        if key == "rangedCrit" or key == "meleeCrit" then return crit and { value = crit } or nil end
    end
    local ok, err = pcall(fn)
    SL.GainsFor, SL.Rate, SL.ETA, B.Breakdown, SD.Get = gains, rate, eta, breakdown, get
    if not ok then error(err, 0) end
end

local BOWS = { key = "bows", name = "Bows", category = "weapon", rank = 253, max = 255, modifier = 0, learned = true }

-- red under: the numbers back on a line of their own, the kind word on the title's right, "Bonuses" as a heading
-- over "Racial / items / buffs | none", the "(2 / h)" or "~26 m at this rate" wording, "Cap at your level" with its
-- "(5 x 51)", a target group's rows not indented under a muted sub-heading, the "At 255 against the boss" row, a
-- note left among the rows, or the click hints on one wrapping line
-- R8-CL2: a skill's tooltip is option B: the weapon's explanation a two-column table (the same-level target, the +3
-- boss), the cap line in one sentence, the notes on one line and the click hints on one line.
test("statmeaning R8-CL2: the owner's Bows tooltip reads as option B lays it out", function()
    withClient({}, { level = 51 }, function()
        withSession(18.5, function()
            assertEqual(drawn(RT.Lines(BOWS, "skill", "row")), table.concat({
                "Bows | 253 / 255", "Weapon skill", "[bar]", "Bonuses | none", "----",
                "This session | +3 \194\183 2 per hour", "To 255 | about 26 min",
                "Your cap (Lv 51) | 255", "Below cap | 2 \194\183 fine", "----",
                "What it means",
                " | Lv 51 | Lv 54 boss",
                "target defense | 255 | 270",
                "You miss | ~5.1% | ~9.4%", "It dodges | ~5.2% | ~6.7%", "Your crit chance | ~18.4% | ~16.6%",
                "At 255 skill: boss miss ~9.0%",
                "----",
                "Before hit from gear and talents. ~ estimate from a published vanilla formula, not yet measured on WoW Forever.",
                "----",
                "Click Skills tab \194\183 Shift-click link in chat \194\183 Right-click menu",
            }, "\n"))
        end)
    end)
end)

-- red under: M.Attack's crit (a change, -0.08 here) drawn as "Your crit chance ~-0.1%"; a crit plus the change
-- left unclamped under 0%
test("statmeaning CL-TIP: a weapon's crit chance is never drawn below 0%", function()
    assertEqual(SM.CritChance(0.05, -1.9), 0, "a tiny crit against a boss clamps at 0")
    assertNear(SM.CritChance(18.5, -0.08), 18.42, 1e-9)
    withClient({}, { level = 51 }, function()
        withSession(0.05, function()
            local s = drawn(RT.Lines(BOWS, "skill", "none"))
            assertTrue(has(s, "Your crit chance | ~0.0% | ~0.0%"), s)
        end)
        withSession(nil, function()   -- no crit reading (as in test mode, a session or an alt): the size lost
            SM.__memo.at = -1
            local s = drawn(RT.Lines(BOWS, "skill", "none"))
            assertTrue(has(s, "Crit chance lost | ~0.1% | ~1.9%"), s)
            assertFalse(has(s, "| ~-") or has(s, "| -"), "no negative value: " .. s)
        end)
    end)
end)

-- red under: the "Scale: vs 30%" line, a scale line under the bar instead of under the name, the estimate note
-- among the rows, or "Against a same-level target" / "Against a +3 boss, at your weapon cap"
test("statmeaning CL-TIP: the owner's Ranged Crit and Agility tooltips read as option A lays them out", function()
    withClient({
        GetCritChanceFromStat = function(_, v) return v / 4370 end,
        GetAttackPowerForStat = function(_, v) return v end,
        GetRangedAttackPowerForStat = function(_, v) return v * 2 end,
        GetDodgeChanceFromAttribute = function() return 0.111 end,
    }, { level = 51 }, function()
        local model = NS.StatData.Build({ rangedCrit = 18.5, agility = 242, strength = 61 }, 51)
        local function entry(key)
            for _, e in ipairs(model.base) do if e.key == key then return e end end
        end
        local hints = "----\nClick | character panel\nShift-click | link in chat\nRight-click | menu"
        assertEqual(drawn(RT.Lines(entry("rangedCrit"), "stat", "row")), table.concat({
            "Ranged Crit | 18.5%", "Bar scale: 30% is full", "[bar]", "----",
            "What it means", "Same-level target | 18.5%", "+3 boss, at weapon cap | ~16.7%", "A crit deals | ~200%",
            "----", "~ estimate from a published vanilla formula, not yet measured on WoW Forever.", hints,
        }, "\n"))
        assertEqual(drawn(RT.Lines(entry("agility"), "stat", "row")), table.concat({
            "Agility | 242", "Bar scale: 242 is full, your highest primary stat", "[bar]", "----",
            "What it gives you", "Crit chance | +5.5%", RT.INDENT .. "1% crit per | 43.7 Agility",
            "Attack power | +242", "Ranged attack power | +484", "Armor | +484", "Dodge | +11.1%", hints,
        }, "\n"))
    end)
end)

-- red under: a bar-scale note that names a number without what it is (the catalog's ref kinds: a number, the
-- group's highest primary stat, the top threshold, the skill cap, the resist cap)
test("statmeaning CL-TIP: the bar-scale note says what a full bar stands for, per reference kind", function()
    local model = NS.StatData.Build({ armor = { 40, 5000 }, defense = 300, fireResist = 30, runSpeed = 100,
        meleeHit = 2 }, 60)
    local by = {}
    for _, g in pairs(model) do for _, e in ipairs(g) do by[e.key] = e end end
    local function scale(key) return RT.ScaleText(by[key], tostring(by[key].display):find("%%") and "%" or "") end
    assertEqual(scale("armor"), "Bar scale: 75% is full, the top threshold")
    assertEqual(scale("meleeHit"), "Bar scale: 9% is full, the top threshold")
    assertEqual(scale("defense"), "Bar scale: 300 is full, the skill cap at your level")
    assertEqual(scale("fireResist"), "Bar scale: 315 is full, the resist cap at your level")
    assertEqual(scale("runSpeed"), "Bar scale: 200% is full")
    assertEqual(RT.ScaleText({ key = "strength", ref = 0 }, ""), nil, "no reference, no note")
end)

-- red under: an unlearned row's hints with a Shift-click line (a trainer row links nothing), or a hint drawn as a
-- single line (AddLine wraps it mid-word; a double line never wraps)
-- R8-CL2: a skill's (option B) hints are one line; a stat's (option A) one double line each, the key left.
test("statmeaning R8-CL2: a skill's click hints are one line, a trainer row's with no Shift-click", function()
    local e = { key = "fistWeapons", name = "Fist Weapons", category = "weapon", rank = 0, max = 0, learned = false }
    local lines, hint = RT.Lines(e, "skill", "row"), {}
    for _, l in ipairs(lines) do
        if l.divider then hint = {} else hint[#hint + 1] = l end
    end
    assertEqual(lines[1].left, "Fist Weapons")
    assertEqual(lines[2].left, "Weapon skill")
    assertEqual(#hint, 1, "one line")
    assertEqual(hint[1].left, "Click trainers and waypoint \194\183 Right-click menu")
    assertEqual(#hint[1].hints, 2, "Click and Right-click, each a key and its action")
    assertEqual(hint[1].hints[1][1], "Click")
    local hitStat = { key = "hit", label = "Hit", value = 2, display = "2.0%", markers = {} }
    local sl, sh = RT.Lines(hitStat, "stat", "row"), {}
    for _, l in ipairs(sl) do if l.divider then sh = {} else sh[#sh + 1] = l end end
    assertEqual(sh[1].left .. " | " .. sh[1].right, "Click | character panel", "a stat's: a double line each")
end)

-- red under: statLines dropping `alt` (an alt's stat explained with the player's class and client readers)
test("statmeaning CL-TIP: an alt's stat explains at its level, asking none of the player's readers", function()
    local asked = 0
    withClient({ GetAttackPowerForStat = function() asked = asked + 1 return 999 end }, { level = 60 }, function()
        local s = drawn(RT.Lines(stat("strength", 61), "stat", "none", { level = 22 }))
        assertEqual(asked, 0, "no reader for an alt")
        assertTrue(has(s, "Attack power | ~+61"), s)
        assertFalse(has(s, "outside test and sim modes"), "an alt's note is not test mode's: " .. s)
    end)
end)

-- ── R8-CL2: the owner's round-8 tooltip ruling (option A roles everywhere, option B for a skill) ───────────────

--- The first line of `lines` whose left text is `left` (after any indent).
local function lineOf(lines, left)
    for _, l in ipairs(lines) do
        if l.left and (l.left == left or l.left == RT.INDENT .. left) then return l end
    end
    return nil
end

-- The R8-CL2 roles test's parts: Agility's lines (`agi`), Armor's (`armor`) and a weapon skill's.
local function assertAgilityRoles(agi)
    assertTrue(agi[1].tone == "title" and agi[1].rightTone == "value" and agi[1].size == 2, "the name: title, value, +2")
    assertTrue(agi[2].tone == "muted" and agi[2].size == -1, "the bar-scale line: muted, one down")
    local h = lineOf(agi, "What it gives you")
    assertTrue(h.tone == "heading" and h.size == 1 and h.section, "the heading: the title color, one up")
    local crit = lineOf(agi, "Crit chance")
    assertTrue(crit.tone == "you" and crit.rightTone == "value", "a row: the you tint (R9-CL1), value value")
    local per = lineOf(agi, "1% crit per")
    assertTrue(per.tone == "muted" and per.rightTone == "muted", "a rate: muted both sides")
    local click = lineOf(agi, "Click")
    assertTrue(click.tone == "emphasis" and click.rightTone == "muted" and click.size == -1, "a hint: key emphasis, one down")
end

local function assertArmorRoles(armor)
    assertEqual(lineOf(armor, "Physical damage cut").tone, "info", "a group's sub-heading: the info color")
    local same = lineOf(armor, "Same-level attacker")
    assertTrue(same.tone == "youSub" and same.rightTone == "body" and same.est,
        "an indented row: the dimmer you tint (R9-CL1), body, its ~")
    local note = lineOf(armor, "~ estimate from a published vanilla formula, not yet measured on WoW Forever.")
    assertTrue(note.tone == "footer" and note.size == -1, "a note: the footer color, one down")
end

local function assertMacesRoles()
    local maces = SM.Lines({ key = "maces", name = "Maces", category = "weapon", rank = 240, max = 255, modifier = 0,
        learned = true }, "skill")
    local at = lineOf(maces, "At 255, you miss")
    assertEqual(at.rightTone, "good", "reaching the cap: good")
    local glance = lineOf(maces, "Glancing white hits")
    assertTrue(glance.tail and glance.right:sub(-#glance.tail) == glance.tail and glance.tail:find("damage", 1, true),
        "the glancing row's qualifier, drawn muted: " .. tostring(glance.right))
end

-- red under: a role reading another token (the name not the title color, a group's sub-heading muted, a note in the
-- body color), a line off its size step, or the hints' keys not in the emphasis color
test("statmeaning R8-CL2: option A's roles, each line kind in its token and size", function()
    local TN = RT.TONES
    assertEqual(TN.title, "gtip.title") assertEqual(TN.value, "gtip.value") assertEqual(TN.body, "gtip.body")
    assertEqual(TN.heading, "gtip.title") assertEqual(TN.info, "sem.info") assertEqual(TN.subtle, "gtip.subtle")
    assertEqual(TN.muted, "gtip.muted") assertEqual(TN.footer, "gtip.footer") assertEqual(TN.emphasis, "gtip.emphasis")
    assertEqual(TN.good, "cl.heat1")   -- R9-CL1: the meaning colors on the heat scale
    withClient({ GetCritChanceFromStat = function(_, v) return v / 4370 end }, { level = 51 }, function()
        local model = NS.StatData.Build({ agility = 242, armor = { 40, 5000 } }, 51)
        local by = {}
        for _, g in pairs(model) do for _, e in ipairs(g) do by[e.key] = e end end
        assertAgilityRoles(RT.Lines(by.agility, "stat", "row"))
        assertArmorRoles(RT.Lines(by.armor, "stat", "none"))
        assertMacesRoles()
    end)
end)

local DAGGERS = { key = "daggers", name = "Daggers", category = "weapon", rank = 50, max = 75, modifier = 0, learned = true }

-- red under: option B's table missing a row or a column, the columns swapped, the boss's not +3, the cap line not one
-- good sentence, or the notes left in the table
test("statmeaning R8-CL2: a weapon skill's option B table, the owner's Daggers at level 15", function()
    withClient({}, { level = 15 }, function()
        withSession(nil, function()
            local lines = SM.WeaponTable(DAGGERS)
            local x, y = SM.Attack(50, 15, 0), SM.Attack(50, 15, 3)
            local function p(v) return ("~%.1f%%"):format(v) end
            assertTrue(lines[1].left == "What it means" and lines[1].section, "the heading")
            local function row(i, left, a, b, tone, colTone)
                local l = lines[i]
                assertTrue(l and l.cols, "row " .. i .. " has two columns")
                assertEqual(l.left, left, "row " .. i)
                assertEqual(l.cols[1], a, left .. ": the same-level column")
                assertEqual(l.cols[2], b, left .. ": the +3 boss column")
                if tone then assertEqual(l.tone, tone, left .. "'s tone") end
                if colTone then assertEqual(l.colTone, colTone, left .. "'s value tone") end
            end
            row(2, "", "Lv 15", "Lv 18 boss", "info", "info")
            row(3, "target defense", "75", "90", "muted", "muted")
            row(4, "You miss", p(x.miss), p(y.miss), "you", SM.Heat("worse", x.miss))
            row(5, "White hits miss, dual wielding", p(x.dualWield), p(y.dualWield))
            row(6, "It dodges", p(x.dodge), p(y.dodge))
            row(7, "It parries (from the front)", p(x.parry), p(y.parry))
            row(8, "Glancing white hits", p(x.glance), p(y.glance))
            row(9, RT.INDENT .. "their damage", ("%d%%"):format(math.floor(x.glanceDamage + 0.5)),
                ("%d%%"):format(math.floor(y.glanceDamage + 0.5)), "themSub")
            row(10, "Crit chance lost", p(-x.crit), p(-y.crit))
            local cap = SM.Attack(75, 15, 3)
            -- R9-CL2: the cap sentence between two spacers
            assertTrue(lines[11].spacer and lines[13].spacer, "a spacer above and below the cap line")
            assertEqual(lines[12].left, ("At 75 skill: boss miss ~%.1f%%, glancing hits deal ~%d%%"):format(cap.miss,
                math.floor(cap.glanceDamage + 0.5)))
            assertEqual(lines[12].tone, "good", "the cap line: good")
            assertTrue(lines[14].note and lines[14].left == "Before hit from gear and talents.", "then the notes")
            local s = drawn(RT.Lines(DAGGERS, "skill", "row"))
            assertTrue(has(s, "What it means\n | Lv 15 | Lv 18 boss\ntarget defense | 75 | 90"), s)
            assertTrue(has(s, "Before hit from gear and talents. ~ estimate"), "the notes on one line: " .. s)
            assertTrue(has(s, "Click Skills tab \194\183 Shift-click link in chat \194\183 Right-click menu"), s)
        end)
    end)
end)

-- red under: a stat's tooltip taking option B (its explanation as a table, its hints on one line)
test("statmeaning R8-CL2: only a skill's tooltip is option B; a stat's keeps option A", function()
    local lines = RT.Lines(stat("armor", 40, 5000), "stat", "row")
    for _, l in ipairs(lines) do assertTrue(not l.cols and not l.hints, tostring(l.left)) end
    assertTrue(lines.styleB == nil, "no band")
    assertTrue(RT.Lines(DAGGERS, "skill", "row").styleB, "a skill's: option B")
end)

-- red under: a tree row's tooltip with no click hints, a header's naming a link, or a leaf's naming a click
test("statmeaning R8-CL2: a tree row's click hints, after a divider: a header folds, a leaf links and has a menu", function()
    local CD, RD = NS.CurrencyData, NS.RepData
    local function hints(lines)
        local out = {}
        for _, l in ipairs(lines) do if l.divider then out = {} else out[#out + 1] = l end end
        local t = {}
        for i, l in ipairs(out) do
            assertTrue(l.tone == "emphasis" and l.rightTone == "muted" and l.size == -1, "option A's hint roles")
            t[i] = l.left .. " | " .. l.right
        end
        return table.concat(t, "; ")
    end
    assertEqual(hints(RT.Lines({ key = "h", name = "Dungeon", header = true }, CD.KIND, "row")),
        "Click | collapse or expand")
    assertEqual(hints(RT.Lines({ key = "c", name = "Honor", quantity = 5 }, CD.KIND, "row")),
        "Shift-click | link in chat; Right-click | menu")
    assertEqual(hints(RT.Lines({ key = "r", name = "Stormwind", hasBar = true, standing = "Honored", value = 1,
        max = 2 }, RD.KIND, "icon")), "Shift-click | link in chat; Right-click | menu")
    local quiet = RT.Lines({ key = "c", name = "Honor", quantity = 5 }, CD.KIND, "none")
    for _, l in ipairs(quiet) do assertTrue(not l.divider, "no hints where nothing opens (the LDB tooltip)") end
    local title = quiet[1]
    assertTrue(title.tone == "title" and title.size == 2, "a tree row's name: the title color, two up")
    assertTrue(quiet[2].tone == "you" and quiet[2].rightTone == "value", "Amount: the you tint (R9-CL1), value")
end)

-- ── R9-CL2: the summary line's gap ──────────────────────────────────────────────────────────────────────────────

-- red under: Defense's crit-immune defense a plain row, or with no gap around it
test("statmeaning R9-CL2: Defense's crit-immune defense is the green summary, a spacer above and below", function()
    withClient({}, { level = 60 }, function()
        local lines = SM.Lines({ key = "defense", name = "Defense", category = "other", rank = 300, max = 300,
            modifier = 0, learned = true }, "skill")
        local at
        for i, l in ipairs(lines) do if l.summary then at = i end end
        assertTrue(at and lines[at].left == "No crits from a +3 boss at 440 defense" and lines[at].tone == "good",
            "the crit-immune defense: the green summary")
        assertTrue(lines[at - 1].spacer and lines[at + 1].spacer, "a spacer above and below it")
    end)
end)

-- ── R9-CL1: the owner's round-9 colors (option B labels, option C numbers) ──────────────────────────────────

-- red under: a band edge off the docs/tooltip-colors.md table, or the signed change not green for a gain
test("statmeaning R9-CL1: the heat bands, as docs/tooltip-colors.md tables them", function()
    local H = SM.Heat
    assertEqual(H("worse", 4.9), "heat1") assertEqual(H("worse", 5), "heat2") assertEqual(H("worse", 9.9), "heat2")
    assertEqual(H("worse", 10), "heat3") assertEqual(H("worse", 19.9), "heat3") assertEqual(H("worse", 20), "heat4")
    assertEqual(H("worse", 39.9), "heat4") assertEqual(H("worse", 40), "heat5")
    assertEqual(H("worse", 4.96), "heat2", "read at the one decimal drawn: 5.0%")
    assertEqual(H("better", 15), "heat1") assertEqual(H("better", 12), "heat2") assertEqual(H("better", 8), "heat3")
    assertEqual(H("better", 7.9), "heat4") assertEqual(H("better", 0), "heat4", "a chance for you is never red")
    assertEqual(H("critsYou", 0), "heat1") assertEqual(H("critsYou", 1.9), "heat2") assertEqual(H("critsYou", 5), "heat3")
    assertEqual(H("critsYou", 5.6), "heat4") assertEqual(H("critsYou", 8), "heat5")
    assertEqual(H("missesYou", 10.6), "heat1") assertEqual(H("missesYou", 5), "heat3") assertEqual(H("missesYou", 4.4), "heat4")
    assertEqual(H("missesYou", 3.9), "heat5")
    assertEqual(H("glanceDmg", 95), "heat1") assertEqual(H("glanceDmg", 85), "heat2") assertEqual(H("glanceDmg", 75), "heat3")
    assertEqual(H("glanceDmg", 65), "heat4") assertEqual(H("glanceDmg", 64), "heat5")
    assertEqual(H("critLost", 0), "heat1") assertEqual(H("critLost", 0.6), "heat2") assertEqual(H("critLost", 2.4), "heat3")
    assertEqual(H("critLost", 4), "heat4") assertEqual(H("critLost", 5), "heat5")
    assertEqual(H("critGained", 0), "heat1") assertEqual(H("critGained", 3), "heat1")
    assertEqual(SM.HeatSigned(0.4), "heat1") assertEqual(SM.HeatSigned(-0.4), "heat4") assertEqual(SM.HeatSigned(-3), "heat5")
    assertEqual(H(nil, 3), nil, "no band, no step") assertEqual(H("worse", "x"), nil, "no number, no step")
end)

-- red under: a label not tinted by who acts, the two columns sharing one tone, "their damage" muted, or the cap line
-- with no gap around it
test("statmeaning R9-CL1: the owner's Daggers table, each label by who acts and each column by its heat", function()
    withClient({}, { level = 15 }, function()
        withSession(nil, function()
            local lines = SM.WeaponTable(DAGGERS)
            local x, y = SM.Attack(50, 15, 0), SM.Attack(50, 15, 3)
            local function row(i, left, tone, band, a, b)
                local l = lines[i]
                assertEqual(l.left, left, "row " .. i)
                assertEqual(l.tone, tone, left .. "'s label")
                assertEqual(l.colTones[1], band and SM.Heat(band, a) or tone, left .. ": the same-level column")
                assertEqual(l.colTones[2], band and SM.Heat(band, b) or tone, left .. ": the boss column")
            end
            row(2, "", "info")
            row(3, "target defense", "muted")
            row(4, "You miss", "you", "worse", x.miss, y.miss)
            row(5, "White hits miss, dual wielding", "you", "worse", x.dualWield, y.dualWield)
            row(6, "It dodges", "them", "worse", x.dodge, y.dodge)
            row(7, "It parries (from the front)", "them", "worse", x.parry, y.parry)
            row(8, "Glancing white hits", "them", "worse", x.glance, y.glance)
            row(9, RT.INDENT .. "their damage", "themSub", "glanceDmg", x.glanceDamage, y.glanceDamage)
            row(10, "Crit chance lost", "you", "critLost", -x.crit, -y.crit)
            assertTrue(lines[11].spacer and lines[12].summary and lines[12].tone == "good" and lines[13].spacer,
                "the cap sentence, green, a spacer above and below (R9-CL2)")
            -- the row tooltip carries the tones and the spacers through
            local drawnLines = RT.Lines(DAGGERS, "skill", "row")
            local seen, spacers = nil, 0
            for _, l in ipairs(drawnLines) do
                if l.left == "It dodges" then seen = l end
                if l.spacer then spacers = spacers + 1 end
            end
            assertTrue(seen and seen.colTones and seen.tone == "them", "the table row's tones reach the row tooltip")
            assertEqual(spacers, 2, "the two spacers reach the row tooltip")
            local cap = RT.Lines(DAGGERS, "skill", "row")
            local function find(left) for _, l in ipairs(cap) do if l.left and l.left:find(left, 1, true) == 1 then return l end end end
            assertEqual(find("Your cap").tone, "you", "Your cap: the you tint")
            local below = find("Below cap")
            assertTrue(below.tone == "you" and below.rightTone == "bad", "Below cap 25: you, far below (the heat's red)")
        end)
    end)
end)

-- red under: Defense's rows in the body color, or its numbers with no heat
test("statmeaning R9-CL1: Defense, the mob's rows in the target tint and its numbers on the heat scale", function()
    withClient({}, { level = 60 }, function()
        local lines = SM.Lines({ key = "defense", name = "Defense", category = "other", rank = 300, max = 300,
            modifier = 0, learned = true }, "skill")
        local same, boss = SM.Defense(300, 60, 0), SM.Defense(300, 60, 3)
        local rows, groups = {}, {}
        for _, l in ipairs(lines) do
            if l.indent then rows[#rows + 1] = l elseif l.tone == "info" then groups[#groups + 1] = l.left end
        end
        assertEqual(table.concat(groups, ", "), "Same-level mob, +3 boss", "the group headings stay info")
        for _, l in ipairs(rows) do assertEqual(l.tone, "themSub", l.left .. ": what the mob does, indented") end
        assertEqual(rows[1].rightTone, SM.Heat("missesYou", same.missed)) assertEqual(rows[1].rightTone, "heat3")
        assertEqual(rows[2].rightTone, SM.Heat("critsYou", same.crit)) assertEqual(rows[2].rightTone, "heat3")
        assertEqual(rows[3].rightTone, "heat4", "+3 boss misses you 4.4%")
        assertEqual(rows[4].rightTone, "heat4", "+3 boss crits you 5.6%")
        assertEqual(rows[5].left, "Crushing blows") assertEqual(rows[5].rightTone, SM.Heat("worse", boss.crushing))
    end)
end)

-- red under: a stat's rows not in the you tint, or a miss and a crit row with no heat
test("statmeaning R9-CL1: a stat's explanation, your rows in the you tint and its chances on the heat scale", function()
    withClient({}, { level = 60 }, function()
        local hit = SM.Lines(stat("meleeHit", 3), "stat")
        local function find(lines, left)
            for _, l in ipairs(lines) do if l.left == left then return l end end
        end
        assertEqual(find(hit, "You miss").tone, "info", "the group heading stays info")
        local same, boss = find(hit, "Same-level target"), find(hit, "+3 boss")
        assertTrue(same.tone == "youSub" and same.rightTone == "heat1", "5% - 3: 2.0%, green")
        assertTrue(boss.tone == "youSub" and boss.rightTone == "heat2", "9% - 3: 6.0%, lime")
        local crit = SM.Lines(stat("meleeCrit", 13), "stat")
        local c1 = find(crit, "Same-level target")
        assertTrue(c1.tone == "you" and c1.rightTone == "heat2", "a 13% crit: lime")
        assertEqual(find(crit, "A crit deals").rightTone, "value", "no good or bad: the value color")
        local armor = SM.Lines(stat("armor", 40, 5000), "stat")
        local a = find(armor, "Same-level attacker")
        assertTrue(a.tone == "youSub" and a.rightTone == "body", "the armor cut: no heat (it depends on the class)")
    end)
end)

-- red under: a tone with no CL token, a token default off the owner's pick, or High Contrast's dim sub tint
test("statmeaning R9-CL1: the tones read CL skin tokens at the owner's colors", function()
    local TN, OWN = RT.TONES, NS.SKIN_OWNER_TOKENS
    local want = { you = "bfe3ff", youSub = "9cc4e0", them = "ffc79a", themSub = "d9b08c", heat1 = "59cc73",
                   heat2 = "b5e06a", heat3 = "ffd24d", heat4 = "ff8000", heat5 = "ff5454" }
    for tone, hex in pairs(want) do
        local token = TN[tone]
        assertTrue(type(token) == "string" and token:sub(1, 3) == "cl." and OWN[token], tone .. ": a CL token")
        local d = OWN[token].default
        assertEqual(("%02x%02x%02x"):format(math.floor(d[1] * 255 + 0.5), math.floor(d[2] * 255 + 0.5),
            math.floor(d[3] * 255 + 0.5)), hex, tone .. "'s default")
    end
    assertEqual(TN.good, TN.heat1) assertEqual(TN.warn, TN.heat4) assertEqual(TN.bad, TN.heat5)
    for sub, full in pairs({ ["cl.labelYouSub"] = "cl.labelYou", ["cl.labelThemSub"] = "cl.labelThem" }) do
        for i = 1, 4 do assertEqual(OWN[sub].skins.contrast[i], OWN[full].default[i], sub .. ": High Contrast draws no dim tint") end
    end
end)
