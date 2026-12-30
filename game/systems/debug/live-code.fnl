; In debug builds, runs our live code setup.

(local cfg (require :game.config))

; reload when we press 'F5' in :key mode
(fn sys-keypressed [key scancode repeat?]
  (when (and (= :key cfg.live-code) (= key :f5))
    (print "Running hotloads...")
    (local live-code (require :game.live-code))
    (live-code.watch-and-hotswap!)))

; reload every frame in :frame mode
(fn sys-update []
  (when (= :frame cfg.live-code)
   (local live-code (require :game.live-code))
   (live-code.watch-and-hotswap!)))

; -- Module Exports ---------------------------------------
{: sys-keypressed
 : sys-update}
