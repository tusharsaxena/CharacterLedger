local _, NS = ...
-- defaults/StatMeaning_Forever.lua — what every stat and weapon-skill value does in game (GitHub issue #20):
-- per stat key its formula, where each number comes from and the client build it was checked against, and
-- the constants the calculator (modules/StatMeaning.lua) reads. Data only; read at CALL time.
--
-- Three kinds of source, the owner's bar for issue #20 (2026-12-13): a number comes from an API where the
-- client has one, else from the client's own UI code, else from a published vanilla formula, labeled an
-- estimate (a "~" in the tooltip) with its source here and a probe in docs/forever-probes.md (P15).
--   api       a client function answers it (named in `apis`), read out of combat or refused when secret.
--   client    Blizzard's own WoW Forever UI computes it this way (wow-ui-source, branch forever, build
--             1.60.1 71346: Interface/AddOns/Blizzard_UIPanels_Game/Camelot/PaperDollFrameStats.lua and
--             PaperDollFrameConstants.lua, the lines cited per constant below).
--   estimate  a published vanilla 1.12 formula (WoWWiki "Attack table", "Glancing blow", "Spell power
--             coefficient"; the classic-warrior research wiki, github.com/magey/classic-warrior/wiki), not
--             yet measured on WoW Forever.
--
-- Field meanings (STATS[key]):
--   formula  the formula in words, for the docs and a reviewer (never drawn).
--   sources  the kinds its lines draw on, in the order above.
--   apis     the client functions it reads, feature-detected (clients-§3): an absent one drops its line.
--   checked  the client build the formula was checked against (the source's, never an in-game reading).

NS.StatMeaning_Forever = {}
local D = NS.StatMeaning_Forever

local BUILD = "1.60.1.71346"
D.BUILD = BUILD

D.META = {
    source   = "Blizzard's WoW Forever UI (wow-ui-source forever 1.60.1 71346, Camelot/PaperDollFrameStats.lua) "
        .. "and API docs; vanilla 1.12 formulas (WoWWiki, magey/classic-warrior) for the estimates",
    verified = "wow-ui-source@forever-71346",
    probe    = "docs/forever-probes.md P15",
}

-- The constants, each with its source. `client` ones are the Forever UI's own numbers.
D.C = {
    AP_PER_DPS          = 14,     -- client: ATTACK_POWER_MAGIC_NUMBER (PaperDollFrameStats.lua:10)
    ARMOR_PER_AGILITY   = 2,      -- client: ARMOR_PER_AGILITY (:6)
    BLOCK_PER_STRENGTH  = 20,     -- client: BLOCK_VALUE_PER_STRENGTH (:1), shield classes
    MANA_PER_INTELLECT  = 15,     -- client: MANA_PER_INTELLECT (PaperDollFrameConstants.lua:26)
    STAT_BREAK          = 20,     -- client: INTELLECT_BREAK / STAMINA_BREAK (PaperDollFrameConstants.lua:24-25): the first 20 give 1 each
    SPIRIT_STANDING     = 0.75,   -- client: spiritStandingPenalty (:296), health regen while standing
    SKILL_PER_LEVEL     = 5,      -- client: SKILL_RANKS_PER_SKILL_LEVEL (:9)
    ENEMY_BASE_MISS     = 5.0,    -- client: BASE_ENEMY_MISS_CHANCE (:7), a mob's swing at you
    ENEMY_BASE_CRIT     = 5.0,    -- client: BASE_ENEMY_CRIT_CHANCE (:8)
    PER_DEFENSE_POINT   = 0.04,   -- client: 0.04 per point of skill difference (:65, :71; STAT_PER_DEFENSE)
    CRUSHING_MIN_DIFF   = 15,     -- client: CRUSHING_BLOW_MIN_SKILL_DIFF (:9); chance = diff x 2 - 15
    -- client: the hit tooltip's miss table, target level +0..+3, at your weapon cap (:460-461).
    MELEE_MISS          = { [0] = 5.0, 5.2, 5.4, 9.0 },
    SPELL_MISS          = { [0] = 4.0, 5.0, 6.0, 17.0 },
    -- client: BASE_ENEMY_DODGE_CHANCE (:14-19), a mob's dodge at your weapon cap.
    MOB_DODGE           = { [0] = 5.0, 5.5, 6.0, 6.5 },
    RESIST_FACTOR       = 0.75,   -- client: ExpectedSpellResistance (:234), 0.75 x resist / (5 x caster level)
    RUN_YARDS           = 7,      -- modules/StatData.lua S.RUN_YARDS: 100% run speed in yards per second

    -- estimates (vanilla 1.12, unmeasured on Forever; P15)
    DUAL_WIELD_MISS     = 19,     -- white hits with two weapons miss 19% more often
    SPELL_MISS_FLOOR    = 1,      -- at least 1% of spells always miss
    BOSS_CRIT_SUPPRESS  = 1.2,    -- a +3 boss takes 1.2% crit on top of the skill gap's 0.6% (1.8% at cap)
    MELEE_CRIT_DAMAGE   = 200,    -- a melee or ranged crit deals double damage
    SPELL_CRIT_DAMAGE   = 150,    -- a spell crit deals one and a half times
    SPELL_FULL_CAST     = 3.5,    -- a cast this long or longer gains the whole bonus; shorter, cast / 3.5
    MOB_PARRY_BOSS_STEP = 0.6,    -- parry past a 10-point gap rises 0.6% a point (14% at 300 vs 315)
    MOB_BLOCK_MAX       = 5.0,    -- a mob blocks at most 5%, from the front, with a shield
    GLANCE_BASE         = 10,     -- glancing chance 10% + 2% per point of defense over min(skill, cap)
    GLANCE_PER_POINT    = 2,
    DEATH_DURABILITY    = 10,     -- each death costs 10% durability on every item
    HEALTH_PER_STAMINA  = 10,     -- health per Stamina past the first 20, where UnitHPPerStamina does not answer
}

-- What each stat key explains. A key missing here draws no explanation.
local function def(formula, sources, apis)
    return { formula = formula, sources = sources, apis = apis or {}, checked = BUILD }
end

D.STATS = {
    strength = def("attack power from Strength (API; else Strength x STRENGTH_AP, an estimate); shield block value "
        .. "Strength / 20 (warrior, paladin, shaman)", { "api", "client", "estimate" }, { "GetAttackPowerForStat" }),
    agility = def("crit, attack power and ranged attack power from Agility (API); armor 2 per point; dodge from "
        .. "Agility (API)", { "api", "client" },
        { "GetCritChanceFromStat", "GetAttackPowerForStat", "GetRangedAttackPowerForStat", "GetDodgeChanceFromAttribute" }),
    stamina = def("health min(20, Sta) + (Sta - 20) x UnitHPPerStamina (else x 10, an estimate)",
        { "api", "client", "estimate" }, { "UnitHPPerStamina" }),
    intellect = def("mana min(20, Int) + (Int - 20) x 15 (not warriors or rogues); spell crit from Intellect (API)",
        { "api", "client" }, { "GetSpellCritChanceFromStat" }),
    spirit = def("health and mana regen from Spirit and in all, per 5 s (API; health x 0.75 while standing)",
        { "api", "client" }, { "GetHealthRegenFromSpirit", "GetManaRegenFromSpirit", "GetHealthRegen", "GetManaRegen" }),
    attackPower = def("damage per second AP / 14; per swing x the main hand's speed (API)", { "client", "api" },
        { "UnitAttackSpeed" }),
    rangedAttackPower = def("damage per second RAP / 14; per shot x the ranged weapon's speed (API)",
        { "client", "api" }, { "UnitRangedDamage" }),
    meleeCrit = def("the sheet is against a same-level target; a +3 boss ~1.8% less at cap; crits deal 200%",
        { "estimate" }),
    rangedCrit = def("as melee crit", { "estimate" }),
    meleeHit = def("miss = the client's table (5.0, 5.2, 5.4, 9.0 by level +0..+3) - hit; dual-wield white +19%",
        { "client", "estimate" }, { "IsDualWielding" }),
    rangedHit = def("miss = the client's table (5.0, 5.2, 5.4, 9.0) - hit", { "client" }),
    spellHit = def("miss = the client's table (4, 5, 6, 17) - hit, never under 1%", { "client", "estimate" }),
    spellDamage = def("a cast gains bonus x min(cast, 3.5) / 3.5", { "estimate" }),
    spellHealing = def("a heal gains bonus x min(cast, 3.5) / 3.5", { "estimate" }),
    spellCrit = def("spell crits deal 150%: on average + crit x 0.5 damage", { "estimate" }),
    manaRegen = def("GetManaRegen's two returns x 5: out of casting, and within 5 s of a cast", { "api" },
        { "GetManaRegen", "GetManaRegenFromSpirit" }),
    armor = def("C_PaperDollInfo.GetArmorEffectiveness(armor, attacker level) at your level and +3; without it, "
        .. "armor / (armor + 400 + 85 x level)", { "api", "estimate" }, { "C_PaperDollInfo.GetArmorEffectiveness" }),
    defense = def("a mob's miss 5 - diff x 0.04, crit 5 + diff x 0.04, crushing diff x 2 - 15 from a 15-point gap, "
        .. "diff = 5 x its level - your defense", { "client" }),
    dodge = def("dodge from Agility (API); a +3 boss's skill takes 0.04% a point over your defense", { "api", "estimate" },
        { "GetDodgeChanceFromAttribute" }),
    parry = def("from the front, with a melee weapon; a +3 boss's skill takes 0.04% a point", { "estimate" }),
    block = def("block value (API); from the front, with a shield; a +3 boss's skill takes 0.04% a point",
        { "api", "estimate" }, { "GetShieldBlock" }),
    fireResist = def("average cut 0.75 x resist / (5 x caster level), at your level and +3", { "client" }),
    natureResist = def("as fire", { "client" }),
    frostResist = def("as fire", { "client" }),
    shadowResist = def("as fire", { "client" }),
    arcaneResist = def("as fire", { "client" }),
    speed = def("percent x 7 yards per second", { "api" }),
    runSpeed = def("percent x 7 yards per second", { "api" }),
    swimSpeed = def("percent x 7 yards per second", { "api" }),
    durability = def("at 0% an item breaks and gives nothing; each death costs 10%", { "estimate" }),
}

-- The weapon skill model (the vanilla defense-difference model, an estimate until probed): one entry per
-- weapon kind, keyed by the catalog's skill key (defaults/SkillCatalog_Forever.lua).
D.WEAPON = {
    formula = "diff = target defense (5 x its level) - your skill. Miss 5 + diff x 0.04 up to a 10-point gap, "
        .. "else 6 + diff x 0.2 (the client's 5.0/5.2/5.4/9.0 at cap); dodge 5 + diff x 0.1 (the client's "
        .. "5.0..6.5); parry 5 + diff x 0.1, past 10 points 5 + diff x 0.6; block min(5, 5 + diff x 0.1); glancing "
        .. "10 + 2 x (defense - min(skill, cap)) at (min(0.91, 1.3 - 0.05 diff) + min(0.99, 1.2 - 0.03 diff)) / 2 "
        .. "damage; crit diff x -0.04, a +3 boss 1.2 more",
    sources = { "estimate" }, checked = BUILD,
    ONE_HAND = { axes = true, daggers = true, fistWeapons = true, maces = true, swords = true, unarmed = true },
    RANGED = { bows = true, crossbows = true, guns = true, thrown = true, wands = true },
}

-- The classes whose Strength gives shield block value, and the ones with no mana.
D.SHIELD_CLASSES = { WARRIOR = true, PALADIN = true, SHAMAN = true }
D.NO_MANA = { WARRIOR = true, ROGUE = true }

-- Melee attack power per Strength (vanilla 1.12, an estimate), where GetAttackPowerForStat does not answer;
-- every other class gets 1.
D.STRENGTH_AP = { WARRIOR = 2, PALADIN = 2, SHAMAN = 2, DRUID = 2 }
