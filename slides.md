# Vibecoding Neovim Plugins

## "hyperextensible Vim-based text editor"

<!-- pause -->
- `:help lua-vim`
<!-- pause -->
  - interact with environment: `vim.fs`, `vim.system`, `vim.net`
<!-- pause -->
  - work with data: `vim.version`, `vim.uri`, `vim.json`, `vim.base64`
<!-- pause -->
  - work with code: `vim.treesitter`, `vim.lsp`
<!-- pause -->
  - niceties: `vim.iter`, `vim.tbl_get`

## "hyperextensible Vim-based text editor"

- run the server anywhere: `nvim --embed`
<!-- pause -->
- use any frontend: `tui`, `GUI`, web, vscode plugin
<!-- pause -->
- multiplex with `:connect`, `:disconnect`, `:restart` commands (`:connect ssh://host` coming 0.13)
<!-- pause -->
- execute lua scripts with `#!/usr/bin/env -S nvim -l`
<!-- pause -->
- run embedded terminals with `:terminal`

## plex.nvim

- handle escapes sequences:
    - Listen for `OSC 9;4` (progress) from `dotnet`, `winget`, `cargo`
    <!-- pause -->
    - `OSC 7501` (Program Status Protocol) from `claude`
    <!-- pause -->
    - `OSC 8` (file links)

<!-- pause -->
- Project switching (multiple neovims)
- Easily spin up worktrees and agents

- 

## The agent calls back

Every terminal knows the address of the editor it runs in

- So the agent can ask: what file is open? what did I select? what are the errors?
<!-- pause -->
- Or run tests in a window you can watch, and read the results
<!-- pause -->
- Packaged as two Claude Code skills: `nvim-state` and `nvim-run`

Ask: "what's wrong in my editor?" · "run the tests"
