## Neovim in one slide

- A text editor that runs in your terminal (a fork of Vim, since 2014)
<!-- pause -->
- Configured and extended in Lua, a small scripting language
<!-- pause -->
- It has quietly turned into a platform: I built an AI agent manager on it

## Batteries included

Things that used to need a plugin now ship with the editor

- **Plugin manager** — `vim.pack`, new in 0.12
<!-- pause -->
- **Language servers** — go to definition, errors, rename, like VS Code, in two lines of config
<!-- pause -->
- **Tree-sitter** — a real parser, so the editor sees functions and classes, not just text
<!-- pause -->
- **HTTP** — `vim.net.request()`, call any API from your editor

## One editor, many screens

Every Neovim is a server; the window you see is just a client

- `:restart` — restart the editor, keep every file and window open
<!-- pause -->
- `:detach` — close the window, the editor keeps running; reattach from any terminal
<!-- pause -->
- `:connect` — point this window at a different running Neovim
<!-- pause -->

Coming in 0.13: `:connect ssh://host` — edit a remote machine with your own setup

## A terminal inside the editor

- `:terminal` — a real terminal in a split: run your shell, tests, anything
<!-- pause -->
- Programs in it can signal the editor: "I moved to /tmp", "I'm done"
<!-- pause -->
- Lua can type into it, or be the program behind it

## plex.nvim: AI agents side by side

My plugin, built from the parts so far

- Each project gets its own Neovim server; `:connect` hops between them
<!-- pause -->
- Each agent runs in a terminal and signals: working, needs you, done
<!-- pause -->
- The agent list is text: add a line to start an agent, delete it to stop one

## The agent calls back

Every terminal knows the address of the editor it runs in

- So the agent can ask: what file is open? what did I select? what are the errors?
<!-- pause -->
- Or run tests in a window you can watch, and read the results
<!-- pause -->
- Packaged as two Claude Code skills: `nvim-state` and `nvim-run`

Ask: "what's wrong in my editor?" · "run the tests"
