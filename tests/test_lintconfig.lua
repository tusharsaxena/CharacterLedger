-- tests/test_lintconfig.lua — lint (v2.127.0): .luacheckrc carries no top-level `ignore`, and a receiver a calling
-- convention forces is ignored only in a per-file stanza, by the one code `212/self` (CL-5).
local T = _G.CL_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- Run the config source `src` as luacheck does (a plain Lua chunk over an empty environment with `files` ready)
--- and answer that environment.
local function evalConfig(src)
    local env = { files = {}, ipairs = ipairs, pairs = pairs }
    local chunk = assert(loadstring(src, "=.luacheckrc"))
    setfenv(chunk, env)
    chunk()
    return env
end

--- The problems in config `env`: a top-level ignore, or a per-file ignore naming anything but `212/self`.
local function problems(env)
    local out = {}
    if env.ignore ~= nil then out[#out + 1] = "a top-level ignore" end
    for path, stanza in pairs(env.files) do
        for _, code in ipairs(type(stanza) == "table" and stanza.ignore or {}) do
            if code ~= "212/self" then out[#out + 1] = path .. " ignores " .. tostring(code) end
        end
    end
    table.sort(out)
    return out
end

local function readConfig()
    local f = assert(io.open(".luacheckrc", "rb"))
    local src = f:read("*a")
    f:close()
    return src
end

test("lintconfig: .luacheckrc has no top-level ignore; a per-file stanza ignores only 212/self", function()
    -- red under: `ignore = { "212/self", "212/event" }` back at the top of .luacheckrc, or a stanza widened past
    -- the one forced receiver code.
    local env = evalConfig(readConfig())
    assertEqual(table.concat(problems(env), "; "), "", "lint: per-file stanzas only")
    local n = 0
    for _, stanza in pairs(env.files) do
        if type(stanza) == "table" and stanza.ignore then n = n + 1 end
    end
    assertTrue(n > 0, "the forced receivers are named file by file")
end)

test("lintconfig: the check is falsifiable, a planted top-level or wide ignore is reported", function()
    local planted = evalConfig('ignore = { "212/self" }\nfiles["a.lua"] = { ignore = { "211" } }\n')
    assertEqual(table.concat(problems(planted), "; "), "a top-level ignore; a.lua ignores 211")
    assertEqual(#problems(evalConfig('files["b.lua"] = { ignore = { "212/self" } }\n')), 0)
end)
