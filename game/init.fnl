; This is the entrypoint for our actual game code.
;
; For now, it just draws some shapes, and that's all.
; Feel free to mess around with it and experiment!
;
; All of the code in here will be replaced in the following
; chapters, as we turn this small animation into the
; foundation of our game.
;
; We've now added a simple REPL to our setup, where we can
; interact with the running game.

(local repl (require :lib.repl))
(local fennel (require :lib.fennel))

; This table holds stuff we want to expose to the REPL as
; globals. That is, in the REPL we could say `(view test)`.
; Try `(view love.graphics)` in the REPL to see a printout
; of all the functions inside love.graphics, for example.
(local repl-env {
  : fennel
  :view fennel.view
  :test 42 })

; LÖVE runs this function once at startup. We can use it for
; one-time setup work.
(fn love.load []
  ; Give our extra context to the REPL.
  (repl.start repl-env))

; Map t onto full turns, then map those onto [0, 1].
(fn sin01 [t]
  (/ (+ 1 (math.sin (* math.pi t 2))) 2))

; An n-sided polygon as a flat array of coordinates.
(local shape
 (let [n 3  size 8]
  (faccumulate [pts [] i 1 n]
   (let [t (* 2 math.pi (/ i n))]
    (doto pts
     (table.insert (* size (math.sin t)))
     (table.insert (* size (math.cos t))))))))

; Love's drawing callback, called once per frame.
(fn love.draw []
  ; set up a few variables
  (let [t (* (- (love.timer.getTime) 1) 0.25)
        rings 128
        win-w (love.graphics.getWidth)
        win-h (love.graphics.getHeight)
        center-x (* 0.5 win-w)
        center-y (* 0.5 win-h)
        spiral (* (math.sin (* math.pi t 0.125)) 0.25)]
    ; clear the window to a changing color
    (love.graphics.clear
      (+ 0.3 (* 0.5 (sin01 (+ t 0.0))))
      (+ 0.3 (* 0.5 (sin01 (+ t 0.20))))
      (+ 0.3 (* 0.5 (sin01 (+ t 0.40))))
      1)
    ; draw a twisting spiral of shapes
    (love.graphics.translate center-x center-y)
    (love.graphics.setBlendMode :add)
    (love.graphics.setColor 1 1 0.8 0.0625)
    (love.graphics.scale 0.4 0.4)
    (for [i 1 rings]
      (let [t2 (/ i rings)]
        (love.graphics.scale 1.05 1.05)
        (love.graphics.rotate (* spiral t2))
        (love.graphics.polygon :line (unpack shape))))))
