# Compat layer — Ka0s Character Ledger

`core/Compat.lua` is the compat family's root and only file (compat). It owns every
version-variant client call the addon makes, normalizes the return shape, and decides nothing
about features. No `LibKa0s-Compat-1.0` member covers these calls, so every shim below is
hand-written; the family carries no library resolution yet.

`modules/Probe.lua` reads the same skill-list APIs raw, on purpose: its job is to report the
unnormalized return shape the owner sends back, so it is the one reader outside the family.

## `Compat.*` surface

| Compat function | Wraps | Contract |
|---|---|---|
| `Compat.NumSkillLines()` | `C_SkillInfo.GetNumSkillLines` → `GetNumSkillLines` (1.12) | The visible line count, headers included and collapsed children excluded; `0` when neither API exists |
| `Compat.SkillLineInfo(i)` | `C_SkillInfo.GetSkillLineInfo` → `GetSkillLineInfo` (1.12) | One record `{ name, isHeader, isExpanded, rank, tempPoints, modifier, max }` from either return shape: the modern struct (`skillName`, `isHeader`, `isExpanded`, `skillRank`, `numTempPoints`, `skillModifier`, `skillMaxRank`) or the 1.12 positional list. Flags are booleans (1.12 answers `1` / `nil`), numbers default to `0`; `nil` past the end or without an API |
| `Compat.SetSkillHeaderExpanded(i, open)` | `C_SkillInfo.ExpandSkillHeader` / `CollapseSkillHeader` → the 1.12 globals | Opens or closes header `i`; the lines below it shift. Answers `true` when a call ran. **Guarded** by the simulator's seam: `false` while a session runs |
| `Compat.PlayerLevel()` | `UnitLevel("player")` | The level, `0` without the API |
| `Compat.PlayerClass()` / `PlayerRace()` | `UnitClass` / `UnitRace` for the player | The localized name and the file token |
| `Compat.WeaponEnchantInfo()` | `C_Item.GetWeaponEnchantInfo` → `GetWeaponEnchantInfo` | The temp-enchant returns (`hasMain, mainExpirationMs, ...`); `nil` without either |
| `Compat.InventoryTooltipData(slot)` | `C_TooltipInfo.GetInventoryItem("player", slot)` | The data table and `true`, or `nil, false` without the API (the caller scans a tooltip) |
| `Compat.UnitSpeed(unit)` | `GetUnitSpeed` | current, run, flight, swim in yards/s; `nil` without the API |
| `Compat.SpellName(spellID)` | `C_Spell.GetSpellName`, then `GetSpellInfo` | the spell's localized name (the crafting overlay's cast, localization-§4); `nil` for an unknown ID or without either API |
| `Compat.SpellTexture(spellID)` | `C_Spell.GetSpellTexture`, then `GetSpellTexture` | the spell's icon (a file ID or a path): a profession row's icon (FB-14); `nil` for an unknown ID or without either API, and the row falls back to the catalog's static `icon` |
| `Compat.PlayerName()` | `UnitName("player")` | the player's name on the summary line (FB-17); `nil` without the API. The simulator answers the sample's |
| `Compat.MapWorldPos(mapID, x, y)` | `C_Map.GetWorldPosFromMapPos(mapID, CreateVector2D(x, y))` | a map point's (`x`, `y` as 0..1) world position: `instanceID, x, y` in yards (round 5, R5-15, the trainer popup's distances); `nil` for a secret or non-number argument or return, a raise (pcall), or without either API |
| `Compat.PlayerWorldPos()` | `C_Map.GetBestMapForUnit("player")`, `C_Map.GetPlayerMapPosition(mapID, "player")`, then `MapWorldPos` | the player's world position: `instanceID, x, y`; `nil` when the client knows no map or position (inside an instance), answers a secret, raises, or lacks an API |
| `Compat.TomTom()` | `C_AddOns.IsAddOnLoaded("TomTom")`, then the `TomTom` global and its `AddWaypoint` | the real TomTom addon's table, told by its folder name so another addon answering TomTom's API is ignored (round 7, R7-7), or nil; the bare `IsAddOnLoaded` is never called (AF-SM-TOMTOM) |
| `Compat.ClassIcon(classFile)` | `C_Texture.GetAtlasInfo("classicon-<class>")`, then `CLASS_ICON_TCOORDS` on `Interface\GLUES\CHARACTERCREATE\UI-CHARACTERCREATE-CLASSES` | `{ atlas }` where the client carries the atlas, else `{ file, coords }`, else `nil` (the summary line hides the icon). Pure: it reads no character, so the simulator passes it through |
| `Compat.OpenTradeSkill(skillLineID)` | `C_TradeSkillUI.OpenTradeSkill` under pcall | Opens a profession's window by its skill line; `true` when the client took the call and did not answer `false`, `false` without the API. Unverified on WoW Forever |
| `Compat.SelectSkillLine(i)` | `Compat.SKILL_SELECTORS` (`C_SkillInfo.SetSelectedSkill`) | Selects line `i` in Character -> Skills; answers the name of the call that ran, or `nil`. `Compat.RefreshSkillsTab` redraws the tab. The 1.12 `SetSelectedSkill` and the `SkillFrame_*` helpers are absent on WoW Forever (`/cl probe`, build 71346) |
| `Compat.RefreshSkillsTab()` | Forever's `SkillsFrame`, `CharacterFrame`'s right pane and `EventRegistry` | Opens the collapsed detail pane, fires `SkillsFrame.NewSkillLineSelected` and refreshes each entry's highlight after a selection made outside the tab; `false` on a client without `SkillsFrame` |
| `Compat.SpellKnown(spellID)` | `C_SpellBook.IsSpellKnown`, under pcall | Whether the player knows the spell: a profession specialization's passive (GitHub issue #12, `NS.Specs.Detect`). `true` or `false`; `nil` without the API, on an error or a secret answer (unknown, never "no"). Forever carries neither the bare `IsSpellKnown` nor `IsPlayerSpell`. The simulator answers `false` while a session runs |
| `Compat.TradeSkillLink(names)` | `C_SpellBook.GetSpellBookItemTradeSkillLink` by slot, with `GetNumSpellBookSkillLines` / `GetSpellBookSkillLineInfo` / `GetSpellBookItemName` | The trade link of the first spellbook spell named one of `names`, scanning past the skill lines' end until `Compat.PAST_LINES` (8) empty slots in a row, stopping at `Compat.MAX_BOOK_SLOT` (1000); `nil` when none is found or without the API |
| `Compat.NumFactions()` / `FactionDataByIndex(i)` | `C_Reputation.GetNumFactions` / `GetFactionDataByIndex`, under pcall | The listed faction rows' count (only an expanded header's children are listed), `0` without the API; listed row `i` as one FactionData table, or `nil` (SMW-08) |
| `Compat.FactionDataByID(id)` | `C_Reputation.GetFactionDataByID`, under pcall | One faction by its id, touching no list state; `nil` without the API |
| `Compat.SetFactionHeaderExpanded(i, open)` / `CanToggleFactionHeaders()` | `C_Reputation.ExpandFactionHeader` / `CollapseFactionHeader` | Opens or closes faction header `i` and answers whether a call ran; whether the client has both toggles (the full read needs them). **Guarded** by the simulator's seam: `false` while a session runs |
| `Compat.FactionStandingLabel(reaction)` | `GetText("FACTION_STANDING_LABEL<n>", UnitSex("player"))`, then the bare global | The client's standing name for reaction 1..8, or `nil` |
| `Compat.FactionBarColor(reaction)` | `FACTION_BAR_COLORS` | `{ r, g, b, 1 }` for the reaction, or `nil` |
| `Compat.NumCurrencies()` / `CurrencyListInfo(i)` | `C_CurrencyInfo.GetCurrencyListSize` / `GetCurrencyListInfo`, under pcall | As the faction pair, for the Currency tab's list (SMW-09); gold is never in it |
| `Compat.CurrencyInfo(id)` | `C_CurrencyInfo.GetCurrencyInfo`, under pcall | One currency by its id, touching no list state; `nil` without the API |
| `Compat.SetCurrencyHeaderExpanded(i, open)` / `CanToggleCurrencyHeaders()` | `C_CurrencyInfo.ExpandCurrencyList` | As the faction pair, and **guarded** the same way |
| `Compat.PanelShown(frame)` | `frame:IsVisible()`, then `frame:IsShown()` | Whether a character panel tab that shares a list's collapse (`ReputationFrame`, `TokenFrame`) is on screen: visible rather than shown, since the panel never clears the shown flag of the tab it closes on |
| `Compat.StatisticsCategories()` / `StatisticsCategoryInfo(id)` | `GetStatisticsCategoryList`, `GetCategoryInfo`, under pcall | The Statistics categories' ids in the client's order (an empty table without the API); a category's name and parent id (`-1` or `nil` for a root) (SMW-10) |
| `Compat.NumStatistics(categoryID)` / `Statistic(categoryID, index)` | `GetCategoryNumAchievements`, `GetStatistic(categoryID, index)`, under pcall | A category's row count (`0` without the API); row `index` in Forever's form, `quantity, skip, statID` (not Retail's `GetStatistic(achievementID)`) |
| `Compat.StatisticName(statID)` | `GetAchievementInfo(statID)`'s second answer | The statistic's name, or `nil` |

`Compat.WeaponEnchantInfo` rests on two public helpers: `Compat.WeaponSlotCandidates()` (the
main-hand slot arguments to try, `Enum.WeaponSlot`'s first, then 16, 0 and 1; the first that does
not error is kept) and `Compat.NormalizeEnchant(...)` (a `C_Item` record, an array of them or the
1.12 positional list, returned in the 1.12 shape; `false` when there is no enchant).

The two list header toggles (`SetFactionHeaderExpanded`, `SetCurrencyHeaderExpanded`) act on the
character panel's own list, so the simulator's seam guards them (`core/SimSetup.lua`) and
`modules/SharedList.lua` is their one caller.

PlayerLevel to SpellName (T5.2) and PlayerName (FB-17) exist for the simulator (it answers `SpellKnown` too, GitHub issue #12) (preview-mode, H1): `core/SimSetup.lua` wraps the whole
table at load with LibKa0s-Sim-1.0's seam, and `modules/Simulator.lua` answers each one from its
simulated world while a session runs. A module reads them as `NS.Compat.Member(...)` at call time,
never through a captured local, and `tests/test_sim.lua` asserts `seam:Unwrapped()` is empty.

## The 1.12 rungs

The skill list used to fall back to the 1.12 globals (`GetNumSkillLines`, `GetSkillLineInfo`,
`ExpandSkillHeader`, `CollapseSkillHeader`), and the Skills-tab selection to `SetSelectedSkill`,
`SkillFrame_SetSelection` and `SkillFrame_UpdateSkills`, while the kit's best-effort Forever set was the
only evidence. The owner's `/cl probe` on build 71346 (2026-12-10) found every `C_SkillInfo` call and none
of those globals, so the rungs were deleted under compat's dead-fallback-rung rule. `modules/Probe.lua`
still reports them under `apis`, on purpose: its job is the raw answer.

Tests: `tests/test_skilldata.lua` (`compat:` cases) drive the struct and the positional list through
`C_SkillInfo`, the no-API case, and two cases that fail if a 1.12 rung comes back: the bare globals
alone read as no skill list, and the selection never calls the 1.12 `SetSelectedSkill`.
