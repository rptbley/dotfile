local neodev = {
  'folke/neodev.nvim',
  config = function()
    require('neodev').setup({
      library = {
        types = true,
      }
    })
  end
}

return neodev
