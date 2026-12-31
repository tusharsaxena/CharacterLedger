-- tests/test_settings_review.lua — the settings review of 2026-12-30 (docs/settings/2026-12-30/,
-- /dev-copilot:wow-settings): each decision's rows, their place, their words and what they do. The strips
-- and subsections the rework pinned stay in tests/test_settings_rework.lua.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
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

--- What a row's tooltip reads at the hover, the library's default sentence included.
local function tip(path)
    local r = assert(NS.FindSchemaRow(path), path)
    return M.LibStub("LibKa0s-Options-1.0").__withDefault(r, r.tooltip or r.desc)
end

--- Run fn with a stored copy of `keys` (paths) put back after, whatever it raises.
local function restoring(keys, fn)
    local saved = {}
    for i, p in ipairs(keys) do saved[i] = NS.GetSetting(p) end
    local ok, err = pcall(fn)
    for i, p in ipairs(keys) do NS.SetByPath(p, saved[i]) end
    if not ok then error(err, 0) end
end

--- Whether the row at `path` is grayed now.
local function grayed(path)
    local r = assert(NS.FindSchemaRow(path), path)
    local cond = r.disabledIf
    if type(cond) == "function" then return cond(r) and true or false end
    return cond ~= nil and NS.GetSetting(cond) and true or false
end

