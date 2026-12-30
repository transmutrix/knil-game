; This is the entrypoint for our actual game code.

(local repl (require :lib.repl))
(local fennel (require :lib.fennel))
(local cfg (require :game.config))
(local systems (require :game.systems))

; This table holds stuff we want to expose to the REPL as
; globals. That is, in the REPL we could say `(view test)`.
; Try `(view love.graphics)` in the REPL to see a printout
; of all the functions inside love.graphics, for example.
(local repl-env {
  : fennel
  :view fennel.view
  :call systems.call})

(fn love.load []
  ; Give our extra context to the REPL.
  (repl.start repl-env)
  (systems.call :sys-load))

(fn love.keypressed [key scancode repeat?]
  (systems.call :sys-keypressed key scancode repeat?))

(fn love.update []
  (systems.call :sys-update))

(fn love.draw []
  (do
    (love.graphics.push :all)
    (systems.call :sys-draw)
    (love.graphics.pop))
  (when cfg.debug
    (love.graphics.push :all)
    (systems.call :sys-debug-draw)
    (love.graphics.pop)))

