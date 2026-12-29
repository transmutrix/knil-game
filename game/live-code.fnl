; Our setup for watching and reloading Fennel modules

; A list of any modules we _don't_ want to be hotswapped
; if they should change on disk. In our case, this will
; be the "state" module.
(local exclude {:game.state true })

; Load lume for its `hotswap` function.
(local fennel (require :lib.fennel))
(local lume (require :lib.lume))

(local modtimes {})
(local errors {})

; Build the path for a normal fennel module.
; NOTE: This currently _only_ supports reloading .fnl files!
(fn module-path [name]
  (.. (name:gsub "%." "/") ".fnl"))

; Build a dictionary of all the names we're tracking.
(fn watched-names []
  (local names {})
  (each [name _ (pairs package.loaded)] (tset names name true))
  (each [name _ (pairs fennel.macro-loaded)] (tset names name true))
  names)

; Try to reload a module and hotswap it in.
(fn reload-module! [name]
  ; Macros: cache any existing version of the module
  (local macro-loaded fennel.macro-loaded)
  (local old-macro-module (. macro-loaded name))
  ; Macros: Force future macro imports of `name` to recompile it.
  (tset macro-loaded name nil)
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
  ; Go through all the modules we're watching.
  (each [name _ (pairs (watched-names))]
    (when (and (= :string (type name))
               (not (. exclude name)))
      ; Get metadata for the file.
      (var info (love.filesystem.getInfo (module-path name)))
      ; If we didn't get it, see if it's actually a
      ; directory with an `init` beneath it.
      (when (not info)
        (let [init-path (module-path (.. name ".init"))]
         (set info (love.filesystem.getInfo init-path))))
      ; If we actually got the metadata, compare modtimes.
      (when info
        (local known (. modtimes name))
        (if (not known)
              (tset modtimes name info.modtime)
            (> info.modtime known)
            (do
              (tset modtimes name info.modtime)
              (reload-module! name)))))))

; Grab any errors so they can be displayed somewhere.
(fn get-error-message []
  (let [messages (icollect [k v (pairs errors)]
                  (.. k ":\n" v))]
  (table.sort messages)
  (table.concat messages "\n")))

; Export our user-facing functions.
{: reload-module!
 : watch-and-hotswap!
 : get-error-message}