--- `f` keeping the scale it is given (the base mock's GetScale answers no number).
local function scaled(f)
    rawset(f, "SetScale", function(self, v) rawset(self, "__scaleSet", v) end)
    rawset(f, "GetScale", function(self) return rawget(self, "__scaleSet") or 1 end)
    return f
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

-- ── D-1: the alert toasts ────────────────────────────────────────────────────────────────────

local TOAST_KEYS = { "alerts.toastSeconds", "alerts.skillUpSeconds", "alerts.toastScale", "alerts.capChat",
                     "alerts.soundChannel", "alerts.sound", "alerts.skillUp", "alerts.weapon" }

--- Run fn(A, printed) on a live toast instance of its own, a craft at its cap standing in the model.
local function withToast(fn)
    local A = NS.Alerts
    local savedToast, savedSkill = A.toast, NS.SkillData
    local e = { key = "leatherworking", name = "Leatherworking", category = "primary", kind = "craft", rank = 150,
                max = 150, learned = true }
    NS.SkillData = setmetatable({ Get = function(_, key) return key == e.key and e or nil end }, { __index = savedSkill })
    A.toast = A.NewToast()
    A.Reset()
    local before = #M.__printed()
    local ok, err = pcall(restoring, TOAST_KEYS, function()
        fn(A, function() return #M.__printed() - before end, e)
    end)
    A.toast:Clear()
    NS.SkillData, A.toast = savedSkill, savedToast
    A.Reset()
    if not ok then error(err, 0) end
end

--- The seconds of the next toast's countdown, read off the timer the shell starts.
local function lifeOf(fn)
    local seconds
    local make = M.C_Timer.NewTimer
    M.C_Timer.NewTimer = function(s, cb) seconds = seconds or s return make(s, cb) end
    local ok, err = pcall(fn)
    M.C_Timer.NewTimer = make
    if not ok then error(err, 0) end
    return seconds
end

test("settings review D-1: the toast rows default to what a toast did before them", function()
    -- red under: a default other than the value it replaced, or a literal left in modules/Alerts.lua
    local d = NS.defaults.profile.alerts
    assertEqual(d.toastSeconds, 8)
    assertEqual(d.skillUpSeconds, 4)
    assertEqual(d.toastScale, 1)
    assertEqual(d.capChat, true)
    assertEqual(d.soundChannel, "Master")
    assertTrue(NS.Alerts.SKILLUP_SECONDS == nil, "the skill-up toast's life is the setting's alone")
    withToast(function(A, printed, e)
        A.toast:Clear()
        assertEqual(lifeOf(function() A.CheckCap(e) end), 8, "a rank cap toast")
        local f = scaled(A.toast:FrameFor("cap:leatherworking:150"))
        A.Refresh()
        assertEqual(f:GetScale(), 1)
        assertEqual(printed(), 1, "and its chat line")
        A.toast:Clear()
        assertEqual(lifeOf(function() A.CheckSkillUp(e) end), 4, "a skill-up toast")
    end)
end)

test("settings review D-1: each duration, the scale and the channel reach the toast", function()
    -- red under: a duration getter reading one key for both kinds, a scale read at the build, or PlaySound's channel fixed
    withToast(function(A, _, e)
        NS.SetByPath("alerts.toastSeconds", 12)
        NS.SetByPath("alerts.skillUpSeconds", 10)
        assertEqual(lifeOf(function() A.CheckCap(e) end), 12)
        assertEqual(lifeOf(function() A.CheckSkillUp(e) end), 10)
        local up = scaled(A.toast:FrameFor("skillup"))
        NS.SetByPath("alerts.toastScale", 1.5)
        assertEqual(up:GetScale(), 1.5, "a toast already up grows at once")
        A.toast:Clear()
        local channel
        local play, kit = M.PlaySound, M.SOUNDKIT
        M.PlaySound, M.SOUNDKIT = function(_, c) channel = c end, { UI_EPICLOOT_TOAST = 1 }
        NS.SetByPath("alerts.sound", true)
        NS.SetByPath("alerts.soundChannel", "Dialog")
        A.Reset()
        local ok, err = pcall(A.CheckCap, e)
        M.PlaySound, M.SOUNDKIT = play, kit
        assertTrue(ok, tostring(err))
        assertEqual(channel, "Dialog", "the alert plays on the picked channel")
    end)
end)

test("settings review D-1: Print rank cap alerts in chat off keeps the toast and drops the line", function()
    -- red under: CheckCap printing whatever the row says
    withToast(function(A, printed, e)
        NS.SetByPath("alerts.capChat", false)
        assertTrue(A.CheckCap(e), "it alerted")
        assertTrue(A.toast:FrameFor("cap:leatherworking:150") ~= nil, "the toast is up")
        assertEqual(printed(), 0, "no chat line")
    end)
end)

test("settings review D-1: the rows, their bounds, their place and their words", function()
    -- red under: a slider that takes a value past its ends from the slash, or a tooltip out of order
    local rows = section("alerts", L["Alerts"], L["Toasts"])
    assertEqual(#rows, 3)
    assertEqual(rows[1].path .. " " .. rows[2].path .. " " .. rows[3].path,
        "alerts.toastSeconds alerts.skillUpSeconds alerts.toastScale")
    assertEqual(section("alerts", L["Alerts"], L["Rank and currency caps"])[2].path, "alerts.capChat")
    assertEqual(section("alerts", L["Alerts"], L["Sound"])[3].path, "alerts.soundChannel")
    restoring(TOAST_KEYS, function()
        for path, ends in pairs({ ["alerts.toastSeconds"] = { 1, 30 }, ["alerts.toastScale"] = { 0.5, 2 } }) do
            NS.Slash:OnSlash("set " .. path .. " 500")
            assertTrue(NS.GetSetting(path) <= ends[2], path .. " holds its top")
            NS.Slash:OnSlash("set " .. path .. " 0")
            assertTrue(NS.GetSetting(path) >= ends[1], path .. " holds its bottom")
        end
    end)
    assertEqual(tip("alerts.toastSeconds"),
        "How long a rank cap, weapon skill or currency cap toast lasts. Default: 8 seconds.")
    assertEqual(tip("alerts.skillUpSeconds"), "How long a skill-up toast lasts. Default: 4 seconds. Needs Skill-up alert.")
    assertEqual(tip("alerts.capChat"), "Also print the alert and its trainer in chat. Default: on. Needs Rank cap alert.")
    assertEqual(tip("alerts.soundChannel"),
        "The game's volume slider the sound follows. Default: Master. Needs Play a sound or Play a sound on skill up.")
end)

test("settings review D-13: the rows under an alert gray while it is off, and say so last", function()
    -- red under: a dependent row left live, or its "Needs ..." before its default
    local KEYS = { "alerts.cap", "alerts.weapon", "alerts.skillUp", "alerts.currencyCap", "alerts.sound", "alerts.skillUpSound" }
    restoring(KEYS, function()
        for _, k in ipairs(KEYS) do NS.SetByPath(k, true) end
        local UNDER = {
            ["alerts.cap"] = { "alerts.capChat" },
            ["alerts.weapon"] = { "alerts.weaponMode", "alerts.weaponGap", "alerts.weaponMuted.bows" },
            ["alerts.skillUp"] = { "alerts.skillUpScope", "alerts.skillUpSound", "alerts.skillUpSeconds" },
        }
        for parent, rows in pairs(UNDER) do
            for _, path in ipairs(rows) do
                assertTrue(not grayed(path), path .. " is live while " .. parent .. " is on")
                NS.SetByPath(parent, false)
                assertTrue(grayed(path), path .. " grays with " .. parent .. " off")
                NS.SetByPath(parent, true)
            end
        end
        NS.SetByPath("alerts.cap", false)
        NS.SetByPath("alerts.weapon", false)
        assertTrue(not grayed("alerts.sound"), "one alert left on: the sound row is live")
        NS.SetByPath("alerts.currencyCap", false)
        assertTrue(grayed("alerts.sound"), "none of its three alerts is on")
        assertTrue(not grayed("alerts.soundChannel"))
        NS.SetByPath("alerts.sound", false)
        NS.SetByPath("alerts.skillUpSound", false)
        assertTrue(grayed("alerts.soundChannel"), "no sound to follow a slider")
    end)
    assertEqual(tip("alerts.weaponGap"),
        "How far below its cap a weapon skill must be before it alerts. Default: 25. Needs Weapon skill alert.")
    assertEqual(tip("alerts.weaponMuted.bows"),
        "Never alert for this weapon, whatever its gap. Default: off. Needs Weapon skill alert. (Alerts > Alerts)")
end)
