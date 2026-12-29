-- A mininmal setup to add Fennel support to LÖVE.

-- Based on this setup:
--   https://sr.ht/~benthor/absolutely-minimal-love2d-fennel/
--   https://codeberg.org/alexjgriffith/min-love2d-fennel/src/branch/master/main.lua

-- Note: this function is a global in LuaJIT, but libraries
-- written for Lua 5.2+ expect it to be in the table library.
if table.unpack == nil and unpack then
  table.unpack = unpack
end

-- Load the Fennel compiler. We don't call `fennel.install`
-- because we want to force modules to go through our custom
-- searcher.
local fennel = require("lib/fennel")

-- Replace debug functions with their fennel equivalents.
debug.getInfo = fennel.getInfo
debug.traceback = fennel.traceback

-- Try to find the file to load for a requested module.
local resolve_path = function(modname)
  local path = ("" .. modname):gsub("%.", "/")
  -- Look for Fennel options first.
  local possible_paths = {
    (path .. ".fnl"),
    (path .. ".fnlm"),
    (path .. "/init.fnl"),
    (path .. ".lua"),
    (path .. "/init.lua"),
  }
  -- Test each possibility and return the path + modtime
  -- for the first one that resolves successfully.
  for _, test in pairs(possible_paths) do
    local info = love.filesystem.getInfo(test)
    if info and info.type == "file" then
      return test, info.modtime
    end
  end
end

-- Keep track of modules we've loaded, for hot-reloading.
local loaded = {}

-- Add a searcher that works for fennel files in love.
-- This is a bit tricky because it has to work when a .love
-- has been fused with the love .exe file, or in a Mac app.
local make_searcher = function(env)
  return function(modname)
    -- Find the file if it is there.
    local path, modtime = resolve_path(modname)
    if path then
      -- Record the path and modtime for the module.
      loaded[modname] = {path = path, modtime = modtime}
      -- Return the loader and path.
      return
        function(...)
          local code = love.filesystem.read(path)
          local options = {
            env = env,
            filename = path,
            correlate = true
          }
          return fennel.eval(code, options, ...)
        end,
        path
    end
  end
end

-- Put our loader in place.
table.insert(package.loaders or package.searchers, make_searcher(_G))
table.insert(fennel["macro-searchers"], make_searcher("_COMPILER"))

-- Give back our loaded modules table.
-- Live coding will use it.
return { loaded = loaded }
