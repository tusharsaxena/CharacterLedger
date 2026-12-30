-- tests/test_settings_review.lua — the settings review of 2026-12-30 (docs/settings/2026-12-30/,
-- /dev-copilot:wow-settings): each decision's rows, their place, their words and what they do. The strips
-- and subsections the rework pinned stay in tests/test_settings_rework.lua.
local T = _G.CL_TEST
local NS = T.NS
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local L = NS.L

--- The drawn rows of one subsection, in declaration order.
local function section(page, group, subgroup)
    local out = {}
    for _, r in ipairs(NS.SchemaForPage(page)) do
        if r.group == group and r.subgroup == subgroup and not r.skipRender then out[#out + 1] = r end
    end
    return out
end

test("settings review D-7: one section holds the six feed texts, each row named for its feed", function()
    -- red under: a subsection per feed again, or two rows that read alike under one heading
    local rows = section("broker", L["Feed"], L["What each feed shows"])
    assertEqual(#rows, 2 * #NS.FAMILY_ORDER, "a picker and a box per feed")
    for i, fid in ipairs(NS.FAMILY_ORDER) do
        local short, base = NS.Families[fid].short, "broker.feeds." .. fid
        local picker, box = rows[2 * i - 1], rows[2 * i]
        assertEqual(picker.path, base .. ".preset", "the paths did not move")
        assertEqual(box.path, base .. ".template")
        assertEqual(picker.label, L["%s feed text"]:format(short))
        assertEqual(box.label, L["%s custom text"]:format(short))
        assertTrue(picker.wide and box.wide, "a preset names its text and its tokens: full width")
        assertEqual(box.shownWhen.path, picker.path, "the box follows its own picker")
    end
    assertEqual(#section("broker", L["Feed"], L["Skill-up flash"]), 1, "the flash keeps its heading")
end)
