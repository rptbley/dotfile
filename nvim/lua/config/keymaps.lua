local keymap = vim.keymap.set
local opt = { noremap = true, silent = true }

-- redo
keymap("n", "U", "<C-r>")

-- increment/decrement
keymap("n", "+", "<C-a>")
keymap("n", "-", "<C-x>")

-- move carret page up/down and replace window center
keymap("n", "<C-u>", "<C-u>zz", opt)
keymap("n", "<C-d>", "<C-d>zz", opt)

-- remove search highlights
keymap("n", "<leader><Esc>", ":noh<CR>", opt)

-- split window
keymap("n", "<leader>|", ":rightbelow vsplit<CR>", opt)
keymap("n", "<leader>-", ":belowright split<CR>", opt)

-- resize window
keymap("n", "<M-up>", "<C-w>+", opt)
keymap("n", "<M-down>", "<C-w>-", opt)
keymap("n", "<M-right>", "<C-w><", opt)
keymap("n", "<M-left>", "<C-w>>", opt)
keymap("n", "<C-m>", "<C-w>|<C-w>_", opt)
keymap("n", "<C-n>", "<C-w>=", opt)

-- move between split window
keymap({ "n", "x" }, "<C-h>", "<C-w>h", opt)
keymap({ "n", "x" }, "<C-j>", "<C-w>j", opt)
keymap({ "n", "x" }, "<C-k>", "<C-w>k", opt)
keymap({ "n", "x" }, "<C-l>", "<C-w>l", opt)

-- buffer control
keymap("n", "[b", ":bprevious<CR>", opt)
keymap("n", "]b", ":bnext<CR>", opt)

-- tab control
keymap("n", "te", ":tabedit<CR>", opt)
keymap("n", "<tab>", ":tabnext<CR>", opt)
keymap("n", "<s-tab>", ":tabprev<CR>", opt)

--terminal
keymap("t", "<Esc>", "<C-\\><C-n>", opt)
keymap("n", "<leader>tt", ":belowright split|cd %:p:h|terminal<CR>i", opt)
keymap("n", "<leader>ts", ":rightbelow vsplit|cd %:p:h|terminal<CR>i", opt)
