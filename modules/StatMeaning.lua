local _, NS = ...
-- modules/StatMeaning.lua — what a stat or weapon-skill value does in game, with this character's numbers
-- (GitHub issue #20): the lines the row tooltip (modules/RowTooltip.lua) appends under its numbers while
-- Explain stats and weapon skills (tooltips.row.explain) is on. The formulas, their sources and the
-- constants are data (defaults/StatMeaning_Forever.lua); this file computes.
--
-- The model functions (Attack, Defense, Resist, Miss, Armor, Glance) are pure, for the headless suite.
-- The readers go through M.Api(name, ...): a client function looked up by name (feature-detected,
-- clients-§3), called under pcall, a secret answer turned away like a missing one (WoW Forever answers
-- some stat reads secret while the code is tainted or in combat), so a line it feeds is left out rather
-- than drawn wrong. In test mode and in a simulation the client's readings belong to the player, not
-- the sample character, so no reader is asked and only the formulas draw; in test mode the weapon crit row reads the
-- sample's own stat model (NS.Preview.Stat, TS-2 of docs/test-sim/2026-12-16/).
--
-- M.Lines(entry, kind[, alt]) -> { { left, right, tone, rightTone, indent?, note? } }, empty when the setting is
--   off or the row has nothing to explain. kind: "stat" or "skill" (a weapon line, or Defense). The first line is
--   the heading ("What it means", "What it gives you" for a primary stat); a muted line with no right is a
--   sub-heading (a target group) or a description; `indent` marks a row under a sub-heading or a rate under its
--   row; `note` a footnote the row tooltip moves to its foot (CL-TIP, option A of the 2026-12-15 tooltip mockup).
-- An estimate's value leads with "~" (U+2248 is not in every font a skin can pick, CL-TIP); a note names what "~"
-- means. A chance is never drawn below 0%.
--
-- Roles (R8-CL2, option A of the owner's round-8 tooltip ruling): a row's label in `body` and its value in `value`;
-- under a group its label `subtle` and its value `body`; a group's sub-heading `info`; a rate `muted` both sides;
-- the heading `heading` one size up (`size` 1, `section`); a note `footer` one size down (`size` -1). An estimate
-- carries `est` (the row tooltip draws its "~" muted) and a trailing qualifier `tail` (drawn muted). Reaching the
-- cap ("At 255, you miss") is `good`.
-- R9-CL1 (the owner's round-9 pick, option B labels and option C numbers): a row's label tints by who acts, `you`
--   (the character) or `them` (the target, the mob), and an indented row by its dimmer `youSub` or `themSub`; a value
--   with a clear good or bad sense takes a step of the five-step heat scale, `heat1` (green) to `heat5` (red), by
--   M.Heat and its band (M.BANDS; the table in docs/tooltip-colors.md). A rate, a description and a value with no
--   good or bad sense keep their R8-CL2 tones.
-- R9-CL2: a summary line (`summary`, `good`: the weapon table's cap sentence, Defense's "No crits from a +3 boss at
--   N defense") sits between two `spacer` lines, which the row tooltip draws as a gap with no rule.
-- M.WeaponTable(entry[, alt]) -> lines: option B's comparison table for a weapon skill (R8-CL2): rows with `cols`
--   { same-level, +3 boss } and `colTones` (each column's tone, R9-CL1), the cap line, then the notes; empty when the
--   setting is off or there is nothing.
-- M.Heat(band, value) -> "heat1".."heat5" | nil; M.HeatSigned(value) -> the signed crit change's step.

NS.StatMeaning = {}
local M = NS.StatMeaning
local L = NS.L
local D = NS.StatMeaning_Forever
local C = D.C

local floor, max, min = math.floor, math.max, math.min
local EST = "~"
local RT_INDENT = "    "   -- a sub-row's indent, as the row tooltip's (NS.RowTooltip.INDENT)

-- ── the readers ───────────────────────────────────────────────────────────────────────────────────

local function isSecret(v) return type(issecretvalue) == "function" and issecretvalue(v) and true or false end

--- A client function by name ("GetShieldBlock", "C_PaperDollInfo.GetArmorEffectiveness"), or nil.
local function lookup(name)
    local ns, fn = name:match("^([%w_]+)%.([%w_]+)$")
    if ns then
        local t = _G[ns]
        return type(t) == "table" and type(t[fn]) == "function" and t[fn] or nil
    end
    local f = _G[name]
    return type(f) == "function" and f or nil
end

--- Call a client reader; nil when it is absent, errors or answers a secret. Answers up to three returns.
function M.Api(name, ...)
    local fn = lookup(name)
    if not fn then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok or isSecret(a) or isSecret(b) or isSecret(c) then return nil end
    return a, b, c
end

local function number(v) return type(v) == "number" and v or nil end

-- ── the model (pure) ──────────────────────────────────────────────────────────────────────────────

local function clamp(v) return max(0, min(100, v)) end

--- The gap a target at `targetLevel` has over a weapon `skill`: its defense (5 x its level) minus the skill.
local function gap(skill, targetLevel) return C.SKILL_PER_LEVEL * targetLevel - skill end

--- A one-weapon special attack's miss chance: 5 + diff x 0.04 up to a 10-point gap, past it 6 + diff x 0.2,
--- which meets the client's own table (5.0, 5.2, 5.4, 9.0) at the cap.
function M.Miss(skill, targetLevel)
    local d = gap(skill, targetLevel)
    if d > 10 then return clamp(C.ENEMY_BASE_MISS + 1 + d * 0.2) end
    return clamp(C.ENEMY_BASE_MISS + d * C.PER_DEFENSE_POINT)
end

--- A white hit that glances: { chance, damage } in percent (vanilla; mobs only).
function M.Glance(skill, level, targetLevel)
    local cap = C.SKILL_PER_LEVEL * level
    local chance = clamp(C.GLANCE_BASE + (C.SKILL_PER_LEVEL * targetLevel - min(skill, cap)) * C.GLANCE_PER_POINT)
    local d = max(0, gap(skill, targetLevel))
    local low = max(0.01, min(0.91, 1.3 - 0.05 * d))
    local high = max(0.2, min(0.99, 1.2 - 0.03 * d))
    return chance, (low + high) / 2 * 100
end

--- The attack table a weapon `skill` meets on a target `offset` levels above a character at `level`.
function M.Attack(skill, level, offset)
    local t = level + offset
    local d = gap(skill, t)
    local parry = d > 10 and C.ENEMY_BASE_MISS + d * C.MOB_PARRY_BOSS_STEP or C.ENEMY_BASE_MISS + d * 0.1
    local glance, glanceDamage = M.Glance(skill, level, t)
    return {
        targetLevel = t, defense = C.SKILL_PER_LEVEL * t,
        miss = M.Miss(skill, t),
        dualWield = clamp(M.Miss(skill, t) + C.DUAL_WIELD_MISS),
        dodge = clamp(C.ENEMY_BASE_MISS + d * 0.1),
        parry = clamp(parry),
        block = clamp(min(C.MOB_BLOCK_MAX, C.ENEMY_BASE_MISS + d * 0.1)),
        glance = glance, glanceDamage = glanceDamage,
        crit = -d * C.PER_DEFENSE_POINT - (offset >= 3 and C.BOSS_CRIT_SUPPRESS or 0),
    }
end

--- What a mob `offset` levels above a character at `level` does against `defense`: the client's own model
--- (PaperDollFrameStats.lua GetEnemyChanceToMiss, GetEnemyCritChance, GetEnemyCrushingBlowChance).
function M.Defense(defense, level, offset)
    local diff = C.SKILL_PER_LEVEL * (level + offset) - defense
    local capped = C.SKILL_PER_LEVEL * (level + offset) - min(defense, C.SKILL_PER_LEVEL * level)
    return {
        missed = clamp(C.ENEMY_BASE_MISS - diff * C.PER_DEFENSE_POINT),
        crit = clamp(C.ENEMY_BASE_CRIT + diff * C.PER_DEFENSE_POINT),
        crushing = capped >= C.CRUSHING_MIN_DIFF and clamp(capped * 2 - 15) or 0,
    }
end

--- The defense that leaves a +3 boss no crit: 5 x (level + 3) + 5 / 0.04 (440 at level 60).
function M.CritImmune(level)
    return C.SKILL_PER_LEVEL * (level + 3) + C.ENEMY_BASE_CRIT / C.PER_DEFENSE_POINT
end

--- The average share a resistance takes off a caster at `casterLevel`'s spells (the client's
--- ExpectedSpellResistance), capped at 75%, in percent.
function M.Resist(resist, casterLevel)
    if casterLevel <= 0 then return 0 end
    return min(C.RESIST_FACTOR, C.RESIST_FACTOR * resist / (C.SKILL_PER_LEVEL * casterLevel)) * 100
end

--- The vanilla armor formula, the fallback where C_PaperDollInfo.GetArmorEffectiveness does not answer.
function M.ArmorFormula(armor, attackerLevel)
    return min(75, max(0, armor / (armor + 400 + 85 * attackerLevel) * 100))
end

--- Physical damage cut by `armor` against an attacker at `attackerLevel`, and whether it is an estimate.
local function armorCut(armor, attackerLevel, live)
    local eff = live and number(M.Api("C_PaperDollInfo.GetArmorEffectiveness", armor, attackerLevel))
    if eff then return eff * 100, false end
    return M.ArmorFormula(armor, attackerLevel), true
end

--- A table's miss chance at a level offset (0..3) less `hit`, and whether the 1% floor applied.
local function missAfter(tbl, offset, hit, floorAt)
    local v = tbl[offset] - hit
    if floorAt and v < floorAt then return floorAt, true end
    return max(0, v), false
end

-- ── R9-CL1: the heat scale (option C) ───────────────────────────────────────────────────────────────

-- A band: `down`, higher is worse (under edge i is heat i), or `up`, higher is better (at or over edge i is heat i);
-- past the last edge, the next step. The owner's two scales are `worse` and `better` (a chance for you is never
-- red); the others are tuned to a stat whose natural range would leave those meaningless (docs/tooltip-colors.md).
M.BANDS = {
    worse      = { dir = "down", 5, 10, 20, 40 },        -- a chance against you: a miss, a dodge, a parry, a glance
    better     = { dir = "up", 15, 12, 8 },              -- a chance for you: your crit chance
    critsYou   = { dir = "down", 0.05, 2, 5.05, 8 },     -- 0% is crit immunity; 5% the base
    missesYou  = { dir = "up", 10, 7.5, 5, 4 },          -- 5% the base at the cap
    glanceDmg  = { dir = "up", 95, 85, 75, 65 },         -- a glancing hit's damage, 95% at the cap on a same-level mob
    critLost   = { dir = "down", 0.05, 1, 3, 5 },
    critGained = { dir = "up", -math.huge },             -- a gain is always green
}

--- The heat step ("heat1" green .. "heat5" red) `value` takes in `band` (a name of M.BANDS, or a band), read at the
--- one decimal it is drawn at; nil for no band or no number.
function M.Heat(band, value)
    local b = type(band) == "string" and M.BANDS[band] or band
    local v = tonumber(value)
    if type(b) ~= "table" or not v then return nil end
    v = floor(v * 10 + 0.5) / 10
    for i, edge in ipairs(b) do
        if (b.dir == "down" and v < edge) or (b.dir == "up" and v >= edge) then return "heat" .. i end
    end
    return "heat" .. (#b + 1)
end

--- The signed crit chance change's step: a gain green, a loss orange, a loss of 3 points or more red.
function M.HeatSigned(value)
    local v = floor((tonumber(value) or 0) * 10 + 0.5) / 10
    if v >= 0 then return "heat1" end
    return v > -3 and "heat4" or "heat5"
end

-- ── the lines ─────────────────────────────────────────────────────────────────────────────────────

local function pct(v) return ("%.1f%%"):format(v) end
local function int(v) return ("%d"):format(floor(v + 0.5)) end
local function plus(v) return ("+%d"):format(floor(v + 0.5)) end
local function signed(v) return ("%+.1f%%"):format(v) end

-- R9-CL1: an indented row's label is its parent's tint, dimmer.
local SUB = { you = "youSub", them = "themSub" }

--- One explanation row: a label tinted by who acts (R9-CL1: `out.who`, the character unless a block says the
--- target) and a value (R8-CL2); under an open group (M.group) indented, the tint's dimmer step and a body value. An
--- estimate's value leads with "~" (`est`). `tail`: a qualifier after the value, drawn muted.
local function add(out, left, right, est, tail)
    local who = out.who or "you"
    local l = { left = left, right = (est and (EST .. right) or right) .. (tail or ""), est = est or nil,
                tail = tail, tone = out.indent and SUB[who] or who, rightTone = out.indent and "body" or "value",
                indent = out.indent or nil }
    out.lines[#out.lines + 1] = l
    if est then out.est = true end
    return l
end

--- Row `l` re-tinted (R9-CL1): its label by `who` ("you" | "them", nil to keep it), its value by heat `band` at `v`.
local function tint(l, who, band, v)
    if who then l.tone = l.indent and SUB[who] or who end
    if band then l.rightTone = M.Heat(band, v) or l.rightTone end
    return l
end

--- A summary line (R9-CL2): one `good` sentence with a spacer above and below it, the gap the owner asked for.
local function summary(out, text)
    local s = out.lines
    s[#s + 1] = { spacer = true }
    s[#s + 1] = { left = text, tone = "good", summary = true }
    s[#s + 1] = { spacer = true }
end

--- A rate under the row before it, on its own indented muted line ("1% crit per | 43.7 Agility").
local function rate(out, left, right)
    out.lines[#out.lines + 1] = { left = left, right = right, tone = "muted", rightTone = "muted", indent = true }
end

--- A sub-heading in the info color ("Lv 51 target · defense 255", R8-CL2); the rows after it indent until the next
--- group or ungroup.
local function group(out, title)
    out.lines[#out.lines + 1] = { left = title, tone = "info" }
    out.indent = true
end

local function ungroup(out) out.indent = nil end

--- A footnote: the row tooltip draws it at its foot, after a divider, in the footer color one size down.
local function note(out, text) out.lines[#out.lines + 1] = { left = text, tone = "footer", size = -1, note = true } end

--- A description that stays where it is (what a stat does, in words).
local function say(out, text) out.lines[#out.lines + 1] = { left = text, tone = "muted" } end

local function api(ctx, name, ...)
    if not ctx.live then return nil end
    return M.Api(name, ...)
end

local STAT = {}

function STAT.strength(out, e, ctx)
    local ap, est = number(api(ctx, "GetAttackPowerForStat", 1, e.value)), false
    if not ap then   -- the client did not answer (test mode, a secret): the vanilla rate, an estimate
        ap, est = e.value * (D.STRENGTH_AP[ctx.class or ""] or 1), true
    end
    if ap > 0 then
        add(out, L["Attack power"], plus(ap), est)
        rate(out, L["As damage per second"], ("%.1f"):format(ap / C.AP_PER_DPS))
    end
    if D.SHIELD_CLASSES[ctx.class or ""] then
        add(out, L["Shield block value"], plus(floor(e.value / C.BLOCK_PER_STRENGTH)))
    end
end

function STAT.agility(out, e, ctx)
    local v = e.value
    local crit = number(api(ctx, "GetCritChanceFromStat", 2, v))
    if crit and crit > 0 then
        add(out, L["Crit chance"], signed(crit * 100))
        rate(out, L["1% crit per"], L["%.1f Agility"]:format(v / (crit * 100)))
    end
    local ap = number(api(ctx, "GetAttackPowerForStat", 2, v))
    if ap and ap > 0 then add(out, L["Attack power"], plus(ap)) end
    local rap = number(api(ctx, "GetRangedAttackPowerForStat", 2, v))
    if rap and rap > 0 then add(out, L["Ranged attack power"], plus(rap)) end
    add(out, L["Armor"], plus(v * C.ARMOR_PER_AGILITY))
    local dodge = number(api(ctx, "GetDodgeChanceFromAttribute"))
    if dodge and dodge > 0 then add(out, L["Dodge"], signed(dodge * 100)) end
end

--- The first 20 points of a stat give 1 each, the rest `per` each (the client's STAMINA_BREAK, INTELLECT_BREAK).
local function broken(v, per) return min(C.STAT_BREAK, v) + (max(C.STAT_BREAK, v) - C.STAT_BREAK) * per end

function STAT.stamina(out, e, ctx)
    local per = number(api(ctx, "UnitHPPerStamina", "player"))
    add(out, L["Health"], plus(broken(e.value, per or C.HEALTH_PER_STAMINA)), not per)
end

function STAT.intellect(out, e, ctx)
    if not D.NO_MANA[ctx.class or ""] then
        add(out, L["Mana"], plus(broken(e.value, C.MANA_PER_INTELLECT)))
    end
    local crit = number(api(ctx, "GetSpellCritChanceFromStat", 4, e.value))
    if crit and crit > 0 then
        add(out, L["Spell crit"], signed(crit * 100))
        rate(out, L["1% spell crit per"], L["%.1f Intellect"]:format(e.value / (crit * 100)))
    elseif #out.lines == 0 then
        say(out, L["Raises your spell crit chance."])
    end
end

local function per5(v) return L["%.1f per 5 s"]:format(v * 5) end

function STAT.spirit(out, _, ctx)
    say(out, D.NO_MANA[ctx.class or ""] and L["Raises your health regeneration out of combat."]
        or L["Raises your health and mana regeneration out of combat."])
    local hp = number(api(ctx, "GetHealthRegenFromSpirit"))
    if hp then add(out, L["Health regen"], per5(hp * C.SPIRIT_STANDING)) end
    local mana = not D.NO_MANA[ctx.class or ""] and number(api(ctx, "GetManaRegenFromSpirit"))
    if mana then add(out, L["Mana regen"], per5(mana)) end
    local hpAll = number(api(ctx, "GetHealthRegen"))
    if hpAll then add(out, L["Health regen in all"], per5(hpAll)) end
    if hp then note(out, L["Health regen from Spirit is shown standing; sitting is faster."]) end
end

local function attackPower(out, e, speed)
    local dps = max(0, e.value) / C.AP_PER_DPS
    add(out, L["Adds to weapon damage"], L["%.1f per second"]:format(dps))
    if speed and speed > 0 then add(out, L["Per hit at %.2f s"]:format(speed), plus(dps * speed)) end
end

function STAT.attackPower(out, e, ctx)
    attackPower(out, e, number(api(ctx, "UnitAttackSpeed", "player")))
end

function STAT.rangedAttackPower(out, e, ctx)
    attackPower(out, e, number(api(ctx, "UnitRangedDamage", "player")))
end

function STAT.meleeCrit(out, e)
    tint(add(out, L["Same-level target"], pct(e.value)), nil, "better", e.value)
    local boss = max(0, e.value - 3 * C.SKILL_PER_LEVEL * C.PER_DEFENSE_POINT - C.BOSS_CRIT_SUPPRESS)
    tint(add(out, L["+3 boss, at weapon cap"], pct(boss), true), nil, "better", boss)
    add(out, L["A crit deals"], ("%d%%"):format(C.MELEE_CRIT_DAMAGE), true)
end
STAT.rangedCrit = STAT.meleeCrit

local function hitLines(out, e, dualWield)
    group(out, L["You miss"])
    local same, boss = (missAfter(C.MELEE_MISS, 0, e.value)), (missAfter(C.MELEE_MISS, 3, e.value))
    tint(add(out, L["Same-level target"], pct(same)), nil, "worse", same)
    tint(add(out, L["+3 boss"], pct(boss)), nil, "worse", boss)
    if dualWield then
        local dw = max(0, C.MELEE_MISS[3] + C.DUAL_WIELD_MISS - e.value)
        tint(add(out, L["+3 boss, white hits dual wielding"], pct(dw), true), nil, "worse", dw)
    end
    ungroup(out)
    note(out, L["At your weapon cap; a lower weapon skill misses more (the weapon's tooltip)."])
end

function STAT.meleeHit(out, e, ctx) hitLines(out, e, api(ctx, "IsDualWielding") == true) end
function STAT.rangedHit(out, e) hitLines(out, e, false) end

function STAT.spellHit(out, e)
    local same, f1 = missAfter(C.SPELL_MISS, 0, e.value, C.SPELL_MISS_FLOOR)
    local boss, f2 = missAfter(C.SPELL_MISS, 3, e.value, C.SPELL_MISS_FLOOR)
    group(out, L["Your spells miss"])
    tint(add(out, L["Same-level target"], pct(same), f1), nil, "worse", same)
    tint(add(out, L["+3 boss"], pct(boss), f2), nil, "worse", boss)
    ungroup(out)
end

local function castLines(out, e, title)
    local v = max(0, e.value)
    group(out, title)
    for _, cast in ipairs({ C.SPELL_FULL_CAST, 2.5, 1.5 }) do
        add(out, L["%.1f s cast"]:format(cast), plus(v * min(cast, C.SPELL_FULL_CAST) / C.SPELL_FULL_CAST), true)
    end
    ungroup(out)
end

function STAT.spellDamage(out, e) castLines(out, e, L["Each cast gains"]) end
function STAT.spellHealing(out, e) castLines(out, e, L["Each heal gains"]) end

function STAT.spellCrit(out, e)
    add(out, L["A spell crit deals"], ("%d%%"):format(C.SPELL_CRIT_DAMAGE), true)
    add(out, L["Average damage added"], signed(e.value * (C.SPELL_CRIT_DAMAGE - 100) / 100), true)
end

function STAT.manaRegen(out, e, ctx)
    add(out, L["Out of casting (5 s after a cast)"], per5(e.value / 5))
    local _, casting = api(ctx, "GetManaRegen")
    if number(casting) then add(out, L["While casting"], per5(casting)) end
    local spirit = number(api(ctx, "GetManaRegenFromSpirit"))
    if spirit then add(out, L["Of it from Spirit"], per5(spirit)) end
end

function STAT.armor(out, e, ctx)
    local armor = tonumber(e.raw)
    if not armor then return end
    local same, e1 = armorCut(armor, ctx.level, ctx.live)
    local boss, e2 = armorCut(armor, ctx.level + 3, ctx.live)
    group(out, L["Physical damage cut"])
    add(out, L["Same-level attacker"], pct(same), e1)
    add(out, L["+3 boss"], pct(boss), e2)
    ungroup(out)
end

--- The defense lines: what a same-level mob and a +3 boss do against `defense` (the client's model). Each row is what
--- the mob does (R9-CL1: the target's tint); the crit-immune defense is the summary line (R9-CL2).
local function defenseLines(out, defense, level)
    out.who = "them"
    for _, o in ipairs({ 0, 3 }) do
        local d = M.Defense(defense, level, o)
        group(out, o == 0 and L["Same-level mob"] or L["+3 boss"])
        tint(add(out, L["Misses you"], pct(d.missed)), nil, "missesYou", d.missed)
        tint(add(out, L["Crits you"], pct(d.crit)), nil, "critsYou", d.crit)
        if d.crushing > 0 then tint(add(out, L["Crushing blows"], pct(d.crushing)), nil, "worse", d.crushing) end
    end
    ungroup(out)
    out.who = nil
    summary(out, L["No crits from a +3 boss at %d defense"]:format(floor(M.CritImmune(level) + 0.5)))
end

function STAT.defense(out, e, ctx) defenseLines(out, e.value, ctx.level) end

--- The player's defense for an avoidance line: the stat model's (the player's own, so only while `live`), else
--- the cap.
local function playerDefense(ctx)
    local d = ctx.live and NS.StatData and NS.StatData.Get and NS.StatData:Get("defense")
    return d and tonumber(d.value) or C.SKILL_PER_LEVEL * ctx.level
end

local function avoidance(out, e, ctx)
    add(out, L["Same-level mob"], pct(e.value))
    local boss = C.SKILL_PER_LEVEL * (ctx.level + 3) - playerDefense(ctx)
    add(out, L["+3 boss"], pct(max(0, e.value - max(0, boss) * C.PER_DEFENSE_POINT)), true)
end

function STAT.dodge(out, e, ctx)
    avoidance(out, e, ctx)
    local agi = number(api(ctx, "GetDodgeChanceFromAttribute"))
    if agi and agi > 0 then add(out, L["Of it from Agility"], signed(agi * 100)) end
end

function STAT.parry(out, e, ctx)
    avoidance(out, e, ctx)
    note(out, L["Only from the front, with a melee weapon."])
end

function STAT.block(out, e, ctx)
    avoidance(out, e, ctx)
    local value = number(api(ctx, "GetShieldBlock"))
    if value and value > 0 then add(out, L["A block stops"], L["%d damage"]:format(floor(value + 0.5))) end
    note(out, L["Only from the front, with a shield."])
end

local function resist(out, e, ctx)
    group(out, L["Average cut"])
    add(out, L["Same-level caster"], ("%d%%"):format(floor(M.Resist(e.value, ctx.level))))
    add(out, L["+3 boss"], ("%d%%"):format(floor(M.Resist(e.value, ctx.level + 3))))
    ungroup(out)
end
STAT.fireResist, STAT.natureResist, STAT.frostResist, STAT.shadowResist, STAT.arcaneResist =
    resist, resist, resist, resist, resist

local function speed(out, e)
    add(out, L["Yards per second"], ("%.1f"):format(e.value / 100 * C.RUN_YARDS))
end
STAT.speed, STAT.runSpeed, STAT.swimSpeed = speed, speed, speed

function STAT.durability(out)
    say(out, L["At 0% an item breaks and gives nothing until repaired."])
    add(out, L["Each death costs every item"], ("%d%%"):format(C.DEATH_DURABILITY), true)
end

-- ── weapon skills ─────────────────────────────────────────────────────────────────────────────────

--- A crit chance against a target: the character's own `crit` plus the target's `delta` (M.Attack's crit), never
--- under 0% (CL-TIP: a skill under the target's defense printed "-0.1%" as a chance).
function M.CritChance(crit, delta) return clamp((tonumber(crit) or 0) + (tonumber(delta) or 0)) end

--- The character's own crit chance for a weapon `key` (its ranged or melee stat): the player's while `live`, the
--- sample's own stat model in test mode (TS-2 of docs/test-sim/2026-12-16/: its crit and its weapon are one
--- character's), none for an alt or in a session (the weapon the world's, the stats the player's).
local function ownCrit(ctx, key)
    local stat = D.WEAPON.RANGED[key] and "rangedCrit" or "meleeCrit"
    local d
    if ctx.live then
        d = NS.StatData and NS.StatData.Get and NS.StatData:Get(stat)
    elseif ctx.preview and not ctx.alt then
        d = NS.Preview.Stat(stat)
    end
    return d and number(d.value) or nil
end

--- The crit row: the chance itself when the character's crit is known, else how much the target takes off (or
--- adds), as a size, never a negative chance.
local function critLine(out, a, crit)
    if crit then
        local v = M.CritChance(crit, a.crit)
        return tint(add(out, L["Your crit chance"], pct(v), true), nil, "better", v)
    end
    if a.crit > 0 then return tint(add(out, L["Crit chance gained"], pct(a.crit), true), nil, "critGained", a.crit) end
    tint(add(out, L["Crit chance lost"], pct(-a.crit), true), nil, "critLost", -a.crit)
end

local function weaponTable(out, key, skill, level, offset, crit)
    local a = M.Attack(skill, level, offset)
    local W = D.WEAPON
    local ranged = W.RANGED[key]
    group(out, offset == 0 and L["Lv %d target \194\183 defense %d"]:format(a.targetLevel, a.defense)
        or L["Lv %d boss \194\183 defense %d"]:format(a.targetLevel, a.defense))
    tint(add(out, L["You miss"], pct(a.miss), true), nil, "worse", a.miss)
    if W.ONE_HAND[key] then
        tint(add(out, L["White hits miss, dual wielding"], pct(a.dualWield), true), nil, "worse", a.dualWield)
    end
    tint(add(out, L["It dodges"], pct(a.dodge), true), "them", "worse", a.dodge)
    if not ranged then
        tint(add(out, L["It parries (from the front)"], pct(a.parry), true), "them", "worse", a.parry)
        local full = L["%s at %d%% damage"]:format(pct(a.glance), floor(a.glanceDamage + 0.5))
        local value = pct(a.glance)
        local tail = full:sub(1, #value) == value and full:sub(#value + 1) or nil
        tint(add(out, L["Glancing white hits"], tail and value or full, true, tail), "them", "worse", a.glance)
    end
    critLine(out, a, crit)
end

local function weaponLines(out, e, ctx)
    local skill = (tonumber(e.rank) or 0) + (tonumber(e.modifier) or 0)
    local crit = ownCrit(ctx, e.key)
    weaponTable(out, e.key, skill, ctx.level, 0, crit)
    weaponTable(out, e.key, skill, ctx.level, 3, crit)
    local cap = C.SKILL_PER_LEVEL * ctx.level
    if skill < cap then   -- under the boss's group: what the cap would make of it
        local a = M.Attack(cap, ctx.level, 3)
        add(out, L["At %d, you miss"]:format(cap), pct(a.miss), true).rightTone = "good"   -- the cap reached (R8-CL2)
        if not D.WEAPON.RANGED[e.key] then
            add(out, L["At %d, glancing hits deal"]:format(cap), ("%d%%"):format(floor(a.glanceDamage + 0.5)), true)
                .rightTone = "good"
        end
    end
    ungroup(out)
    note(out, L["Before hit from gear and talents."])
end

-- ── the entry point ───────────────────────────────────────────────────────────────────────────────

--- Whether Explain stats and weapon skills (tooltips.row.explain) is on; on by default.
function M.On()
    local t = NS.db and NS.db.profile.tooltips
    local row = t and t.row
    return not (row and row.explain == false)
end

-- Whether a `kind` row (not an alt's) is the player's own stat reading in a simulation: explained live.
local function liveStatInSim(alt, kind)
    return not alt and kind == "stat" and NS.Sim and NS.Sim:IsActive() and not NS.Preview.IsOn()
end

-- Whether the displays draw a sample: test mode or a simulation.
local function drawsSample()
    return NS.Preview.IsOn() or (NS.IsSimMode and NS.IsSimMode()) or false
end

--- Whose numbers the lines use: `alt` (another character's level), else the displays' character.
--- `live` says the client's readings are the player's: not in test mode, not in a simulation. In a session a
--- `kind` "stat" row is the player's own reading (the world answers only the speed; the stat readers are globals,
--- modules/StatData.lua), so it is explained live: the player's real level and class through NS.SimSeam:Live, and
--- the client readers (TS-5 of docs/test-sim/2026-12-14/). A weapon or Defense skill row is the world's.
--- `preview` says test mode draws the sample, whose own stat model the weapon table's crit row reads (TS-2 of
--- docs/test-sim/2026-12-16/).
function M.Context(alt, kind)
    if liveStatInSim(alt, kind) then
        local c = NS.SimSeam:Live(NS.Preview.Character)
        return { level = max(1, tonumber(c.level) or 1), class = c.classFile, live = true }
    end
    local c = NS.Preview.Character()
    local sample = drawsSample()
    return { level = max(1, tonumber(alt and alt.level or c.level) or 1), class = not alt and c.classFile or nil,
             live = not (alt or sample), preview = NS.Preview.IsOn() }
end

-- The last answer per entry, kept for one second: a hover redraws the tooltip, the readers stay cheap.
local memo = { at = -1, lines = {} }
M.__memo = memo

local function signature(e, kind, ctx)
    return table.concat({ kind, tostring(e.key), tostring(e.value), tostring(e.raw), tostring(e.rank),
        tostring(e.modifier), ctx.level, tostring(ctx.class), tostring(ctx.live), tostring(ctx.alt ~= nil),
        tostring(ctx.preview) }, "|")
end

--- The explanation's heading: the title color one size up, a section (option B draws it on a band, R8-CL2).
local function heading(text) return { left = text, tone = "heading", size = 1, section = true } end

--- The notes every explanation ends with: what "~" means, and that a sample's readings are formulas only.
local function closingNotes(out, ctx)
    if out.est then note(out, L["~ estimate from a published vanilla formula, not yet measured on WoW Forever."]) end
    if not ctx.live and not ctx.alt then note(out, L["The client's own readings show outside test and sim modes."]) end
end

-- The primary stats: their heading reads "What it gives you".
local PRIMARY = { strength = true, agility = true, stamina = true, intellect = true, spirit = true }

local function build(e, kind, ctx)
    local out = { lines = {} }
    if kind == "stat" then
        local fn = STAT[e.key]
        if not (fn and tonumber(e.value)) then return {} end
        fn(out, e, ctx)
    elseif e.key == "defense" then
        defenseLines(out, (tonumber(e.rank) or 0) + (tonumber(e.modifier) or 0), ctx.level)
    elseif e.category == "weapon" and e.learned ~= false then
        weaponLines(out, e, ctx)
    else
        return {}
    end
    if #out.lines == 0 then return {} end
    table.insert(out.lines, 1, heading(kind == "stat" and PRIMARY[e.key] and L["What it gives you"] or L["What it means"]))
    closingNotes(out, ctx)
    return out.lines
end

--- The explanation lines for a stat or skill entry; empty while the setting is off.
function M.Lines(e, kind, alt)
    if not (e and M.On()) then return {} end
    local ctx = M.Context(alt, kind)
    ctx.alt = alt
    local now = floor(type(GetTime) == "function" and GetTime() or 0)
    if memo.at ~= now then memo.at, memo.lines = now, {} end
    local sig = signature(e, kind, ctx)
    local hit = memo.lines[sig]
    if hit then return hit end
    local lines = build(e, kind, ctx)
    memo.lines[sig] = lines
    return lines
end

-- ── option B: a weapon skill's comparison table (R8-CL2) ─────────────────────────────────────────────

--- A table row: `label` with the same-level and the +3 boss column, its label in `tone` (R9-CL1: `you`, `them`, ...)
--- and each column in its own tone (`t1`, `t2`: a heat step; `value` by default, `t2` as `t1` when not given).
--- `colTone` stays the first column's, for a reader of one tone.
local function cols(out, label, a, b, est, tone, t1, t2)
    t1 = t1 or "value"
    out.lines[#out.lines + 1] = { left = label, cols = { est and (EST .. a) or a, est and (EST .. b) or b },
                                  est = est or nil, tone = tone or "body", colTone = t1, colTones = { t1, t2 or t1 } }
    if est then out.est = true end
end

--- A row whose two values take heat `band` (R9-CL1): `x` and `y` the numbers, `fmt` how each is drawn.
local function heatCols(out, label, x, y, fmt, est, who, band)
    cols(out, label, fmt(x), fmt(y), est, who, M.Heat(band, x), M.Heat(band, y))
end

--- The crit row: the chance against each target when the character's crit is known, else how much each target
--- takes off (or adds), as a size; a signed change only when the two differ in sign. Never a negative chance.
local function critCols(out, x, y, crit)
    if crit then
        return heatCols(out, L["Your crit chance"], M.CritChance(crit, x.crit), M.CritChance(crit, y.crit), pct, true,
            "you", "better")
    end
    if x.crit <= 0 and y.crit <= 0 then
        return heatCols(out, L["Crit chance lost"], -x.crit, -y.crit, pct, true, "you", "critLost")
    end
    if x.crit >= 0 and y.crit >= 0 then
        return heatCols(out, L["Crit chance gained"], x.crit, y.crit, pct, true, "you", "critGained")
    end
    cols(out, L["Crit chance change"], signed(x.crit), signed(y.crit), true, "you", M.HeatSigned(x.crit),
        M.HeatSigned(y.crit))
end

local function comparison(e, ctx)
    local out = { lines = {} }
    local skill = (tonumber(e.rank) or 0) + (tonumber(e.modifier) or 0)
    local W = D.WEAPON
    local ranged = W.RANGED[e.key]
    local x, y = M.Attack(skill, ctx.level, 0), M.Attack(skill, ctx.level, 3)
    cols(out, "", L["Lv %d"]:format(x.targetLevel), L["Lv %d boss"]:format(y.targetLevel), false, "info", "info")
    cols(out, L["target defense"], int(x.defense), int(y.defense), false, "muted", "muted")
    heatCols(out, L["You miss"], x.miss, y.miss, pct, true, "you", "worse")
    if W.ONE_HAND[e.key] then
        heatCols(out, L["White hits miss, dual wielding"], x.dualWield, y.dualWield, pct, true, "you", "worse")
    end
    heatCols(out, L["It dodges"], x.dodge, y.dodge, pct, true, "them", "worse")
    if not ranged then
        heatCols(out, L["It parries (from the front)"], x.parry, y.parry, pct, true, "them", "worse")
        heatCols(out, L["Glancing white hits"], x.glance, y.glance, pct, true, "them", "worse")
        local function whole(v) return ("%d%%"):format(floor(v + 0.5)) end
        heatCols(out, RT_INDENT .. L["their damage"], x.glanceDamage, y.glanceDamage, whole, false, "themSub",
            "glanceDmg")
    end
    critCols(out, x, y, ownCrit(ctx, e.key))
    local cap = C.SKILL_PER_LEVEL * ctx.level
    if skill < cap then   -- what the cap would make of the boss
        local a = M.Attack(cap, ctx.level, 3)
        local text = ranged and L["At %d skill: boss miss %s"]:format(cap, EST .. pct(a.miss))
            or L["At %d skill: boss miss %s, glancing hits deal %s"]:format(cap, EST .. pct(a.miss),
                EST .. ("%d%%"):format(floor(a.glanceDamage + 0.5)))
        summary(out, text)   -- R9-CL2: the green sentence, a gap above and below
        out.est = true
    end
    note(out, L["Before hit from gear and talents."])
    table.insert(out.lines, 1, heading(L["What it means"]))
    closingNotes(out, ctx)
    return out.lines
end

--- Option B's table for a learned weapon skill `e` (R8-CL2); empty while the setting is off or for any other entry.
function M.WeaponTable(e, alt)
    if not (e and M.On() and e.category == "weapon" and e.learned ~= false) then return {} end
    local ctx = M.Context(alt, "skill")
    ctx.alt = alt
    local now = floor(type(GetTime) == "function" and GetTime() or 0)
    if memo.at ~= now then memo.at, memo.lines = now, {} end
    local sig = "table|" .. signature(e, "skill", ctx)
    local hit = memo.lines[sig]
    if hit then return hit end
    local lines = comparison(e, ctx)
    memo.lines[sig] = lines
    return lines
end
