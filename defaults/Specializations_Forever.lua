local _, NS = ...
-- defaults/Specializations_Forever.lua — the profession specializations (GitHub issue #12): Engineering's
-- Gnomish and Goblin schools, Leatherworking's Dragonscale, Elemental and Tribal, Blacksmithing's Armorsmith
-- and Weaponsmith and the Weaponsmith's Axe, Hammer and Sword masters. Read by modules/Specs.lua at CALL time
-- (its index is built once, on first use) and checked by tools/seeds/seeds.py (docs/validate-seeds.md).
--
-- Forever adds no other specialization: Tailoring's and Alchemy's (Mooncloth, Shadoweave and Spellfire;
-- Transmutation, Elixir and Potion Master: spells 26797, 26798, 26801, 28672, 28675, 28677) are no SpellName
-- row on wowf 1.60.1.71139, and the client holds no other "<X> Engineer" or "<X> Leatherworking" passive.
--
-- A profession: { [1..n] = spec }, each spec { id, name, short (the Journal's Alts suffix), group (specs of one
-- group exclude each other: "school", or "master" under Blacksmithing), requires (a spec id the spec needs,
-- or nil), minSkill, minLevel (the gate: the quest's requirement), spellID, spell (the passive the client
-- teaches with it: the detection, modules/Specs.lua), spellVerified (the build tag whose SpellName row has
-- that name, or false), unlearnable, unlearnSource, npcs }.
-- An npc: { name, npcID, faction ("Alliance"|"Horde"|"Neutral"), city, subzone|nil, mapName, mapID, x, y,
-- role ("quest": gives the quest that teaches the spec, and trains it; "trainer": trains its recipes only),
-- quest = { questID, quest, faction|nil (the side it is offered to, when the NPC serves both), verified }|nil,
-- verified = false, unverified (why), hold|nil (Forever-only, as defaults/Trainers_Forever.lua's) }.
--
-- Sources, cited as defaults/TrainerProvenance_Forever.lua does:
--   the spells: DB2 SpellName on wowf 1.60.1.71139, docs/seed-research/2026-11-29-forever/raw (a frozen table);
--   the quests: foreverdb@v2026.11.27.57's quest and qx rows (title, minLevel and requiredSkill), read
--     2026-12-14 as evidence only (GPL-3.0: no row is copied, only the values compared, as
--     docs/validate-seeds.md's rules say);
--   the NPCs: their vanilla 1.12 places (recalled), each within 1.0 map-% of that tag's spawn projected onto
--     the shipped UiMap (spw through umaa, seeds.py's spot check). No source has seen them on Forever, so each
--     is unverified until the owner's smoke (docs/smoke-tests.md, SM-SPEC-*).
-- Unlearning: vanilla 1.12 has no way to unlearn a specialization short of unlearning the profession
-- (recalled, not cross-checked on Forever; SM-SPEC-6 asks).

local SPELL_TAG = "wowf@1.60.1.71139"
local QUEST_TAG = "foreverdb@v2026.11.27.57"
local SRC_NPC = "vanilla 1.12 place (recalled); foreverdb@v2026.11.27.57 spawn within 1.0 map-%"
local NOT_SEEN = "not checked by the trainer probe; not yet seen in game"
local FOREVER_ONLY = "Forever-only, from QuestieDB spawn, not yet seen in game"
local UNLEARN = "vanilla 1.12: only by unlearning the profession (recalled, not cross-checked)"

NS.Specializations_Forever = {
    engineering = {
        { id = "gnomish", name = "Gnomish Engineering", short = "Gnomish", group = "school",
          minSkill = 200, minLevel = 30, spellID = 20219, spell = "Gnomish Engineer", spellVerified = SPELL_TAG,
          unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Tinkmaster Overspark", npcID = 7944, faction = "Alliance", city = "Ironforge",
                subzone = "Tinker Town", mapName = "Ironforge", mapID = 1455, x = 69.5, y = 50.4, role = "quest",
                quest = { questID = 3641, quest = "Show Your Work", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              { name = "Oglethorpe Obnoticus", npcID = 7406, faction = "Neutral", city = "Booty Bay",
                mapName = "Stranglethorn Vale", mapID = 1434, x = 28.4, y = 76.4, role = "quest",
                quest = { questID = 3643, quest = "Show Your Work", faction = "Horde", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
        { id = "goblin", name = "Goblin Engineering", short = "Goblin", group = "school",
          minSkill = 200, minLevel = 30, spellID = 20222, spell = "Goblin Engineer", spellVerified = SPELL_TAG,
          unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Nixx Sprocketspring", npcID = 8126, faction = "Neutral", city = "Gadgetzan",
                mapName = "Tanaris", mapID = 1446, x = 52.5, y = 27.3, role = "quest",
                quest = { questID = 3639, quest = "Show Your Work", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              { name = "Vazario Linkgrease", npcID = 8738, faction = "Neutral", city = "Ratchet",
                mapName = "The Barrens", mapID = 1413, x = 62.7, y = 36.3, role = "trainer",
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              -- Melbin Powderfuse, "Master Goblin Engineer" (defaults/Trainers_Forever.lua's Forever-only row,
              -- which keeps his Journeyman reading): the card and the row tooltip name his school.
              { name = "Melbin Powderfuse", npcID = 260562, faction = "Neutral", city = "Riverglades",
                mapName = "Riverglades", mapID = 2548, x = 77.8, y = 50.9, role = "trainer",
                verified = false, unverified = FOREVER_ONLY, hold = FOREVER_ONLY, source = SRC_NPC },
          } },
    },
    leatherworking = {
        { id = "dragonscale", name = "Dragonscale Leatherworking", short = "Dragonscale", group = "school",
          minSkill = 225, minLevel = 40, spellID = 10656, spell = "Dragonscale Leatherworking",
          spellVerified = SPELL_TAG, unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Peter Galen", npcID = 7866, faction = "Alliance", city = "Azshara", mapName = "Azshara",
                mapID = 1447, x = 37.6, y = 65.4, role = "quest",
                quest = { questID = 5141, quest = "Dragonscale Leatherworking", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              { name = "Thorkaf Dragoneye", npcID = 7867, faction = "Horde", city = "Badlands", mapName = "Badlands",
                mapID = 1418, x = 62.7, y = 57.4, role = "quest",
                quest = { questID = 5145, quest = "Dragonscale Leatherworking", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
        { id = "elemental", name = "Elemental Leatherworking", short = "Elemental", group = "school",
          minSkill = 225, minLevel = 40, spellID = 10658, spell = "Elemental Leatherworking",
          spellVerified = SPELL_TAG, unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Sarah Tanner", npcID = 7868, faction = "Alliance", city = "Searing Gorge",
                mapName = "Searing Gorge", mapID = 1427, x = 63.6, y = 76.0, role = "quest",
                quest = { questID = 5144, quest = "Elemental Leatherworking", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              { name = "Brumn Winterhoof", npcID = 7869, faction = "Horde", city = "Arathi Highlands",
                mapName = "Arathi Highlands", mapID = 1417, x = 28.3, y = 45.1, role = "quest",
                quest = { questID = 5146, quest = "Elemental Leatherworking", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
        -- Tribal's quest follows "Master of the Wild Leather" (the quest row's prerequisite).
        { id = "tribal", name = "Tribal Leatherworking", short = "Tribal", group = "school",
          minSkill = 225, minLevel = 40, spellID = 10660, spell = "Tribal Leatherworking",
          spellVerified = SPELL_TAG, unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Caryssia Moonhunter", npcID = 7870, faction = "Alliance", city = "Feralas",
                mapName = "Feralas", mapID = 1444, x = 89.4, y = 46.6, role = "quest",
                quest = { questID = 5143, quest = "Tribal Leatherworking", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              { name = "Se'Jib", npcID = 7871, faction = "Horde", city = "Stranglethorn Vale",
                mapName = "Stranglethorn Vale", mapID = 1434, x = 36.5, y = 34.1, role = "quest",
                quest = { questID = 5148, quest = "Tribal Leatherworking", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
    },
    blacksmithing = {
        { id = "armorsmith", name = "Armorsmith", short = "Armor", group = "school",
          minSkill = 200, minLevel = 40, spellID = 9788, spell = "Armorsmith", spellVerified = SPELL_TAG,
          unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Grumnus Steelshaper", npcID = 5164, faction = "Alliance", city = "Ironforge",
                subzone = "The Great Forge", mapName = "Ironforge", mapID = 1455, x = 50.0, y = 42.8, role = "quest",
                quest = { questID = 5283, quest = "The Art of the Armorsmith", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              { name = "Okothos Ironrager", npcID = 11177, faction = "Horde", city = "Orgrimmar",
                subzone = "Valley of Honor", mapName = "Orgrimmar", mapID = 1454, x = 79.8, y = 24.0, role = "quest",
                quest = { questID = 5301, quest = "The Art of the Armorsmith", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
        { id = "weaponsmith", name = "Weaponsmith", short = "Weapon", group = "school",
          minSkill = 200, minLevel = 40, spellID = 9787, spell = "Weaponsmith", spellVerified = SPELL_TAG,
          unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Ironus Coldsteel", npcID = 11146, faction = "Alliance", city = "Ironforge",
                subzone = "The Great Forge", mapName = "Ironforge", mapID = 1455, x = 50.3, y = 43.5, role = "quest",
                quest = { questID = 5284, quest = "The Way of the Weaponsmith", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
              { name = "Borgosh Corebender", npcID = 11178, faction = "Horde", city = "Orgrimmar",
                subzone = "Valley of Honor", mapName = "Orgrimmar", mapID = 1454, x = 79.4, y = 23.7, role = "quest",
                quest = { questID = 5302, quest = "The Way of the Weaponsmith", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
        -- The Weaponsmith's masters, all three in Everlook, for both factions.
        { id = "axesmith", name = "Master Axesmith", short = "Axe", group = "master", requires = "weaponsmith",
          minSkill = 250, minLevel = 50, spellID = 17041, spell = "Master Axesmith", spellVerified = SPELL_TAG,
          unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Kilram", npcID = 11192, faction = "Neutral", city = "Everlook", mapName = "Winterspring",
                mapID = 1452, x = 61.3, y = 37.1, role = "quest",
                quest = { questID = 5306, quest = "Snakestone of the Shadow Huntress", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
        { id = "hammersmith", name = "Master Hammersmith", short = "Hammer", group = "master", requires = "weaponsmith",
          minSkill = 250, minLevel = 50, spellID = 17040, spell = "Master Hammersmith", spellVerified = SPELL_TAG,
          unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Lilith the Lithe", npcID = 11191, faction = "Neutral", city = "Everlook",
                mapName = "Winterspring", mapID = 1452, x = 61.3, y = 37.1, role = "quest",
                quest = { questID = 5305, quest = "Sweet Serenity", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
        { id = "swordsmith", name = "Master Swordsmith", short = "Sword", group = "master", requires = "weaponsmith",
          minSkill = 250, minLevel = 50, spellID = 17039, spell = "Master Swordsmith", spellVerified = SPELL_TAG,
          unlearnable = false, unlearnSource = UNLEARN,
          npcs = {
              { name = "Seril Scourgebane", npcID = 11193, faction = "Neutral", city = "Everlook",
                mapName = "Winterspring", mapID = 1452, x = 61.3, y = 37.2, role = "quest",
                quest = { questID = 5307, quest = "Corruption", verified = QUEST_TAG },
                verified = false, unverified = NOT_SEEN, source = SRC_NPC },
          } },
    },
}
