# Forever probes — Ka0s Character Ledger

The in-game facts the WoW Forever build still leaves open, gathered from the assumed rows of
[forever-quirks.md](forever-quirks.md) (the addon's own section, outside the vendored block) into one
sheet. Each probe says what to do, what to read, and **what the code assumes today**, so a different
answer is a finding and not a surprise. Run them on the WoW Forever client and record the answer on
the probe's `Result:` line with the date and the client build. These are the owner's to run; an agent
never fills a result (forever-quirks-§1). A result that contradicts a default becomes a finding in
forever-quirks.md's own section, with its build, and the row it settles there is corrected; the build
does not wait for them.

This sheet is required while any probe below is unanswered (documentation-§3, Tier 2). When every
`Result:` line is filled and folded into forever-quirks.md, the sheet's row in
[ARCHITECTURE.md](ARCHITECTURE.md)'s Documentation map turns *Not applicable* and the file goes.

What is already measured stays in forever-quirks.md, not here: the skill list's `C_SkillInfo` record
and its fields, the child profession lines, the enUS header names, the weapon-enchant call's slot and
record (build 70862), the secret `UnitStat` and the raising aura read, and the character panel's
tainted `OnShow` (build 70888).

## The probe verb

`/cl probe` is the one verb (`modules/Probe.lua`, `modules/ProbeSections.lua`; [debug.md](debug.md)).
It writes one JSON report to the debug console, ungated, and prints one chat pointer; the console's
Copy carries it out. Send the JSON back whole. It changes nothing it does not put back: a collapsed
Skills header is opened, read and closed again, and a collapsed Reputation or Currency header the
same way, but never in combat and never while its tab of the character panel is shown (`skipped`
says why it did not).

| Field | What it holds |
|---|---|
| `client`, `build` | `GetBuildInfo()` and the locale: the stamp every result carries |
| `apis` | `true` or `false` for every name in `P.APIS`: whether the client has it as a function |
| `skillSource`, `skillLines`, `headers` | which skill-list API was read, every line's raw returns, the localized header names |
| `enchant`, `enchantTries`, `enchantSlotEnum` | the weapon-enchant returns, one try per slot argument, and `Enum.WeaponSlot` |
| `factions`, `currencies`, `statistics` | the raw rows, what was expanded or skipped and why, and the by-id checks (SMW-01) |

A `"<nil>"` is a nil the client returned at that position; a table return is kept whole.

## The skill list

**P1. The line count and the header expand.** From the probe: `skillLines` (count it) against the
lines the stock Skills tab shows with every header open; run it once with a header collapsed in the
Skills tab, and read that the header is collapsed again afterward. **Assumes:**
`C_SkillInfo.GetNumSkillLines()` counts headers and excludes a collapsed header's children, and
`ExpandSkillHeader(i)` / `CollapseSkillHeader(i)` open and close header `i`, shifting the indices
below, as in 1.12; SkillData opens every collapsed header, reads, and closes them again bottom up.
Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `skillSource` is `C_SkillInfo`; 37 lines with every header open, under the six enUS headers; `C_SkillInfo.ExpandSkillHeader` and `CollapseSkillHeader` present, the 1.12 globals absent. Still open: the count against the stock tab, and a run with a header collapsed (none was).

**P2. The Skills tab's selection and the tab switch.** Turn on taint logging (`/console taintLog 1`),
click a weapon or Other row whose mark targets the Skills tab (smoke SM-CS-CL-1), then read
`Logs/taint.log` and the error frame; from the probe, `apis` for `C_SkillInfo.SetSelectedSkill`,
`SetSelectedSkill`, `SkillFrame_SetSelection` and `SkillFrame_UpdateSkills`. **Assumes:** the micro
button's secure click shows the panel untainted, and the insecure switch to the Skills tab on the
shown panel (`ToggleCharacter("SkillsFrame", true)`, then the selection and the redraw through
`NS.Compat`) raises nothing; the selection through `C_SkillInfo.SetSelectedSkill` was seen working
(build 70888). A line in the log is the trigger of the events-frames-taint-§10 row in
ARCHITECTURE.md's Documented deviations. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `apis`: `C_SkillInfo.SetSelectedSkill` true; `SetSelectedSkill`, `SkillFrame_SetSelection` and `SkillFrame_UpdateSkills` false, so their rungs left `core/Compat.lua` the same day. Still open: the taint log for the tab switch. The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine" (the taint check included).

## The weapon enchant and the tooltips

**P3. The enchant's `timeLeft` unit.** Put a fishing lure (or any timed weapon enchant) on the main
hand, note its minutes in the tooltip, then `/cl probe`: read `enchantTries[1].returns`'s
`timeLeft`. **Assumes:** a field named for milliseconds, or a value above 7200, is milliseconds, and
anything else is seconds (`msLeft`, `core/Compat.lua`); the lure timer in Bonuses counts down from
it. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): no enchant on either weapon (`hasEnchant` false, `timeLeft` 0), so the unit is still open. Also seen: the bare `GetWeaponEnchantInfo` is present (`apis`), though the kit's Forever set leaves it out. The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine".

