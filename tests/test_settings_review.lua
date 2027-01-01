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

-- ── D-2: the Journal window's scale, opacity and strata ──────────────────────────────────────

local JOURNAL_KEYS = { "journal.scale", "journal.alpha", "journal.strata" }

--- Run fn(J, f, calls) with the Journal up, its scale recorded and its SetPoint calls in `calls`.
local function withJournal(fn)
    local J, j = NS.Journal, NS.db.profile.journal
    local point, size = j.point, j.size
    j.point, j.size = false, false
    J.Show()
    local f, calls = scaled(J.Frame()), {}
    rawset(f, "SetPoint", function(_, ...) calls[#calls + 1] = { ... } end)
    local ok, err = pcall(restoring, JOURNAL_KEYS, function() fn(J, f, calls) end)
    for _, k in ipairs({ "SetPoint", "GetPoint", "GetLeft", "GetTop", "SetScale", "GetScale", "SetResizeBounds", "SetSize" }) do rawset(f, k, nil) end
    j.point, j.size = point, size
    J.ResetPosition()
    J.Hide()
    if not ok then error(err, 0) end
end

test("settings review D-2: the Journal's look defaults to what it was before the rows", function()
    -- red under: a default that changes the Journal for a player who touched nothing
    local d = NS.defaults.profile.journal
    assertEqual(d.scale, 1)
    assertEqual(d.alpha, 1)
    assertEqual(d.strata, NS.Constants.LAYERS.STRATA.WINDOW)
    withJournal(function(J, f, calls)
        J.ApplyGeometry()
        assertEqual(f:GetScale(), 1)
        assertEqual(f:GetFrameStrata(), "MEDIUM")
        assertEqual(calls[#calls][1], "CENTER")
    end)
end)

test("settings review D-2: scale, opacity and strata reach the open Journal; opacity rests through the fade", function()
    -- red under: a row whose write waits for the next show, or SetAlpha on the frame past its fader
    withJournal(function(_, f)
        local rested
        local set = NS.Fade.SetAlpha
        NS.Fade.SetAlpha = function(frame, a) if frame == f then rested = a end set(frame, a) end
        local ok, err = pcall(function()
            NS.SetByPath("journal.scale", 1.3)
            NS.SetByPath("journal.alpha", 0.5)
            NS.SetByPath("journal.strata", "HIGH")
        end)
        NS.Fade.SetAlpha = set
        assertTrue(ok, tostring(err))
        assertEqual(f:GetScale(), 1.3)
        assertEqual(rested, 0.5)
        assertEqual(f:GetFrameStrata(), "HIGH")
        NS.db.profile.journal.strata = "TOOLTIP"
        NS.Journal.ApplyGeometry()
        assertEqual(f:GetFrameStrata(), "MEDIUM", "a value the row never offers reads as the default")
    end)
end)

test("settings review D-2: a drag at another scale is saved in the screen's units and comes back where it was", function()
    -- red under: the point stored in the frame's own units, so the next scale moves the Journal
    withJournal(function(J, f, calls)
        NS.SetByPath("journal.scale", 2)
        rawset(f, "GetPoint", function() return "TOPLEFT", M.UIParent, "BOTTOMLEFT", 150, 350 end)
        f:GetScript("OnDragStop")(f)
        local p = NS.db.profile.journal.point
        assertEqual(p.x .. "," .. p.y, "300,700", "its top left corner on the screen")
        J.ApplyGeometry()
        local at = calls[#calls]
        assertEqual(at[4] .. "," .. at[5], "150,350", "back where it was at the same scale")
        NS.SetByPath("journal.scale", 1)
        at = calls[#calls]
        assertEqual(at[4] .. "," .. at[5], "300,700", "and the same corner at another")
    end)
end)

test("settings review D-2: the grip and a saved size stop at the screen, in the window's own units", function()
    -- red under: a screen cap in UIParent's units, which lets the Journal at scale 2 grow past it
    withJournal(function(J, f)
        M.UIParent:__setGeom(2400, 1200)
        local bounds, size
        rawset(f, "SetResizeBounds", function(_, ...) bounds = { ... } end)
        rawset(f, "SetSize", function(_, w, h) size = w .. "x" .. h end)
        NS.db.profile.journal.size = { w = 2000, h = 1000 }
        NS.SetByPath("journal.scale", 2)
        M.UIParent.__geomLive = nil
        assertEqual(bounds and (bounds[3] .. "x" .. bounds[4]), "1200x600", "the grip's most")
        assertEqual(size, "1200x600", "the saved size, held on the screen")
        assertEqual(NS.db.profile.journal.size.w, 2000, "the stored size is the player's still")
        assertEqual(J.MIN_W, bounds[1], "the least is unchanged")
    end)
end)

test("settings review D-2: the Journal page's two sections, their bounds and their words", function()
    -- red under: the three rows of before left unheaded beside the new section (options-ui-§7)
    local log, win = section("journal", L["Journal"], L["Log and alts"]), section("journal", L["Journal"], L["Window"])
    assertEqual(#log, 3)
    assertEqual(#win, 3)
    assertEqual(win[1].path .. " " .. win[2].path .. " " .. win[3].path, "journal.scale journal.alpha journal.strata")
    assertTrue(win[2].isPercent, "an opacity reads out in percent")
    assertEqual(#win[3].values, #NS.Constants.LAYERS.STRATA_CHOICES)
    restoring(JOURNAL_KEYS, function()
        NS.Slash:OnSlash("set journal.scale 9")
        assertTrue(NS.GetSetting("journal.scale") <= 2)
        NS.Slash:OnSlash("set journal.strata TOOLTIP")
        assertEqual(NS.GetSetting("journal.strata"), "MEDIUM", "a layer the row does not offer is refused")
    end)
    assertEqual(tip("journal.scale"), "Scales the Journal window. Master scale does not reach it. Default: 1.")
    assertEqual(tip("journal.alpha"), "Opacity of the Journal window. Master opacity does not reach it. Default: 100%.")
    local strata = tip("journal.strata")
    assertEqual(strata:find("Which layer the Journal draws in. A higher layer draws over a lower one. ", 1, true), 1)
    assertEqual(strata:sub(-16), "Default: Medium.")
    assertTrue(strata:find(NS.Helpers.StrataTooltip(NS.Constants.LAYERS.STRATA_CHOICES), 1, true) ~= nil,
        "the library's list of layers (frame-layering-§1)")
end)

test("settings review D-14: every Journal row says its default", function()
    -- red under: a page registered past NS.SayDefaults
    assertTrue(tip("journal.keep"):sub(-13) == "Default: 500.", tip("journal.keep"))
    assertTrue(tip("journal.range"):find("Default: All time.", 1, true) ~= nil, tip("journal.range"))
    assertTrue(tip("journal.filter"):find("Default: Primary", 1, true) ~= nil, tip("journal.filter"))
end)

-- ── D-3: the trainer popup's scale and greatest height ───────────────────────────────────────

local POPUP_KEYS = { "trainers.popupScale", "trainers.popupMaxHeight" }

--- Run fn(P, f, calls) with the popup up on Fist Weapons, its scale, height and SetPoint calls recorded.
local function withPopup(fn)
    local P = NS.TrainerPopup
    P.Show("fistWeapons")
    local f, calls = scaled(P.Frame()), {}
    rawset(f, "SetHeight", function(self, h) rawset(self, "__heightSet", h) end)
    rawset(f, "SetPoint", function(_, ...) calls[#calls + 1] = { ... } end)
    local ok, err = pcall(restoring, POPUP_KEYS, function() fn(P, f, calls) end)
    for _, k in ipairs({ "SetHeight", "SetPoint", "SetScale", "GetScale", "GetLeft", "GetTop" }) do rawset(f, k, nil) end
    P.Hide()
    if not ok then error(err, 0) end
end

test("settings review D-3: the popup opens at scale 1 and grows to 600 by default", function()
    -- red under: a default that lays the popup out another way
    local d = NS.defaults.profile.trainers
    assertEqual(d.popupScale, 1)
    assertEqual(d.popupMaxHeight, 600)
    assertTrue(NS.TrainerPopup.MAX_HEIGHT == nil, "no second copy of the height in the module")
    withPopup(function(P, f)
        P.Relayout()
        assertEqual(f:GetScale(), 1)
        assertTrue(rawget(f, "__heightSet") <= 600)
        assertEqual(select(2, P.Scroll()), 0, "everything fits")
    end)
end)

test("settings review D-3: a lower maximum scrolls the open popup, and a new scale keeps its corner", function()
    -- red under: a write read at the next open only, or a scale that moves the popup under the pointer
    withPopup(function(P, f, calls)
        NS.SetByPath("trainers.popupMaxHeight", 200)
        assertEqual(rawget(f, "__heightSet"), 200, "the window stops at the maximum, at once")
        assertTrue(select(2, P.Scroll()) > 0, "and the trainers scroll")
        rawset(f, "GetLeft", function() return 300 end)
        rawset(f, "GetTop", function() return 600 end)
        NS.SetByPath("trainers.popupScale", 1.5)
        assertEqual(f:GetScale(), 1.5)
        local at = calls[#calls]
        assertEqual(at[1] .. " " .. at[4] .. "," .. at[5], "TOPLEFT 200,400", "300,600 on the screen still")
        P.Hide()
        NS.SetByPath("trainers.popupScale", 1)
        P.Show("fistWeapons")
        assertEqual(f:GetScale(), 1, "a scale set while it was closed is there at the next open")
    end)
end)

test("settings review D-3, D-15: the Trainers tab's rows, their bounds and their words", function()
    -- red under: the swatch parted from its class color companion (options-ui-§17), or a row with no default said
    local rows = section("trainers", L["Trainers"], L["Trainer popup"])
    local paths = {}
    for i, r in ipairs(rows) do paths[i] = r.path end
    assertEqual(table.concat(paths, " "), "trainers.showAll trainers.popupScale trainers.popupMaxHeight "
        .. "trainers.nameColor trainers.useClassColorName trainers.nameColorFromSkin")
    restoring(POPUP_KEYS, function()
        NS.Slash:OnSlash("set trainers.popupMaxHeight 5000")
        assertTrue(NS.GetSetting("trainers.popupMaxHeight") <= 1000)
        NS.Slash:OnSlash("set trainers.popupScale 0")
        assertTrue(NS.GetSetting("trainers.popupScale") >= 0.5)
    end)
    assertEqual(tip("trainers.popupScale"), "Scales the trainer popup. Master scale does not reach it. Default: 1.")
    assertEqual(tip("trainers.popupMaxHeight"),
        "The tallest the trainer popup grows; past it, the trainers scroll. Default: 600 px.")
    assertEqual(tip("trainers.nameColor"):sub(1, 76),
        "The color the trainer's name is drawn in, in the trainer popup. Not read whi")
    for path, said in pairs({ ["trainers.showAll"] = "off", ["trainers.nameColorFromSkin"] = "on",
                              ["waypoints.provider"] = "Automatic", ["waypoints.announce"] = "on", ["waypoints.arrow"] = "on" }) do
        assertTrue(tip(path):find("Default: " .. said .. ".", 1, true) ~= nil, path .. ": " .. tip(path))
    end
end)

-- ── D-4: what the row tooltip shows ──────────────────────────────────────────────────────────

local TIP_KEYS = { "tooltips.row.show", "tooltips.row.hints" }

local function bowsEntry()
    return { key = "bows", name = "Bows", category = "weapon", kind = "weapon", rank = 80, max = 130, modifier = 0,
             tempPoints = 0, learned = true }
end

local function miningEntry()
    return { key = "mining", name = "Mining", category = "primary", rank = 80, max = 150, modifier = 0,
             tempPoints = 0, learned = true }
end

--- How many lines, dividers and "Right-click" hints a list of tooltip lines holds.
local function shape(lines)
    local dividers, hints = 0, 0
    for _, l in ipairs(lines) do
        if l.divider then dividers = dividers + 1 end
        if type(l.left) == "string" and l.left:find(L["Right-click"], 1, true) then hints = hints + 1 end
    end
    return #lines, dividers, hints
end

test("settings review D-4: Show click hints off drops the hint lines and their divider alone", function()
    -- red under: hintLines writing whatever the row says, or its divider left behind as a bare rule
    assertEqual(NS.defaults.profile.tooltips.row.show, true)
    assertEqual(NS.defaults.profile.tooltips.row.hints, true)
    restoring(TIP_KEYS, function()
        local unlearned = bowsEntry()
        unlearned.learned = false
        for name, e in pairs({ skill = bowsEntry(), unlearned = unlearned }) do
            local n, d, h = shape(NS.RowTooltip.Lines(e, "skill", "row"))
            assertEqual(h, 1, name .. ": the hints show by default")
            NS.SetByPath("tooltips.row.hints", false)
            local n2, d2, h2 = shape(NS.RowTooltip.Lines(e, "skill", "row"))
            assertEqual(h2, 0, name .. ": no hint")
            assertEqual(d - d2, 1, name .. ": one divider fewer")
            assertEqual(n - n2, 2, name .. ": and nothing else")
            NS.SetByPath("tooltips.row.hints", true)
        end
    end)
end)

test("settings review D-4: Show row tooltips off opens none; a profile switch reads the new profile's", function()
    -- red under: ShowEntry past the switch, or a cached switch that outlives its profile
    local owned = 0
    local tooltip = M.GameTooltip
    M.GameTooltip = setmetatable({ SetOwner = function(_, ...) owned = owned + 1 return tooltip:SetOwner(...) end },
        { __index = tooltip })
    local host = M.CreateFrame("Frame", nil, M.UIParent)
    local db, was = NS.db, NS.db:GetCurrentProfile()
    local ok, err = pcall(restoring, TIP_KEYS, function()
        NS.RowTooltip.ShowEntry(host, miningEntry(), "skill")
        assertEqual(owned, 1, "on: it opens")
        NS.SetByPath("tooltips.row.show", false)
        NS.RowTooltip.ShowEntry(host, miningEntry(), "skill")
        assertEqual(owned, 1, "off: it does not")
        db:SetProfile("SettingsReviewTip")
        NS.RowTooltip.ShowEntry(host, miningEntry(), "skill")
        assertEqual(owned, 2, "the new profile's switch is on")
        db:SetProfile(was)
        NS.RowTooltip.ShowEntry(host, miningEntry(), "skill")
        assertEqual(owned, 2, "and the old one's is off still")
    end)
    if db:GetCurrentProfile() ~= was then db:SetProfile(was) end
    db:DeleteProfile("SettingsReviewTip", true)
    M.GameTooltip = tooltip
    if not ok then error(err, 0) end
end)

test("settings review D-4: with row tooltips off a hovered row still arms its click overlay", function()
    -- red under: the row's OnEnter returning with the tooltip, before the crafting overlay is laid
    local W, SO = NS.MainWindow, NS.SecureOverlay
    NS.Preview.Apply(true)
    W.Show()
    restoring(TIP_KEYS, function()
        NS.SetByPath("tooltips.row.show", false)
        local synced
        local hover, kindFor = SO.Hover, SO.KindFor
        SO.Hover = function() synced = true end
        SO.KindFor = function() return "act" end
        local row = W.Rows()[1]
        local ok, err = pcall(row:GetScript("OnEnter"), row)
        SO.Hover, SO.KindFor = hover, kindFor
        assertTrue(ok, tostring(err))
        assertTrue(synced, "the overlay is laid")
        row:GetScript("OnLeave")(row)
    end)
    W.Hide()
    NS.Preview.Apply(false)
end)

test("settings review D-4: the Row tooltip section, after Spacing and clicks, and its words", function()
    -- red under: the hints row live while there is no tooltip to hint in
    local rows = section("layout", L["All windows"], L["Row tooltip"])
    assertEqual(#rows, 2)
    assertEqual(rows[1].path .. " " .. rows[2].path, "tooltips.row.show tooltips.row.hints")
    restoring(TIP_KEYS, function()
        assertTrue(not grayed("tooltips.row.hints"))
        NS.SetByPath("tooltips.row.show", false)
        assertTrue(grayed("tooltips.row.hints"))
    end)
    assertEqual(tip("tooltips.row.hints"), "Show what a click, a shift-click and a right-click do at the foot of the "
        .. "tooltip. Default: on. Needs Show row tooltips.")
end)

-- ── D-9: the Layout page's words, and what a docked block's rows do ──────────────────────────

test("settings review D-9: a docked block's lock, scale and width gray, and say why", function()
    -- red under: a row that acts on the detached window alone left live while the block is docked
    local B = "layout.blocks.weapon."
    restoring({ B .. "docked" }, function()
        for _, key in ipairs({ "locked", "scale", "width", "belowCapOnly" }) do
            NS.SetByPath(B .. "docked", true)
            assertTrue(grayed(B .. key), key .. " grays while docked")
            assertTrue(tip(B .. key):find("Not read while Dock in the window is on. Default: ", 1, true) ~= nil,
                key .. " says so, before its default (options-ui-§32)")
            NS.SetByPath(B .. "docked", false)
            assertTrue(not grayed(B .. key), key .. " is live while detached")
        end
        assertTrue(not grayed(B .. "sort") and not grayed(B .. "filter"), "what a docked block reads stays live")
    end)
end)

test("settings review D-9: the detached border's style and thickness gray while neither is read", function()
    -- red under: a dim on Use the skin's border alone, or Border color losing its own
    local D = "layout.detached."
    restoring({ D .. "border", D .. "borderFromSkin" }, function()
        for _, key in ipairs({ "borderStyle", "borderSize" }) do
            NS.SetByPath(D .. "border", true)
            NS.SetByPath(D .. "borderFromSkin", true)
            assertTrue(grayed(D .. key), key .. ": the skin's border is drawn")
            NS.SetByPath(D .. "borderFromSkin", false)
            assertTrue(not grayed(D .. key), key .. ": its own is")
            NS.SetByPath(D .. "border", false)
            assertTrue(grayed(D .. key), key .. ": none is")
        end
    end)
end)

test("settings review D-9: the strata, opacity and spacing rows read as the glossary has them", function()
    -- red under: "This window's layer. The layer this frame draws in.", or an opacity read as 0.85
    assertEqual(tip("windows.skills.strata"):find("Which layer this window draws in. A higher layer draws over a lower one. ",
        1, true), 1)
    assertEqual(tip("layout.detachedStrata"):find("Which layer a detached block draws in. A higher layer draws over a "
        .. "lower one. ", 1, true), 1)
    assertEqual(tip("windows.skills.strata"):sub(-16), "Default: Medium.")
    assertTrue(NS.FindSchemaRow("layout.detached.alpha").isPercent)
    assertEqual(tip("layout.detached.alpha"):sub(-14), "Default: 100%.")
    assertEqual(tip("layout.blockGap"), "Gap between two docked blocks, in pixels, in every window and in the LDB "
        .. "tooltip's Main window style. Default: 0 px.")
    assertEqual(tip("windows.skills.width"),
        "Width of this window. Default: 420 px. Multiplied by Master scale on General > Master controls.")
end)

-- ── D-5: Reset position reaches the Journal and the alert toasts ─────────────────────────────

--- The General page's Reset position button, as its Master controls tail builds it.
local function resetPositionButton()
    local H, found = NS.Helpers, nil
    local real = H.InlineButtonPair
    H.InlineButtonPair = function(ctx, left, right)
        if left and left.text == "Reset position" then found = left end
        return real(ctx, left, right)
    end
    local panel = M.__subcategories["General"]
    local ok, err = pcall(function()
        panel:Show()
        panel:__fire("OnShow")
        NS.Helpers.SelectTab("general", NS.Helpers.MASTER_GROUP)
        NS.Helpers.RefreshPanel(NS.Helpers.__panelFor("general"), true)
    end)
    H.InlineButtonPair = real
    panel:Hide()
    panel:__fire("OnHide")
    if not ok then error(err, 0) end
    return found
end

test("settings review D-5: Reset position moves the windows, the Journal and the toasts, and nothing else", function()
    -- red under: a button that leaves a dragged Journal or toast where it is, or one that moves a detached block
    local p = NS.db.profile
    local button = resetPositionButton()
    assertTrue(button ~= nil, "the General page draws the button")
    assertEqual(button.tooltip, L["Move every window, the Journal and the alert toasts back to where they started. A detached block stays where you put it."])
    local savedJ, savedA, savedW = p.journal.point, p.alerts.point, p.windows.skills.point
    local block = p.layout.blocks.weapon
    local savedB, x, y = block.point, p.waypoints.arrowX, p.waypoints.arrowY
    p.journal.point = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 10, y = -10 }
    p.alerts.point = { "TOPLEFT", "TOPLEFT", 20, -20 }
    p.windows.skills.point = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 30, y = -30 }
    block.point = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 40, y = -40 }
    p.waypoints.arrowX, p.waypoints.arrowY = 50, 60
    local ok, err = pcall(function()
        button.onClick()
        assertEqual(p.journal.point, false, "the Journal")
        assertEqual(p.alerts.point, false, "the toasts, with none shown yet")
        assertTrue(not p.windows.skills.point, "the windows, as before")
        assertEqual(block.point.x, 40, "a detached block keeps its place")
        assertEqual(p.waypoints.arrowX .. "," .. p.waypoints.arrowY, "50,60", "so does the waypoint arrow")
    end)
    p.journal.point, p.alerts.point, p.windows.skills.point, block.point = savedJ, savedA, savedW, savedB
    p.waypoints.arrowX, p.waypoints.arrowY = x, y
    if not ok then error(err, 0) end
end)

-- ── D-11: Other skills, named in full in the settings ────────────────────────────────────────

test("settings review D-11: the settings read Other skills; the Journal and a merged window keep Other", function()
    -- red under: a renamed short name, which would reach the Journal's sub-tab and a merged title too
    assertEqual(NS.OptionsRows.TabKey("other"), L["Other skills"])
    assertEqual(NS.OptionsRows.TabKey("weapon"), L["Weapons"])
    assertEqual(NS.BlockDefs.other.short, L["Other"])
    assertTrue(#section("layout", L["Skills"], L["Other skills"]) > 0, "Layout > Skills' section")
    assertEqual(#section("layout", L["Skills"], L["Other"]), 0)
    for _, r in ipairs(NS.SchemaForPage("rows")) do
        assertTrue(r.group ~= L["Other"], r.path .. " sits on the renamed tab")
    end
    assertEqual(NS.FindSchemaRow("broker.tooltip.hiddenSkills.fishing").desc,
        "Leave this row out of its feed's LDB tooltip. The tooltip's row menu's Hide sets it too.")
end)

-- ── D-12: the Broker page's rows say their defaults ──────────────────────────────────────────

test("settings review D-12: every Broker row says its default, a feed's text by its preset's name", function()
    -- red under: a Broker page registered past NS.SayDefaults
    local n = 0
    for _, r in ipairs(NS.SchemaForPage("broker")) do
        if not r.skipRender and (r.group == L["Feed"] or r.group == L["Tooltip"]) then
            n = n + 1
            assertTrue(tip(r.path):find("Default: ", 1, true) ~= nil, r.path .. ": " .. tostring(tip(r.path)))
        end
    end
    assertTrue(n >= 20, "the Feed and Tooltip tabs' rows: " .. n)
    assertTrue(tip("broker.feeds.stats.preset"):find("Default: Pinned stat", 1, true) ~= nil, tip("broker.feeds.stats.preset"))
    assertEqual(tip("broker.flashSeconds"):sub(-19), "Default: 5 seconds.", tip("broker.flashSeconds"))
    assertEqual(tip("tooltips.ldb.style"):sub(-21), "Default: Main window.")
end)

-- ── D-10: the Bars page's rows live, gray and hide with what reads them ──────────────────────

local COLOR_KEYS = { "primary", "secondary", "weapon", "other", "stats" }
local SURFACE_PREFIX = { "bars.", "surfaces.detached.bars.", "surfaces.rowTooltip.bars.", "surfaces.broker.bars.",
                         "surfaces.journal.bars." }

--- Whether the row at `path` is drawn: its shownWhen clause holds (none: always), as OptionsSwitch reads one.
local function drawn(path)
    local when = NS.FindSchemaRow(path).shownWhen
    if when == nil then return true end
    local value, want = NS.GetSetting(when.path), when.equals
    for _, v in ipairs(type(want) == "table" and want or { want }) do if v == value then return true end end
    return false
end

test("settings review D-10: each palette swatch shows in the color modes that read it, the bonus pair always", function()
    -- red under: five swatches on the page in By progress, By skill-up chance and Flat, where nothing reads them
    for _, pre in ipairs(SURFACE_PREFIX) do
        restoring({ pre .. "colorMode" }, function()
            for mode, want in pairs({ category = "11111", progress = "00000", likelihood = "00001", flat = "00000" }) do
                NS.SetByPath(pre .. "colorMode", mode)
                local got = ""
                for _, key in ipairs(COLOR_KEYS) do got = got .. (drawn(pre .. "colors." .. key) and "1" or "0") end
                assertEqual(got, want, pre .. " in " .. mode)
                if NS.FindSchemaRow(pre .. "colors.bonusTemp") then
                    assertTrue(drawn(pre .. "colors.bonusTemp") and drawn(pre .. "colors.bonusPerm"), pre .. " bonus in " .. mode)
                end
                if NS.FindSchemaRow(pre .. "tierColors") then
                    assertEqual(drawn(pre .. "tierColors"), mode == "category", pre .. " rank tiers in " .. mode)
                end
            end
        end)
    end
end)

test("settings review D-10: the palette grays while the skin's colors are drawn, and says so", function()
    -- red under: a swatch that takes a color nothing shows
    restoring({ "bars.colors.fromSkin" }, function()
        for _, key in ipairs({ "primary", "secondary", "weapon", "other", "stats", "bonusTemp", "bonusPerm" }) do
            local path = "bars.colors." .. key
            NS.SetByPath("bars.colors.fromSkin", true)
            assertTrue(grayed(path), key)
            NS.SetByPath("bars.colors.fromSkin", false)
            assertTrue(not grayed(path), key .. " with the skin's off")
            assertTrue(tip(path):find("Not read while Use the skin's colors is on. Default: the skin's color.", 1, true) ~= nil,
                tip(path))
        end
    end)
end)

test("settings review D-10: a border's style and thickness need Show border, an icon's rows need Show icons", function()
    -- red under: pickers live under a parent that is off, or a parent's dim that loses the companion's own
    restoring({ "bars.border", "bars.borderStyleFromSkin", "icons.show", "icons.border", "icons.borderStyleFromSkin" }, function()
        NS.SetByPath("icons.show", true)
        NS.SetByPath("icons.borderStyleFromSkin", false)
        NS.SetByPath("bars.borderStyleFromSkin", false)
        for _, pre in ipairs({ "bars.", "icons." }) do
            for _, key in ipairs({ "borderStyle", "borderSize" }) do
                NS.SetByPath(pre .. "border", false)
                assertTrue(grayed(pre .. key), pre .. key .. " with no border")
                assertTrue(tip(pre .. key):sub(-18) == "Needs Show border.", tip(pre .. key))
                NS.SetByPath(pre .. "border", true)
                assertTrue(not grayed(pre .. key), pre .. key .. " with one")
            end
            assertTrue(not grayed(pre .. "useClassColorBorder"), pre .. " the color rows keep their own dim")
        end
        NS.SetByPath("icons.show", false)
        local n = 0
        for _, r in ipairs(section("bars", L["Main window"], L["Icon border"])) do
            n = n + 1
            assertTrue(grayed(r.path), r.path .. " with no icons")
            assertTrue(tip(r.path):find("Needs Show icons.", 1, true) ~= nil, r.path .. ": " .. tip(r.path))
        end
        assertEqual(n, 8, "the Icon border rows")
        assertEqual(tip("icons.size"):sub(-33), "Default: 16 px. Needs Show icons.", tip("icons.size"))
    end)
end)

test("settings review D-10: every Bars row that has a default a sentence can carry says it, tails last", function()
    -- red under: a Bars block registered past NS.SayDefaults, or a tail in front of the default
    local n = 0
    for _, r in ipairs(NS.SchemaForPage("bars")) do
        if r.type ~= "note" and not r.skipRender then
            n = n + 1
            local said = tip(r.path)
            local at = said:find("Default: ", 1, true)
            assertTrue(at ~= nil, r.path .. ": " .. said)
            local needs = said:find("Needs ", 1, true)
            assertTrue(needs == nil or needs > at, r.path .. ": " .. said)
        end
    end
    assertTrue(n > 200, "the page's rows: " .. n)
    assertEqual(tip("bars.barColor"):find("The color the bar is drawn in while Color mode is Flat, and a capped "
        .. "currency's bar in every mode. Not read while Use the skin's color is on. ", 1, true), 1)
    assertEqual(tip("tooltips.row.fontSize"), "Height of the text, in points, of Character Ledger's lines in the tooltip of "
        .. "a main window or detached row. The game's other tooltips keep theirs. Default: 12.")
    assertEqual(tip("tooltips.ldb.fontSize"):sub(1, 30), "Height of the text, in points,")
end)
