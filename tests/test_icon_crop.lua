-- tests/test_icon_crop.lua — IR-R-CharacterLedger (Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140,
-- 03_SPEC.md §1.4; the owner's R10/R11): every piece of game icon art this addon draws is cropped 0.08 a side
-- through the library (LibKa0s-Core-1.0's CropIcon / SetIcon / IconFloor, reached as NS.CropIcon,
-- NS.SetIcon and NS.IconFloor), never a hand-written constant; the rows' Icon zoom setting defaults to 8 %
-- and is floored at 0.08 at draw time, so a stored 7 % still draws at 8 %; a glyph is drawn whole.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local assertNear = T.assertNear

local W, R, A = T.windows, NS.Rows, NS.Alerts

local function coords(tex)
    local l, t, _, b, r = tex:GetTexCoord()
    return l, r, t, b
end

local function withWorld(fn)
    NS.Helpers.RestoreDefaults("bars")
    NS.Preview.Apply(true)
    W.Show()
    M.__fireTimers()
    local ok, err = pcall(fn)
    NS.Helpers.RestoreDefaults("bars")
    W.Hide()
    NS.Preview.Apply(false)
    M.__fireTimers()
    if not ok then error(err, 0) end
end

local function windowRow(key)
    for _, row in ipairs(W.Rows()) do
        if row.entry and row.entry.key == key then return row end
    end
end

test("icon crop: the library's crop reaches the addon as NS.ICON_CROP, CropIcon, SetIcon and IconFloor", function()
    assertNear(NS.ICON_CROP, 0.08, 1e-9, "the owner's R10: 0.08 a side")
    for _, name in ipairs({ "CropIcon", "SetIcon", "IconFloor" }) do
        assertEqual(type(NS[name]), "function", name)
    end
    assertEqual(R.ICON_TRIM, nil, "no private crop constant is left")
    assertNear(NS.IconFloor(0.05), 0.08, 1e-9, "a zoom under the crop is floored")
    assertNear(NS.IconFloor(0.1), 0.1, 1e-9, "one over it stands")
end)

test("icon crop: Icon zoom defaults to 8 % and its slider starts at 8 %", function()
    assertEqual(NS.defaults.profile.icons.zoom, 8)
    local row = NS.FindSchemaRow("icons.zoom")
    assertEqual(row.default, 8)
    assertEqual(row.min, 8, "the slider shows the floor")
end)

test("icon crop: a row's icon draws at 0.08 by default, a stored 5 % floored to 8 %, 20 % standing", function()
    withWorld(function()
        local row = windowRow("leatherworking")
        local l, r, t, b = coords(row.icon)
        assertNear(l, 0.08, 1e-9)
        assertNear(r, 0.92, 1e-9)
        assertNear(t, 0.08, 1e-9)
        assertNear(b, 0.92, 1e-9)
        NS.db.profile.icons.zoom = 5   -- an old profile's value, under today's slider minimum
        row = windowRow("leatherworking")
        row:SetSkill(row.entry)
        l, r = coords(row.icon)
        assertNear(l, 0.08, 1e-9, "floored at draw time; the stored value is not rewritten")
        assertNear(r, 0.92, 1e-9)
        assertEqual(NS.db.profile.icons.zoom, 5)
        NS.db.profile.icons.zoom = 20
        row:SetSkill(row.entry)
        l, r = coords(row.icon)
        assertNear(l, 0.2, 1e-9, "a zoom over the crop stands")
        assertNear(r, 0.8, 1e-9)
    end)
end)

test("icon crop: the toast's skill icon is cropped 0.08 through the library", function()
    local savedToast, savedAlerts, savedLevel = A.toast, NS.db.profile.alerts, M.UnitLevel
    M.UnitLevel = function() return 22 end
    NS.db.profile.alerts = { cap = true, weapon = true, weaponGap = 25, sound = false, point = false, skillUp = true }
    A.Reset()
    A.toast = A.NewToast()
    local ok, err = pcall(function()
        A.CheckGap({ key = "daggers", name = "Daggers", category = "weapon", kind = "weapon", rank = 74, max = 110,
                     tempPoints = 0, modifier = 0, learned = true })
        local f = A.toast:FrameFor("weapon:daggers")
        assertTrue(f ~= nil, "the gap toast is up")
        local l, r, t, b = coords(f.clIcon.art)
        assertNear(l, 0.08, 1e-9)
        assertNear(r, 0.92, 1e-9)
        assertNear(t, 0.08, 1e-9)
        assertNear(b, 0.92, 1e-9)
    end)
    A.toast:Clear()
    A.toast, NS.db.profile.alerts, M.UnitLevel = savedToast, savedAlerts, savedLevel
    A.Reset()
    if not ok then error(err, 0) end
end)

test("icon crop: a boxed list's label crops game icon art and draws a glyph whole", function()
    local tex = M.UIParent:CreateTexture(nil, "ARTWORK")
    NS.OptionsList.PaintImage(tex, "Interface\\Icons\\Trade_LeatherWorking")
    local l, r = coords(tex)
    assertNear(l, 0.08, 1e-9)
    assertNear(r, 0.92, 1e-9)
    assertTrue(tex:IsShown())
    NS.OptionsList.PaintImage(tex, NS.Icon("eye"))
    l, r = coords(tex)
    assertEqual(l, 0, "a Ka0s glyph is never cropped")
    assertEqual(r, 1)
    NS.OptionsList.PaintImage(tex, nil)
    assertFalse(tex:IsShown(), "no image: hidden")
end)

test("icon crop: the summary line's class icon from the class sheet crops inside its sub-rect", function()
    local W2 = NS.MainWindow
    if NS.IsTestMode() then NS.ToggleTestMode() end
    NS.ToggleTestMode()
    local saved = { C_Texture = M.C_Texture, CLASS_ICON_TCOORDS = M.CLASS_ICON_TCOORDS }
    M.C_Texture = nil
    M.CLASS_ICON_TCOORDS = { HUNTER = { 0, 0.25, 0.25, 0.5 } }
    local ok, err = pcall(function()
        W2.Show()
        local icon = W2.Frame().summaryIcon
        assertTrue(icon:IsShown(), "the sheet's icon shows")
        local l, r, t, b = coords(icon)
        assertNear(l, 0.02, 1e-9, "0.08 of the sub-rect's width in from its left")
        assertNear(r, 0.23, 1e-9)
        assertNear(t, 0.27, 1e-9)
        assertNear(b, 0.48, 1e-9)
    end)
    M.C_Texture, M.CLASS_ICON_TCOORDS = saved.C_Texture, saved.CLASS_ICON_TCOORDS
    W2.Hide()
    NS.ToggleTestMode()
    if not ok then error(err, 0) end
end)
