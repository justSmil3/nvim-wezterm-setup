return { -- Useful plugin to show you pending keybinds.
  'folke/which-key.nvim',
  event = 'VimEnter', -- Sets the loading event to 'VimEnter'
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  config = function() -- This is the function that runs, AFTER loading
    require('which-key').setup()

    -- visual mode
    require('which-key').add {
      { '<leader>h', desc = 'Git [H]unk', mode = 'v' },
    }
  end,
}
