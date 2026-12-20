; Based on this setup:
;   https://codeberg.org/alexjgriffith/min-love2d-fennel/src/branch/master/lib/stdio.fnl
;
; This module exists to expose stdio over a channel so that
; another thread can use it without blocking execution. We
; use this to create a barebones REPL for love.
;
; Documentation:
;   https://love2d.org/wiki/Thread
;   https://love2d.org/wiki/Channel
;   https://love2d.org/wiki/love.event (love.handlers)
;   https://www.lua.org/pil/9.html     (Lua coroutines)
;
; This module is loaded twice
;  1. First in the main thread where ... is nil.
;  2. Then again in a separate thread where ... holds the
;     channel used to communicate with the main thread.
;
; Returns a module with one exposed function `start` that
; spins up the REPL.

(local fennel (require :lib.fennel))
(require :love.event)


; Write the REPL prompt, then wait for input.
(fn prompt [cont?]
  (io.write (if cont? ".." ">> "))
  (io.flush)
  (.. (tostring (io.read)) "\n"))


; Given an event and the channel, call `demand` on the
; channel. `demand` will block util a message is in the
; queue, then pop and return it. Then we write if it's a
; write, or we push the event if it's a read. After that,
; we call the looper again, recursing indefinitely.
(fn looper [event channel]
  (match (channel:demand)
    [:write vals] (do (io.write (table.concat vals "\t"))
                      (io.write "\n"))
    [:read cont?] (love.event.push event (prompt cont?)))
  (looper event channel))


; When this file is loaded, match any incoming args.
; If there are two non-nil values, bind them to event and
; channel, then call the looper and pass them in.
(match ...
  (event channel) (looper event channel))


; Spin up the REPL. We load *this file*, then compile it,
; we create a thread with the compiled code and a coroutine
; with Fennel's built in REPL.
;
; The thread is used to do the console i/o _without_
; blocking on the main thread where the game is running.
; Otherwise, the game would freeze and wait for your text
; commands.
;
; The coroutine is then used to run code from the console on
; the main thread intentionally, because we want the user's
; REPL commands to run there, with the full context of the
; game. Whew!
;
; Pass a table for `?extras` to expose extra values as
; globals inside the REPL.
(fn start [?extras]
  (let [code (love.filesystem.read "lib/repl.fnl")
        luac (if code
                 (love.filesystem.newFileData
                   (fennel.compileString code) "io")
                 (love.filesystem.read "lib/repl.lua"))
        thread (love.thread.newThread luac)
        io-channel (love.thread.newChannel)
        ; Note: Fennel 1.5 has updated `repl` to be a table
        ; with a metatable __call value. `coroutine.create`
        ; does not reference this value! By applying partial
        ; we fix this issue in a backwards-compatible way.
        coro (coroutine.create (partial fennel.repl))
        options {
          ; Take any extras we supply, but fall back to _G.
          :env (setmetatable (or ?extras {}) {:__index _G})
          ; Note: Without this, Fennel would build its own
          ; list of allowed globals from the keys in
          ; `?extras`, and it would _ignore_ the stuff in
          ; `__index`, meaning it would _hide_ all the stuff
          ; in _G from the REPL. That is, `print` and `love`
          ; would be inaccessible unless `?extras` exposed
          ; them explicitly.
          :allowedGlobals false
          :readChunk (fn [{: stack-size}]
                      (io-channel:push [:read (< 0 stack-size)])
                      (coroutine.yield))
          :onValues  (fn [vals]
                      (io-channel:push [:write vals]))
          :onError   (fn [errtype err]
                      (io-channel:push [:write [err]]))
          :moduleName "lib.fennel"}]
    ; This thread will send "eval" events for us to consume.
    (coroutine.resume coro options)
    (thread:start :eval io-channel)
    ; Add a handler for the event that invokes our coroutine.
    (set love.handlers.eval
     (fn [input] (coroutine.resume coro input)))))


; Return a table with our starter function. Note that
; `: start` is a shorthand for `:start start` -- it lets us
; add a field with the same name as the already-bound name
; for the variable.
{: start}
