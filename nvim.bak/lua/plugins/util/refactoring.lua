local refactoring = {
	"ThePrimeagen/refactoring.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
	},
	keys = {
		{
			"<leader>rr",
			':lua require("refactoring").select_refactor()<CR>',
			mode = { "n", "x" },
			silent = true,
			noremap = true,
		},
	},
	config = function()
		require("refactoring").setup({})
	end,
}

return refactoring
