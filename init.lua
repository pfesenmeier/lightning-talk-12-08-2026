-- Minimal config for the lightning talk. Needs Neovim 0.12+ (vim.pack).
-- Try it without touching your own config:
--   nvim -u init.lua

-- Leader first, so mappings below pick it up.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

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
require('slidedeck').setup()
vim.keymap.set('n', '<Leader>s', '<Cmd>Slidedeck<CR>', { desc = 'Slidedeck' })

-- plex: set up projects and term eagerly, since every workspace's nvim loads
-- this same config.
require('plex.projects').setup()
require('plex.term').setup()

local explorer = require('plex.explorer')
vim.keymap.set('n', '<Leader>ep', explorer.open, { desc = 'Projects' })
vim.keymap.set('n', '<Leader>ew', explorer.open_workspaces, { desc = 'Workspaces' })
vim.keymap.set('n', '<Leader>ea', explorer.open_agents, { desc = 'Agents' })
