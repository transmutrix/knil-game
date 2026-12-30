; A system for gathering and displaying debug information
; such as performance stats and other miscellany.

(local cfg (require :game.config))


; Start out turned on in a debug build.
(var enabled cfg.debug)

; Stats and other stuff, populated by other systems.
(local top-row-items [])

(fn add-top-row [text]
 (table.insert top-row-items text))

(fn clear-array! [arr]
 (for [i (length arr) 1 -1] (tset arr i nil)))

; Press "F3" to toggle the overlay on and off.
(fn sys-keypressed [key scancode repeat?]
 (when (= :f3 key)
  (set enabled (not enabled))
  (print (if enabled
             "[overlay] turned on"
             "[overlay] turned off"))))

; Draw all the stats we've been given.
(fn sys-debug-draw []
 (when enabled
  ; Draw a black bar across the top of the window.
  (love.graphics.setColor 0 0 0 0.7)
  (love.graphics.rectangle :fill 0 0 (love.graphics.getWidth) 24)
  ; Draw any top-row items we have
  (local font (love.graphics.getFont))
  (love.graphics.setColor 1 1 1 1)
  (do
   (var x 5)
   (each [_ item (ipairs top-row-items)]
    (let [width (font:getWidth item)]
     (love.graphics.print item x 5)
     (set x (+ x width 20)))))
  ; Clear out data for next frame.
  (clear-array! top-row-items)))


; -- Module Exports ---------------------------------------
{: sys-keypressed
 : sys-debug-draw
 : add-top-row}
