local keymap = vim.keymap.set
local opt = { noremap = true, silent = true }

-- increment/decrement
keymap("n", "+", "<C-a>")
keymap("n", "-", "<C-x>")

-- neovim native lsp api keymaps
keymap("n", "gd", vim.lsp.buf.definition, opt)
keymap("n", "gr", vim.lsp.buf.references, opt)
keymap("n", "gi", vim.lsp.buf.implementation, opt)
keymap("n", "gt", vim.lsp.buf.type_definition, opt)
keymap("n", "<leader>ca", vim.lsp.buf.code_action, opt)
keymap("n", "<leader>p", vim.lsp.buf.signature_help, opt)
keymap("n", "<leader>d", vim.diagnostic.open_float, opt)

-- split window
keymap("n", "<leader>|", ":vsplit<CR><C-w>l", opt)
keymap("n", "<leader>-", ":split<CR>", opt)

-- move between split window
keymap("n", "<C-h>", "<C-w>h", opt)
keymap("n", "<C-j>", "<C-w>j", opt)
keymap("n", "<C-k>", "<C-w>k", opt)
keymap("n", "<C-l>", "<C-w>l", opt)

-- tab control
keymap("n", "te", ":tabedit", opt)
keymap("n", "<tab>", ":tabnext<CR>", opt)
keymap("n", "<s-tab>", ":tabprev<CR>", opt)
