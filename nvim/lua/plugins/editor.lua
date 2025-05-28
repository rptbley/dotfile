local treesitter = {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	config = function()
		local configs = require("nvim-treesitter.configs")

		configs.setup({
			modules = {},
			auto_install = false,
			ignore_install = {},
			ensure_installed = {
				"bash",
				"html",
				"json",
				"markdown_inline",
				"sql",
				"lua",
				"java",
				"javascript",
				"typescript",
				"tsx",
				"toml",
				"vim",
				"yaml",
			},
			sync_install = false,
			highlight = { enable = true },
			indent = { enable = true },
		})
	end,
}

local telescope = {
	"nvim-telescope/telescope.nvim",
	tag = "0.1.8",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{
			"nvim-telescope/telescope-fzf-native.nvim",
			build = "make",
		},
	},
	keys = {
		{ "gd", ":Telescope lsp_definitions<CR>", silent = true, noremap = true },
		{ "gr", ":Telescope lsp_references<CR>", silent = true, noremap = true },
		{ "gi", ":Telescope lsp_implementations<CR>", silent = true, noremap = true },
		{ "gt", ":Telescope lsp_type_definitions<CR>", silent = true, noremap = true },
		{ "<leader>ff", ":Telescope fd<CR>", silent = true, noremap = true },
		{ "<leader>fg", ":Telescope live_grep<CR>", silent = true, noremap = true },
		{ "<leader>fb", ":Telescope buffers<CR>", silent = true, noremap = true },
		{ "<leader>fo", ":Telescope oldfiles<CR>", silent = true, noremap = true },
	},
	config = function()
		local telescope = require("telescope")
		local actions = require("telescope.actions")

		telescope.setup({
			defaults = {
				sorting_strategy = "ascending",
				initial_mode = "normal",
				mappings = {
					i = {
						["<C-h>"] = "which_key",
					},
					n = {
						["q"] = actions.close,
						["o"] = actions.select_default,
						["s"] = actions.select_horizontal,
						["v"] = actions.select_vertical,
					},
				},
			},
			extensions = {
				fzf = {
					fuzzy = true,
					override_generic_sorter = true,
					override_file_sorter = true,
					case_mode = "smart_case",
				},
			},
		})

		telescope.load_extension("fzf")
	end,
}

local neotree = {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
	keys = {
		{ "<leader>1", ":Neotree filesystem toggle<CR>", silent = true, noremap = true },
		{ "<leader>2", ":Neotree float git_status<CR>", silent = true, noremap = true },
		{ "<leader>3", ":Neotree float buffers<CR>", silent = true, noremap = true },
	},
	config = function()
		require("neo-tree").setup({
			window = {
				mappings = {
					["o"] = "open",
					["<Tab>"] = "next_source",
					["oc"] = "none",
					["od"] = "none",
					["og"] = "none",
					["om"] = "none",
					["on"] = "none",
					["os"] = "none",
					["ot"] = "none",
				},
			},
			defaults_component_configs = {
				git_status = {
					symbols = {
						added = "✚",
						modified = "",
						deleted = "✖",
						renamed = "󰁕",
						untracked = "",
						ignored = "",
						unstaged = "󰄱",
						staged = "",
						conflict = "",
					},
				},
			},
		})
	end,
}

local gitsigns = {
	"lewis6991/gitsigns.nvim",
	config = function()
		local gitsigns = require("gitsigns")

		gitsigns.setup()

		vim.keymap.set("n", "<leader>hs", gitsigns.stage_hunk, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hr", gitsigns.reset_hunk, { silent = true, noremap = true })
		vim.keymap.set("v", "<leader>hs", function()
			gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, { silent = true, noremap = true })
		vim.keymap.set("v", "<leader>hr", function()
			gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hS", gitsigns.stage_buffer, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hu", gitsigns.undo_stage_hunk, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hR", gitsigns.reset_buffer, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hp", gitsigns.preview_hunk, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hb", function()
			gitsigns.blame_line({ full = true })
		end, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>tb", gitsigns.toggle_current_line_blame, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hd", gitsigns.diffthis, { silent = true, noremap = true })
		vim.keymap.set("n", "<leader>hD", function()
			gitsigns.diffthis("~")
		end, { silent = true, noremap = true })
	end,
}

local dap = {
	"rcarriga/nvim-dap-ui",
	dependencies = {
		"mfussenegger/nvim-dap",
		"nvim-neotest/nvim-nio",
		"theHamsta/nvim-dap-virtual-text",
	},
	keys = {
		{ "<F3>", ":lua require('dapui').toggle()<CR>", silent = true, noremap = true },
		{ "<F5>", ":DapContinue<CR>", silent = true, noremap = true },
		{ "<F6>", ":DapStepOver<CR>", silent = true, noremap = true },
		{ "<F7>", ":DapStepInto<CR>", silent = true, noremap = true },
		{ "<F8>", ":DapStepOut<CR>", silent = true, noremap = true },
		{ "<leader>bp", ":DapToggleBreakpoint<CR>", silent = true, noremap = true },
		{ "<leader>bn", ':DapNew<CR>|:lua require("dapui").open()<CR>', silent = true, noremap = true },
		{ "<leader>bt", ':DapTerminate<CR>|:lua require("dapui").close()<CR>', silent = true, noremap = true },
		{
			"<leader>tm",
			':DapToggleRepl<CR>|:lua require("jdtls").test_nearest_method()<CR>',
			silent = true,
			noremap = true,
		},
		{ "<leader>tc", ':DapToggleRepl<CR>|:lua require("jdtls").test_class()<CR>', silent = true, noremap = true },
	},
	config = function()
		local dapui = require("dapui")
		dapui.setup()
		require("nvim-dap-virtual-text").setup({})

		local sign = vim.fn.sign_define

		sign("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
		sign("DapBreakpointCondition", { text = "●", texthl = "DapBreakpointCondition", linehl = "", numhl = "" })
		sign("DapLogPoint", { text = "◆", texthl = "DapLogPoint", linehl = "", numhl = "" })
	end,
}

local grug = {
	"MagicDuck/grug-far.nvim",
	cmd = "GrugFar",
	keys = {
		{ "<leader>sr", ":GrugFar<CR>" },
	},
	config = function()
		require("grug-far").setup()
	end,
}

local peek = {
	"toppair/peek.nvim",
	ft = "markdown",
	build = "deno task --quiet build:fast",
	config = function()
		require("peek").setup()
		vim.api.nvim_create_user_command("PeekOpen", require("peek").open, {})
		vim.api.nvim_create_user_command("PeekClose", require("peek").close, {})
	end,
}

return { telescope, treesitter, neotree, gitsigns, dap, grug, peek }
