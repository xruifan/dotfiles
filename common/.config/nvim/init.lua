-- disable netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Set <space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Compat shims for APIs renamed in Nvim 0.13 that some plugins still call
-- by their old names (plenary.nvim -- archived upstream -- and
-- telescope-ui-select use vim.F.if_nil; lazydev.nvim, trouble.nvim and
-- lspconfig server configs use vim.uri_*). Guarded on the new names
-- existing, so this is a no-op on older Nvim. Remove once upstream fixes land.
if vim.nonnil then
  vim.F.if_nil = vim.nonnil
end
if vim.uri and vim.uri.from_buf then
  vim.uri_from_bufnr = vim.uri.from_buf
  vim.uri_from_fname = vim.uri.from_fname
  vim.uri_to_bufnr = vim.uri.to_buf
  vim.uri_to_fname = vim.uri.to_fname
end

-- Make line numbers default
vim.opt.number = true

-- Enable mouse mode
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  See `:help 'clipboard'`
-- Prefer the native clipboard provider (wl-copy/pbcopy/xclip). Only force
-- OSC 52 when no provider is available, e.g. in a bare SSH session; always
-- forcing it breaks large pastes and terminals without OSC 52 support.
vim.opt.clipboard = 'unnamedplus'
if vim.fn['provider#clipboard#Executable']() == '' then
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = {
      ['+'] = require('vim.ui.clipboard.osc52').copy '+',
      ['*'] = require('vim.ui.clipboard.osc52').copy '*',
    },
    paste = {
      ['+'] = require('vim.ui.clipboard.osc52').paste '+',
      ['*'] = require('vim.ui.clipboard.osc52').paste '*',
    },
  }
end

-- Enable break indent
vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or capital in search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace in the editor.
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live as typing.
vim.opt.inccommand = 'split'

-- Show which line cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Exit terminal mode in the builtin terminal
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Keybinds to make split navigation easier.
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    -- vim.hl.hl_op (Nvim 0.13+) replaces deprecated vim.hl.on_yank.
    if vim.hl.hl_op then
      vim.hl.hl_op()
    else
      vim.hl.on_yank()
    end
  end,
})

-- [[ Install `lazy.nvim` plugin manager ]]
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
end ---@diagnostic disable-next-line: undefined-field
vim.opt.runtimepath:prepend(lazypath)

-- [[ Configure and install plugins ]]
require('lazy').setup({
  { import = 'plugins' },
}, {
  -- Cap parallel git tasks: unlimited (the Linux default) bursts 34 parallel
  -- DNS lookups at the router resolver (192.168.100.53), which drops them
  -- after ~9 queries -> "Could not resolve host: github.com" on sync/update.
  concurrency = 4,
})

-- [[ Big-file handling (see lua/bigfile.lua) ]]
require('bigfile').setup()
