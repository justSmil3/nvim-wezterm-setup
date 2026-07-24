vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
vim.g.have_nerd_font = false

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.clipboard = 'unnamedplus'
vim.opt.breakindent = true
vim.opt.linebreak = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.smarttab = false
vim.opt.hlsearch = true
vim.opt.spell = true
vim.opt.spelllang = 'en_us'

require 'utils'

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

require("config.lazy")

-- Function to handle Enter key in HTML contexts
function _G.smart_html_enter()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1 -- Cursor position, 1-based index

  -- Check if cursor is between '>' and '<' of HTML tags
  if line:sub(col - 1, col) == '><' then
    -- Calculate the current indentation
    local indent = line:match '^%s*' -- Matches leading whitespace on the line

    -- Construct and execute commands to insert two new lines and adjust the cursor position with proper indentation
    return vim.api.nvim_replace_termcodes('<CR><C-t><CR><C-o>k<C-o>$', true, true, true)
  else
    -- Default behavior of Enter
    return vim.api.nvim_replace_termcodes('<CR>', true, true, true)
  end
end

-- Map the Enter key to use this function in insert mode
-- vim.api.nvim_set_keymap('i', '<CR>', 'v:lua.smart_html_enter()', { expr = true, noremap = true })

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'javascriptreact', 'typescriptreact', 'typescript', 'tsx', 'jsx', 'javascript' },
  callback = function()
    vim.api.nvim_buf_set_keymap(0, 'i', '<CR>', 'v:lua.smart_html_enter()', { expr = true, noremap = true })
  end,
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
