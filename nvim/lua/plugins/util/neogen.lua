local neogen = {
	"danymat/neogen",
	dependencies = {
		"garymjr/nvim-snippets",
	},
	keys = {
		{
			"<leader>cf",
			function()
				require("neogen").generate({ type = "func" })
			end,
			desc = "Geenerate Annotations (Neogen)",
		},
		{
			"<leader>cc",
			function()
				require("neogen").generate({ type = "class" })
			end,
			desc = "Geenerate Annotations (Neogen)",
		},
	},
	opts = {
		snippet_engine = "nvim",
	},
}

return neogen
