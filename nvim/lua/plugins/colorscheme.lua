return {
  {
    "pmouraguedes/neodarcula.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = false , -- Enable transparent background
      dim = true, -- Dim inactive windows with a black background
    },
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      transparent_background = true, -- Enable transparent background
    },
  },
  {
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000,
    config = function()
      -- Optionally configure and load the colorscheme
      -- directly inside the plugin declaration.
      vim.g.gruvbox_material_enable_italic = true
      vim.g.gruvbox_material_foreground = 'original'
      vim.g.gruvbox_material_background = 'soft'
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "darcula-jb", -- colors/darcula-jb.lua (IntelliJ Darcula 재현). 이전: "neodarcula"
    },
  },
}
