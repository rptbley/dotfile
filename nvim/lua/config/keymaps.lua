local keymap = vim.keymap.set
local opt = { noremap = true }

-- increment/decrement
keymap("n", "+", "<C-a>")
keymap("n", "-", "<C-x>")

-- neovim native lsp api keymaps
keymap("n", "gd", ":CustomGoToDefinition<CR>", opt)
keymap("n", "K", vim.lsp.buf.hover, opt)
keymap("n", "<leader>ca", vim.lsp.buf.code_action, opt)
keymap("n", "<leader>p", vim.lsp.buf.signature_help, opt)
keymap("n", "<F2>", vim.diagnostic.goto_next, opt)
keymap("n", "<leader>d", vim.diagnostic.open_float, opt)

-- split window
keymap("n", "<leader>|", ":vsplit<CR><C-w>l", opt)
keymap("n", "<leader>-", ":split<CR>", opt)

-- move between split window
keymap("n", "<C-h>", "<C-w>h", opt)
keymap("n", "<C-j>", "<C-w>j", opt)
keymap("n", "<C-k>", "<C-w>k", opt)
keymap("n", "<C-l>", "<C-w>l", opt)

-- resize split window
keymap("n", "<C-w>h", "<C-w><", opt)
keymap("n", "<C-w>j", "<C-w>-", opt)
keymap("n", "<C-w>k", "<C-w>+", opt)
keymap("n", "<C-w>l", "<C-w>>", opt)

-- tab control
keymap("n", "te", ":tabedit", opt)
keymap("n", "<tab>", ":tabnext<CR>", opt)
keymap("n", "<s-tab>", ":tabprev<CR>", opt)
