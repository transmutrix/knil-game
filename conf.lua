-- Documentation:
--   https://love2d.org/wiki/Config_Files

love.conf = function(t)
  t.title = "Legend of Knil - ch-03"
  t.identity = "com.transmutrix.knil"

  t.gammacorrect = true

  t.window.vsync = true
  t.window.width = 1280
  t.window.height = 720
  t.window.minwidth = 320
  t.window.minheight = 180
  t.window.resizable = true

  -- Note: We're not using Box2D, so we can turn it off.
  t.modules.physics = false
end
