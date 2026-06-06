local lspsaga = {
	"nvimdev/lspsaga.nvim",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",
	},
	config = function()
		require("lspsaga").setup({
			lightbulb = {
				enable = false,
			},
			ui = {
				kind = require("catppuccin.groups.integrations.lsp_saga").custom_kind(),
			},
		})

		local keymap = vim.keymap.set
		local opt = { noremap = true, silent = true }

		keymap("n", "<leader>ca", ":Lspsaga code_action<CR>", opt)
		keymap("n", "gd", ":Lspsaga finder<CR>", opt)
		keymap("n", "gD", ":Lspsaga peek_definition<CR>", opt)
		keymap("n", "gt", ":Lspsaga peek_type_definition<CR>", opt)
		keymap("n", "<leader>rn", ":Lspsaga rename<CR>", opt)
		keymap("n", "K", ":Lspsaga hover_doc<CR>", opt)
		keymap("n", "[e", ":Lspsaga diagnostic_jump_prev<CR>", opt)
		keymap("n", "]e", ":Lspsaga diagnostic_jump_next<CR>", opt)
		keymap("n", "E", ":Lspsaga show_cursor_diagnostics<CR>", opt)
	end,
}

return lspsaga
