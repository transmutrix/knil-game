; Our setup for watching and reloading Fennel modules.

(local fennel (require :lib.fennel))
(local loader (require :lib.fennel_load))
(local lume (require :lib.lume))

; A list of any modules we _don't_ want to be hotswapped
; if they should change on disk. In our case, this will
; be the "state" module.
(local exclude {:game.state true })

; We'll store any buils errors so they can be displayed.
(local errors {})

; Try to reload a module and hotswap it in.
(fn reload-module! [name]
  ; Macros: cache any existing version of the module
  (local macro-loaded fennel.macro-loaded)
  (local old-macro-module (. macro-loaded name))
  ; Macros: Force future macro imports of `name` to recompile it.
  (tset macro-loaded name nil)
  ; Clear errors for a module before we try reloading it.
  (tset errors name nil)
  ; If the module was already loaded, swap it.
  (when (. package.loaded name)
    (print (.. "[hotswap] reloading " name))
    ; Use lume's helper to do the reload + swap.
    (local (_ err) (lume.hotswap name))
    ; Record any errors we get.
    (when err
      (local message (tostring err))
      (tset errors name message)
      (print (.. "[ERROR] [hotswap] " name ": " message))
      ; Restore the old macro compile.
      (tset macro-loaded name old-macro-module))))

; Go down the list of all the modules and see if they've
; been modified.
(fn watch-and-hotswap! []
  (each [name known (pairs loader.loaded)]
   (let [info (love.filesystem.getInfo known.path)]
    (when (and info (> info.modtime known.modtime))
     (reload-module! name)))))

; Grab any errors so they can be displayed somewhere.
(fn get-error-message []
  (let [messages (icollect [k v (pairs errors)] (.. k ":\n" v))]
  (table.sort messages)
  (table.concat messages "\n")))

; Export our user-facing functions.
{: reload-module!
 : watch-and-hotswap!
 : get-error-message}
