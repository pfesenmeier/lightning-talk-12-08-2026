-- Minimal config for the lightning talk. Needs Neovim 0.12+ (vim.pack).
-- Try it without touching your own config:
--   nvim -u init.lua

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
-- this same config.
require('plex.projects').setup()
require('plex.term').setup()

local explorer = require('plex.explorer')
vim.keymap.set('n', '<Leader>ep', explorer.open, { desc = 'Projects' })
vim.keymap.set('n', '<Leader>ew', explorer.open_workspaces, { desc = 'Workspaces' })
vim.keymap.set('n', '<Leader>ea', explorer.open_agents, { desc = 'Agents' })
