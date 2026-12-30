
# Legend of Knil

_Legend of Knil_ is a small, top-down action-adventure game
being created as part of a [digital book](https://legend-of-knil.com)
about game development with LÖVE and Fennel.

This game runs on [LÖVE](https://love2d.org). It is written
primarily in the [Fennel](https://fennel-lang.org)
programming language.

<!--TODO: add a trailer embed once there is one-->

<!--TODO: add some screenshots as well?-->


## Getting Started

If you have LÖVE installed and on your PATH, you can run the
game from a shell with `love --console knil-game`.

For more detailed help, please [read the book](https://legend-of-knil.com).


## Git Tags

Each chapter of the book is associated with a git tag on
this repo. This is to make it easy to view or diff a
snapshot of the codebase that corresponds with a given
chapter.


## REPL

A minimalist Fennel REPL is exposed to stdout. You can use
it to explore the running game's state, print things, and
run code.

```fennel
; pretty-print a table
(view {:x 1 :y 2})
```

You can expose new things to the REPL by adding them to the
environment extras passed in when it is created.


## Live Coding

In a debug build, this game supports live coding. When
you modify one of the Fennel files on disk, it will be
reloaded after a moment if live-code is enabled.

Programming in this environment therefore requires some
consideration -- any one-time startup you do at file scope
in a module will be re-done every time that module is
reloaded.

If you want some information to persist across reloads of
the module, store it in the `state` module, which is just a
big table of state for the entire game.


## Architecture

Most game code lives in _systems_ (see: [game/systems/](/game/systems/)).
To include a system in the game, add it to the top level
systems list in [game/systems/init.fnl](/game/systems/init.fnl).

Each system exposes certain functions to be called to handle
different events, such as `sys-draw` or `sys-keypressed`.
These can be called on loaded systems using
`(systems.call :sys-do-something ...)`. If a system does not
have a given function, then it is not called.


## Vendored Libraries

- fennel (1.6.1) ([site](https://fennel-lang.org))
- lume (2.3.0) ([repo](https://github.com/rxi/lume))
