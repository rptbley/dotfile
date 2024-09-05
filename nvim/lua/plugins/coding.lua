local autopairs = {
	"echasnovski/mini.pairs",
	event = "InsertEnter",
	config = function()
		require("mini.pairs").setup({
			modes = { insert = true, command = true, terminal = false },
			skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
			skip_ts = { "string" },
			skip_unbalanced = true,
			markdown = true,
		})
	end,
}

local ts_comment = {
	"folke/ts-comments.nvim",
	ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
	opts = {},
}

local lazydev = {
	"folke/lazydev.nvim",
	ft = "lua",
	cmd = "LazyDev",
	opts = {
		library = {
			{ path = "luvit-meta/library", words = { "vim%.uv" } },
			{ path = "LazyVim", words = { "LazyVim" } },
			{ path = "lazy.nvim", words = { "LazyVim" } },
		},
	},
}

local increname = {
	"smjonas/inc-rename.nvim",
	keys = {
		{ "<leader>rn", ":IncRename ", silent = true, noremap = true },
	},
	config = function()
		require("inc_rename").setup()
	end,
}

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
		require("refactoring").setup()
	end,
}

return { autopairs, ts_comment, lazydev, increname, refactoring }
