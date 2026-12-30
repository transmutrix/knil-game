; In debug builds, displays live-code and systems errors.

(local cfg (require :game.config))

(fn count-lines [str]
 (let [(_ newlines) (str:gsub "\n" "")] (+ 1 newlines)))

(fn draw-box-text [text x y]
  (let [font (love.graphics.getFont)
        nlines (count-lines text)
        width (+ 10 (font:getWidth text))
        height (+ 12 (* nlines (font:getHeight text)))]
   (when (not= "" text)
     (love.graphics.push)
     (love.graphics.translate x y)
     (love.graphics.scale 1.2 1.2)
     (love.graphics.setColor 0 0 0 0.95)
     (love.graphics.rectangle :fill 0 0 width height)
     (love.graphics.setColor 1 0 0 1)
     (love.graphics.print text 5 5)
     (love.graphics.pop))))

(fn draw-live-code-errors []
  (local live-code (require :game.live-code))
  (let [errors (live-code.get-errors)]
   (when (not= "" errors) (draw-box-text errors 5 5))))

(fn draw-system-errors []
  (local systems (require :game.systems))
  (let [errors (systems.get-errors)]
   (when (not= "" errors) (draw-box-text errors 5 5))))

(fn sys-debug-draw []
  (draw-system-errors)
  (when cfg.live-code (draw-live-code-errors)))

; -- Module Exports ---------------------------------------
{: sys-debug-draw}
