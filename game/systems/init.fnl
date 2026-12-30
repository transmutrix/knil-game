; A manager for our game systems.

(local cfg (require :game.config))

; ---------------------------------------------------------
; An ordered list of all the systems in the entire game.
; Systems are loaded and called in this order.
(local system-names [
  :game.systems.base.gc
  :game.systems.example
  ])

; ---------------------------------------------------------
; Debug systems are only loaded if we launched in debug mode.
(when cfg.debug
  (table.insert system-names :game.systems.debug.live-code)
  (table.insert system-names :game.systems.debug.hotkeys)
  (table.insert system-names :game.systems.debug.overlay)
  (table.insert system-names :game.systems.debug.errors))

; Load all the systems into an array.
(local systems (icollect [_ name (ipairs system-names)] (require name)))
(print (string.format "[systems] loaded %i systems." (length systems)))

; We'll store any runtime errors so they can be displayed.
(local errors {})

; Grab any errors so they can be displayed somewhere.
(fn get-errors []
  (let [messages (icollect [k v (pairs errors)] v)]
  (table.sort messages)
  (table.concat messages "\n")))

; Try to call a function on a system and trap any errors.
(fn call-fn [name module fn-name ...]
  (let [fn? (. module fn-name)]
   (when (= :function (type fn?))
    (tset errors name nil)
    (fn on-err [err] (tset errors name err))
    (xpcall fn? on-err ...))))

; Iterate over systems and call a function on them.
(fn call [fn-name ...]
  (each [i system (ipairs systems)]
   (let [name (or (. system-names i) "?")]
    (call-fn name system fn-name ...))))

; -- Module Exports ---------------------------------------
{: call
 : get-errors}
