-- tests/test_sample_names.lua — one source of sample names (FB2-SM-01 of Ka0sAddonsCommonTasks
-- docs/2026-11-24-FEEDBACK_BATCH, decision D1, LibKa0s#104).
--
-- The owner, 2026-11-24: "adopt the predefined test mode names consistently across all addon's
-- test/sim modes". Every named sample person Character Ledger draws (test mode's character and alts, the
-- simulator's character) comes from LibKa0s-Sim-1.0's Sim.Sample("forever"), so no `Sample*` or
-- `Mock*` name may be written anywhere in the addon's own files. The walk covers every tracked file
-- but tests/ (the suites check the library's names), libs/ (the library owns them), the frozen
-- bundles (docs/audits, reviews, automated-tests, perf-analysis, revendor, superpowers, trainer-probe,
-- seed-research and test-sim hold what was true when written) and docs/smoke-tests.md (the owner's checks
-- name what the client shows, with their results recorded).
local T = _G.CL_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local SKIP = { "^libs/", "^tests/", "^docs/audits/", "^docs/reviews/", "^docs/automated%-tests/",
               "^docs/perf%-analysis/", "^docs/revendor/", "^docs/superpowers/", "^docs/trainer%-probe/",
               "^docs/seed%-research/", "^docs/settings/", "^docs/test%-sim/", "^docs/smoke%-tests%.md$", "^media/" }

local function skipped(path)
    for _, pat in ipairs(SKIP) do if path:find(pat) then return true end end
    return false
end

--- Every `Sample<lower>` / `Mock<lower>` word in `text` (the convention's name shape: Samplehunter,
--- Mockstride, Samplerealm), as "line: word".
local function names(text)
    local out, n = {}, 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        for word in line:gmatch("%f[%w](%u%l+)") do
            if word:find("^Sample%l") or word:find("^Mock%l") then out[#out + 1] = n .. ": " .. word end
        end
    end
    return out
end

test("sample names: the matcher finds a planted name and passes an identifier", function()
    assertEqual(#names('local who = "Samplehunter Mockstride"'), 2, "two planted names")
    assertEqual(#names("P.SampleCharacter(); onSampleClear; MockClient"), 0, "identifiers are not names")
end)

test("sample names: no Sample*/Mock* name literal outside tests/, libs/ and the frozen docs", function()
    local p = assert(io.popen("git ls-files"))
    local bad, walked = {}, 0
    for path in p:lines() do
        if not skipped(path) and (path:find("%.lua$") or path:find("%.md$") or path:find("%.toc$")
            or path:find("%.xml$")) then
            local f = io.open(path, "rb")
            if f then
                walked = walked + 1
                for _, hit in ipairs(names(f:read("*a"))) do bad[#bad + 1] = path .. ":" .. hit end
                f:close()
            end
        end
    end
    p:close()
    assertTrue(walked > 50, "the walk read the addon's files, got " .. walked)
    assertEqual(#bad, 0, table.concat(bad, " | "))
end)
-- ── LibKa0s#138: test and sim modes never draw the player's real name ─────────────────────────────
-- Kit revision 75's real-name check (T.assertNoRealName): the player's name readers answer a sentinel and
-- every string a frame, the tooltip or chat is told is recorded. Character Ledger's test mode and its sim
-- draw the shared sample character (Sim.Sample("forever") row 1, above), never the player, so nothing
-- needs Sim.SampleYouAs here (docs/revendor/2026-12-13-v1.132.0/); these cases keep it that way.

local NS, M = T.NS, T.mocks
local W = NS.MainWindow

--- Test mode off, any session stopped, every window hidden.
local function quiet()
    if NS.Sim:IsActive() then NS.Sim:Stop("stop") end
    NS.Sim:HidePanel()
    if NS.IsTestMode() then NS.ToggleTestMode() end
    W.Hide()
    NS.Windows.HideAll()
    NS.Journal.Hide()
    M.__fireTimers()
end

--- `fn` under the real-name check, the surfaces put back on an error too.
local function guarded(fn)
    quiet()
    local ok, err = pcall(T.assertNoRealName, M, fn)
    quiet()
    if not ok then error(err, 0) end
end

-- red under: the check not reaching this addon's read path (the live name would then stay the mock's own)
test("lk138: live, the summary line names the player, so the check sees this addon's reads", function()
    quiet()
    local guard = T.guardRealName(M)
    local ok, err = pcall(function()
        assertEqual(W.Identity().name, T.REAL_NAME.name, "UnitName's first return, through NS.Compat")
    end)
    guard:restore()
    if not ok then error(err, 0) end
end)

-- red under: test mode's character or alts drawing NS.Compat.PlayerName() (or any name reader)
test("lk138: test mode's windows, journal and LDB tooltip never draw the player's real name", function()
    guarded(function(guard)
        assertTrue(NS.ToggleTestMode(), "test mode on")
        assertTrue(T.windows.Show(), "the skill and stat windows show")
        W.Show()
        guard:watch(W.Frame())
        guard:note("the summary line", W.Identity().name)
        NS.Journal.Show()
        M.__fireTimers()
        NS.Broker.OnEnter(M.UIParent)
        M.GameTooltip:Hide()
        assertTrue(W.Identity().name ~= "", "the sample character is named")
    end)
end)

-- red under: the simulator's world naming the player (H.NewWorld's name from a live read)
test("lk138: a sim session's every step never draws the player's real name", function()
    guarded(function(guard)
        assertTrue(NS.Sim:Start({ scenario = NS.SimHost.SCENARIO }), "a session runs")
        M.__fireTimers()
        W.Show()
        for _ = 1, #NS.Sim:Steps() do
            NS.Sim:Step()
            M.__fireTimers()
        end
        guard:note("the summary line", W.Identity().name)
        guard:note("the seam's player name", NS.Compat.PlayerName() or "")
    end)
end)
