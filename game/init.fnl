; This is the entrypoint for our actual game code.
;
; We've now separated our Fennel setup and the example code
; out into their own files, and we've added a bare-bones
; live coding setup.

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

; When we press the 'R' key, reload any changed code modules.
(fn love.keypressed [key scancode repeat?]
  (when (= key :r)
    (print "Checking hotloads...")
    (local live-code (require :game.live-code))
    (live-code.watch-and-hotswap!)))

; Load our spiraling shapes example.
(require :game.example)

; (print "test")
