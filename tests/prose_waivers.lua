-- Prose-gate waivers (localization-§5), per file AND per word, each with its reason.
-- Read by tests/_kit/test_prose.lua; nothing loads this file in the client.
return {
  waived = {
    -- The library's icon is `libs/LibKa0s/media/icons/minimise.tga`, cataloged as `minimise`: the
    -- CLAUDE.md `LibKa0s icons:` line must name the catalog key so the prune keeps the file (the debug
    -- console's minimize mark from LibKa0s v1.133.0, and the windows' from MIN-CL). The library's
    -- spelling, not ours.
    ["CLAUDE.md"] = { minimis = true },
    -- The same catalog key, drawn by the minimize mark with no Widgets library (NS.Chrome.PlainMinimize, MIN-CL).
    ["modules/Chrome.lua"] = { minimis = true },
    -- The suites that read the stock mark's face by its catalog key (MIN-CL).
    ["tests/test_hb_bands.lua"] = { minimis = true },
    ["tests/test_minimize.lua"] = { minimis = true },
  },
}
