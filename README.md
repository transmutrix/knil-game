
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


## REPL

A minimalist Fennel REPL is exposed to stdout. You can use
it to explore the running game's state, print things, and
run code.

```fennel
# pretty-print something
(g-repl.view {:x 1 :y 2})
```

You can expose new things to the REPL by storing them in a
global variable, like this:

```fennel
(global g-foo "value")
```

However, there is already a global table called `g-repl`
where you can put things to access them without polluting
the global environment.


## Git Tags

Each chapter of the book is associated with a git tag on
this repo. This is to make it easy to view or diff a
snapshot of the codebase that corresponds with a given
chapter.


## Vendored Libraries

- fennel (1.6.1) ([site](https://fennel-lang.org))

