local function append_test(name)
  if not name or name == '' then
    return
  end

  local lines = {
    ('def test_%s():'):format(name),
    '    ...',
    '',
  }

  vim.fn.append(vim.fn.line '$', lines)
  vim.cmd 'normal! G'
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function()
    -- Normal mode: word under cursor
    vim.keymap.set('n', '<leader>tf', function()
      append_test(vim.fn.expand '<cword>')
    end, { desc = 'Append Python test for word under cursor' })

    -- Visual mode: selection
    vim.keymap.set('v', '<leader>tf', function()
      vim.cmd 'normal! "zy'
      local name = vim.fn.getreg('z'):gsub('%s+', '')
      append_test(name)
    end, { desc = 'Append Python test for visual selection' })
  end,
})

local function remove_pyright_ignore(start_line, end_line)
  local lines = vim.api.nvim_buf_get_lines(0, start_line, end_line, false)

  for i, line in ipairs(lines) do
    lines[i] = line:gsub('%s*#%s*pyright:%s*ignore%b[]', '')
  end

  vim.api.nvim_buf_set_lines(0, start_line, end_line, false, lines)
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function()
    -- normal mode (current line)
    vim.keymap.set('n', '<leader>pri', function()
      local row = vim.api.nvim_win_get_cursor(0)[1] - 1
      remove_pyright_ignore(row, row + 1)
    end, { buffer = true, desc = 'Remove pyright ignore (line)' })

    -- visual mode (selection)
    vim.keymap.set('v', '<leader>pri', function()
      local start_line = vim.fn.line 'v' - 1
      local end_line = vim.fn.line '.'
      remove_pyright_ignore(start_line, end_line)
    end, { buffer = true, desc = 'Remove pyright ignore (selection)' })

    -- whole buffer
    vim.keymap.set('n', '<leader>prI', function()
      remove_pyright_ignore(0, -1)
    end, { buffer = true, desc = 'Remove pyright ignore (buffer)' })
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function(event)
    vim.keymap.set('n', '<leader>pi', function()
      local row = vim.api.nvim_win_get_cursor(0)[1] - 1
      local line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1]

      local suffix = '  # pyright: ignore[]'
      local new_line = line .. suffix

      vim.api.nvim_buf_set_lines(0, row, row + 1, false, { new_line })

      local col = #new_line - 1
      vim.api.nvim_win_set_cursor(0, { row + 1, col })
      vim.cmd 'startinsert'
    end, {
      buffer = event.buf,
      desc = 'Append pyright ignore and edit inside brackets',
    })
  end,
})
