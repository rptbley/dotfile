local refactoring = {
  'ThePrimeagen/refactoring.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-treesitter/nvim-treesitter'
  },
  config = function()
    require('refactoring').setup()
  end
}

local increname = {
  'smjonas/inc-rename.nvim',
  config = function()
    require('inc_rename').setup()
  end
}

return { refactoring, increname }
