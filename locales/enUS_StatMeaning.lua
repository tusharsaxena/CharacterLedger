local _, NS = ...
-- locales/enUS_StatMeaning.lua — the stat and weapon-skill explanations' strings (GitHub issue #20): the row
-- tooltip's lines (modules/StatMeaning.lua) and their switch on Layout > Character Stats (settings/Layout.lua).
-- A topic file of NS.L, which locales/enUS.lua creates; the key IS the English string (localization).
local L = NS.L

-- The switch (settings/Layout.lua, Character Stats > Window).
L["Explain stats and weapon skills"] = true
L["Under a stat's or weapon skill's numbers in its tooltip: what the value does in game, with this character's numbers (attack power from Agility, the chance to miss a boss, the damage armor cuts). A value marked ~ is an estimate from a published formula."] = true

-- The tooltip lines (modules/StatMeaning.lua), as option A of the 2026-12-15 tooltip mockup words them (CL-TIP).
L["Attack power"] = true
L["As damage per second"] = true
L["Shield block value"] = true
L["Crit chance"] = true
L["1% crit per"] = true
L["%.1f Agility"] = true
L["Ranged attack power"] = true
L["Health"] = true
L["Mana"] = true
L["Spell crit"] = true
L["1% spell crit per"] = true
L["%.1f Intellect"] = true
L["Raises your spell crit chance."] = true
L["%.1f per 5 s"] = true
L["Raises your health regeneration out of combat."] = true
L["Raises your health and mana regeneration out of combat."] = true
L["Health regen"] = true
L["Mana regen"] = true
L["Health regen in all"] = true
L["Health regen from Spirit is shown standing; sitting is faster."] = true
L["Adds to weapon damage"] = true
L["%.1f per second"] = true
L["Per hit at %.2f s"] = true
L["Same-level target"] = true
L["+3 boss, at weapon cap"] = true
L["A crit deals"] = true
L["You miss"] = true
L["+3 boss"] = true
L["+3 boss, white hits dual wielding"] = true
L["At your weapon cap; a lower weapon skill misses more (the weapon's tooltip)."] = true
L["Your spells miss"] = true
L["%.1f s cast"] = true
L["Each cast gains"] = true
L["Each heal gains"] = true
L["A spell crit deals"] = true
L["Average damage added"] = true
L["Out of casting (5 s after a cast)"] = true
L["While casting"] = true
L["Of it from Spirit"] = true
L["Physical damage cut"] = true
L["Same-level attacker"] = true
L["Same-level mob"] = true
L["Misses you"] = true
L["Crits you"] = true
L["Crushing blows"] = true
L["No crits from a +3 boss at %d defense"] = true
L["Of it from Agility"] = true
L["Only from the front, with a melee weapon."] = true
L["A block stops"] = true
L["%d damage"] = true
L["Only from the front, with a shield."] = true
L["Average cut"] = true
L["Same-level caster"] = true
L["Yards per second"] = true
L["At 0% an item breaks and gives nothing until repaired."] = true
L["Each death costs every item"] = true
L["Your crit chance"] = true
L["Crit chance gained"] = true
L["Crit chance lost"] = true
L["Lv %d target \194\183 defense %d"] = true
L["Lv %d boss \194\183 defense %d"] = true
L["White hits miss, dual wielding"] = true
L["It dodges"] = true
L["It parries (from the front)"] = true
L["Glancing white hits"] = true
L["%s at %d%% damage"] = true
L["At %d, you miss"] = true
L["At %d, glancing hits deal"] = true
L["Before hit from gear and talents."] = true
L["What it gives you"] = true
L["What it means"] = true
L["~ estimate from a published vanilla formula, not yet measured on WoW Forever."] = true
L["The client's own readings show outside test and sim modes."] = true
-- R8-CL2 (owner feedback round 8): option B's comparison table for a weapon skill (NS.StatMeaning.WeaponTable).
L["Lv %d boss"] = true
L["target defense"] = true
L["their damage"] = true
L["Crit chance change"] = true
L["At %d skill: boss miss %s, glancing hits deal %s"] = true
L["At %d skill: boss miss %s"] = true

-- `true` only documents the key: replace each with the key so a lookup never answers a boolean.
for k, v in pairs(L) do if v == true then rawset(L, k, k) end end
