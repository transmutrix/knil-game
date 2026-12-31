; Manages the Lua garbage collector.

(local cfg (require :game.config))

; Pause automatic garbage collection. We will invoke it.
(collectgarbage :stop)

; How much memory was recovered last time we ran the gc?
(var runs 0)
(var last-collected 0)
(var cycle-finished-at 0)

; How much memory is the Lua VM using right now?
(fn get-memory-usage []
 (collectgarbage :count))

; Do a "complete" garbage collection. This can be slow so
; we'll only call it in very specific circumstances.
(fn collect-all []
 (collectgarbage :collect))

; Each frame, step the garbage collector.
(fn sys-update []
 (let [usage-before (get-memory-usage)]
  ; Do one bounded step of garbage collection.
  (set runs (+ 1 runs))
  (let [cycle-finished (collectgarbage :step cfg.gc-step-size)]
   (when cycle-finished (set cycle-finished-at runs)))
  (set last-collected (- usage-before (get-memory-usage)))))

; Draw stats using the overlay system.
(fn sys-debug-draw []
 ; Send some stats to the debug overlay
 (local overlay (require :game.systems.debug.overlay))
 (when overlay
  (let [used (/ (get-memory-usage) 1024)
       flux (/ last-collected 1024)
       flux-percent (* 100 (/ flux (+ used flux)))]
  (overlay.add-top-row (string.format "memory: %5.2f MB" used))
  (overlay.add-top-row (string.format "collected: %5.4f MB (%.1f%%)"
                        flux flux-percent))
  (overlay.add-top-row (string.format "gc finished? %s"
                        (if (= cycle-finished-at runs) "yes" "no"))))))


; -- Module Exports ---------------------------------------
{: sys-update
 : sys-debug-draw
 : collect-all}
