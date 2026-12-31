-- tests/test_settings_rework.lua — the settings rework of 2026-12-09 (docs/settings-rework/2026-12-09/,
-- /dev-copilot:wow-settings-rework): each changed page's strip order and subsections, pinned. A page's
-- tab order is the declaration order of its groups (RenderTabbedSchema), and a subgroup split by
-- another draws its heading twice, so both are read straight off the schema. No schema path moved:
-- the rows only changed `page`, `group`, `subgroup`, `solo` and their declaration order.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local L = NS.L

local function aceGUI() return M.__libs["AceGUI-3.0"] end

--- `rows`' groups in declaration order.
local function groups(rows)
    local out, seen = {}, {}
    for _, r in ipairs(rows) do
        if r.group and not seen[r.group] then seen[r.group] = true; out[#out + 1] = r.group end
    end
    return out
end

--- Group `g`'s subgroups in declaration order, and whether each is one contiguous run.
local function subgroups(rows, g)
    local out, seen, last, split = {}, {}, nil, nil
    for _, r in ipairs(rows) do
        if r.group == g and r.subgroup ~= last then
            if r.subgroup and seen[r.subgroup] then split = r.subgroup end
            if r.subgroup and not seen[r.subgroup] then seen[r.subgroup] = true; out[#out + 1] = r.subgroup end
            last = r.subgroup
        end
    end
    return out, split
end

local function joined(t) return table.concat(t, " | ") end

local function page(key) return NS.SchemaForPage(key) end

test("settings rework: Layout's strip is All windows, one tab per window, then Detached windows", function()
    -- red under: a window's rows declared after Detached windows, or the old Window / Blocks / Block order tabs back
    local want = { L["All windows"] }
    for _, fid in ipairs(NS.FAMILY_ORDER) do want[#want + 1] = NS.Families[fid].short end
    want[#want + 1] = L["Detached windows"]
    assertEqual(joined(groups(page("layout"))), joined(want), "the strip")
    assertEqual(#want, 8, "eight labels, the options-ui-§13 ceiling")
end)

test("settings rework: each Layout tab's subsections, in order, each one contiguous", function()
    -- red under: a block's rows split by another subsection, or a stem that restates its tab
    local rows = page("layout")
    local WANT = {
        [L["All windows"]] = { L["Spacing and clicks"], L["Row tooltip"], L["Block order"] },
        [L["Professions"]] = { L["Window"], L["Primary"], L["Secondary"], L["Gathering hints"] },
        [L["Skills"]] = { L["Window"], L["Weapons"], L["Other skills"] },
        [L["Character Stats"]] = { L["Window"], L["Base and Combat"], L["Spell and Regen"], L["Defense and Resists"], L["Utility"] },
        [L["Currencies"]] = { L["Window"], L["Block"] },
        [L["Reputations"]] = { L["Window"], L["Block"] },
        [L["Statistics"]] = { L["Window"], L["Block"] },
        [L["Detached windows"]] = { L["Window"], L["Background"], L["Border"] },
    }
    for g, want in pairs(WANT) do
        local got, split = subgroups(rows, g)
        assertEqual(joined(got), joined(want), g .. ": its subsections")
        assertTrue(split == nil, g .. ": " .. tostring(split) .. " is split")
    end
    local unlearned = NS.FindSchemaRow("skills.showUnlearned")
    assertEqual(unlearned.group .. " > " .. unlearned.subgroup, L["Skills"] .. " > " .. L["Window"],
        "Show unlearned skills ends the Skills window's Window subsection")
end)

test("settings rework: All windows draws Spacing and clicks, then Block order's heading and its drag list once", function()
    -- red under: the afterSubgroup hook keyed by another name, or the list drawing its own second heading
    local panel = M.__subcategories["Layout"]
    panel:Show()
    panel:__fire("OnShow")
    M.__fireTimers()
    NS.Helpers.SelectTab("layout", L["All windows"])
    M.__fireTimers()
    local from = #aceGUI().__created
    NS.Helpers.RefreshAllPanels()
    M.__fireTimers()
    local heads, labels = {}, 0
    local list = aceGUI().__created
    for i = from + 1, #list do
        local w = list[i]
        if not w.__released then
            if w.type == "Heading" then heads[#heads + 1] = w.text end
        end
    end
    -- FU-CL-BOX: the rows are the page's pooled list's, bound again by this render, not created by it.
    local order = NS.OptionsList.For(NS.Helpers.__panelFor("layout"), "order")
    for _, s in ipairs(NS.OptionsList.Shown(order)) do
        if s.label.type == "CharacterLedgerListLabel" then labels = labels + 1 end
    end
    panel:Hide()
    panel:__fire("OnHide")
    M.__fireTimers()
    assertEqual(joined(heads), joined({ L["Spacing and clicks"], L["Row tooltip"], L["Block order"] }), "the tab's headings")
    assertEqual(labels, #NS.BLOCKS, "one boxed row per block")
end)

test("settings rework: Broker > Tooltip opens on Style and size, then one subsection per feed, the trees merged", function()
    -- red under: the style rows registered after the section switches, or the three one-row tree subsections back
    local rows = page("broker")
    assertEqual(joined(groups(rows)), joined({ L["Feed"], L["Tooltip"] }), "the schema groups (Pins is a host tab)")
    assertEqual(joined(subgroups(rows, L["Feed"])), joined({ L["What each feed shows"], L["Skill-up flash"] }),
        "the Feed tab's subsections (settings review D-7)")
    local got, split = subgroups(rows, L["Tooltip"])
    assertEqual(joined(got), joined({ L["Style and size"], L["Professions"], L["Skills"], L["Character Stats"],
        L["Currencies, reputations and statistics"] }), "the Tooltip tab's subsections")
    assertTrue(split == nil, "no subsection split")
    assertEqual(NS.FindSchemaRow("tooltips.ldb.style").page, "broker", "Tooltip style is on the Broker page")
end)

test("settings rework: Bars keeps its strip; each tooltip tab's Size holds its bar width and font size", function()
    -- red under: a moved row stamped to another page (its Defaults would miss it), or the LDB note unheaded
    assertEqual(joined(groups(page("bars"))), joined({ L["Main window"], L["Detached windows"],
        L["Main window tooltip"], L["LDB tooltip"], L["Journal"] }), "the strip")
    local note
    for _, r in ipairs(page("bars")) do
        if r.type == "note" and r.subgroup == L["Size"] then note = r end
    end
    assertTrue(note ~= nil, "the LDB Size note is under the Size heading (options-ui-§7)")
    assertEqual(note.group, L["LDB tooltip"], "on the LDB tooltip tab")
    assertEqual(note.shownWhen.path .. "=" .. note.shownWhen.equals, "tooltips.ldb.style=window", "shown in the Main window style")
end)

test("settings rework: the Alerts tab's four subjects, each under its heading", function()
    -- red under: an unheaded run left on the Alerts tab (options-ui-§7), or Play a sound on skill up back under Skill ups
    local rows = page("alerts")
    assertEqual(joined(groups(rows)), joined({ L["Alerts"], L["Muted weapons"] }), "the strip")
    local got, split = subgroups(rows, L["Alerts"])
    assertEqual(joined(got), joined({ L["Rank and currency caps"], L["Weapon skills"], L["Skill ups"], L["Sound"], L["Toasts"] }),
        "the subsections")
    assertTrue(split == nil, "no subsection split")
    for _, r in ipairs(rows) do
        if r.group == L["Alerts"] and not r.skipRender then assertTrue(r.subgroup ~= nil, r.path .. " has a heading") end
    end
end)

test("settings rework: Trainers and Waypoints head every row; Show all trainers leads the popup, solo", function()
    -- red under: Show all trainers left unheaded, or the arrow's heading restating the Waypoints tab
    local rows = page("trainers")
    assertEqual(joined(subgroups(rows, L["Trainers"])), L["Trainer popup"], "the Trainers tab")
    local wp = subgroups(rows, L["Waypoints"])
    assertEqual(wp[1], L["Map pin and chat"], "the Waypoints tab opens on the map pin and chat")
    assertEqual(wp[2], L["Arrow"], "then the arrow")
    local show = NS.FindSchemaRow("trainers.showAll")
    assertTrue(show.solo == true and show.subgroup == L["Trainer popup"], "solo, so the swatch keeps its companion")
    for _, r in ipairs(rows) do assertTrue(r.subgroup ~= nil, tostring(r.path) .. " has a heading") end
end)

test("settings rework: the dependent rows name their parent, the moved rows their new place (options-ui-§21)", function()
    -- red under: a retired page or tab name left in a player-facing string, or a tail missing
    assertTrue(NS.FindSchemaRow("alerts.weaponMuted.bows").desc:find("Needs Weapon skill alert. (Alerts > Alerts)", 1, true) ~= nil,
        "a Muted weapons row names its parent and its tab")
    assertTrue(NS.FindSchemaRow("alerts.skillUpSound").desc:find("Needs Skill-up alert.", 1, true) ~= nil,
        "Play a sound on skill up names its parent")
    assertTrue(NS.FindSchemaRow("alerts.sound").desc:find("currency cap", 1, true) ~= nil,
        "Play a sound names the three toasts it reaches")
    local RETIRED = { "Tooltips >", "Tooltips page", "Skills page", "Skills > General", "Layout > Window",
                      "Layout > Blocks", "Layout > Block order", "Waypoint arrow", "Blocks tab" }
    for _, r in ipairs(NS.Schema) do
        for _, s in ipairs({ r.label or "", r.desc or "", r.text or "" }) do
            for _, gone in ipairs(RETIRED) do
                assertTrue(not s:find(gone, 1, true), tostring(r.path or r.group) .. " names " .. gone)
            end
        end
    end
end)
