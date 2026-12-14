local _, NS = ...
-- locales/enUS_StatMeaning.lua — the stat and weapon-skill explanations' strings (GitHub issue #20): the row
-- tooltip's lines (modules/StatMeaning.lua) and their switch on Layout > Character Stats (settings/Layout.lua).
-- A topic file of NS.L, which locales/enUS.lua creates; the key IS the English string (localization).
local L = NS.L

-- The switch (settings/Layout.lua, Character Stats > Window).
L["Explain stats and weapon skills"] = true
L["Under a stat's or weapon skill's numbers in its tooltip: what the value does in game, with this character's numbers (attack power from Agility, the chance to miss a boss, the damage armor cuts). A value marked ~ is an estimate from a published formula."] = true

-- The tooltip lines (modules/StatMeaning.lua).
L["Attack power from Strength"] = true
L["%s (%.1f damage per second)"] = true
L["Shield block value from Strength"] = true
L["Crit chance from Agility"] = true
L["%s (1%% per %.1f)"] = true
L["Attack power from Agility"] = true
L["Ranged attack power from Agility"] = true
L["Armor from Agility"] = true
L["Dodge from Agility"] = true
L["Health from Stamina"] = true
L["Mana from Intellect"] = true
L["Spell crit from Intellect"] = true
L["%.1f per 5 s"] = true
L["Health regen from Spirit"] = true
L["Mana regen from Spirit"] = true
L["Health regen in all"] = true
L["Health regen from Spirit is shown standing; sitting is faster."] = true
L["Adds to weapon damage"] = true
L["%.1f per second"] = true
L["Per hit at %.2f s"] = true
L["Against a same-level target"] = true
L["Against a +3 boss, at your weapon cap"] = true
L["A crit deals"] = true
L["You miss a same-level target"] = true
L["You miss a +3 boss"] = true
L["White hits miss a +3 boss, dual wielding"] = true
L["At your weapon cap; a lower weapon skill misses more (the weapon's tooltip)."] = true
L["Your spells miss a same-level target"] = true
L["Your spells miss a +3 boss"] = true
L["A %.1f s cast gains"] = true
L["A %.1f s heal gains"] = true
L["A spell crit deals"] = true
L["Average damage added"] = true
L["Out of casting (5 s after a cast)"] = true
L["While casting"] = true
L["Of it from Spirit"] = true
L["Physical damage cut, same-level attacker"] = true
L["Physical damage cut, +3 boss"] = true
L["Same-level mob"] = true
L["+3 boss"] = true
L["misses %s \194\183 crits %s"] = true
L["%s crushing blows"] = true
L["No crits from a +3 boss at"] = true
L["Against a same-level mob"] = true
L["Against a +3 boss"] = true
L["Of it from Agility"] = true
L["Only from the front, with a melee weapon."] = true
L["A block stops"] = true
L["%d damage"] = true
L["Only from the front, with a shield."] = true
L["Average cut, same-level caster"] = true
L["Average cut, +3 boss"] = true
L["Yards per second"] = true
L["At 0% an item breaks and gives nothing until repaired."] = true
L["Each death costs every item"] = true
L["Against a Lv %d target (defense %d)"] = true
L["Against a Lv %d boss (defense %d)"] = true
L["You miss"] = true
L["White hits miss, dual wielding"] = true
L["It dodges"] = true
L["It parries (from the front)"] = true
L["Glancing white hits"] = true
L["%s at %d%% damage"] = true
L["Your crit chance"] = true
L["At %d against the boss"] = true
L["miss %s"] = true
L["miss %s \194\183 glancing at %d%% damage"] = true
L["Before hit from gear and talents."] = true
L["What it means"] = true
L["~ estimate: a published vanilla formula, not yet measured on WoW Forever."] = true
L["The client's own readings show outside test and sim modes."] = true
L["Raises your spell crit chance."] = true
L["Raises your health regeneration out of combat."] = true
L["Raises your health and mana regeneration out of combat."] = true

-- `true` only documents the key: replace each with the key so a lookup never answers a boolean.
for k, v in pairs(L) do if v == true then rawset(L, k, k) end end
