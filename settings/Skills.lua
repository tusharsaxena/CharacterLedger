local _, NS = ...
-- settings/Skills.lua — the skill catalog in the window's order (NS.SortedSkillKeys), which the Rows
-- and Alerts pages walk. It registers no page: the Skills page retired in the settings rework of
-- 2026-12-09 (docs/settings-rework/2026-12-09/), its three switches moving with their paths to the
-- Layout page (Show unlearned skills on Layout > Skills, the gathering hints on Layout > Professions).
--
-- Every skill's and stat's Hide (the window's and the LDB tooltip's) is on the Rows page
-- (settings/Rows.lua, round 5, R5-13).
local RANK = { primary = 1, secondary = 2, weapon = 3, other = 4 }
local keys = {}
for key in pairs(NS.SkillCatalog) do keys[#keys + 1] = key end
table.sort(keys, function(a, b)
    local ca, cb = NS.SkillCatalog[a], NS.SkillCatalog[b]
    if ca.category ~= cb.category then return (RANK[ca.category] or 9) < (RANK[cb.category] or 9) end
    if (ca.order or 0) ~= (cb.order or 0) then return (ca.order or 0) < (cb.order or 0) end
    return a < b
end)
-- The catalog in the window's order (category, then catalog order): the Rows and Alerts pages walk
-- it (settings/Rows.lua, settings/Alerts.lua, loaded after this file).
NS.SortedSkillKeys = keys
