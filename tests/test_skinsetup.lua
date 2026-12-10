-- tests/test_skinsetup.lua — the skin owner (skinning): registration, the stored choice, the verb.
local T = _G.CL_TEST
local NS, M = T.NS, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

test("skin: this addon is a registered owner wearing its stored choice", function()
    local lib = M.LibStub("LibKa0s-Skin-1.0")
    assertTrue(lib:IsOwner("CharacterLedger"), "RegisterOwner ran at load")
    local source, skin = lib:GetChoice("CharacterLedger")
    local s2, k2 = NS.SkinChoice()
    assertEqual(source .. ":" .. skin, s2 .. ":" .. k2)
end)

test("skin: writing the skin row applies it through the owner", function()
    NS.SetByPath("skin.skin", "ka0s")
    local _, skin = M.LibStub("LibKa0s-Skin-1.0"):GetChoice("CharacterLedger")
    assertEqual(skin, "ka0s")
    NS.SetByPath("skin.skin", NS.DEFAULT_SKIN)
end)

test("skin: the picker's preview is the test mode (skinning-§10)", function()
    local spec = NS.SkinPickerSpec()
    assertEqual(spec.preview.mode, "test")
    spec.preview.enter()
    assertTrue(NS.IsTestMode(), "enter turns test mode on")
    spec.preview.exit()
    assertTrue(not NS.IsTestMode(), "exit turns it off")
end)

test("skin: /cl skin opens the library's picker", function()
    local real, seen = NS.Helpers.SkinVerb, nil
    NS.Helpers.SkinVerb = function(spec) seen = spec return {}, nil end
    NS.Slash:OnSlash("skin")
    NS.Helpers.SkinVerb = real
    assertTrue(seen ~= nil and seen.owner == "CharacterLedger", "the verb handed the library this owner's spec")
end)

-- skinning-§3 (owner ruling of 2026-10-30): the Scope's *Ignore settings panel* defaults to on in
-- every profile, so the settings panel keeps the client's look until the player clears it.
test("skin: Ignore settings panel defaults to on, Ignore fonts to off (skinning-§3)", function()
    assertEqual(NS.defaults.profile.skin.ignorePanel, true, "defaults: ignorePanel")
    assertEqual(NS.defaults.profile.skin.ignoreFonts, false, "defaults: ignoreFonts")
end)

-- PF-LK-04 (Ka0sAddonsCommonTasks docs/2026-12-10-PERF_FINDINGS_REMEDIATION, the owner's ruling of
-- 2026-12-10): a new profile whose player just closes the first-run picker still wears the client's
-- default skin, WoW Forever on this Forever-only addon (LibKa0s-Skin-1.0's DefaultSkin). This host's
-- get falls back to NS.DEFAULT_SKIN (DefaultSkin()), so the close already leaves the default worn;
-- the library's settle (OptionsSkinPickerQueue minor 3) writes only for a get that answers no skin.
test("skin: closing the first-run picker with no choice leaves the client's default skin (PF-LK-04)", function()
    local Skin = M.LibStub("LibKa0s-Skin-1.0")
    local P = NS.db.profile.skin
    local wasSkin, wasSeen = P.skin, P.pickerSeen
    P.skin, P.pickerSeen = nil, false
    local ok, err = pcall(function()
        local f = NS.MaybeShowSkinPicker()
        assertTrue(f ~= nil and f.close ~= nil, "a new profile opens the picker")
        f.close:__fire("OnClick")
        local _, worn = Skin:GetChoice("CharacterLedger")
        assertEqual(worn, Skin:DefaultSkin(), "the client's default is worn")
        assertEqual(worn, "forever", "WoW Forever on the Forever client")
        local _, chosen = NS.SkinChoice()
        assertEqual(chosen, Skin:DefaultSkin(), "and is the profile's choice")
        assertEqual(NS.GetSetting("skin.pickerSeen"), true, "the close marks the picker seen")
    end)
    NS.HideSkinPicker()
    P.skin, P.pickerSeen = wasSkin, wasSeen
    if not ok then error(err, 0) end
end)
