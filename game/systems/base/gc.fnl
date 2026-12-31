; Manages the Lua garbage collector.

(local cfg (require :game.config))

; Pause automatic garbage collection. We will invoke it.
(collectgarbage :stop)

; We'll track a couple pieces of information.
(var runs 0)
(var last-collected 0)
(var cycle-finished-at 0)

; How much memory is the Lua VM using right now?
(fn get-used-kb []
 (collectgarbage :count))

; Call this before doing work that could generate a lot of
; garbage and blow out our memory budget, like parsing a
; huge JSON file during a loading screen or something.
(fn collect-resume []
  (collectgarbage :restart))

; Do a "complete" garbage collection. This can be slow so
; we'll only call it in very specific circumstances.
(fn collect-all []
 (collectgarbage :collect))

; Distribute GC work & try to stay within a time budget.
; Based on this approach:
;   https://github.com/1bardesign/batteries/blob/master/manual_gc.lua
(fn collect-step []
 (let [budget     cfg.gc-frame-budget
       max-steps  cfg.gc-step-size
       cap        cfg.gc-max-mem
       start-time (love.timer.getTime)]
  ; Run distributed collection and try to keep within our
  ; time budget.
  (var steps 0)
  (var finished false)
  (while (and (not finished)
              (< steps max-steps)
              (< (- (love.timer.getTime) start-time) budget))
   (set finished (collectgarbage :step 1))
   (set steps (+ 1 steps)))
  ; If we blow our memory cap, do a full collect.
  (when (> (/ (get-used-kb) 1024) cap)
    (print "[gc] warning - memory cap exceeded!")
    (set finished true)
    (collect-all))
  ; Don't collect outside the budgeted time.
  (collectgarbage :stop)
  ; Return whether we finished or not.
  finished))

; Each frame, step the garbage collector.
(fn sys-update []
 (set runs (+ 1 runs))
 ; Do one bounded step of garbage collection.
 (local prior-usage (get-used-kb))
 (when (collect-step) (set cycle-finished-at runs))
 (collectgarbage :stop) ; Note: has to be done every time!
 (set last-collected (- prior-usage (get-used-kb))))

; Draw stats using the overlay system.
(fn sys-debug-draw []
 (local overlay (require :game.systems.debug.overlay))
 (when overlay
  (let [used (/ (get-used-kb) 1024)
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
 : collect-resume
 : collect-all}
