## Lua stdlib: the `vim` module

Batteries Lua leaves out, built into Neovim (`:h lua-stdlib`)

- `vim.iter` — `map` `filter` `fold` `take` `unique` `join`, lists *and* iterators
<!-- pause -->
- `vim.deepcopy` · `vim.tbl_deep_extend` · `vim.defaulttable` · `vim.spairs`
<!-- pause -->
- `vim.split` · `vim.trim` · `vim.startswith` · `vim.inspect` / `vim.print`
<!-- pause -->
- `vim.json` (now pretty: `indent`, `sort_keys`) · `vim.base64` · `vim.text.diff`
<!-- pause -->
- `vim.version` — parse, compare, ranges · `vim.list.unique` · `vim.list.bisect`
<!-- pause -->
- `vim.re` / `vim.lpeg` — real grammars, not just patterns

## Editor stdlib: the editor as a runtime

What used to need a plugin (or a shell-out) is one call away

- **Files** — `vim.fs.find` `root` `dir` `joinpath` `relpath` `ext` `rm`
<!-- pause -->
- **Watch** — `vim.uv.new_fs_event()` (libuv: inotify / FSEvents)
<!-- pause -->
- **Processes** — `vim.system(cmd):wait()` or async with a callback
<!-- pause -->
- **Tree-sitter** — parse any buffer or string, query it like a database
<!-- pause -->
- **LSP** — `vim.lsp.config()` + `vim.lsp.enable()`, no plugin needed
<!-- pause -->
- **HTTP** — `vim.net.request(url)` to GET, `vim.uv.new_tcp()` to serve

`script.lua` — select a block, `:'<,'>lua`, watch `:messages`

## Client / server: one editor, many UIs

Every `nvim` is a server; the terminal UI is just a client (`:h ui-lifecycle`)

- `:restart` — new process, same session and windows (`ZR`)
<!-- pause -->
- `:detach` — close the UI, the editor keeps running
<!-- pause -->
- `nvim --server $ADDR --remote-ui` — attach again, from any terminal
<!-- pause -->
- `:connect $ADDR` — move this UI to another running nvim
<!-- pause -->
- `vim.rpcrequest()` — drive any nvim from Lua, with the API the UIs use

## Heads up: 0.13 is coming soon

Not in 0.12 (what this demo runs), but close:

- `:connect` — no arguments: pick from known servers and `~/.ssh/config` hosts
<!-- pause -->
- `:connect ssh://[user@]host[:port]` — your UI, a remote nvim, over SSH
<!-- pause -->
- Installs nvim and copies your config to the remote if needed
<!-- pause -->
- `:detach!` — survive a dropped connection, then `:connect` to pick it back up

## Terminal: a real terminal emulator you can script

- `:terminal`, or `jobstart(cmd, { term = true })` from Lua
<!-- pause -->
- `chansend()` types into it; `b:term_title` and `TermClose` report back
<!-- pause -->
- `TermRequest` — catch escape sequences (OSC / DCS / APC) the program prints
<!-- pause -->
- OSC 7: the shell reports its directory; OSC 133 marks prompts for `]]` / `[[`
<!-- pause -->
- `nvim_open_term()` — a terminal with Lua behind it, no process needed

## Closing the loop: the agent calls back

An agent in a `:terminal` can reach the editor it runs in

- `$NVIM` — Neovim sets it in every terminal: its own server socket
<!-- pause -->
- `nvim --server $NVIM --remote-send ':e foo.lua<CR>'` — type keys into it
<!-- pause -->
- `--remote-expr` evaluates and prints, but writes escape codes on a tty
<!-- pause -->
- So the skills use `nvim -l`: a script with the whole `vim` module, no UI
<!-- pause -->
- `vim.fn.sockconnect('pipe', $NVIM, { rpc = true })` → a channel
<!-- pause -->
- `vim.rpcrequest(chan, 'nvim_exec_lua', 'return dofile(...)', ...)` — run Lua inside the editor, get the result back

## Skills: teach the agent the trick

A skill is a folder: `SKILL.md` plus the scripts it calls

```markdown
---
name: nvim-state
description: Read the live state of the user's Neovim ... Use
  whenever the user refers to their editor: "this file", "my selection"
allowed-tools: Bash("${CLAUDE_SKILL_DIR}/nvim-state" *)
---
```

<!-- pause -->
- `description` — when to reach for it; the agent reads only this up front
<!-- pause -->
- The body — commands, and how to read the output right
<!-- pause -->
- Symlink the folder into `~/.claude/skills/`, and it is there next session

## nvim-state and nvim-run

From `plex.nvim/skills/`, both built on that one RPC call

- `nvim-state` — reads: `summary`, `selection`, `diagnostics`, `lines`, `quickfix`
<!-- pause -->
- "Fix this" → the agent's own terminal is excluded, so focus is `wincmd p`
<!-- pause -->
- Which terminal is mine? It sends its pids up the tree; nvim matches `jobpid()`
<!-- pause -->
- `nvim-run npm test` — a new terminal buffer you can open and watch
<!-- pause -->
- Output streams back to the agent, escape codes stripped, with the real exit code
<!-- pause -->
- Ctrl-C the agent → the job stops; outside Neovim it just runs the command

Ask: "what's wrong in my editor?" · "run the tests"

## Closer: DOOM, built from the same parts

`actually-doom.nvim` — `:Doom`, no shell, no pty

- `vim.system()` — runs the DOOM process in the background
<!-- pause -->
- `vim.uv.new_pipe()` — a socket: frames come in, keys go out
<!-- pause -->
- `nvim_open_term()` — the screen: a terminal buffer used as a canvas
<!-- pause -->
- `nvim_chan_send()` — draws each frame with escape codes: colored cells, or kitty graphics that point at shared memory for real pixels
<!-- pause -->
- `vim.on_key()` — catches your keys and sends them to DOOM

`:Doom`, pick `1` — arrows move, `x` fires, Space opens doors, `<C-\><C-n>` to escape
