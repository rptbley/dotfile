local treesitter = {
	"nvim-treesitter/nvim-treesitter",
	branch = "master",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		require("nvim-treesitter.configs").setup({
			modules = {},
			ignore_install = {},
			ensure_installed = {
				"c",
				"lua",
				"luadoc",
				"vim",
				"vimdoc",
				"markdown",
				"markdown_inline",
				"bash",
				"css",
				"dockerfile",
				"dot",
				"html",
				"java",
				"javadoc",
				"javascript",
				"jsdoc",
				"json",
				"scss",
				"sql",
				"tmux",
				"tsx",
				"typescript",
				"typespec",
			},
			sync_install = false,
			auto_install = true,
			highlight = { enable = true },
			indent = { enable = true },
		})
	end,
}

return treesitter
