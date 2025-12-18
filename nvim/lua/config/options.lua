local options = vim.o

options.backup = false
options.showcmd = true
options.cmdheight = 1
options.scrolloff = 20
options.expandtab = true
options.background = "dark"
options.endofline = false
options.ignorecase = true
options.breakindent = true
options.number = true
options.relativenumber = true
options.smartindent = true
options.smarttab = true
options.tabstop = 2
options.shiftwidth = 2
options.swapfile = false
options.title = true
options.termguicolors = true
options.cursorline = true
options.signcolumn = 'number'
vim.opt.clipboard = "unnamedplus"
vim.opt.path:append({ "**" })
vim.opt.wildignore:append({ "*/node_modules/*" })

vim.g.mapleader = " "
vim.g.maplocalleader = " "
