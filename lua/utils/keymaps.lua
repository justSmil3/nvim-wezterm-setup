vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { desc = 'Go to previous [D]iagnostic message' })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { desc = 'Go to next [D]iagnostic message' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

vim.keymap.set('n', '<leader>w', ':w<cr>', { desc = 'Save' })
vim.keymap.set('n', '<leader>q', ':q<cr>', { desc = 'quit' })
vim.keymap.set('n', '<leader>wq', ':wq<cr>', { desc = 'Save & quit' })
-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
vim.keymap.set('x', '<leader>#', [[:s/^\(\s*\)/\1# /<cr>]], { desc = 'comment selected lines' })
vim.keymap.set('x', '<leader>u', [[:s/^\(\s*\)#\s\?/\1/<CR>]], { desc = 'Uncomment selected lines' })

vim.keymap.set('n', '<leader>"', function()
  local row = vim.fn.line '.' - 1
  local col = vim.fn.col '.' -- 1-based
  local line = vim.api.nvim_get_current_line()
  local len = #line
  if len == 0 then
    return
  end

  local function ch(pos)
    return line:sub(pos, pos)
  end
  local function is_word(pos)
    return pos >= 1 and pos <= len and ch(pos):match '[%w_%-]' ~= nil
  end

  -- cursor must be on a word char (no snapping)
  if not is_word(col) then
    return
  end

  local s, e = col, col
  while is_word(s - 1) do
    s = s - 1
  end
  while is_word(e + 1) do
    e = e + 1
  end

  local word = line:sub(s, e)
  vim.api.nvim_buf_set_text(0, row, s - 1, row, e, { '"' .. word .. '"' })
end, { silent = true })
