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
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "darcula-jb", -- colors/darcula-jb.lua (IntelliJ Darcula 재현). 이전: "neodarcula"
    },
  },
}
