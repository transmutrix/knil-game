; This is the entrypoint for our actual game code.
;
; We've now separated our Fennel setup and the example code
; out into their own files, and we've added a bare-bones
; live coding setup.

(local repl (require :lib.repl))
(local fennel (require :lib.fennel))
(local cfg (require :game.config))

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

; When we press the 'R' key, reload any changed code modules.
(fn love.keypressed [key scancode repeat?]
  ; debug keys
  (when (and cfg.debug (= :key cfg.live-code))
    (when (= key :r)
      (print "Running hotloads...")
      (local live-code (require :game.live-code))
      (live-code.watch-and-hotswap!))
  ))

; This function is called once per frame. For now, we'll
; just have it run our hotloads.
(fn love.update []
  (when (and cfg.debug (= :frame cfg.live-code))
    (local live-code (require :game.live-code))
    (live-code.watch-and-hotswap!)))

; Load our spiraling shapes example.
(local example (require :game.example))

(fn count-lines [str]
 (let [(_ newlines) (str:gsub "\n" "")] (+ 1 newlines)))

(fn draw-live-code-errors []
  (local live-code (require :game.live-code))
  (let [font (love.graphics.getFont)
        errors (live-code.get-errors)
        nlines (count-lines errors)
        width (+ 10 (font:getWidth errors))
        height (+ 12 (* nlines (font:getHeight errors)))]
   (when (not= "" errors)
     (love.graphics.scale 1.2 1.2)
     (love.graphics.setColor 0 0 0 0.95)
     (love.graphics.rectangle :fill 0 0 width height)
     (love.graphics.setColor 1 0 0 1)
     (love.graphics.print errors 5 5))))

(fn love.draw []
  ; draw our example
  (do
    (love.graphics.push :all)
    (example.draw)
    (love.graphics.pop))
  ; debug drawing
  (do
    (love.graphics.push :all)
    (when cfg.debug
      (when cfg.live-code
        (draw-live-code-errors)))
    (love.graphics.pop)))

