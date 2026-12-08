-- Minimal config for the lightning talk. Needs Neovim 0.12+ (vim.pack).
-- Try it without touching your own config:
--   nvim -u init.lua

-- `-u` skips your own init.lua, but Neovim still sources the plugin/ and
-- after/ folders of ~/.config/nvim. Those often expect globals that init.lua
-- sets (mini.nvim-style configs use `Config`), so drop them from the path.
local user_config = vim.fn.stdpath('config')
vim.opt.runtimepath:remove(user_config)
vim.opt.runtimepath:remove(vim.fs.joinpath(user_config, 'after'))

-- Leader first, so mappings below pick it up.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- ui2 (experimental in 0.12): the new message and cmdline UI. No "Press
-- ENTER" after multi-line output, and :messages opens in a pager window.
-- Messages go to a small window that fades after 10 seconds, so they stay
-- visible in Terminal mode too (the cmdline would show -- TERMINAL -- instead).
require('vim._core.ui2').enable({
  msg = { targets = 'msg', msg = { timeout = 10000 } },
})

-- Sanity options
local o = vim.opt
o.number = true
o.relativenumber = true
o.mouse = 'a'
o.clipboard = 'unnamedplus'
o.ignorecase = true
o.smartcase = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.signcolumn = 'yes'
o.termguicolors = true
o.undofile = true
o.splitright = true
o.splitbelow = true
o.scrolloff = 5
o.updatetime = 250

-- Plugins
vim.pack.add({
  'https://github.com/MeanderingProgrammer/render-markdown.nvim',
  'https://github.com/pfesenmeier/slidedeck.nvim',
  'https://github.com/pfesenmeier/plex.nvim',
  'https://github.com/seandewar/actually-doom.nvim',
})

-- render-markdown: draws headings, tables and code blocks in the slides.
-- Its icons need a Nerd Font in the terminal.
require('render-markdown').setup({})

-- slidedeck: `:Slidedeck [file]` toggles the presentation.
-- `file` is slides.md next to this init.lua, so <Leader>s works right away.
local talk_dir = vim.fs.dirname(vim.fs.abspath(debug.getinfo(1, 'S').source:sub(2)))
require('slidedeck').setup({ file = vim.fs.joinpath(talk_dir, 'slides.md') })
vim.keymap.set('n', '<Leader>s', '<Cmd>Slidedeck<CR>', { desc = 'Slidedeck' })

-- Terminal: <C-b> toggles in and out of Terminal mode.
vim.keymap.set('t', '<C-b>', [[<C-\><C-n>]], { desc = 'Leave Terminal mode' })
vim.api.nvim_create_autocmd('TermOpen', {
  group = vim.api.nvim_create_augroup('talk.term', {}),
  callback = function(ev)
    -- Only in terminal buffers, so <C-b> (page up) still works elsewhere.
    vim.keymap.set('n', '<C-b>', '<Cmd>startinsert<CR>', { buffer = ev.buf, desc = 'Enter Terminal mode' })
  end,
})

-- actually-doom: `:Doom` plays the bundled shareware DOOM. The first run
-- builds it with your C compiler (`cc`, or `$CC`). In kitty, Ghostty or
-- WezTerm it draws real pixels with the kitty graphics protocol; elsewhere it
-- falls back to colored cells. In the game, CTRL-K switches between the two.
-- On Linux the build links `-lm` before the object files, which breaks on
-- linkers that default to --as-needed (Ubuntu, Debian): "undefined reference
-- to `powf'". Same flags here, with -lm moved to the end.
if vim.fn.has('linux') == 1 then
  local cflags = { vim.env.CC or 'cc', '-std=c99', '-DNDEBUG', '-DFEATURE_SOUND', '-O3',
    '-D_POSIX_C_SOURCE=199309', '-D_GNU_SOURCE', '-flto=auto' }
  require('actually-doom').setup({
    build = {
      cc = {
        compile_cmd = function(src, obj)
          return vim.list_extend(vim.deepcopy(cflags), { '-c', src, '-o', obj })
        end,
        link_cmd = function(objs, exe)
          local cmd = vim.list_extend(vim.deepcopy(cflags), { '-o', exe })
          return vim.list_extend(vim.list_extend(cmd, objs), { '-lm' })
        end,
      },
    },
  })
end

-- LSP: lua-language-server, registered with no plugin. Install it first, see
-- README.md. `library` points it at Neovim's runtime, so it knows `vim.*`.
vim.lsp.config('lua_ls', {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    },
  },
})
if vim.fn.executable('lua-language-server') == 1 then
  vim.lsp.enable('lua_ls')
else
  vim.notify('lua-language-server is not on $PATH: see README.md', vim.log.levels.WARN)
end

-- plex: set up projects and term eagerly, since every workspace's nvim loads
-- this same config. plex starts those with plain `nvim`, which would load
-- ~/.config/nvim instead: $VIMINIT, inherited by every program this nvim
-- starts, points them back at this file.
vim.env.VIMINIT = 'source ' .. vim.fn.fnameescape(vim.fs.joinpath(talk_dir, 'init.lua'))
require('plex.projects').setup()
require('plex.term').setup()

-- plex.termlink: click or `gf` on OSC 8 links printed in terminals
require('plex.termlink').setup()

-- Statusline: the agent state of this window's terminal (plex.term), and
-- the number of agents in every running workspace (plex.explorer).
function _G.TalkStatus()
  local win = vim.g.statusline_winid or vim.api.nvim_get_current_win()
  local icon = PlexTerm.get_icon(vim.api.nvim_win_get_buf(win))
  return (icon and icon .. ' ' or '') .. require('plex.explorer').statusline()
end
vim.o.statusline = '%<%f %h%m%r%=%{v:lua.TalkStatus()} %-14.(%l,%c%V%) %P'

local explorer = require('plex.explorer')
vim.keymap.set('n', '<Leader>ep', explorer.open, { desc = 'Projects' })
vim.keymap.set('n', '<Leader>ew', explorer.open_workspaces, { desc = 'Workspaces' })
vim.keymap.set('n', '<Leader>ea', explorer.open_agents, { desc = 'Agents' })
vim.keymap.set('n', '<Leader>fw', function() PlexProjects.pick() end, { desc = 'Find workspace' })
