local addonName, NS = ...
-- settings/OptionsSetup.lua — the settings panel descriptor (LibKa0s-Options-1.0, options-ui-§1).
-- NS.Helpers IS the library instance, decorated in place.
--
-- LOAD-BEARING: publishes NS.Helpers and NS.RegisterOptionsPage, which every settings/<Page>.lua
-- calls at file load, so it loads after settings/Slash.lua and before every page file.

-- Named ONCE: the Profiles page, the minimap row and every profile-backed row are vetoed from the
-- walk; the global reset IS a profile reset (options-ui-§12), so the walk keeps only session rows.
local function vetoedFromResetAll(row)
    if row.path == NS.Constants.MINIMAP_PATH then return true end
    if row.page == "profiles" then return true end
    return not row.sessionOnly
end

local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)

-- ---------------------------------------------------------------------------------------------
-- The live apply (T5.1): every display row's onChange. One LAYOUT_CHANGED per write repaints the
-- window, the detached blocks, the journal and the Bars page's preview (modules/Blocks.lua); a
-- bulk reset (a page's Defaults, Reset all settings) coalesces into one, on the next frame.
-- ---------------------------------------------------------------------------------------------
-- The next-frame send's AceTimer handle; a stand-down's CancelAllTimers drops the timer, and a handle
-- with no time left is a dropped one, not one still waiting (review F-005).
local pending

local function sendLayout()
    pending = nil
    if NS.bus and NS.MSG then NS.bus:SendMessage(NS.MSG.LAYOUT_CHANGED) end
end

function NS.ApplyLook()
    -- Stood down, nothing is on screen and nothing may stay armed (slash-commands-§7); the stand-up
    -- repaints from the stored values.
    if NS.IsStoodDown and NS.IsStoodDown() then return end
    local S = NS.SchemaRuntime
    if not (S and S.InBulk and S.InBulk()) then return sendLayout() end
    if not (NS.addon and NS.addon.ScheduleTimer) then return sendLayout() end
    if pending and NS.addon:TimeLeft(pending) > 0 then return end
    pending = NS.addon:ScheduleTimer(sendLayout, 0)
end

--- Stamp `onChange` (default NS.ApplyLook) on every row of `rows` that has none; answers `rows`.
function NS.Live(rows, onChange)
    for _, row in ipairs(rows) do
        if row.onChange == nil then row.onChange = onChange or NS.ApplyLook end
    end
    return rows
end

--- Stamp every hand-written row of `rows` so its tooltip says its default: the library puts "Default: <value>."
--- in at the hover, from the row as it is then (row.defaultAfter, LibKa0s#168), after the row's own words. A row's
--- `tail` ("Needs Skill-up alert.") goes after that, the order options-ui-§32 fixes. A row a composer stamped
--- keeps its stamp. Answers `rows`.
function NS.SayDefaults(rows)
    for _, r in ipairs(rows) do
        local body = r.desc ~= nil and "desc" or "tooltip"   -- a composed row's words are its `tooltip`
        if type(r[body]) == "string" and not r.skipRender then
            if r.defaultAfter == nil then r.defaultAfter = r[body] end
            if r.tail then r[body], r.tail = r[body] .. " " .. r.tail, nil end
        end
    end
    return rows
end

-- What a row's own `disabledIf` says, in the library's two forms (OptionsWidgets isDisabled / readKey), spelled
-- with if/else: an `a and b or c` would fall through to the settings path whenever a path-less row's own get
-- answers false (design §4.4).
local function priorDim(prior, self)
    if prior == nil then return false end
    if type(prior) == "function" then
        local ok, v = pcall(prior, self)
        return (ok and v) and true or false
    end
    if self.path == nil and type(self.get) == "function" then
        return self.get(prior) and true or false   -- a path-less composed row reads its own record
    end
    return NS.GetSetting(prior) and true or false
end

--- Gray every row of `rows` while `when()` holds, keeping each row's own dim (a fromSkin companion, Show icons)
--- the rest of the time. `tail` is the "Needs <label>." its tooltip closes on, after its default (NS.SayDefaults,
--- options-ui-§32); a row whose words already say why takes none. Answers `rows`.
function NS.GrayWhile(rows, when, tail)
    for _, r in ipairs(rows) do
        local prior = r.disabledIf
        r.disabledIf = function(self) return (when() and true or false) or priorDim(prior, self) end
        if tail then r.tail = r.tail and (r.tail .. " " .. tail) or tail end
    end
    return rows
end

--- Wrap every row of `rows` so its write also closes the open LDB tooltip (the next hover redraws it);
--- answers `rows`. The one seam for Broker > Tooltip's style rows and the Bars page's LDB tab (issue #1, design 4.7).
function NS.ClosesLdb(rows)
    for _, r in ipairs(rows) do
        local live = r.onChange
        r.onChange = function(...)
            if live then live(...) end
            if NS.Broker and NS.Broker.HideTooltip then NS.Broker.HideTooltip() end
        end
    end
    return rows
end

-- The player's strata (frame-layering-§1): four values, and the library's one tooltip over them after what the
-- row's own frame is.
local STRATA_TEXT = { BACKGROUND = NS.L["Background"], LOW = NS.L["Low"], MEDIUM = NS.L["Medium"], HIGH = NS.L["High"] }

--- A strata row's values: { { value, text } ... }, lowest first.
function NS.StrataValues()
    local out = {}
    for i, s in ipairs(NS.Constants.LAYERS.STRATA_CHOICES) do out[i] = { value = s, text = STRATA_TEXT[s] } end
    return out
end

--- A strata row's tooltip: `what`, then the library's list of layers.
function NS.StrataDesc(what)
    local H = NS.Helpers
    local layers = H.StrataTooltip and H.StrataTooltip(NS.Constants.LAYERS.STRATA_CHOICES) or ""
    return layers ~= "" and (what .. " " .. layers) or what
end

--- Block `id`'s name in the settings: its short name, but for the catch-all, which reads as its window block does
--- (the settings review of 2026-12-30, D-11). The Journal's sub-tab and a merged title keep the short name.
function NS.BlockWord(id)
    local d = NS.BlockDefs[id]
    return id == "other" and d.title or d.short
end

--- `list` as prose: "a", "a and b", "a, b and c" (the last pair joined by L["%s and %s"]).
function NS.JoinList(list)
    local n = #list
    if n == 0 then return "" end
    if n == 1 then return list[1] end
    return NS.L["%s and %s"]:format(table.concat(list, ", ", 1, n - 1), list[n])
end

-- ---------------------------------------------------------------------------------------------
-- A text template as a presets dropdown plus "Custom" (feedback round 1, FB-2). A template row
-- used to be a bare `type = "string"` row, which the library draws as a dropdown with nothing in it
-- (LibKa0s Options' EMPTY_DROPDOWN). Two rows now stand for one stored template:
--
--   the picker  `presetPath`, session-only (nothing stored): its get answers the preset the stored
--               template matches, else "custom"; its set writes the preset's template through
--               NS.SetByPath, or, for "custom", remembers the choice for the session and writes
--               nothing.
--   the box     `path`, the stored template itself, drawn as an EditBox (`dialogControl`) and only
--               while the picker reads "custom" (`shownWhen`, the library's switched sections).
--
-- The stored value is still the template string, so no SavedVariables shape changes: a string
-- matching no preset reads as Custom, with its text in the box.
-- ---------------------------------------------------------------------------------------------
NS.CUSTOM_PRESET = "custom"
local customChosen = {}   -- [path] = true once the player picks Custom this session

local function presetOf(presets, value)
    for _, p in ipairs(presets) do
        if p.value == value then return p.value end
    end
    return nil
end

local function presetPicker(spec)
    local values = {}
    for i, p in ipairs(spec.presets) do values[i] = { value = p.value, text = p.text } end
    values[#values + 1] = { value = NS.CUSTOM_PRESET, text = NS.L["Custom"] }
    return {
        path = spec.presetPath, page = spec.page, group = spec.group, subgroup = spec.subgroup,
        type = "string", sessionOnly = true, wide = true, values = values,
        default = spec.default, label = spec.label, desc = spec.desc,
        get = function()
            if customChosen[spec.path] then return NS.CUSTOM_PRESET end
            return presetOf(spec.presets, NS.GetSetting(spec.path)) or NS.CUSTOM_PRESET
        end,
        set = function(v)
            if v == NS.CUSTOM_PRESET then
                customChosen[spec.path] = true
                return
            end
            customChosen[spec.path] = nil
            -- A reset (a page's Defaults, Reset all settings) writes the box row's own default in
            -- the same walk; the picker only lets go of a Custom choice there.
            local S = NS.SchemaRuntime
            if S and S.InBulk and S.InBulk() then return end
            NS.SetByPath(spec.path, v)
        end,
        -- The write above runs the box row's own onChange; the picker repaints nothing itself.
        onChange = function() end,
    }
end

--- The two rows of one template setting. `spec` = { path, presetPath, page, group, subgroup,
--- default, label, desc, boxLabel, boxDesc, presets = { { value = <template>, text = <label> }, ... } };
--- `boxLabel` names the box where several share a section (default "Custom text"). The default must be
--- one of the presets, so a fresh profile reads as that preset.
function NS.TemplateRows(spec)
    assert(presetOf(spec.presets, spec.default), "the default template is one of the presets: " .. spec.path)
    return {
        presetPicker(spec),
        { path = spec.path, page = spec.page, group = spec.group, subgroup = spec.subgroup, type = "string",
          dialogControl = "EditBox", wide = true, default = spec.default,
          label = spec.boxLabel or NS.L["Custom text"],
          desc = spec.boxDesc, shownWhen = { path = spec.presetPath, equals = NS.CUSTOM_PRESET } },
    }
end

--- Forget this session's Custom choices (the suites start each case from the stored values).
function NS.ForgetCustomTemplates()
    for k in pairs(customChosen) do customChosen[k] = nil end
end

--- A schema page: a canvas subcategory drawn as a tab strip over its rows' groups (options-ui-§13),
--- its Defaults button restoring the page. `spec` = { tabs, header, beforeRender, defaultsTooltip }:
--- `tabs` the host tabs (RenderTabbedSchema's opts.tabs), `header` a PageHeader spec drawn above the
--- strip, `beforeRender(ctx)` run before the first widget of a render (a reorder list's Cancel),
--- `afterSubgroup` RenderRows' hooks keyed by subgroup (round 9: the waypoint arrow's Reset position).
function NS.RegisterSchemaPage(key, title, spec)
    spec = spec or {}
    NS.RegisterOptionsPage(key, title, function(mainCategory)
        local H = NS.Helpers
        local ctx = H.CreatePanel("CharacterLedger" .. key:gsub("^%l", string.upper) .. "Panel", title, {
            pageKey         = key,
            defaultsButton  = true,
            defaultsTooltip = spec.defaultsTooltip
                or NS.L["Restore every setting on this page to its default, on this profile."],
        })
        ctx.panel.defaultsOnClick = function() H.RestoreDefaults(key, ctx) end
        H.SetRenderer(ctx, function(c)
            if spec.beforeRender then spec.beforeRender(c) end
            H.ClearScroll(c)
            if spec.header then H.PageHeader(c, spec.header) end
            H.RenderTabbedSchema(c, key, nil, nil, { tabs = spec.tabs, afterSubgroup = spec.afterSubgroup })
        end)
        return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, title)
    end)
end

local descriptor = {
    parentTitle   = NS.Constants.BRAND,
    mainPanelName = "CharacterLedgerMainPanel",
    addonName     = addonName,   -- the FOLDER (library-stack-§8), never a display label

    get          = function(path) return NS.GetSetting(path) end,
    set          = function(path, value) return NS.SetByPath(path, value) end,
    applyDefault = function(row) return NS.ApplyDefault(row) end,
    allRows      = function() return NS.Schema end,
    rowsForPage  = function(pageKey) return NS.SchemaForPage(pageKey) end,

    skipRestoreAll = vetoedFromResetAll,
    resetProfile   = function()
        local db = NS.db
        if db and db.ResetProfile then NS.ResetProfileCounted(db) end
    end,
    profilesPage = true,
    bulkBegin    = NS.SchemaRuntime.BulkBegin,
    bulkEnd      = NS.SchemaRuntime.BulkEnd,

    -- Colors are stored positionally, { r, g, b, a } (defaults/Profile.lua, the bar styles read c[1]..c[4]);
    -- a keyed table is still read, so a hand-edited value draws.
    colorDecode = function(c)
        c = type(c) == "table" and c or {}
        return c[1] or c.r or 1, c[2] or c.g or 1, c[3] or c.b or 1, c[4] or c.a or 1
    end,
    colorEncode = function(r, g, b, a) return { r, g, b, a or 1 } end,

    -- The landing body is the library's (options-ui-§5); NS.LANDING is declared in General.lua.
    buildMain     = function(ctx) NS.Helpers.BuildLandingPage(ctx, NS.LANDING) end,
    getLSM        = function() return LibStub("LibSharedMedia-3.0", true) end,
    scheduleTimer = function(fn, delay) return NS.addon:ScheduleTimer(fn, delay) end,
    validate      = function() NS.ValidateSchema() end,
    onAceGUI      = function(AceGUI) NS.AceGUI = AceGUI end,
    print         = function(line) NS.Print(line) end,
    debug         = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,
}

if not lib then
    -- The LOAD-COMPLETING stub (options-ui-§1): every member a page file touches at load, the
    -- composers hollow ({}), the global reset real, everything else a no-op or one honest line.
    local MISSING = NS.L["%s, so the settings panel is unavailable."]:format(NS.LIBKA0S_MISSING)
    local H = {}
    NS.Helpers = H
    H.LSMValues = function() return function() return {} end end
    for _, name in ipairs({ "ColorPair", "FontGroup", "BorderGroup", "BarGroup" }) do
        H[name] = function() return {} end
    end
    H.MasterControls = function() return {}, function() end end
    H.RestoreAllDefaults = function()
        NS.SchemaRuntime.BulkRun("reset", "all", function(info)
            for _, row in ipairs(NS.Schema) do
                if not vetoedFromResetAll(row) then NS.ApplyDefault(row) end
            end
            if NS.db and NS.db.ResetProfile then
                NS.ResetProfileCounted(NS.db)
                info.profileReset = true
            end
        end)
    end
    for _, name in ipairs({
        "CreatePanel", "EnsureDefaultsButton", "EnsureScroll", "ClearScroll", "Section", "AddSpacer",
        "AttachTooltip", "InlineButtonPair", "RenderField", "RenderGrid", "RenderRows", "RenderSchema",
        "SessionCheckbox", "RefreshAllPanels", "RestoreDefaults", "PatchAlwaysShowScrollbar",
        "SetRenderer", "SetChromeHeight", "TabStrip", "PageHeader", "RenderTabbedSchema",
        "ChoiceGrid", "IdInput", "IdList", "SelectTab", "NavRail", "LabelFont", "HideSkinPicker",
        "RefreshScalars", "SideTabs",
    }) do
        H[name] = function() end
    end
    H.ResolveId          = function() return nil end
    H.UnnamedCandidates  = function() return nil end
    H.ID_NAME_HINT       = {}
    H.KeybindingsTab     = function() return nil end
    H.KeybindRows        = function() return nil end
    H.KEYBINDS_UNCHANGED = ""
    H.StrataTooltip      = function() return "" end
    H.ResetAllTooltip    = function(tail) return type(tail) == "string" and tail or "" end
    H.AppearanceTab      = function() return { key = "Appearance", label = NS.L["Skin"], render = function() end } end
    H.AppearanceRows     = function() return nil end
    H.FadeRows           = function() return {} end   -- Options 9 appearance (LibKa0s v1.134.0): no Window tab rows
    H.SkinPicker         = function() return nil end
    H.SkinVerb           = function() return nil, "absent" end
    H.SkinNotice         = function() return nil, "unavailable" end
    H.SkinNoticeArm      = function()   -- Options 40 (LibKa0s v1.129.0): the notice's combat retry
        return { Ask = function() return nil, "unavailable" end, Cancel = function() end,
                 Pending = function() return false end }
    end
    H.PositionBlock      = function() return {}, function() end end
    H.RefuseInCombat     = function() return false end   -- Options 41 (LibKa0s v1.130.0): no lock to refuse through
    -- Options 42 / OptionsTabbed 4 (LibKa0s v1.137.0): no kept tabs, so a view switch just runs.
    H.ViewSwitch         = function(ctx, fn) if type(fn) == "function" then fn(ctx) end end
    H.ForgetTabs         = function() end
    H.KeepProbe          = function() end   -- OptionsTabbed 5 (LibKa0s v1.138.0): no kept body to probe
    -- OptionsTabbed 6 (LibKa0s v1.139.0): no kept body, so nothing is hung on one and a later fill just runs.
    H.KeepOwn            = function() return false end
    H.KeepDefer          = function()
        return function(fn) if type(fn) == "function" then fn() end return true end, function() end, false
    end
    -- OptionsSaveBox 1 (LibKa0s v1.151.0): no page, so no text box and no unsaved text to forget.
    H.SaveBox            = function() return nil end
    H.SaveBoxState       = function() return nil end
    H.DropSaveDrafts     = function() end
    H.__panels           = function() return {} end
    H.__panelFor         = function() return nil end
    NS.RegisterOptionsPage = function() end
    NS.CreateOptionsPanel  = function() NS.Print(MISSING) end
    NS.OpenOptionsPanel    = function() NS.Print(MISSING) end
    return
end

NS.Helpers = lib:New(descriptor)
local H = NS.Helpers
NS.RegisterOptionsPage = function(key, name, builder) H.RegisterOptionsPage(key, name, builder) end
NS.CreateOptionsPanel  = function() H.CreateOptionsPanel() end
NS.OpenOptionsPanel    = function() H.OpenOptionsPanel() end   -- the `config` verb and left-click
