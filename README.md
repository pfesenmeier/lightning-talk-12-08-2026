# lightning-talk-12-08-2026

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

The demos target Neovim 0.12. Heads up for 0.13, coming soon: `:connect` with
no arguments picks from known servers and ssh hosts, and
`:connect ssh://[user@]host[:port]` attaches to nvim on a remote machine.
