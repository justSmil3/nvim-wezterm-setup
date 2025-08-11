return {
  'mfussenegger/nvim-dap',
  event = 'VeryLazy',
  config = function()
    require('nvim-dap').setup {}
  end,
}
