local _, NS = ...
-- settings/Alerts.lua — the Alerts page (modules/Alerts.lua, T4.2): the rank-cap and weapon-gap
-- alerts, the gap that counts as behind, the toast's sound, and how long and how big a toast is. `alerts.point` is the toast stack's
-- drag-only drop point and has no row.
local L = NS.L
local P = NS.defaults.profile.alerts
local PAGE, ALERTS = "alerts", L["Alerts"]

-- The Alerts tab, one subsection per subject (options-ui-§7; the settings rework of 2026-12-09):
-- Rank and currency caps, Weapon skills, Skill ups, then Sound and Toasts, which reach every toast.
local CAPS, WEAPONS, SKILLUPS, SOUND = L["Rank and currency caps"], L["Weapon skills"], L["Skill ups"], L["Sound"]
local TOASTS = L["Toasts"]
local WEAPON_TAIL, SKILLUP_TAIL = L["Needs Weapon skill alert."], L["Needs Skill-up alert."]

--- A row's disabledIf: gray while none of the switches `...` is on (the settings review of 2026-12-30, D-13).
local function off(...)
    local keys = { ... }
    return function()
        for _, key in ipairs(keys) do if NS.GetSetting("alerts." .. key) == true then return false end end
        return true
    end
end

NS.RegisterSchemaRows(NS.SayDefaults({
    { path = "alerts.cap", page = PAGE, group = ALERTS, subgroup = CAPS, type = "bool", default = P.cap,
      label = L["Rank cap alert"],
      desc = L["A toast when a profession reaches its rank's cap and a higher rank can be trained."] },
    { path = "alerts.capChat", page = PAGE, group = ALERTS, subgroup = CAPS, type = "bool", default = P.capChat,
      label = L["Print rank cap alerts in chat"], disabledIf = off("cap"),
      desc = L["Also print the alert and its trainer in chat."], tail = L["Needs Rank cap alert."] },
    -- A currency at its cap (SMW-09, GitHub issue #7): off by default.
    { path = "alerts.currencyCap", page = PAGE, group = ALERTS, subgroup = CAPS, type = "bool", default = P.currencyCap,
      label = L["Currency cap alert"],
      desc = L["A toast when a currency with a cap reaches it, once per currency per session."] },
    { path = "alerts.weapon", page = PAGE, group = ALERTS, subgroup = WEAPONS, type = "bool", default = P.weapon,
      label = L["Weapon skill alert"],
      desc = L["A toast when a weapon skill falls behind its cap (5 per level) by the gap below."] },
    { path = "alerts.weaponMode", page = PAGE, group = ALERTS, subgroup = WEAPONS, type = "string", default = P.weaponMode,
      values = { { value = "untrained", text = L["Skip untrained weapons"] },
                 { value = "equipped", text = L["Equipped weapons only"] },
                 { value = "all", text = L["Every learned weapon"] } },
      label = L["Weapons that alert"], disabledIf = off("weapon"),
      desc = L["Skip untrained weapons leaves out a weapon still at 5 points or fewer. Equipped weapons only reads the main hand, off hand and ranged weapons you wear now."],
      tail = WEAPON_TAIL },
    { path = "alerts.weaponGap", page = PAGE, group = ALERTS, subgroup = WEAPONS, type = "number", default = P.weaponGap,
      min = 5, max = 100, step = 5, label = L["Weapon skill gap (points)"], disabledIf = off("weapon"),
      desc = L["How far below its cap a weapon skill must be before it alerts."], tail = WEAPON_TAIL },
    -- The skill-up toast (owner feedback round 4).
    { path = "alerts.skillUp", page = PAGE, group = ALERTS, subgroup = SKILLUPS, type = "bool",
      default = P.skillUp, label = L["Skill-up alert"],
      desc = L["A short green toast on every skill point. Skill-ups a few seconds apart share one toast."] },
    { path = "alerts.skillUpScope", page = PAGE, group = ALERTS, subgroup = SKILLUPS, type = "string",
      default = P.skillUpScope,
      values = { { value = "all", text = L["All skills"] },
                 { value = "professions", text = L["Professions only"] },
                 { value = "combat", text = L["Weapons and Other only"] } },
      label = L["Skill-up alerts for"], disabledIf = off("skillUp"),
      desc = L["Which skills the skill-up alert reads: every skill, the primary and secondary professions, or the weapon and Other skills."],
      tail = SKILLUP_TAIL },
    -- One subject, two switches: the toast's sound picks its switch by the toast's kind (modules/Alerts.lua).
    { path = "alerts.sound", page = PAGE, group = ALERTS, subgroup = SOUND, type = "bool", default = P.sound,
      label = L["Play a sound"], disabledIf = off("cap", "weapon", "currencyCap"),
      desc = L["Play the toast's sound as each rank cap, weapon skill or currency cap alert shows."],
      tail = L["Needs Rank cap alert, Weapon skill alert or Currency cap alert."] },
    { path = "alerts.skillUpSound", page = PAGE, group = ALERTS, subgroup = SOUND, type = "bool",
      default = P.skillUpSound, label = L["Play a sound on skill up"], disabledIf = off("skillUp"),
      desc = L["Play the toast's sound as each skill-up toast shows."], tail = SKILLUP_TAIL },
    { path = "alerts.soundChannel", page = PAGE, group = ALERTS, subgroup = SOUND, type = "string",
      default = P.soundChannel, label = L["Sound channel"], disabledIf = off("sound", "skillUpSound"),
      values = { { value = "Master", text = L["Master"] }, { value = "SFX", text = L["Sound effects"] },
                 { value = "Dialog", text = L["Dialog"] } },
      desc = L["The game's volume slider the sound follows."],
      tail = L["Needs Play a sound or Play a sound on skill up."] },
    -- The toasts themselves (the settings review of 2026-12-30, D-1): read as each toast shows.
    { path = "alerts.toastSeconds", page = PAGE, group = ALERTS, subgroup = TOASTS, type = "number",
      default = P.toastSeconds, min = 1, max = 30, step = 1, label = L["Toast duration (seconds)"],
      desc = L["How long a rank cap, weapon skill or currency cap toast lasts."] },
    { path = "alerts.skillUpSeconds", page = PAGE, group = ALERTS, subgroup = TOASTS, type = "number",
      default = P.skillUpSeconds, min = 1, max = 30, step = 1, label = L["Skill-up toast duration (seconds)"],
      desc = L["How long a skill-up toast lasts."], tail = SKILLUP_TAIL, disabledIf = off("skillUp") },
    { path = "alerts.toastScale", page = PAGE, group = ALERTS, subgroup = TOASTS, type = "number",
      default = P.toastScale, min = 0.5, max = 2, step = 0.05, label = L["Toast scale"], commitOn = "change",
      desc = L["Scales every alert toast."],
      onChange = function() if NS.Alerts then NS.Alerts.Refresh() end end },
    { path = "alerts.weaponMuted", page = PAGE, group = ALERTS, type = "set", default = {}, skipRender = true,
      label = L["Muted weapons"], desc = L["The weapons the weapon skill alert never reads, as a set of keys."] },
}))

-- One Mute row per weapon line (owner feedback round 3), in the catalog's order.
local MUTED = L["Muted weapons"]
local function muted() return NS.db and NS.db.profile.alerts.weaponMuted end
local muteRows = {}
for _, key in ipairs(NS.SortedSkillKeys) do
    local c = NS.SkillCatalog[key]
    if c.category == "weapon" then
        muteRows[#muteRows + 1] = {
            path = "alerts.weaponMuted." .. key, page = PAGE, group = MUTED, type = "bool", default = false,
            label = L["Mute %s"]:format(L[c.name]),
            -- Its parent is on the other tab, so the tail names where (options-ui-§21, Dependent rows).
            desc = L["Never alert for this weapon, whatever its gap."],
            tail = L["Needs Weapon skill alert. (Alerts > Alerts)"], disabledIf = off("weapon"),
            get = function() local m = muted() return m ~= nil and m[key] == true end,
            set = function(v) local m = muted() if m then m[key] = v and true or nil end end,
        }
    end
end
NS.RegisterSchemaRows(NS.SayDefaults(muteRows))

NS.RegisterSchemaPage(PAGE, L["Alerts"], {
    defaultsTooltip = L["Restore every Alerts setting on this profile to its default: every alert, its sound, the toasts' durations and scale, and the muted weapons."],
})