**P4. The item, lure and buff tooltip text.** With a skill item equipped (a `+N <Skill>` item), a lure
on the main hand and a skill buff up, open the Fishing (or that skill's) row's bonus breakdown, and
read whether each bonus is named or falls into *Other*. Fallback: `/run local d=C_TooltipInfo.
GetInventoryItem("player",16) for _,l in ipairs(d and d.lines or {}) do print(l.leftText) end`.
**Assumes:** `C_TooltipInfo.GetInventoryItem` answers `{ lines = { { leftText }, ... } }` (a hidden
`GameTooltip` and `SetInventoryItem` where it is absent); the enUS lines read `Equip: Increased <Skill>
+N.` or `+N <Skill>`, and a lure `<Name> (+N <Skill> Skill) (M min)` (the lure's wording is a guess);
a buff's `expirationTime` is in `GetTime()` seconds, 0 for none. A line no pattern matches lands in
*Other*, never dropped. Result: The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine".

## The stats

**P5. The stat readers' shapes.** Open the Stats window beside the stock character panel and compare
every value; from the probe, `apis` for each stat reader. **Assumes:** `GetCritChance`,
`GetRangedCritChance`, `GetDodgeChance`, `GetParryChance` and `GetBlockChance` answer a percentage;
`GetSpellHitModifier`, `GetSpellBonusDamage(school)`, `GetSpellCritChance(school)`,
`GetRangedHitModifier` and `GetSpellBonusHealing` answer what their names say; `UnitAttackPower` and
`UnitRangedAttackPower` answer `base, pos, neg`; `UnitArmor` answers `base, effective, armor, pos,
neg`; `UnitDefenseSkill` answers `base, modifier`; `GetManaRegen` answers mana per second (shown x5);
`GetInventoryItemDurability(slot)` answers `current, max` or nil; `GetUnitSpeed` answers yards per
second (7 = 100%). A reader the client lacks leaves its stat out of the defaults (clients-§3), and
`GetCombatRating` is left out unless it answers. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `apis` only: `GetCritChance`, `GetRangedCritChance`, `GetDodgeChance`, `GetParryChance`, `GetBlockChance`, `GetHitModifier`, `GetSpellHitModifier`, `GetSpellBonusDamage`, `GetSpellCritChance`, `GetCombatRating`, `GetUnitSpeed` and `UnitResistance` present. Still open: every shape against the stock panel, and the readers `P.APIS` does not list.

**P15. The stat and weapon-skill explanations (GitHub issue #20).** Hover each Character Stats row and a
weapon row with *Explain stats and weapon skills* on (Layout > Character Stats > Window), out of combat, beside
the stock character panel's stat tooltips. **Assumes:** the client readers answer as Blizzard's own Forever
paper doll uses them (wow-ui-source forever 1.60.1 71346, `Camelot/PaperDollFrameStats.lua`):
`GetAttackPowerForStat(stat, value)` and `GetRangedAttackPowerForStat(stat, value)` the attack power, and
`GetCritChanceFromStat(2, agility)`, `GetSpellCritChanceFromStat(4, intellect)` and
`GetDodgeChanceFromAttribute()` a fraction (shown x 100); `UnitHPPerStamina("player")` the health per Stamina
past 20; `GetHealthRegenFromSpirit()`, `GetManaRegenFromSpirit()`, `GetHealthRegen()` and `GetManaRegen()` per
second (shown x 5, Spirit's health x 0.75 standing); `UnitAttackSpeed` and `UnitRangedDamage` the swing
speed first; `GetShieldBlock()` the block value; `C_PaperDollInfo.GetArmorEffectiveness(armor, attackerLevel)`
a fraction. Each number should equal the stock panel's. The estimates, marked `~` in the tooltip
(`defaults/StatMeaning_Forever.lua`, the vanilla 1.12 figures): a +3 boss takes 1.8% crit at the weapon cap
(0.6% from the skill gap, 1.2% more), parries 14% and glances 40% of white hits at 65% damage at 300 skill;
white hits dual wielding miss 19% more; at least 1% of spells always miss; a cast gains its bonus x
min(cast, 3.5) / 3.5; a melee crit deals 200% and a spell crit 150%; a death costs 10% durability. The
client's `GetGlancingBlowChance` and `GetGlancingBlowPenalty` exist on Forever (the kit's Forever list) but
their arguments are unpublished: `/run print(GetGlancingBlowChance())` and `/run print(GetGlancingBlowPenalty())`
at level 60 with a 300 weapon, and with a target selected, would let the glancing lines read the client.
A figure that differs is a finding for forever-quirks.md's own section and a correction in
`defaults/StatMeaning_Forever.lua`. Result:

## Icons and names

**P6. The catalog's icons.** Open every window and read every row's icon, and the summary line's
class icon (smoke SM-DISP-10, SM-DISP-13). **Assumes:** every 1.x `Interface\Icons\<name>` path and
every catalog `iconSpellID` (vanilla) resolves through `C_Spell.GetSpellTexture` (or
`GetSpellTexture`); the class icon is the `classicon-<class>` atlas where `C_Texture.GetAtlasInfo`
answers it, else the class sheet cut by `CLASS_ICON_TCOORDS` (`core/Compat.lua`). Name any row that
draws a question mark or nothing. Result: The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine".

**P7. The crafting cast's spell names.** Click each crafting row's open action out of combat and read
that its profession window opens; fallback `/run print(C_Spell.GetSpellName(2259))` for each
catalog `openSpellID`. **Assumes:** `C_Spell.GetSpellName` (or `GetSpellInfo`) answers the localized
name of each vanilla Apprentice-rank `openSpellID`, and the secure overlay casts it by that name;
when it answers nothing the locale key's name is used (the localization-§4 row in ARCHITECTURE.md).
`CastSpellByName` is assumed protected in combat, which is why the cast goes through the secure
overlay. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `CastSpellByName` present (`apis`). Still open: the casts and the call's protection. The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine".

**P8. Skinning's and Fishing's windows.** Click the Skinning row and the Fishing row; from the probe,
`apis["C_TradeSkillUI.OpenTradeSkill"]`. **Assumes:** `C_TradeSkillUI.OpenTradeSkill(skillLineID)`
opens the profession's own window (393, 356) and is not protected, as on Retail; the windows were
seen in game (2026-11-11), the call was not. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `C_TradeSkillUI.OpenTradeSkill` present (`apis`). Still open: whether it opens Skinning's and Fishing's windows.

## Maps and waypoints

**P9. The trainer distances.** In Stormwind, open the trainer popup on an unlearned rank and read the
distance against walking to the trainer (smoke SM-DISP-31); repeat inside an instance. **Assumes:**
`C_Map.GetPlayerMapPosition(mapID, "player")` answers a 0..1 vector or nil inside an instance,
`C_Map.GetWorldPosFromMapPos` answers `instanceID, vector` in world yards, either may be secret, and
the catalog's uiMapIDs (1453 Stormwind, ...) are Forever's. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `C_Map.GetBestMapForUnit` present (`apis`). Still open: the distances. The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine".

**P10. The waypoint arrow.** Set a waypoint from the trainer popup and walk around it (smoke
SM-DISP-43). **Assumes:** `GetPlayerFacing()` answers radians counter-clockwise from north (nil or
secret indoors and in instances); world yards are x north and y west; `C_Map.SetUserWaypoint`,
`ClearUserWaypoint`, `HasUserWaypoint`, `GetUserWaypoint`, `C_SuperTrack.SetSuperTrackedUserWaypoint
(false)` and `USER_WAYPOINT_UPDATED` behave as on Retail. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `C_Map.SetUserWaypoint` present (`apis`). Still open: the arrow itself.

**P11. TomTom by name.** With TomTom installed and enabled, set a waypoint (smoke SM-DISP-64).
**Assumes:** `C_AddOns.IsAddOnLoaded("TomTom")` answers true for it; the bare `IsAddOnLoaded` is in
neither of the kit's sets. Result:

## Reputations, currencies and Statistics

**P12. The reputation rows.** With at least one Reputation header collapsed and the panel closed,
`/cl probe`: read `factions.rows`, `factions.count`, `factions.expanded`, `factions.skipped` and
`factions.byIDCollapsed`, and that the collapsed header is collapsed again in the panel. **Assumes:**
the FactionData table and the header and standing-bar shapes in forever-quirks.md (*Reputations,
currencies and Statistics*), from Blizzard's Forever source; `GetFactionDataByID` answers for a
child of a collapsed header. If it does not, the by-id refresh of such a faction keeps its last
values until the next full read. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `factions.source` is `C_Reputation`, 17 rows, nothing to expand (`expanded` false), the FactionData fields as assumed. No row is `isChild`: Alliance, Steamwheedle Cartel and Other are all top headers (`isHeader` true, `isChild` and `isHeaderWithRep` false), Alliance and Steamwheedle Cartel still carry standing values, and Other's `factionID` is 0. `byIDCollapsed` was not exercised (no collapsed header). Still open: a run with a header collapsed. The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine".

**P13. The currency rows.** The same run: read `currencies.rows`, `currencies.count`,
`currencies.expanded`, `currencies.skipped` and `currencies.byID`. **Assumes:** the CurrencyInfo
table from Blizzard's Forever source, gold not in the list, and `ExpandCurrencyList(i, expand)` and
`GetCurrencyInfo(id)` as named. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `currencies.source` is `C_CurrencyInfo`, 4 rows (Player vs. Player with Honor Points, Professions & Tradeskills with Merchant's Favor), headers open, gold not listed. `byID` (1792) answers the same table plus `transferPercentage`; header rows carry no `iconFileID`. Still open: `ExpandCurrencyList` (nothing was collapsed). The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine".

**P14. The Statistics form.** The same run: read `statistics.categories` (ids, names, parents, three
rows each) and `statistics.retailForm`; open a Wealth statistic in the Statistics window. **Assumes:**
`GetStatistic(categoryID, i)` in the two-argument form answers `quantity, skip, statID`, and a Wealth
row's quantity is shown verbatim whether it is copper or a money string. If the one-argument form is
the one that works, `NS.Compat.Statistic` is the one place to change. Result: 2026-12-10, build 1.60.1.71346, enUS Night Elf Hunter (the owner's `/cl probe`, transcribed): `GetStatisticsCategoryList` answers 26 categories with ids, names and parents (-1 for a root). The two-argument `GetStatistic(categoryID, i)` answers `quantity, skip, statID`, with `skip` true on a boss row (Rath'mael); the one-argument Retail form answers too (`retailForm`: statID 57, `--`). Wealth rows read `230 58 36`, gold, silver and copper separated by spaces, with no money icons in the copied text. Still open: how a Wealth row draws in the Statistics window. The owner, in game, 2026-12-10, on what the probe left open: "These all look and work fine" (the Wealth rows included).
