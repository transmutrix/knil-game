
-- Based on this setup:
--   https://sr.ht/~benthor/absolutely-minimal-love2d-fennel/
--   https://codeberg.org/alexjgriffith/min-love2d-fennel/src/branch/master/main.lua

-- Note: this function is a global in LuaJIT, but libraries
-- written for Lua 5.2+ expect it to be in the table library.
if table.unpack == nil and unpack then
  table.unpack = unpack
end

-- Load the Fennel compiler and set it up. 'correlate' tells
-- the compiler to remap line numbers in errors to match the
-- Fennel source code.
local fennel = require("lib/fennel")
  .install({ correlate = true, moduleName = "lib.fennel" })

-- Replace debug functions with their fennel equivelents.
debug.getInfo = fennel.getInfo
debug.traceback = fennel.traceback

-- Add a searcher that works for fennel functions in love.
-- This is a bit tricky because it has to work when a .love
-- has been fused with the love .exe file, or in a Mac app.
local make_searcher = function(env)
  return function(module_name)
    local path = ("" .. module_name):gsub("%.", "/")
    local fnl_path = (path .. ".fnl")
    local macro_path = (path .. ".fnlm")
    local options = { env = env, filename = fnl_path, correlate = true }
    if love.filesystem.getInfo(fnl_path) then
      return
        function(...)
          local code = love.filesystem.read(fnl_path)
          return fennel.eval(code, options, ...)
        end,
        path
    elseif env == "_COMPILER" and love.filesystem.getInfo(macro_path) then
      return
        function(...)
          local code = love.filesystem.read(macro_path)
          return fennel.eval(code, options, ...)
        end,
        path
    end
  end
end

-- Put our loader in place.
table.insert(package.loaders or package.searchers, make_searcher(_G))
table.insert(fennel["macro-searchers"], make_searcher("_COMPILER"))

-- Now we can load our actual game code!
require("game")
