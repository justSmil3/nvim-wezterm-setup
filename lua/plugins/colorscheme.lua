return { 
    'Shatur/neovim-ayu',
    priority = 1000, 
    init = function()
      require('ayu').setup {
        style = 'dark',
        transparent = true,
        styles = {
          sidebars = 'transparent',
          floats = 'transparent',
        },
      }
      vim.cmd.colorscheme 'ayu-dark'

      vim.api.nvim_set_hl(0, 'CursorLine', { bg = 'none' })
      vim.api.nvim_set_hl(0, 'CursorLineNr', { bg = 'none' })

      vim.cmd.hi 'Comment gui=none'
    end,
  }
