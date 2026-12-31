local _, NS = ...
-- settings/Journal.lua — the Journal page (modules/Journal.lua, modules/SessionLog.lua): how much of
-- the log a character keeps, the range the Log tab shows (the window's own picker writes the same
-- row, FB-32) and the Alts sub-tab on open (one per main-window block, FB-33); then the window's own scale,
-- opacity and strata (modules/JournalLook.lua, the settings review of 2026-12-30). `journal.point` and
-- `journal.size` are the window's drag-only geometry and have no row.
local L = NS.L
local P = NS.defaults.profile.journal
local PAGE, JOURNAL = "journal", L["Journal"]
local LOG, WINDOW = L["Log and alts"], L["Window"]

local function rangeValues()
    local out = {}
    for i, r in ipairs(NS.Journal.RANGE_ORDER) do out[i] = { value = r, text = NS.Journal.RangeLabel(r) } end
    return out
end

-- The Alts sub-tabs, by the main window's block titles.
local function filterValues()
    local out = {}
    for i, id in ipairs(NS.Journal.FILTER_ORDER) do out[i] = { value = id, text = NS.BlockDefs[id].title } end
    return out
end

NS.RegisterSchemaRows(NS.SayDefaults(NS.Live({
    { path = "journal.keep", page = PAGE, group = JOURNAL, subgroup = LOG, type = "number", default = P.keep,
      min = 50, max = 2000, step = 50, label = L["Skill-ups to keep"],
      desc = L["How many skill-ups the Log keeps per character, and as many reputation and currency changes besides; the oldest go first."],
      -- Lowering it trims at once; a profile switch to a lower value never does (review F-015).
      onChange = function(v)
          if NS.SessionLog and NS.SessionLog.Trim then NS.SessionLog:Trim(v) end
          NS.ApplyLook()
      end },
    { path = "journal.range", page = PAGE, group = JOURNAL, subgroup = LOG, type = "string", default = P.range,
      label = L["Log shows"], desc = L["The skill-ups, reputation and currency changes the Log tab lists and sums: this session, the last few days or all of them."],
      values = rangeValues(),
      -- The Journal alone reads it: a repaint of the open window, not a full look change.
      onChange = function() if NS.Journal then NS.Journal.Refresh() end end },
    { path = "journal.filter", page = PAGE, group = JOURNAL, subgroup = LOG, type = "string", default = P.filter,
      label = L["Alts tab opens on"], desc = L["The block the Alts tab shows when the Journal opens."],
      values = filterValues() },
})))

-- The window's own look (the settings review of 2026-12-30, D-2). Each write re-applies the open Journal, its
-- place included: the drop point is kept in the screen's units, so the window grows in place.
local function applyWindow() if NS.Journal then NS.Journal.ApplyGeometry() end end
NS.RegisterSchemaRows(NS.SayDefaults(NS.Live({
    { path = "journal.scale", page = PAGE, group = JOURNAL, subgroup = WINDOW, type = "number", default = P.scale,
      min = 0.5, max = 2, step = 0.05, label = L["Journal scale"], commitOn = "change",
      desc = L["Scales the Journal window. Master scale does not reach it."] },
    { path = "journal.alpha", page = PAGE, group = JOURNAL, subgroup = WINDOW, type = "number", default = P.alpha,
      min = 0, max = 1, step = 0.05, isPercent = true, label = L["Journal opacity"], commitOn = "change",
      desc = L["Opacity of the Journal window. Master opacity does not reach it."] },
    { path = "journal.strata", page = PAGE, group = JOURNAL, subgroup = WINDOW, type = "string", default = P.strata,
      values = NS.StrataValues(), label = L["Journal strata"],
      desc = NS.StrataDesc(L["Which layer the Journal draws in. A higher layer draws over a lower one."]) },
}, applyWindow)))

NS.RegisterSchemaPage(PAGE, L["Journal"], {
    defaultsTooltip = L["Restore every Journal setting on this profile to its default: the log's length and range, the Alts tab's first block, and the window's scale, opacity and strata. The log itself is kept."],
})
