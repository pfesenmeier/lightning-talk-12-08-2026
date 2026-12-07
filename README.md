# lightning-talk-12-08-2026

## Setup

Requirements:

- Neovim 0.12 or later
- [lua-language-server](https://luals.github.io/#install), on `$PATH`:
  - macOS: `brew install lua-language-server`
  - Arch: `pacman -S lua-language-server`
  - Anything else: unpack a
    [release](https://github.com/LuaLS/lua-language-server/releases) and put
    its `bin/` on `$PATH`
- `git` and `curl` (for `vim.pack` and `vim.net.request`), and `bash` (for the
  terminal demos)
- A C compiler (`cc`, or `$CC`), Linux or macOS, for `:Doom`
- A Nerd Font in your terminal, for render-markdown's icons

Then start Neovim with the talk config, which installs the plugins on first
run and registers lua-language-server:

```sh
nvim -u init.lua script.lua
```

Check it with `:checkhealth vim.lsp`.

Keys:

- `<Space>s` toggles the slides (`slides.md`)
- `<C-b>` toggles in and out of Terminal mode
- `:Doom` plays DOOM ([actually-doom.nvim](https://github.com/seandewar/actually-doom.nvim)):
  pick `1` (the bundled shareware WAD); the first run builds it, which takes
  under a minute. Arrows move, `x` fires, Space opens doors, `<C-\><C-n>`
  leaves Terminal mode. In kitty, Ghostty or WezTerm it draws real pixels with
  the kitty graphics protocol; `CTRL-K` switches to colored cells and back.

The config sets `$VIMINIT` to load itself, so the nvims it starts load it
too: the workspace servers plex starts, and plain `nvim` run in its
terminals.

The config turns on ui2, Neovim's experimental new message UI: output shows in
a window at the bottom right for 10 seconds with no "Press ENTER" prompt, and
`:messages` opens everything in a pager window (`q` closes it).

## Neovim stdlib highlights

Demos for each are in [`script.lua`](script.lua): select a block with `vip`,
run it with `:lua`, and read the output in `:messages`.

- **`vim.iter`**: `map`, `filter`, `fold`, `take`, `unique` and `join` over
  lists, dicts and plain Lua iterators
- **Tables**: `vim.deepcopy`, `vim.tbl_deep_extend`, `vim.defaulttable`,
  `vim.spairs`
- **Strings**: `vim.split`, `vim.trim`, `vim.startswith`, `vim.inspect`
- **Lists**: `vim.list.unique` and `vim.list.bisect` (new in 0.12)
- **Encoding**: `vim.json` (pretty output new in 0.12), `vim.base64`,
  `vim.text.hexencode`
- **Diffs**: `vim.text.diff`
- **Versions**: `vim.version`: parse, compare and ranges
- **Grammars**: `vim.re` and `vim.lpeg`
- **File system**: `vim.fs.find`, `root`, `dir`, `joinpath`, `relpath`,
  `ext`, `rm`
- **File watcher**: `vim.uv.new_fs_event()`
- **Processes**: `vim.system`, sync with `:wait()` or async with a callback
- **Tree-sitter**: parse a buffer or a string and query it
- **LSP**: `vim.lsp.config()` and `vim.lsp.enable()`, with no plugin
- **HTTP**: `vim.net.request()` to GET (new in 0.12), `vim.uv.new_tcp()` to
  serve
- **Client / server**: `:restart`, `:detach`, `:connect` (new in 0.12),
  `--remote-ui`, and `vim.rpcrequest()` to drive another nvim from Lua
- **Terminal**: `:terminal` and `jobstart(cmd, { term = true })`,
  `chansend()`, `TermRequest` to catch escape sequences (OSC 7, OSC 133,
  your own), `TermClose` exit codes, and `nvim_open_term()`

- **plex.nvim**: one slide and demo per module. `plex.projects` (a headless
  nvim server per workspace, `:connect` between them), `plex.agents` (start
  and list agents over RPC), `plex.term` (agent state from OSC 7501),
  `plex.termlink` (clickable OSC 8 links) and `plex.explorer` (floating panes
  you edit to start and stop agents). The demos use
  [`fake-agent.sh`](fake-agent.sh), a pretend agent that reports its state
  like Claude Code, so they need no network or account. They add this folder
  to plex's project list; the last block, "Clean up", removes it
- **Agent skills**: `$NVIM`, `nvim -l` and `vim.rpcrequest()` let an agent
  in a Neovim terminal call back into the editor. The talk demos
  [plex.nvim](https://github.com/pfesenmeier/plex.nvim)'s `nvim-state` and
  `nvim-run` skills: see its README to install them, then start your agent
  from a `:terminal` in this config

The demos target Neovim 0.12. Heads up for 0.13, coming soon: `:connect` with
no arguments picks from known servers and ssh hosts, and
`:connect ssh://[user@]host[:port]` attaches to nvim on a remote machine.
