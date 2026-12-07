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
