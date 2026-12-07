## Lua stdlib: the `vim` module

Batteries Lua leaves out, built into Neovim (`:h lua-stdlib`)

- `vim.iter` — `map` `filter` `fold` `take` `unique` `join`, lists *and* iterators
- `vim.deepcopy` · `vim.tbl_deep_extend` · `vim.defaulttable` · `vim.spairs`
- `vim.split` · `vim.trim` · `vim.startswith` · `vim.inspect` / `vim.print`
- `vim.json` (now pretty: `indent`, `sort_keys`) · `vim.base64` · `vim.text.diff`
- `vim.version` — parse, compare, ranges · `vim.list.unique` · `vim.list.bisect`
- `vim.re` / `vim.lpeg` — real grammars, not just patterns

## Editor stdlib: the editor as a runtime

What used to need a plugin (or a shell-out) is one call away

- **Files** — `vim.fs.find` `root` `dir` `joinpath` `relpath` `ext` `rm`
- **Watch** — `vim.uv.new_fs_event()` (libuv: inotify / FSEvents)
- **Processes** — `vim.system(cmd):wait()` or async with a callback
- **Tree-sitter** — parse any buffer or string, query it like a database
- **LSP** — `vim.lsp.config()` + `vim.lsp.enable()`, no plugin needed
- **HTTP** — `vim.net.request(url)` to GET, `vim.uv.new_tcp()` to serve

`script.lua` — select a block, `:'<,'>lua`, watch `:messages`
