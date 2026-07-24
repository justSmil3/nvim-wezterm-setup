local function yank_with_regex(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local names = {}

  for _, line in ipairs(lines) do
    local fn = line:match '^%s*def%s+([%w_]+)%s*%('
    if fn then
      table.insert(names, fn)
    end
  end

  return names
end

local function yank_with_treesitter(bufnr)
  local ok, ts = pcall(require, 'vim.treesitter')
  if not ok then
    return nil
  end

  local parser = ts.get_parser(bufnr, 'python')
  if not parser then
    return nil
  end

  local tree = parser:parse()[1]
  if not tree then
    return nil
  end
  local root = tree:root()

  local ok_query, query = pcall(
    ts.query.parse,
    'python',
    [[
    (function_definition
      name: (identifier) @fn)
  ]]
  )
  if not ok_query then
    return nil
  end

  local names = {}
  for _, node in query:iter_captures(root, bufnr) do
    table.insert(names, ts.get_node_text(node, bufnr))
  end

  return names
end

local function split_names(text)
  local names = {}
  -- split on commas, trim whitespace around items
  for raw in text:gmatch '[^,]+' do
    local name = raw:gsub('^%s+', ''):gsub('%s+$', '')
    if name ~= '' then
      table.insert(names, name)
    end
  end
  return names
end

local function collect_existing_tests(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local existing = {}

  -- capture: def test_<name>(
  for _, line in ipairs(lines) do
    local test_name = line:match '^%s*def%s+test_([%w_]+)%s*%('
    if test_name then
      existing[test_name] = true
    end
  end

  return existing
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function(args)
    -- args.buf is the current buffer number
    vim.api.nvim_buf_create_user_command(args.buf, 'YankFnAll', function()
      local names = yank_with_treesitter(args.buf)

      if not names or #names == 0 then
        names = yank_with_regex(args.buf)
        -- optional: print("YankFnAll: used regex fallback")
      end

      local result = table.concat(names, ', ')
      vim.fn.setreg('+', result)
      print('Yanked: ' .. result)
    end, { desc = 'Yank all Python function names as comma-separated list' })
    vim.api.nvim_buf_create_user_command(args.buf, 'DefTestAll', function()
      local text = vim.fn.getreg '+'
      if not text or text == '' then
        print 'DefAllTest: register " is empty (run :YankFnAll first)'
        return
      end

      local names = split_names(text)
      if #names == 0 then
        print 'DefAllTest: no names found'
        return
      end

      local existing = collect_existing_tests(args.buf)

      local lines_to_append = {}
      local added, skipped = 0, 0

      for _, name in ipairs(names) do
        -- we store existing tests without the "test_" prefix
        if existing[name] then
          skipped = skipped + 1
        else
          table.insert(lines_to_append, '')
          table.insert(lines_to_append, ('def test_%s():'):format(name))
          table.insert(lines_to_append, '    ...')
          added = added + 1
        end
      end

      if added > 0 then
        vim.fn.append(vim.fn.line '$', lines_to_append)
      end

      print(('DefAllTest: added %d, skipped %d'):format(added, skipped))
    end, { desc = 'Append test stubs for names in register, skipping existing tests' })
    vim.api.nvim_create_user_command('SortImports', function()
      local buf = 0
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

      local function trim(s)
        return (s:gsub('^%s+', ''):gsub('%s+$', ''))
      end

      -- Make a sort key:
      -- - use first line
      -- - normalize whitespace a bit
      -- - keep case-sensitive (Python style); switch to :lower() if you prefer case-insensitive
      local function sort_key(block)
        local first = block:match '([^\n]+)' or block
        first = trim(first):gsub('%s+', ' ')
        return first
      end

      -- Collect a full Python import statement starting at index i (1-based),
      -- including multiline paren blocks like: from x import (a,\n b,\n c)
      local function collect_stmt(i)
        local stmt = { lines[i] }
        local open_parens = 0

        local function count_parens(s)
          local o = 0
          for c in s:gmatch '.' do
            if c == '(' then
              o = o + 1
            end
            if c == ')' then
              o = o - 1
            end
          end
          return o
        end

        open_parens = open_parens + count_parens(lines[i])

        local j = i
        -- Keep consuming while:
        -- - we're inside parentheses, OR
        -- - line ends with backslash continuation
        while j < #lines do
          local cur = lines[j]
          local in_parens = open_parens > 0
          local has_backslash = cur:match '\\%s*$' ~= nil

          if not in_parens and not has_backslash then
            break
          end

          j = j + 1
          table.insert(stmt, lines[j])
          open_parens = open_parens + count_parens(lines[j])
        end

        return table.concat(stmt, '\n'), j
      end

      local import_blocks = {}
      local from_blocks = {}

      -- Mark which original lines should be removed
      local remove = {}

      local i = 1
      while i <= #lines do
        local line = lines[i]
        if line:match '^%s*import%s+' or line:match '^%s*from%s+' then
          local block, j = collect_stmt(i)

          -- Only treat as import if it truly starts with import/from (ignoring indentation)
          local first = trim((block:match '([^\n]+)' or ''))
          if first:match '^import%s+' then
            table.insert(import_blocks, block)
          elseif first:match '^from%s+' then
            table.insert(from_blocks, block)
          end

          for k = i, j do
            remove[k] = true
          end

          i = j + 1
        else
          i = i + 1
        end
      end

      -- Remove all import lines from the rest of the file
      local other = {}
      for idx, line in ipairs(lines) do
        if not remove[idx] then
          table.insert(other, line)
        end
      end

      table.sort(import_blocks, function(a, b)
        return sort_key(a) < sort_key(b)
      end)
      table.sort(from_blocks, function(a, b)
        return sort_key(a) < sort_key(b)
      end)

      -- Rebuild file: imports, blank line, froms, blank line, rest
      local result = {}

      local function append_blocks(blocks)
        for _, block in ipairs(blocks) do
          -- split block back into lines
          for s in (block .. '\n'):gmatch '([^\n]*)\n' do
            table.insert(result, s)
          end
        end
      end

      if #import_blocks > 0 then
        append_blocks(import_blocks)
      end

      if #import_blocks > 0 and #from_blocks > 0 then
        table.insert(result, '')
      end

      if #from_blocks > 0 then
        append_blocks(from_blocks)
      end

      if #import_blocks > 0 or #from_blocks > 0 then
        table.insert(result, '')
      end

      -- Avoid accumulating too many blank lines at the top
      while #result > 0 and result[1] == '' do
        table.remove(result, 1)
      end

      vim.list_extend(result, other)

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, result)
    end, { desc = 'sort all python imports alphabetically' })
  end,
})
